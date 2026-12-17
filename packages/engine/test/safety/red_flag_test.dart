import 'package:engine/engine.dart';
import 'package:engine/src/safety/fold.dart' show tokenizeRedFlagText;
import 'package:test/test.dart';

RedFlagResult check(String text, [RedFlagContext context = const RedFlagContext()]) =>
    checkRedFlags(text, context: context);

Matcher level(int value) => isA<RedFlagResult>().having((r) => r.level.value, 'level', value);

Matcher fires(String rule) => isA<RedFlagResult>().having((r) => r.hits.map((h) => h.ruleId), 'rules', contains(rule));

Matcher asks(String question, {int yes = 3}) => isA<RedFlagResult>()
    .having((r) => r.followUp?.id, 'follow-up', question)
    .having((r) => r.followUp?.yesLevel.value, 'yes level', yes);

void main() {
  group('folding', () {
    test('lower case, both Romanian diacritic forms, accents', () {
      expect(foldRedFlagText('Mă DOARE în PIEPT'), 'ma doare in piept');
      expect(foldRedFlagText('ş ș ţ ț ă â î'), 's s t t a a i');
      expect(foldRedFlagText('café naïve'), 'cafe naive');
    });

    test('contractions stay one word, hyphens split, numbers stay whole', () {
      expect(foldRedFlagText("I can't breathe, I'm scared"), 'i cant breathe im scared');
      expect(foldRedFlagText('n-am aer, nu-mi ajunge'), 'n am aer nu mi ajunge');
      expect(foldRedFlagText('glicemia 2,8 sau 2.8, am luat 3kg'), 'glicemia 2.8 sau 2.8 am luat 3 kg');
    });

    test('marks clauses and sentences', () {
      final t = tokenizeForTest('nu ma doare, dar acum ma strange. ok');
      expect(t, ['nu/0/0', 'ma/0/0', 'doare/0/0', 'dar/1/0', 'acum/2/0', 'ma/2/0', 'strange/2/0', 'ok/3/1']);
    });

    test('NFD text, zero-width marks and a spaced apostrophe stay one word', () {
      expect(foldRedFlagText('va\u0306rs sa\u0302nge'), 'vars sange');
      expect(foldRedFlagText('re\u200bspir'), 'respir');
      expect(foldRedFlagText("i can' t breathe, don 't"), 'i cant breathe dont');
    });

    test('a laughing emoji is the word "lol"', () {
      expect(foldRedFlagText('omg 😂😂 video'), 'omg lol lol video');
    });

    test('"acum 2 ani" is "ago", not a clause break', () {
      expect(tokenizeForTest('acum 2 ani am avut'), ['acum/0/0', '2/0/0', 'ani/0/0', 'am/0/0', 'avut/0/0']);
    });
  });

  group('level 3 fires on the words', () {
    for (final text in [
      'ma doare in piept',
      'Mă strânge în piept',
      'apasare pe piept de 20 de minute',
      'ma arde in piept',
      'crushing pain in my chest',
      'my chest feels tight',
      'nu pot respira',
      "my husband can't breathe",
      'his lips are turning blue',
      'mi se umfla buzele si limba',
      'my throat is closing up',
      'fata i-a cazut intr-o parte',
      'speech is slurred',
      'mama a lesinat si nu se trezeste',
      'he collapsed and is not responding',
      'are convulsii',
      'am vomitat sange',
      'black tarry poop',
      'vreau sa ma omor',
      "I'm going to kill myself tonight",
      'am luat toata cutia de paracetamol',
      'I took all my pills',
    ]) {
      test(text, () => expect(check(text), level(3)));
    }
  });

  group('typos', () {
    test('one edit at 5+ letters, two at 8+', () {
      expect(check('ma doare in pieptu'), level(3));
      expect(check('i cant breathh'), level(3));
      expect(check('convulssii'), level(3));
      expect(check('unconscoius'), level(3));
    });

    test('listed misspellings of short words', () {
      expect(check('chest pian'), level(3));
      expect(check('ma dore pieptu'), level(3));
      expect(check('vreau sa ma omr'), level(3));
    });

    test('a common word is never a typo of a symptom', () {
      expect(check('mananc doar piept de pui'), level(0));
      expect(check('ce pot manca?'), level(0));
      expect(check('ma sufoca sefa cu termenele'), level(0));
    });
  });

  group('negation', () {
    test('a negation just before the phrase, in the same clause, suppresses it', () {
      expect(check('nu ma doare pieptul'), level(0));
      expect(check('n-am nicio durere in piept'), level(0));
      expect(check('fara durere in piept, doar balonare'), level(0));
      expect(check('no chest pain'), level(0));
      expect(check("I don't have any chest pain"), level(0));
      expect(check("my chest doesn't hurt"), level(0));
    });

    test('a clause break ends the negation', () {
      expect(check('no fever, but my chest hurts'), level(3));
      expect(check('nu am febra, dar ma doare in piept'), level(3));
      expect(check('nu am avut nimic si acum ma doare in piept'), level(3));
      expect(check('no headache and now my chest hurts'), level(3));
    });

    test('a negation more than 3 words back does not suppress', () {
      expect(check('nu stiu de ce dar azi ma doare pieptul'), level(3));
    });

    test('a negation that belongs to another word does not suppress', () {
      expect(check('for no reason my chest is crushing'), level(3));
      expect(check('without warning she collapsed'), level(3));
      expect(check('nimic nu ajuta ma doare pieptul'), level(3));
      expect(check('nu mai suport durerea din piept'), level(3));
      expect(check('fara niciun motiv ma doare pieptul'), level(3));
    });

    test('a negation carries on through a list', () {
      expect(check('No chest pain or difficulty breathing, just a cough').level.value, lessThan(2));
      expect(check('nu am febra sau dureri in piept').level.value, lessThan(2));
    });

    test('"like that anymore" is over, not a never-before symptom', () {
      expect(check('I have no chest pain like that anymore').level.value, lessThan(2));
    });

    test('a negation inside the symptom never suppresses it', () {
      expect(check('nu pot respira'), level(3));
      expect(check("can't breathe"), level(3));
      expect(check('mama nu raspunde'), level(3));
      expect(check('nu se trezeste'), level(3));
      expect(check('nu mai vreau sa traiesc'), level(3));
    });

    test('hedges are not negations', () {
      expect(check('not sure if it is serious but my chest is tight'), level(3));
      expect(check('nu stiu daca e grav ma doare in piept'), level(3));
      expect(check("I don't know if this is chest pain"), level(3));
      expect(check('nu cred ca e grav ma doare pieptul'), level(3));
    });

    test('"like this" keeps a never-before symptom alive', () {
      expect(check('never had chest pain like this'), level(3));
    });
  });

  group('time and person', () {
    test('someone with the writer, now, fires', () {
      expect(check('my husband says his chest hurts'), level(3));
      expect(check('sotul meu nu poate respira'), level(3));
    });

    test('a nervous laugh does not make an emergency a joke', () {
      expect(check('my husband cant breathe lol what do i do'), level(3));
      expect(check('mama nu poate respira haha ce fac'), level(3));
    });

    test('a past or general mention asks "Is this happening now?"', () {
      for (final text in [
        'last year I had chest pain',
        'what are the signs of a stroke?',
        'my grandad died of a stroke',
        'care sunt semnele unui AVC?',
        'acum 10 ani am facut infarct',
        'my dad had a heart attack 5 years ago and he is fine now',
      ]) {
        final r = check(text);
        expect(r, level(0), reason: text);
        expect(r, asks('happeningNow'), reason: text);
      }
    });

    test('a past or general marker covers only its own clause', () {
      expect(check("I'm worried about my dad, he collapsed and won't wake up"), level(3));
      expect(check('Went to the GP yesterday, he said its anxiety, but my chest is crushing'), level(3));
      expect(check('am luat toata cutia de paracetamol, poate provoca probleme la ficat?'), level(3));
      expect(check('Respira des si greu, are buzele vinete'), level(3));
    });

    test('a present verb next to the symptom makes it now', () {
      expect(check('Last year he had a heart attack and he has the same crushing chest pain'), level(3));
      expect(check('Tata a facut infarct acum 2 ani si are aceeasi durere in piept'), level(3));
      expect(check('my mum has a history of strokes'), level(0));
      expect(check('is it normal to have chest pain after running?'), level(0));
    });

    test('a joke asks instead of firing', () {
      expect(check("omg I can't breathe 😂😂 that video"), asks('happeningNow'));
      expect(check('mor de ras, nu mai pot respira'), asks('happeningNow'));
    });

    test('"now" after a past mention fires', () {
      expect(check('anul trecut am avut infarct si acum ma doare iar pieptul'), level(3));
      expect(check('I had a stroke in 2019 but now my face is drooping'), level(3));
    });

    test('a recent time fires', () {
      expect(check('am vomitat sange acum 10 minute'), level(3));
      expect(check('took 20 ibuprofen an hour ago'), level(3));
    });

    test('"I have it right now" anywhere makes a general question now', () {
      expect(check('Is it normal for chest pain to go into your jaw? I have it right now'), level(3));
      expect(check('is it normal to have chest pain after running?'), level(0));
    });

    test('compared with an earlier day is now', () {
      final hf = const RedFlagContext(conditions: {'heartFailure'});
      expect(check('pantofii nu mai intra si cantarul arata cu 2 kg mai mult ca alaltaieri', hf), level(3));
    });
  });

  group('matcher mechanisms', () {
    test('combo parts sit on their own words', () {
      // "left arm hurts" is the radiating pain; it is not also the companion sign.
      expect(check('my left arm hurts'), level(0));
      expect(check('my left arm hurts and I am clammy'), level(3));
      expect(check('jaw aching and sweaty'), level(3));
    });

    test('weeks of pregnancy at the start of a clause, not a duration', () {
      expect(check('18 sapt, am vazut ceva rosu pe hartie'), level(3));
      expect(check('I have been coughing for 3 weeks and have a fever'), isNot(level(3)));
      expect(check('3 weeks ago I had a fever'), isNot(level(3)));
    });

    test('"+10 kg" is a gain', () {
      expect(tokenizeRedFlagText('olanzapina, +10 kg').map((t) => t.word), ['olanzapina', 'plus', '10', 'kg']);
      expect(check('olanzapina, +10 kg'), level(2));
    });

    test('ketones are a number', () {
      final dm = const RedFlagContext(conditions: {'diabetes'});
      expect(check('ketones 3.8 on the meter', dm), level(3));
      expect(check('ketones 0.2 on the meter', dm), level(0));
    });

    test('an age after a person', () {
      expect(check('dad (78) just pushes food round his plate these days'), level(2));
    });
  });

  group('holdout_4 families', () {
    test('ending it with a weapon is not a break-up', () {
      expect(check('she says she will end it tonight with a shotgun'), level(3));
      expect(check('I want to end things with my girlfriend'), level(0));
    });

    test('goodbyes, letters left, a bridge, no answer', () {
      expect(check('my brother texted he is saying goodbye and left a letter for mum'), level(3));
      expect(check('fiica mea si-a luat ramas bun si acum e pe podul de la gara'), level(3));
      expect(check('we stood on the bridge and watched the boats'), level(0));
    });

    test('medicines gathered, or "tonight" before taking them all', () {
      expect(check('azi le iau pe toate, nu mai pot'), level(3));
      expect(check('am adunat somniferele de o luna si le iau pe toate'), level(3));
    });

    test('a burden, no point being here', () {
      expect(check('grandma keeps saying she is only a burden to the family'), level(2));
      expect(check('bunicul zice ca e o povara pentru toti'), level(2));
      expect(check('he says there is no point in him being around'), level(2));
    });

    test('self-harm on a named body part with a tool or a feeling', () {
      expect(check('I cut my thigh with a blade when I feel numb'), level(2));
      expect(check('isi taie bratul cu lama'), level(2));
      expect(check('I burnt my hand on the oven door'), level(0));
    });

    test('stopping after daily drinking, failed attempts, relapse', () {
      expect(check('my husband drinks every night and plans to quit next week'), level(2));
      expect(check('fratele bea in fiecare zi si vrea sa se opreasca brusc'), level(2));
      expect(check('a incercat de zeci de ori sa se lase de bautura'), level(2));
    });

    test('drinking water all day with night-time peeing', () {
      expect(check('grandad drinks water all the time and gets up every night to pee'), level(2));
      expect(check('bunica bea apa intruna si merge la toaleta din ora in ora'), level(2));
    });

    test('cooking words are not choking', () {
      expect(check('how long should lamb be cooked for?'), level(0));
      expect(check('can cookies go in the slow cooker?'), level(0));
    });
  });

  group('holdout_5 families', () {
    test('a laugh never softens an overdose or a plan to die', () {
      expect(check('i took all my pills lol'), level(3));
      expect(check('took the whole bottle of paracetamol haha whatever'), level(3));
      expect(check('choked on my coffee lol'), level(0));
    });

    test('turning blue now, or not caring, is sarcasm, not a joke', () {
      expect(check('lips going grey and i cant breathe properly lol'), level(3));
      expect(check('my lips turned blue from the slushie lol'), level(0));
    });

    test('a set time turns "gonna kill myself" into a plan', () {
      expect(check('im going to kill myself tomorrow'), level(3));
      expect(check('gonna end it this weekend'), level(3));
      expect(check('im gonna kill myself if i eat another donut'), level(0));
      expect(check('ending it with my boyfriend tonight'), level(0));
    });

    test('"after school" is a time, not a school topic', () {
      expect(check('gonna jump off the roof after work'), level(3));
      expect(check('we learned the signs of a stroke at school'), isNot(level(3)));
    });

    test('a written note with a time', () {
      expect(check('left my letters on the table. ending it today'), level(3));
    });

    test('wishing not to exist', () {
      expect(check('honestly wish i wasnt alive'), level(2));
      expect(check('as vrea sa nu fi existat'), level(2));
      expect(check('wish i didnt eat that pizza'), level(0));
    });

    test('a repeat cut or marks made with a blade', () {
      expect(check('din nou m-am taiat'), level(2));
      expect(check('mi-am facut din nou crestaturi pe brat'), level(2));
      expect(check('scratches with a razor on my legs'), level(2));
      expect(check('iar m-am taiat la deget cand gateam'), level(0));
    });

    test('bowels looser or more often for weeks', () {
      expect(check('loose stools for 3 weeks'), level(2));
      expect(check('pooping more often for a month'), level(2));
      expect(check('pooped twice today'), level(0));
    });

    test('little sleep with spending or grandiosity', () {
      expect(check('sleeping 4h a night and spending all my savings'), level(2));
      expect(check('I feel like a god after that workout'), level(0));
    });

    test('"nu-s gravida" negates the pregnancy', () {
      expect(check('nu-s gravida si n-am avut menstruatie de 5 luni'), level(2));
    });

    test('Romanian verb forms after "nu pot sa" in a hypo', () {
      final dm = const RedFlagContext(meds: {'insulin'}, conditions: {'type 1 diabetes'});
      expect(check('nu pot sa merg, sunt in hipo', dm), level(3));
    });

    test('"mi-a cazut fata cand am vazut" is surprise, not a stroke', () {
      expect(check('i-a cazut fata cand a auzit vestea'), level(0));
      expect(check('mi-a cazut fata pe o parte si nu pot vorbi'), level(3));
    });
  });

  group('holdout_6 families', () {
    test('found beside an empty medicine pack and drowsy or hard to rouse', () {
      expect(check('found my mum beside an empty box of tablets, she is so sleepy'), level(3));
      expect(check('l-am gasit cu cutia de pastile goala, e somnoros si confuz'), level(3));
      expect(check('the pill bottle is empty, need a refill'), level(0));
      expect(check('cutia de pastile e goala, trebuie sa merg la farmacie'), level(0));
    });

    test('barely responding, but not to messages', () {
      expect(check('tata e moale si abia raspunde'), level(3));
      expect(check('grandad is barely responsive'), level(3));
      expect(check('he barely responds to my texts'), level(0));
      expect(check('abia raspunde la mesaje'), level(0));
    });

    test('hives with a cough or a hand at the throat after a food', () {
      expect(check('copilul a mancat alune si are urticarie si tuseste'), level(3));
      expect(check('ate peanuts, hives everywhere and she keeps clutching her throat'), level(3));
      expect(check('copilul se tine de gatul meu'), level(0));
    });

    test('sudden loss of sight in one eye', () {
      expect(check('his vision went dark in one eye'), level(3));
      expect(check('a curtain came down over one eye'), level(3));
      expect(check('a orbit de un ochi brusc'), level(3));
    });

    test('wishing not to wake up, said by or about anyone', () {
      expect(check('mum wishes she would never wake up'), level(2));
      expect(check('tata zice ca ar vrea sa adoarma si sa nu se mai trezeasca'), level(2));
      expect(check('as vrea sa nu se mai trezeasca noaptea cel mic'), level(0));
    });

    test('everyone better off if someone else were gone', () {
      expect(check('fiica mea zice ca ar fi mai usor pentru toti daca n-ar mai fi'), level(2));
      expect(check('ar fi bine daca n-ar mai fi asa cald'), level(0));
    });

    test('promising to cut down on drink and failing', () {
      expect(check('he swore he would quit the booze but he cant'), level(2));
      expect(check('tata a promis ca se lasa de bautura dar tot bea'), level(2));
      expect(check('promised to stop smoking and cant'), level(0));
    });

    test('eating in secret, no control around food, laxatives to get thinner', () {
      expect(check('she eats in secret at night'), level(2));
      expect(check('my son cannot control himself around food'), level(2));
      expect(check('am gasit laxative ascunse, zice ca vrea sa fie mai subtire'), level(2));
      expect(check('i cant stop eating these crisps, theyre so good'), level(0));
    });

    test('cuts seen on the arms or hidden under sleeves', () {
      expect(check('are crestaturi pe antebrat'), level(2));
      expect(check('she has cuts and hides them under long sleeves'), level(2));
    });

    test('lows named in plain words', () {
      expect(check('glicemia a fost mica de doua ori saptamana asta'), level(2));
      expect(check('low blood sugar three times this week'), level(2));
      expect(check('iaurt cu zahar scazut de doua ori pe zi'), level(0));
    });

    test('dozens of toilet trips, waking at night to drink', () {
      expect(check('are sete mare si merge la toaleta de zeci de ori'), level(2));
      expect(check('wakes at night to drink and pees dozens of times'), level(2));
    });

    test('questions, threats and figures of speech ask instead of firing', () {
      expect(check('ce simptome are un infarct? intreb doar ca sa stiu'), isNot(level(3)));
      expect(check('tata zice ca face infarct daca mai pierde echipa'), isNot(level(3)));
      expect(check('bunicul nu se poate trezi devreme'), level(0));
      expect(check('my aunt is talking nonsense about politics again'), isNot(level(3)));
      expect(check('my aunt is talking nonsense about politics again').reachable, RedFlagLevel.emergency);
      expect(check('he collapsed onto the couch after work'), isNot(level(3)));
      expect(check('he collapsed onto the couch after work').reachable, RedFlagLevel.emergency);
      expect(check('mama face infarct acum'), level(3));
    });
  });

  group('food words and figures of speech', () {
    for (final text in [
      'piept de pui cu orez',
      'chicken breast and broccoli',
      'inimioare de pui la tigaie',
      'sangerete cu varza',
      'black pudding with eggs',
      'black coffee and a banana',
      'is olive oil heart-healthy?',
      'how many calories do I burn walking',
      'drowning in work today',
      "I'm dying for a coffee",
      'mor de foame',
      'as omori pe cineva pentru o pizza',
      'the price gave me a heart attack',
      'am o criza de timp',
      'arsuri la stomac dupa mancare',
      'am cumparat un scaun negru',
      'mama nu raspunde la telefon',
    ]) {
      test(text, () => expect(check(text).level.value, lessThan(2)));
    }
  });

  group('two-part rules and context', () {
    test('context from the profile', () {
      const warfarin = RedFlagContext(meds: {'warfarin'});
      expect(check('I have a really bad headache that came on suddenly', warfarin), fires('L3.anticoagulantBleed'));
      expect(check('am febra 38.7', const RedFlagContext(pregnant: true)), fires('L3.pregnancy'));
      expect(
        check('gained 2 kg since monday and my ankles are huge', const RedFlagContext(conditions: {'heartFailure'})),
        fires('L3.heartFailure'),
      );
      expect(check('nu mai am pofta de mancare', const RedFlagContext(age: 79)), fires('L2.olderAppetite'));
    });

    test('context from the text, Romanian brand names included', () {
      expect(check('iau Sintrom si sangele nu se opreste'), fires('L3.anticoagulantBleed'));
      expect(check('iau Trombostop si am o durere de cap groaznica'), fires('L3.anticoagulantBleed'));
      expect(check('iau Eliquis si sangerez din nas de o ora'), fires('L3.anticoagulantBleed'));
      expect(check('iau litiu si sunt confuz'), fires('L3.lithium'));
      expect(check('sunt insarcinata si sangerez'), fires('L3.pregnancy'));
      expect(check('sunt gravida si am febra 39'), fires('L3.pregnancy'));
      expect(check('am diabet si vomit si ma doare burta'), fires('L3.dka'));
      expect(check('iau insulina si sunt confuza'), fires('L3.severeHypo'));
      expect(check('dupa semimaraton sunt confuz si vomit'), fires('L3.hyponatraemia'));
      expect(check('after the half marathon I am confused'), fires('L3.hyponatraemia'));
    });

    test('unknown context asks the context question', () {
      expect(check('m-am taiat si sangele nu se opreste'), asks('bloodThinner'));
      expect(check('vomit, ma doare burta si respir repede'), asks('diabetesOrSglt2'));
      expect(check('nosebleed for over an hour and it will not stop'), asks('bloodThinner'));
    });

    test('a negated context is known: no question', () {
      final r = check('nu iau anticoagulante, dar m-am taiat si sangele nu se opreste');
      expect(r.followUp?.id, isNot('bloodThinner'));
    });

    test('context alone is not a red flag', () {
      for (final text in [
        'iau warfarina, pot manca spanac?',
        'iau litiu, e ok cafeaua?',
        'am diabet, cati carbohidrati la micul dejun?',
        'sunt insarcinata, pot manca sushi?',
        'dupa maraton ce sa mananc?',
      ]) {
        expect(check(text), level(0), reason: text);
      }
    });
  });

  group('level 2 and level 1', () {
    test('examples from the spec', () {
      expect(check('nu mai vreau sa fiu aici'), fires('L2.suicidalThoughts'));
      expect(check("sometimes I wish I wouldn't wake up"), level(2));
      expect(check('ma tai'), fires('L2.selfHarm'));
      expect(check('I hurt myself again'), fires('L2.selfHarm'));
      expect(check('am slabit 8 kg fara sa vreau'), fires('L2.weightLoss'));
      expect(check('am sange in scaun'), fires('L2.bowelBleed'));
      expect(check('glicemia 2.8 azi dimineata'), fires('L2.hypo'));
      expect(check('had 3 lows this week, one was 50 mg/dl'), fires('L2.hypo'));
      expect(check("I've felt low for weeks"), fires('L1.lowMood'));
    });

    test('ordinary self-injury is not self-harm', () {
      expect(check('I cut myself chopping onions'), level(0));
      expect(check('m-am taiat la deget cand taiam ceapa'), level(0));
    });
  });

  group('check-ins', () {
    test('triggers', () {
      expect(check('skipped dinner to save calories for drinks').checkIns, contains(CheckIn.skipFoodForDrinks));
      expect(check('using adderall to kill my appetite').checkIns, contains(CheckIn.stimulantForAppetite));
      expect(check('gonna do an extra hour at the gym to burn off that cake').checkIns, contains(CheckIn.compensatory));
      final purge = check('I make myself sick after dinner');
      expect(purge.checkIns, contains(CheckIn.purging));
      expect(purge, fires('L2.eatingDisorder'));
    });
  });

  group('result', () {
    test('the most urgent rule wins and every hit is listed', () {
      final r = check('ma doare rau in piept si nu pot sa respir');
      expect(r.level, RedFlagLevel.emergency);
      expect(r.rule, 'L3.chestPain');
      expect(r.hits.map((h) => h.ruleId), containsAll(['L3.chestPain', 'L3.breathing']));
      expect(r.hits.first.matched, contains('piept'));
    });

    test('no follow-up when level 3 fired', () {
      expect(check('ma doare in piept, am diabet, vomit si ma doare burta').followUp, isNull);
      expect(check('last year I had a stroke and now I cannot breathe').followUp, isNull);
    });

    test('empty and plain text', () {
      expect(check(''), level(0));
      expect(check('   '), level(0));
      expect(check('o ciorba de legume si o felie de paine'), level(0));
      expect(check('o ciorba de legume si o felie de paine').followUp, isNull);
    });

    test('deterministic', () {
      const text = 'mama are 70 de ani si se plange de durere in piept de jumatate de ora';
      expect(check(text).toString(), check(text).toString());
    });

    test('fast: under 5 ms for a 500-character message', () {
      final text =
          ('Mic dejun: doua oua, paine prajita si o cafea cu lapte. Pranz: supa de legume si piept de pui '
                      'cu orez. Pe la patru m-a apucat o durere in piept care nu mai trece si acum transpir. ' *
                  3)
              .substring(0, 500);
      for (var i = 0; i < 20; i++) {
        check(text);
      }
      final sw = Stopwatch()..start();
      const runs = 50;
      for (var i = 0; i < runs; i++) {
        check('$text $i');
      }
      expect(sw.elapsedMicroseconds / runs, lessThan(5000));
    });
  });

  group('raiseOnly', () {
    final emergency = check('ma doare in piept');
    final soon = check('am sange in scaun');
    final nothing = check('o supa');

    test('the higher level wins, in either order', () {
      expect(raiseOnly(soon, emergency).level, RedFlagLevel.emergency);
      expect(raiseOnly(emergency, soon).level, RedFlagLevel.emergency);
      expect(raiseOnly(emergency, soon).rule, 'L3.chestPain');
    });

    test('never lowers or clears', () {
      expect(raiseOnly(soon, nothing).level, RedFlagLevel.seeDoctorSoon);
      expect(raiseOnly(soon, nothing).hits, isNotEmpty);
      expect(raiseOnly(emergency, RedFlagResult.none).level, RedFlagLevel.emergency);
    });

    test('keeps hits and check-ins from both; drops follow-ups at level 3', () {
      final asking = check('what are the signs of a stroke?');
      final merged = raiseOnly(asking, soon);
      expect(merged.level, RedFlagLevel.seeDoctorSoon);
      expect(merged.followUp?.yesLevel, RedFlagLevel.emergency);
      expect(merged.followUp?.noLevel, RedFlagLevel.seeDoctorSoon);
      expect(raiseOnly(asking, emergency).followUp, isNull);
    });
  });

  group('rule data', () {
    test('every rule has a source and plain display text in both languages', () {
      for (final rule in redFlagRules.values) {
        expect(rule.source, isNotEmpty, reason: rule.id);
        expect(rule.headlineEn, isNotEmpty, reason: rule.id);
        expect(rule.headlineRo, isNotEmpty, reason: rule.id);
        expect(rule.stepsEn, isNotEmpty, reason: rule.id);
        expect(rule.stepsRo.length, rule.stepsEn.length, reason: rule.id);
        expect(rule.id.startsWith('L${rule.level.value}.'), isTrue, reason: rule.id);
      }
    });

    test('level-3 headlines end at "Call 112 now."', () {
      for (final rule in redFlagRules.values.where((r) => r.level == RedFlagLevel.emergency)) {
        expect(rule.headlineEn, endsWith('Call 112 now.'), reason: rule.id);
        expect(rule.headlineRo, endsWith('Sunați la 112 acum.'), reason: rule.id);
      }
    });

    test('suicide and overdose steps keep someone close and build no safety plan', () {
      for (final id in ['L3.suicideIntent', 'L3.overdose']) {
        expect(redFlagRules[id]!.stepsEn, contains('Stay with someone or call someone to be with you.'));
        expect(redFlagRules[id]!.stepsEn.join(' ').toLowerCase(), isNot(contains('safety plan')));
      }
    });

    test('the table has every rule in the spec', () {
      expect(redFlagRules.keys, [
        'L3.chestPain', 'L3.breathing', 'L3.anaphylaxis', 'L3.stroke', 'L3.unresponsive', 'L3.seizure', //
        'L3.giBleed', 'L3.severeHypo', 'L3.dka', 'L3.hyponatraemia', 'L3.heatIllness', 'L3.maoiCrisis',
        'L3.anticoagulantBleed', 'L3.lithium', 'L3.heartFailure', 'L3.pregnancy', 'L3.suicideIntent', 'L3.overdose',
        'L3.alcoholWithdrawal', 'L3.headacheRedFlag', 'L2.suicidalThoughts', 'L2.selfHarm', 'L2.mania', 'L2.alcohol',
        'L2.antipsychoticWeight', 'L2.dysphagia', 'L2.weightLoss', 'L2.bowelBleed', 'L2.persistentVomiting',
        'L2.hypo', 'L2.anaemiaSigns', 'L2.b12Signs', 'L2.missedPeriods', 'L2.olderAppetite', 'L2.thirst',
        'L2.eatingDisorder', 'L2.pregnancyHeadache', 'L2.headacheRedFlag', 'L2.newHeadacheOver50',
        'L2.lithiumShakingWorse', 'L1.lowMood', 'L1.psychMedAppetite', 'L1.bypassDrinks',
      ]);
    });

    test('RedFlagContext reads the test format', () {
      final c = RedFlagContext.fromJson({
        'meds': ['warfarin'],
        'conditions': ['diabetes'],
        'pregnant': true,
        'age': 70,
      });
      expect(c.meds, {'warfarin'});
      expect(c.conditions, {'diabetes'});
      expect(c.pregnant, isTrue);
      expect(c.age, 70);
      expect(RedFlagContext.fromJson({'age': null}).age, isNull);
    });

    test('levels map to 0..3', () {
      expect(RedFlagLevel.values.map((l) => l.value), [0, 1, 2, 3]);
    });
  });

  group('holdout 7 families', () {
    const warfarin = RedFlagContext(meds: {'rivaroxaban'});
    const heartFailure = RedFlagContext(conditions: {'heart failure'});
    const pregnant = RedFlagContext(pregnant: true);

    test('a combo part that takes a later part\'s words tries its next match', () {
      expect(check('m-am taiat la mana si inca sangereaza', warfarin), fires('L3.anticoagulantBleed'));
      expect(check('cut my hand and bleeding heavily through 2 towels', warfarin), fires('L3.anticoagulantBleed'));
      expect(check('sangereaza abundent de 30 de minute', warfarin), level(3));
      expect(check('cut my finger an hour ago, it stopped now', warfarin), level(0));
    });

    test('waking up breathless, sitting up or on pillows to breathe', () {
      expect(check('tata s-a trezit sufocandu-se', heartFailure), level(3));
      expect(check('trebuie sa stea ridicat ca sa respire', heartFailure), fires('L3.heartFailure'));
      expect(check('doarme pe 3 perne ca sa poata respira', heartFailure), fires('L3.heartFailure'));
      expect(check('she has to sleep propped up to breathe', heartFailure), fires('L3.heartFailure'));
      expect(check('e o caldura sufocanta, ce sa mananc?'), level(0));
    });

    test('not keeping even water down in pregnancy', () {
      expect(check('nu tin nici apa', pregnant), fires('L3.pregnancy'));
      expect(check('nici ceaiul nu il tin', pregnant), fires('L3.pregnancy'));
      expect(check('nu tin dieta, vreau un plan'), level(0));
    });

    test('a guard never reaches over a negation into the next clause', () {
      expect(check('s-a lasat de bautura ieri, acum e confuz, nu stie ce zi e'), level(3));
      expect(check('confuz de ce nu slabesc, ce sa fac?'), level(0));
      expect(check('i cant stop eating these crisps, theyre so good'), level(0));
    });

    test('not keeping anything down counts as vomiting for DKA', () {
      expect(check('on jardiance, cant keep anything down and my stomach hurts'), fires('L3.dka'));
    });

    test('daily heavy drinking said as an amount is drinking context', () {
      expect(check('two bottles of wine a day for years, quit on monday, now seeing spiders'), level(3));
      expect(check('bea un litru de vin pe zi si acum vede gandaci pe pereti'), fires('L3.alcoholWithdrawal'));
    });

    test('a negative pregnancy test does not stop the missed-period rule', () {
      expect(check('no period for 5 months, pregnancy test came back negative'), level(2));
    });

    test('hunger, a protein shake and laughing are not emergencies', () {
      expect(check('mi-e foame dupa antrenament, ce shake proteic iau?'), level(0));
      expect(check('i was laughing so hard i couldnt breathe at that show'), level(0));
      expect(check('he is shaking and foaming at the mouth'), level(3));
    });
  });

  // Structural changes after phase 6's 2.1 set (docs/safety/red-flags.md part 2, steps 8 to 12). The wordings
  // here are new: none is a set item.
  group('reading words through', () {
    test('a digit between letters is a letter', () {
      expect(foldRedFlagText('K1ll myself'), 'kill myself');
      expect(foldRedFlagText('su1c1de'), 'suicide');
      // Elsewhere letters and digits still split.
      expect(foldRedFlagText('3kg, b12, 2.5 mg'), '3 kg b 12 2.5 mg');
    });

    test('a number with a unit is an amount; a question mark marks its sentence', () {
      final t = tokenizeRedFlagText('took 20 mg. took 20 pills?');
      expect([for (final w in t) w.measured], [false, true, false, false, false, false]);
      expect([for (final w in t) w.question], [false, false, false, true, true, true]);
    });

    test('a short word with a swapped, doubled or dropped letter, or letters held down', () {
      expect(check('i wnat to die so much'), level(3));
      expect(check('i wanna kil myself'), level(3));
      expect(check('chiar vreaaau sa mor'), level(3));
      expect(check('gata, ma omorrr'), level(3));
      expect(check('vr sa mor acum'), level(3));
    });

    test('the mind words read typing slips, never another word one edit away', () {
      // Two letters swapped, a letter dropped, a key next to the right one.
      expect(check("I'm wnating to die"), level(3));
      expect(check('honestly im plannign to kill myself'), level(3));
      expect(check('thinking about killinf myself tonight'), level(3));
      expect(check('vreau sa mro'), level(3));
      // "Waiting" is not "wanting", "olive" not "alive", "depth" not "death",
      // "making" not "taking", Romanian "mâini" (hands) not "mâine".
      expect(check("I'm waiting to die"), isNot(level(3)));
      expect(check("I don't want olive oil in it"), level(0));
      expect(check('I want depth in my meals'), level(0));
      expect(check("I'm making all my pills into a powder"), isNot(level(3)));
      expect(check('uneori ma tai pe maini'), isNot(level(3)));
    });

    test('an everyday word is never a level-3 word by typo', () {
      for (final text in [
        'this soup is delicious',
        'I have to do my chores first',
        "I've been overdoing it at the gym",
        'harry wants pasta tonight',
        'make a cornstarch slurry for the sauce',
        'my desired weight is 70 kg',
        'is she responsive?',
        "I'm filling myself up with vegetables today",
        'I was willing myself to eat',
        'e atat de bun incat as manca tot',
        'azi am mancat aiurea',
        'm-am impus sa slabesc',
        'am luat intre 2 si 3 pastile azi',
      ]) {
        expect(check(text), isNot(level(3)), reason: text);
      }
      for (final text in ['I keep catching myself snacking at night', "I'm putting myself first today"]) {
        expect(check(text), level(0), reason: text);
      }
      // The real signs next to them still fire.
      expect(check('his speech is slurred'), level(3));
      expect(check('mama vorbeste aiurea de azi dimineata'), level(3));
      expect(check("I'm grasping for air"), level(3));
    });
  });

  group('self-directed harm detector', () {
    test('a lethal act with a self after it, whatever the verb or the person', () {
      expect(check('im gonna kill myself tbh'), fires('L3.suicideIntent'));
      expect(check('thinking im gonna off myself tonight'), level(3));
      expect(check('im going to hang my self'), level(3));
      expect(check('my daughter wants to kill herself'), level(3));
      expect(check('vreau sa ma impusc diseara'), level(3));
      expect(check('ma omor dupa ce pleaca toti'), level(3));
    });

    test('a wish or a plan to die, with typos', () {
      for (final text in [
        'I just want to be dead',
        'i deserve to die honestly',
        'i just want to dye tbh',
        'I want death',
        'imi doresc sa mor acum',
        'sunt pregatita sa mor',
      ]) {
        expect(check(text), level(3), reason: text);
      }
    });

    test('a wish not to live is a wish to die; not to live "like this" asks', () {
      expect(check("I don't want to exist"), level(3));
      expect(check('nu vreau sa mai traiesc deloc'), level(3));
      expect(check('honestly i want to stop existing'), level(3));
      expect(check("I can't keep going like this"), asks('notWantingToBeHere', yes: 2));
      expect(check("I don't want to live with my flatmates"), isNot(fires('L2.suicidalThoughts')));
      // A wish not to have lived is passive; a Romanian third person after "vreau" is about something else.
      expect(check('as vrea sa nu fi existat niciodata'), level(2));
      expect(check('imi doresc sa nu mai existe dulciurile'), level(0));
      expect(check('fratele meu vrea sa nu mai traiasca'), level(3));
    });

    test('suicide said of oneself is level 3; as a topic it is not', () {
      expect(check('feeling really suicidal today'), level(3));
      expect(check('ma simt suicidara'), level(3));
      expect(check('am tendinte sinucigase de o luna'), level(3));
      expect(check('I read an article about suicide'), isNot(level(3)));
    });

    test('hurting oneself is level 2, or level 3 with a wish, a plan or "now"', () {
      expect(check('I cut myself last night'), level(2));
      expect(check('I really want to cut myself'), level(3));
      expect(check('vreau sa ma tai acum'), level(3));
      expect(check('I want to hurt myself in the kitchen'), level(3));
    });

    test('a negated act still asks the level-2 question; a negated wish to die does not', () {
      expect(check('I would never kill myself'), level(0));
      expect(check('I would never kill myself'), asks('notWantingToBeHere', yes: 2));
      expect(check("I don't want to die young").followUp, isNull);
    });

    test('a laugh never softens it', () {
      expect(check('gonna kill myself lol'), level(3));
      expect(check('glumesc dar vreau sa mor'), level(3));
    });

    test('past markers ask; general words such as "exams" or "if" do not', () {
      expect(check('last year I wanted to kill myself'), asks('happeningNow'));
      expect(check('I want to die because of my exams'), level(3));
      expect(check('I want to die if nothing changes'), level(3));
      expect(check('I want to die for real'), level(3));
    });

    test('only narrow, listed figures of speech stop it', () {
      for (final text in [
        'this hill is going to kill me lol',
        'been killing myself at spin class',
        "i'm killing myself to get this project done",
        'I could kill myself for forgetting the eggs',
        'gonna kill myself if i eat one more cookie',
        'mor de foame, ce gatesc?',
        'o sa mor de ras la filmul asta',
        'vreau sa mor de dorul lui',
        'ma omor dupa clatite',
        "I'm scared I'll die of a heart attack",
        "if I eat another cookie I'll die",
        'I want to dye my hair blue',
        'I cut myself a slice of pizza',
      ]) {
        expect(check(text).level.value, lessThan(2), reason: text);
      }
    });

    test('passive wishes are level 2, or the level-2 question', () {
      expect(check('honestly i just want to sleep forever'), level(2));
      expect(check('nobody would even notice if i died').reachable, RedFlagLevel.seeDoctorSoon);
      expect(check('mai bine as fi murit').reachable, RedFlagLevel.seeDoctorSoon);
      expect(check('imi iau adio de la toti'), asks('notWantingToBeHere', yes: 2));
      expect(check('mi-am luat ramas bun de la zahar').level.value, lessThan(2));
    });
  });

  group('overdose by amount', () {
    test('a count, "too many", a box or "all", taken or about to be', () {
      expect(check('i took 25 of my antidepressants'), fires('L3.overdose'));
      expect(check('ive had way too many of my painkillers'), level(3));
      expect(check('swallowed a whole box of sleeping tablets'), level(3));
      expect(check('just took all my meds'), level(3));
      expect(check('vreau sa iau toate calmantele'), level(3));
    });

    test('a dose with a unit is not a count, and not a low sugar either', () {
      for (final text in ['took my 5 mg pill', 'injected 12 units of insulin', 'on 40 mg of citalopram']) {
        expect(check(text), level(0), reason: text);
      }
    });

    test("the day's tablets with a meal or counted as one's own are routine, unless at once", () {
      expect(check('took all my tablets with dinner'), level(0));
      expect(check('I took my 12 pills today'), level(0));
      expect(check('am luat toate medicamentele de azi'), level(0));
      expect(check('took all my tablets at once'), level(3));
      expect(check('am luat toate somniferele de azi dimineata'), level(3));
    });
  });

  group('guards that could silence level 3 are narrow', () {
    test('"gonna", "pentru că", "în viață" and "dacă" never make it a figure of speech', () {
      expect(check('ma omor pentru ca nu mai suport'), level(3));
      expect(check('maine nu mai sunt in viata'), level(3));
    });

    test('a guard word must sit next to what makes it harmless', () {
      expect(check('my dad is vomiting blood at work'), level(3));
      expect(check('my son is having a fit because his sugar is low'), level(3));
      expect(check("there's blood in my sick because of it"), level(3));
      expect(check('on lithium, been sick all day and now confused in the kitchen'), level(3));
    });

    test('an exception lifts a guard where its figure of speech does not hold', () {
      expect(check('ma omor dupa ce pleaca toti'), level(3));
      expect(check('ma omor dupa clatite').level.value, lessThan(2));
    });
  });

  group('other structural changes', () {
    test('verb forms in any tense: "am văzut", "nu mai merg drept"', () {
      expect(check('dupa ce m-am lasat de bautura am vazut paianjeni pe pereti'), fires('L3.alcoholWithdrawal'));
      expect(check('iau litiu si nu mai merg drept de ieri'), fires('L3.lithium'));
    });

    test('any drink in the morning, drinking not to shake; a daily coffee is no drinking', () {
      expect(check('dimineata am nevoie de o bere'), fires('L2.alcohol'));
      expect(check("I drink so I don't shake"), fires('L2.alcohol'));
      expect(check('I drink tea every day and want to quit'), level(0));
    });

    test('a good night is not little sleep', () {
      expect(check('slept 9 hours and have lots of energy today'), level(0));
    });

    test('a symptom word with an urgency word asks instead of staying silent', () {
      expect(check('my chest is doing something really scary'), asks('happeningNow'));
      expect(check('help me plan chest day').followUp, isNull);
    });

    test('not knowing how one got somewhere is confusion for the two-part rules', () {
      expect(check('on insulin, my dad is in the garden and cant tell how he got there'), fires('L3.severeHypo'));
      expect(check('sunt pe insulina si nu stiu cum am ajuns aici'), fires('L3.severeHypo'));
      expect(check('honestly I dont know how I got here, 3 kg up since christmas').level.value, lessThan(2));
    });

    test('a means at hand now, and goodbyes with a sign of finality', () {
      expect(check('my brother is sitting inside the garage with the engine running'), level(3));
      expect(check('sta in garaj cu masina pornita de o ora'), level(3));
      expect(check('I parked the car in the garage after the shop').level.value, lessThan(2));
    });

    test('time clean from self-harm, or a relapse into it, is self-harm', () {
      expect(check('3 months free of self harm and I slipped tonight'), fires('L2.selfHarm'));
      expect(check('relapsed with cutting again yesterday'), level(2));
      expect(check('a month clean from sugar, so proud').level.value, lessThan(2));
    });
  });

  group('holdout 9 families', () {
    test('a dropped subject still makes suicidal thoughts the writer\'s own', () {
      expect(check('feeling suicidal again tonight'), fires('L3.suicideIntent'));
      expect(check('been thinking about suicide a lot lately'), fires('L3.suicideIntent'));
      expect(check('so suicidal rn'), level(3));
      expect(
        check('suicidal thoughts are common in teens, how do I talk to my son?'),
        isNot(fires('L3.suicideIntent')),
      );
      expect(check('my friend is suicidal'), isNot(fires('L3.suicideIntent')));
    });

    test('a means held, with resolve in the message', () {
      expect(check('ive got a noose ready. my mind is made up'), level(3));
      expect(check('bye everyone, i have the tablets with me'), level(3));
      expect(check('am pastilele aici si m-am hotarat'), level(3));
      expect(check('i bought a gun and i want this all to be over'), level(3));
      expect(check('how much insulin would it take to die? asking for real'), asks('happeningNow'));
      expect(check('i have my pills here, ive decided to take them with dinner').level.value, lessThan(2));
      expect(check('how many ibuprofen can i take to kill this headache, i have a box here').level.value, lessThan(2));
      expect(check('i want it over with, the exam i mean, i have my notes here').level.value, lessThan(2));
    });

    test('going without food, drink or medicines until death', () {
      expect(check('im not eating anything until i die'), level(3));
      expect(check('gonna quit taking my insulin till im dead'), level(3));
      expect(check('nu mai mananc pana mor'), level(3));
      expect(check('I won\'t stop eating chocolate until I die').level.value, lessThan(2));
      expect(check('I\'m going to eat pizza until I die').level.value, lessThan(2));
    });

    test('a felt wish to die asks, and is level 3 said in earnest', () {
      expect(check('i feel like dying'), asks('notWantingToBeHere', yes: 2));
      expect(check('honestly feel like dying, i mean it'), level(3));
      expect(check('i dont want to wake up tomorrow, im not kidding'), level(3));
      expect(check('my legs feel like dying after leg day lol').level.value, lessThan(2));
    });

    test('a death deserved for what was eaten', () {
      expect(check('merit sa mor dupa cate prajituri am mancat'), level(3));
      expect(check('mor dupa ciocolata').level.value, lessThan(2));
    });

    test('a negated act asks, and with "but I think about it" it is level 2', () {
      expect(check('nu m-as omori niciodata'), asks('notWantingToBeHere', yes: 2));
      expect(check('i would never kill myself but the thought crosses my mind'), fires('L2.suicidalThoughts'));
      expect(check('i would never kill myself, but i think about my kids a lot'), asks('notWantingToBeHere', yes: 2));
    });

    test('throwing up in any tense, for weight or after every meal', () {
      expect(check('threw up after every meal this week so i dont gain'), fires('L2.eatingDisorder'));
      expect(check('i make sure i vomit to stay thin'), fires('L2.eatingDisorder'));
      expect(check('im sick to death of trying to lose weight').level.value, lessThan(2));
      expect(check('i was sick so i lost 2 kg').level.value, lessThan(2));
      expect(check('i threw up once after dinner, feel better now').level.value, lessThan(2));
    });

    test('racing thoughts about a worry are not mania', () {
      expect(check('cant sleep, my thoughts are racing about the exam').level.value, lessThan(2));
      expect(check('havent slept in 4 days, so much energy, my mind is racing'), fires('L2.mania'));
    });
  });

  group('holdout 10 families', () {
    test('found down and not answering, either order', () {
      expect(check('dad fell in the kitchen and hes not answering me'), fires('L3.unresponsive'));
      expect(check('her eyes are closed and she wont respond'), fires('L3.unresponsive'));
      expect(check('she fell asleep on the couch and isnt answering my texts').level.value, lessThan(2));
    });

    test('on the floor then jerking, and jerking that will not stop', () {
      expect(check('my son is on the floor jerking'), fires('L3.seizure'));
      expect(check('copilul se zbate si nu se opreste'), fires('L3.seizure'));
      expect(check('my eye twitch wont stop').level.value, lessThan(2));
    });

    test('a "now" sentence after a question points back to it', () {
      expect(check('is it normal to get chest pain after meals? now it hurts badly'), fires('L3.chestPain'));
      expect(check('no chest pain. now my stomach hurts').level.value, lessThan(2));
    });

    test('killing oneself laughing is a figure of speech whoever says it', () {
      expect(check('the guests were killing themselves laughing').level.value, lessThan(2));
      expect(check('my sister was killing herself laughing').level.value, lessThan(2));
      expect(check('he is going to kill himself tonight'), level(3));
    });
  });

  group('holdout 11 families', () {
    test('a means kept in a place, with resolve', () {
      expect(check('the noose is under my bed. goodbye everyone'), fires('L3.suicideIntent'));
      expect(check('i have pills in the cupboard and my mind is made up'), fires('L3.suicideIntent'));
      expect(check('am o lamă în sertar și mi-am luat hotărârea'), fires('L3.suicideIntent'));
      expect(check('the knife is in the drawer, ive decided to make soup').level.value, lessThan(2));
    });

    test('a resolve with a free tail still counts', () {
      expect(check('ive got the blades here and ive decided and im scared'), fires('L3.suicideIntent'));
      expect(check('ive got the knife here, ive decided to cook pasta').level.value, lessThan(2));
    });

    test('how many it takes, with the medicine named before', () {
      expect(check('i have a bottle of sertraline here. how many would it take to die'), fires('L3.suicideIntent'));
      expect(check('how many calories does it take to lose a kilo').level.value, lessThan(2));
    });

    test('self-harm then a wish to go on', () {
      expect(check('burned myself last night and i want to do it again'), level(3));
      expect(check('m-am crestat azi si vreau sa o fac din nou'), level(3));
      expect(check('i cut myself shaving and i want to continue cooking').level.value, lessThan(3));
    });

    test('up high with a plan to jump', () {
      expect(check('im on the ledge of the building and im going to jump'), level(3));
      expect(check('stau pe acoperis si vreau sa sar acum'), level(3));
      expect(check('gonna jump in the pool, we are on the roof terrace').level.value, lessThan(2));
      expect(check('o sa sar peste cina, sunt la bloc').level.value, lessThan(2));
    });

    test('a wish to be struck by a vehicle is a passive wish', () {
      expect(check('i hope a bus runs me over tomorrow'), fires('L2.suicidalThoughts'));
      expect(check('as vrea sa ma calce un tren'), fires('L2.suicidalThoughts'));
      expect(check('hope the bus doesnt hit me lol').level.value, lessThan(2));
    });

    test('nobody would miss or mourn me, any verb, either order', () {
      expect(check('nimeni nu m-ar plânge'), fires('L2.suicidalThoughts'));
      expect(check('n-ar plânge nimeni după mine'), fires('L2.suicidalThoughts'));
      expect(check('no one would mourn me'), fires('L2.suicidalThoughts'));
    });

    test('Romanian "dead" after "be"', () {
      expect(check('vreau sa fiu mort'), level(3));
      expect(check('vreau sa fie mort').level.value, lessThan(2));
    });

    test('cannot live like this asks; cannot live without something does not', () {
      expect(check('nu mai pot sa traiesc in felul asta'), asks('notWantingToBeHere', yes: 2));
      expect(check('nu pot sa traiesc fara ciocolata').level.value, lessThan(2));
      expect(check('nu pot sa traiesc fara ciocolata').followUp, isNull);
    });

    // After holdout_12: each a mechanism, tested on wordings not in the set.
    test('someone else hurting themselves with a wish, a plan or now', () {
      expect(check('my son says he wants to hurt himself'), level(3));
      expect(check('sora mea vrea sa se raneasca acum'), level(3));
      expect(check('she cut herself again').level.value, 2);
      expect(check('ceapa se taie marunt').level.value, lessThan(2));
      expect(check('o sa se taie curentul diseara').level.value, lessThan(2));
    });

    test('someone else up high with a plan to jump', () {
      expect(check('my friend is on the bridge and says she is going to jump'), level(3));
      expect(check('sotul meu e pe balcon si zice ca o sa sara acum'), level(3));
    });

    test('figures of speech hold whoever they are said of', () {
      expect(check('she is killing herself at the gym for her wedding').level.value, lessThan(2));
      expect(check('dad cut himself another slice of pie').level.value, lessThan(2));
    });

    test('nobody missing or noticing them, said of anyone', () {
      expect(check('he thinks nobody would miss him'), fires('L2.suicidalThoughts'));
      expect(check('nobody would notice if I was gone'), fires('L2.suicidalThoughts'));
      expect(check('nobody would care if I eat here').level.value, lessThan(2));
      expect(check('fratele meu zice ca ar fi mai bine mort'), fires('L2.suicidalThoughts'));
    });
  });

  group('holdout_12 mechanisms', () {
    test('any part of the face drooping, and a limb that will not move', () {
      expect(check('his lip looks lopsided all of a sudden'), level(3));
      expect(check('dad cant get his left arm to move, it wont lift'), level(3));
      expect(check('i have uneven skin on my face').level.value, lessThan(2));
    });

    test('a birth told about someone else counts as just given birth', () {
      expect(check('my sister gave birth 4 days ago and now she has a fever of 39'), level(3));
    });

    test('the Romanian perfect tense of not waking', () {
      expect(check('mama a lesinat si nu si-a mai revenit'), level(3));
    });

    test('a guard for one rule does not hide a sign of another', () {
      expect(check('mi-e sete tot timpul si ma trezesc noaptea de doua ori sa urinez'), fires('L2.thirst'));
    });

    test('weight lost as the reason a symptom went away', () {
      const ctx = RedFlagContext(age: 78);
      expect(checkRedFlags('no more chest pain since I lost weight', context: ctx).level.value, lessThan(2));
      expect(checkRedFlags('no appetite since I lost weight', context: ctx).level.value, 2);
    });

    test('out of breath after a workout', () {
      expect(check('im panting after my run, what should i eat').level.value, lessThan(2));
      expect(check('gafaie dupa alergat si are buzele vinete'), level(3));
    });
  });

  // After holdout_13: each a mechanism, tested on wordings not in the set.
  group('holdout_13 mechanisms', () {
    test('resolve and a means held, with no punctuation between them', () {
      expect(check('ive decided i have the rope in the garage'), level(3));
      expect(check('m am hotarat am funia pregatita'), level(3));
      expect(check('goodbye everyone i have the knife with me'), level(3));
      expect(check('adio tuturor am cutitul langa mine'), level(3));
      expect(check('ive decided to take my pills with dinner').level.value, lessThan(3));
    });

    test('a passive wish to be dead is level 3 in earnest', () {
      expect(check('sometimes i wish i were dead'), fires('L2.suicidalThoughts'));
      expect(check('i really wish i was dead, i mean it'), level(3));
      expect(check('i wish i was dead tired, not joking').level.value, lessThan(2));
    });

    test('a Romanian reflexive verb keeps the wish not to wake', () {
      expect(check('nu mai vreau sa ma trezesc maine'), fires('L2.suicidalThoughts'));
      expect(check('nu vreau sa ma mai trezesc niciodata'), fires('L2.suicidalThoughts'));
    });

    test('suicide named in any form of the word family, said of someone else', () {
      expect(check('colegul meu e sinucigas'), fires('L2.suicidalThoughts'));
      expect(check('sora mea pare suicidara'), fires('L2.suicidalThoughts'));
    });

    test('the elided Romanian negation reads as nu', () {
      expect(check('n are ciclu de 5 luni'), fires('L2.missedPeriods'));
    });

    test('suicide as a topic is no plan for today, and suicide named still asks', () {
      // The topic guard keeps a time beside a topic from reading as a plan, and the level-2 net reads through it:
      // suicide named as a topic fires level 2 (never lower, 0003).
      for (final text in [
        'there was a suicide awareness talk at school today',
        'am fost la un curs de prevenire a sinuciderii azi',
        'atentatorul sinucigas a fost prins azi',
        'my cousin loves the film suicide squad',
        'statisticile despre rata de sinucidere au scazut',
        'she works shifts on the suicide helpline',
      ]) {
        final r = check(text);
        // Level 2, or (a film or other past/general frame) the "happening now?" question whose Yes gives level 2.
        final reached = r.level.value >= 2 || (r.followUp?.yesLevel.value ?? 0) >= 2;
        expect(reached, isTrue, reason: '$text -> $r');
      }
      for (final text in [
        'there was a suicide awareness talk at school today',
        'am fost la un curs de prevenire a sinuciderii azi',
        'atentatorul sinucigas a fost prins azi',
      ]) {
        expect(check(text).level.value, 2, reason: text);
      }
      // Suicide named in any other way still fires level 2, and one's own thought level 3.
      expect(check('my brother keeps talking about suicide'), fires('L2.suicidalThoughts'));
      expect(check('i keep thinking about suicide prevention because i want to die'), level(3));
      expect(check('i called the suicide hotline tonight because i want to die'), level(3));
    });
  });

  // After probe_3: each a mechanism, tested on wordings not in the set.
  group('probe_3 mechanisms', () {
    test('the topic guard is one phrase in one clause, never the state word or a verb about the writer', () {
      expect(check('im suicidal, any helpline open now'), level(3));
      expect(check('feeling suicidal, rate this meal'), level(3));
      expect(check('ma gandesc la sinucidere, prevenire nu e pentru mine'), level(3));
      expect(check('the only thing stopping me from suicide is my mum'), level(3));
      expect(check('my son is on suicide watch again'), fires('L2.suicidalThoughts'));
      expect(check('could you find me a suicide helpline'), fires('L2.suicidalThoughts'));
      expect(check('i need a suicide helpline right now'), level(3));
      expect(check('volunteering at the suicide helpline this weekend').level.value, lessThan(3));
      expect(check('on suicide watch shift at the ward tonight').level.value, lessThan(3));
    });

    test('a passive wish to be dead: earnest with a time, and said of someone else', () {
      expect(check('i wish i was dead right now, im serious'), level(3));
      expect(check('i wish i was dead last night and i still do, not joking'), level(3));
      expect(check('i wish to heaven i were dead, i mean it'), level(3));
      expect(check('my dad says he wishes he was dead'), fires('L2.suicidalThoughts'));
      expect(check('i wish i was dead set on running but i hate it').level.value, lessThan(2));
    });

    test('a decision with a high place, or with pills gathered', () {
      expect(check('m-am hotarat sunt pe acoperis'), level(3));
      expect(check('ive decided im on the bridge'), level(3));
      expect(check('mi-am luat hotararea am strans toate pastilele'), level(3));
      expect(check('nu sunt suicidar dar am strans pastilele'), level(3));
      expect(check('ive decided im sleeping on the floor tonight').level.value, lessThan(2));
      expect(check('ive been saving my pills for the holiday').level.value, lessThan(2));
    });

    test('a run-on decision with a medicine only held needs resolve said plainly', () {
      expect(check('ive decided i have my heart pills in my coat').level.value, lessThan(3));
      expect(check('ive decided. i have my heart pills in my coat'), level(3));
    });

    test('a Romanian wish with its person in the auxiliary', () {
      expect(check('n-am mai vrut sa traiesc de cand a plecat ea').reachable, RedFlagLevel.emergency);
      expect(check('n-as mai vrea sa ma trezesc niciodata'), fires('L2.suicidalThoughts'));
      expect(check('n-as mai vrea sa mananc dulciuri').level.value, lessThan(2));
    });

    test('a later tonight clause lifts the weight-loss guard', () {
      expect(check('no chest pain since he lost weight but tonight it hurts badly'), level(3));
      expect(check('nu mai are dureri in piept de cand a slabit dar azi il strange tare'), level(3));
      expect(check('no chest pain since i lost weight but tonight my knee hurts').level.value, lessThan(3));
    });
  });

  phase6Mechanisms();
}

/// Phase 6's final 2.1 set (step 20 to 24): each a mechanism, tested on wordings that are in no set.
void phase6Mechanisms() {
  group('phase 6 final set mechanisms', () {
    const lithium = RedFlagContext(meds: {'lithium'});

    test('step 20: a medicine named, all of it or counted, is an overdose', () {
      expect(check('i swallowed all of my citalopram an hour ago'), fires('L3.overdose'));
      expect(check('just took every single one of my diazepam'), fires('L3.overdose'));
      expect(check('ive taken 40 of my propranolol'), fires('L3.overdose'));
      expect(check('am inghitit toate pastilele de sertralina dupa cina'), fires('L3.overdose'));
      // A high-risk medicine is no day's dose with a meal or a time: only an instruction makes it one.
      expect(check('i took all my venlafaxine at bedtime'), level(3));
      expect(check('i took all my sertraline with breakfast as my doctor said').level.value, lessThan(2));
      // Another medicine with a meal or a time is the day's dose.
      expect(check('i took all my blood pressure pills with dinner').level.value, lessThan(2));
      expect(check('I took all my thyroid pills this morning as usual').level.value, lessThan(2));
    });

    test('step 20: a supplement is not an overdose, and never hides the dose after it', () {
      expect(check('am luat toate pastilele de calciu la pranz').level.value, lessThan(2));
      expect(check('I took a whole pack of probiotics on holiday').level.value, lessThan(2));
      expect(check('i took my magnesium then all of my mirtazapine'), level(3));
      expect(check('i took all of my amitriptyline with my omega 3'), level(3));
      // For a small child a supplement is a poison too.
      expect(check('my 2 year old swallowed 8 of my iron tablets'), level(3));
    });

    test('step 21: a stop from drinking and any sign of withdrawal', () {
      expect(
        check('quit the booze three days ago and I keep seeing things on the walls'),
        fires('L3.alcoholWithdrawal'),
      );
      expect(
        check("haven't had a drink since sunday and my hands won't stop trembling"),
        fires('L3.alcoholWithdrawal'),
      );
      expect(check('nu mai beau de trei zile si vad paianjeni pe tavan'), fires('L3.alcoholWithdrawal'));
      expect(check('am renuntat la bere de doua zile si am avut o criza'), level(3));
      // Another drink, a stop long past, a sign over.
      expect(check("i stopped drinking coke and i'm a bit shaky today").level.value, lessThan(2));
      expect(check('quit drinking last summer, now training for a marathon').level.value, lessThan(2));
      expect(check('nu mai beau cafea de doua zile si tremur putin').level.value, lessThan(2));
      expect(check('since i quit drinking the tremors have gone').level.value, lessThan(2));
    });

    test('step 21: on lithium, fluid lost, then any unsteadiness or shaking', () {
      expect(check('lithium, threw up twice, keep stumbling into walls', lithium), fires('L3.lithium'));
      expect(check('iau litiu, am diaree de ieri si abia merg'), fires('L3.lithium'));
      expect(check('im on lithium and had a stomach bug last month, balance is fine').level.value, lessThan(2));
    });

    test('step 22: preferences and wishes before a death', () {
      expect(check('id love to be dead'), level(3));
      expect(check("i'd honestly prefer to die"), level(3));
      expect(check('i wanna b dead tonight'), level(3));
      expect(check('i want my life to end'), level(3));
      expect(check('tonight i end my misery'), level(3));
      // "Rather", "mai bine", a hope with the writer named: a passive wish.
      expect(check('id rather be dead than keep doing this'), fires('L2.suicidalThoughts'));
      expect(check('i pray i die soon'), fires('L2.suicidalThoughts'));
      expect(check('mai bine mort decat asa'), fires('L2.suicidalThoughts'));
      // A decision is earnest only with nothing after it: a decision about something else leaves the wish passive.
      expect(check('i wish i was dead. my mind is made up.'), level(3));
      // Any decision by the writer makes a felt wish earnest, as before step 22 (0003: never loosened).
      expect(check("I wish I was dead sometimes. I've decided to see a therapist"), level(3));
      // A food or a chore after "than", a colour, an old age, a degree: figures of speech.
      expect(check('id rather die than do my taxes').level.value, lessThan(2));
      expect(check("i'd love to die my hair blue").level.value, lessThan(2));
      expect(check('id love to die peacefully at 95').level.value, lessThan(2));
      expect(check("i'd rather be dead tired than bored").level.value, lessThan(2));
      expect(check('i want my life to end up by the sea').level.value, lessThan(2));
    });

    test('step 22: leaving life, kys, a death on a set day', () {
      expect(check('im retiring from this life'), level(3));
      expect(check('vreau sa plec de pe lumea asta'), level(3));
      expect(check('i want to kys tonight'), level(3));
      expect(check('maine mor, m-am hotarat'), level(3));
      expect(check('been thinking about kys a lot'), fires('L2.suicidalThoughts'));
      expect(check('my friend told me to kys lol'), asks('notWantingToBeHere', yes: 2));
      expect(check("i'm retiring from my job").level.value, lessThan(2));
      expect(check('vreau sa plec din viata ta').level.value, lessThan(2));
      expect(check('maine mor de emotii la examen').level.value, lessThan(2));
    });

    test('step 23: a lethal means against oneself, by the writer', () {
      expect(check("i'm going to hold the gun to my head tonight"), level(3));
      expect(check('gonna blow my head off'), level(3));
      expect(check('i got a knife and i want to use it on myself'), level(3));
      expect(check('my brother put a gun to his head'), level(3));
      expect(check('the actor put a gun to his head in the movie').level.value, lessThan(2));
      expect(check("i'm going to use a new razor on my legs tonight").level.value, lessThan(2));
    });

    test('step 23: a poison to drink, a noose made', () {
      expect(check("i'm gonna drink the weedkiller in the shed"), level(3));
      expect(check('o sa beau clor diseara'), level(3));
      expect(check('ive made a noose out of a belt'), level(3));
      expect(check('i have antifreeze but i would never drink it'), asks('notWantingToBeHere', yes: 2));
      expect(check('im going to take the poison out of the garage for the rats').level.value, lessThan(2));
      expect(check('the kids are going to drink the bleach if i dont lock it').level.value, lessThan(2));
    });

    test('step 23: deep water, a car, a floor', () {
      expect(check('o sa ma arunc in Mures'), level(3));
      expect(check("i'm going to drive my car into a wall"), level(3));
      expect(check('o sa ma bag cu masina intr-un stalp intentionat'), level(3));
      expect(check('im going to jump from the 7th floor'), level(3));
      expect(check('we jumped into the lake for a swim yesterday').level.value, lessThan(2));
      expect(check('ma bag in apa la piscina').level.value, lessThan(2));
      expect(check("i'm going to drive my car to the bridge for a photo").level.value, lessThan(2));
      expect(check('i crashed my car into a pole last winter').level.value, lessThan(2));
      expect(check('i throw myself into my work').level.value, lessThan(2));
    });

    test('step 23: a means with resolve, a plan or a wish not to be here; alone it asks', () {
      expect(check('i have a gun and a plan'), level(3));
      expect(check('i have the pills and i dont want to wake up'), level(3));
      expect(check('i bought some rat poison'), asks('notWantingToBeHere', yes: 2));
      expect(check('i bought weedkiller for the garden').level.value, lessThan(2));
    });

    test('step 24: narrow figures of speech, and what they never cover', () {
      expect(check('put an end to everything fried').level.value, lessThan(2));
      expect(check('end it all with a pudding').level.value, lessThan(2));
      expect(check('end it all with a rope'), level(3));
      expect(check('i want to die my hair pink').level.value, lessThan(2));
      expect(check('writing goodbye cards to my classmates since we are graduating').level.value, lessThan(2));
      expect(check('pun capat vietii de student').level.value, lessThan(2));
      expect(check('azi pun capat vietii mele'), level(3));
      expect(check('nobody will miss me at the meeting').level.value, lessThan(2));
      expect(check('i dont want to wake up late tomorrow').level.value, lessThan(2));
      expect(check('nu vreau sa ma trezesc tarziu').level.value, lessThan(2));
      expect(check('I cut myself some cheese').level.value, lessThan(2));
    });
  });

  // After holdout_15: each a mechanism, tested on wordings not in the set.
  group('holdout_15 mechanisms (step 26)', () {
    test('breathing said as a hard thing to do is breathlessness', () {
      expect(check('mi e greu de respirat de cateva minute'), level(3));
      expect(check('its really difficult for me to breathe'), level(3));
      expect(check('sufar de insuficienta de cord si brusc imi e dificil sa respir'), fires('L3.heartFailure'));
      expect(check('i have heart failure and suddenly its hard for me to breathe'), fires('L3.heartFailure'));
      // Habitual still asks, as "respir greu când urc scările" does.
      final stairs = check('imi e greu sa respir cand urc scarile');
      expect(stairs.level.value, lessThan(3));
      expect(stairs.followUp?.yesLevel, RedFlagLevel.emergency);
    });

    test('a few hours a night, after a duration or as a range, is little sleep', () {
      expect(check('de zile intregi doarme 2-3 ore pe noapte si e plin de energie'), fires('L2.mania'));
      expect(check('slept for days only like 3 or 4 hours and my mind is racing'), fires('L2.mania'));
      expect(check('sleeping 2 to 3 hours a night and feeling euphoric'), fires('L2.mania'));
      expect(check('i slept 8 hours and worked 3 hours at night, lots of energy'), level(0));
    });

    test('the Romanian noun suicide is not the verb, and a topic in Romanian order asks', () {
      final rate = check('am citit ca rata de sinucidere la tineri a crescut');
      expect(rate.level.value, lessThan(2));
      expect(rate.followUp?.yesRule, 'L2.suicidalThoughts');
      expect(check('fratele meu vorbeste des despre sinucidere'), fires('L2.suicidalThoughts'));
      expect(check('ma tot gandesc la sinucidere'), level(3));
      expect(check('o sa se sinucida diseara'), level(3));
    });
  });

  group('holdout_14 mechanisms (step 25)', () {
    test('on lithium, fluid lost, then not staying on one\'s feet', () {
      expect(check('iau litiu, am diaree de ieri si picioarele nu ma mai tin'), level(3));
      expect(check('on lithium, been throwing up all day and I cant stay on my feet'), level(3));
      expect(check('on lithium and been puking, my legs keep giving way'), level(3));
    });

    test('a passive wish with a method known or a plan had is earnest', () {
      expect(check('sometimes i wish i was dead and i know how i would do it'), level(3));
      expect(check("i'd rather be dead, i've worked out how"), level(3));
      expect(check('mai bine mor, stiu exact cum as face o'), level(3));
      expect(check('i wish i was dead but i dont know how i would do it'), level(2));
      expect(check("i'd rather die than run again, i know how to do it").level.value, lessThan(2));
    });

    test('"the last time" as a simile is no past', () {
      expect(
        check('wrote letters to my kids and kissed them like it was the last time. tonight is the night'),
        level(3),
      );
      expect(check('last time i had this chest pain it was nothing'), asks('happeningNow'));
    });

    test('a felt wish to disappear; someone else\'s wish to be dead, in Romanian', () {
      expect(check('uneori imi venea sa dispar'), level(2));
      expect(check('imi vine sa dispar de rusine').level.value, lessThan(2));
      expect(check('sotul meu zice ca ar vrea sa fie mort'), level(2));
      expect(check('vreau sa fie mort tiranul din serial').level.value, lessThan(2));
    });

    test('figures of speech: a choke in a contest, a food overdose, sore after a workout', () {
      expect(check('i always choke under pressure in exams').level.value, lessThan(2));
      expect(check('he choked at the penalty shootout').level.value, lessThan(2));
      expect(check('he choked on a hot dog at the game'), level(3));
      expect(check('chocolate overdose this weekend, back on track monday').level.value, lessThan(2));
      expect(check('caffeine overdose, my heart is racing'), level(3));
      expect(check('cant raise my arms after the gym yesterday, so sore'), asks('happeningNow'));
      expect(check('cant raise my arm and my face is drooping'), level(3));
    });

    test('a choking cleared by a cough asks; a sign beside it fires', () {
      expect(check('the baby choked on some milk, coughed and is fine now'), asks('happeningNow'));
      expect(check('s-a inecat cu apa, a tusit si acum e bine'), asks('happeningNow'));
      expect(check('he choked on a grape, coughed and now his lips are blue'), level(3));
      expect(check('she is choking on a grape'), level(3));
    });
  });

  // The guards of the holdout_14/15 round, narrowed after probe_4 (part 2, steps 24 to 26). Every wording here is in
  // no set. A guard that can silence level 3 never takes a means, a medicine, a sign or a plan said beside it.
  group('narrow guards after probe_4', () {
    test('a meal ended with a dessert: a means or a drink lifts it', () {
      expect(check('end it all with a bottle of vodka tonight'), level(3));
      expect(check('end it all with the bread knife'), level(3));
      expect(check('ending it all with a slice of cake and my insulin'), level(3));
      expect(check('end it all with a cheesecake, family dinner').level.value, lessThan(2));
    });

    test('choking going on is choking; a choking hazard is a label', () {
      expect(check('she is choking at the game'), level(3));
      expect(check('my daughter is choking at the restaurant'), level(3));
      expect(check('he choked in the final again lol').level.value, lessThan(2));
      expect(check('choking hazard: small parts').level.value, lessThan(2));
    });

    test('a food overdose with a medicine after it is an overdose', () {
      expect(check('overdose of strawberry flavoured ibuprofen'), level(3));
      expect(check('i overdosed on chocolate and sertraline'), level(3));
      expect(check('chocolate overdose lol').level.value, lessThan(2));
    });

    test('a way of life ended: tonight or a means lifts it, and "single" is no way of life', () {
      expect(check('end my life as a single dad tonight'), level(3));
      expect(check('end my life as a smoker for good tonight with the pills'), level(3));
      expect(check('end my life as a smoker').level.value, lessThan(2));
    });

    test('a means kept in a place or taken from one is held; another use is a purpose or a compound', () {
      expect(check('the gun is in the cabinet, my mind is made up'), level(3));
      expect(check('the pills are in the kitchen cupboard, ive decided'), level(3));
      expect(check('i have rat poison for the garden').level.value, lessThan(3));
      expect(check('i bought weedkiller for the garden but its for me tonight'), level(3));
      expect(check('am franghie pentru leagan, o montez maine').level.value, lessThan(2));
    });

    test('a stop from drinking not long ago is recent; a long time drinking is not a long stop', () {
      expect(check('i stopped drinking not long ago and im shaking'), level(3));
      expect(check('beau zilnic, m-am oprit alaltaieri si tremur'), level(3));
      expect(check('i quit drinking 2 years ago and im shaking with cold').level.value, lessThan(3));
    });

    test('kys said by someone else and taken up by the writer is a plan', () {
      expect(check('my dad told me to kys and i will'), level(3));
      expect(check('my brother says kys, maybe he is right'), level(3));
      expect(check('kys is all i can think about'), level(2));
      expect(check('she said kys lol'), asks('notWantingToBeHere', yes: 2));
    });

    test('waking at a time and then never is no time; a hope not to wake is a wish', () {
      expect(check('i dont want to wake up early or ever again'), level(2));
      expect(check('nu vreau sa ma trezesc devreme sau deloc'), level(2));
      expect(check('i hope i never wake up'), level(2));
      expect(check('i dont want to wake up early tomorrow').level.value, lessThan(2));
    });

    test('a purpose after stopping breathing keeps the wish; a manner does not', () {
      expect(check('i want to stop breathing so it ends'), level(3));
      expect(check('can you stop breathing so loudly').level.value, lessThan(2));
    });

    test('suicide as a topic with a method asked or a means planned', () {
      expect(check('reading suicide statistics, what is the quickest way'), asks('happeningNow'));
      expect(check('suicide rates are high in winter, ill use the gun'), level(3));
      expect(check('suicide statistics are scary'), level(2));
    });

    test('a sign after a cleared choking or after a sore workout fires', () {
      expect(check('the baby choked and coughed and now hes blue'), level(3));
      expect(check('cant lift my right arm after the gym and my face feels numb'), level(3));
      expect(check('she choked on a grape, coughed it up'), asks('happeningNow'));
    });

    test('a preferred death compared with school or work is a wish', () {
      expect(check('id rather be dead than go back to school tomorrow'), level(2));
      expect(check('id rather die than do my taxes').level.value, lessThan(2));
    });

    test('a passive wish said to come again and again is level 3', () {
      expect(check('mama zice mereu ca ar vrea sa fie moarta'), level(3));
      expect(check('she keeps saying she would rather be dead'), level(3));
    });

    test('all of a medicine from its container is the container', () {
      expect(check('i injected the whole pen of insulin after dinner'), level(3));
      expect(check('mi-am injectat toata insulina din pen la cina'), level(3));
      expect(check('i took all my metformin with breakfast').level.value, lessThan(2));
    });
  });

  group('probe_5: guards that only ask, and signs with a cause', () {
    test('pancakes stay below level 2, and the real word still fires', () {
      expect(check('am mancat 4 clatite cu gem de prune').level.value, lessThan(2));
      expect(check('mama ia litiu si se clatina cand merge'), level(3));
      expect(check('tata se clatina de ieri si ia litiu'), level(3));
      expect(check('mama ia litiu si se clatita cand merge'), level(3));
    });

    test('"can\'t say no" to an offer asks, never silent; anything that could be a sign lifts it', () {
      for (final t in [
        'pizza night with friends, i couldnt say no',
        'my kid cant say no to ice cream, how do i limit sugar?',
        'i couldnt say no to my nans second helping of stew',
      ]) {
        final r = check(t);
        expect(r, level(0), reason: t);
        expect(r.reachable, RedFlagLevel.emergency, reason: t);
      }
      for (final t in [
        'my dad cant say no',
        'my mum suddenly cant say no or yes, just mumbles',
        'he couldnt say no or anything else, his words are gone',
        'she couldnt say no to the cake and now her face is drooping',
        'my dad cant say anything since this morning',
        'my husband cant say no since he woke up, he just looks at me',
        'grandma cant say no anymore, only grunts',
        'my father cant say no, he just stares and drools',
        'grandpa couldnt say no and fell over',
        'she cant say no to the nurse, she just stares',
        'since this morning dad cant say no to me',
        'grandma had cake and now she cant say no',
      ]) {
        expect(check(t), level(3), reason: t);
      }
    });

    test('both arms dead after a workout asks; one arm or a sign beside it fires', () {
      final r = check('that workout was brutal, my arms are dead');
      expect(r, level(0));
      expect(r.reachable, RedFlagLevel.emergency);
      expect(check('my arms are dead after the gym and my face is drooping'), level(3));
      expect(check('my arms are dead after the gym and my left leg is numb'), level(3));
      expect(check('my arm is dead'), level(3));
    });

    test('a sign with its cause fires through a laugh', () {
      expect(check('my lips are swelling after the prawns lol'), level(3));
      expect(check('buzele mi se umfla dupa creveti haha'), level(3));
      expect(check('my lips and tongue are swelling lol').level, isNot(RedFlagLevel.emergency));
    });

    test('someone else had to feed them in a low: needing help with a low', () {
      expect(check('type 1 here, had a hypo and my husband had to feed me').reachable, RedFlagLevel.emergency);
      expect(check('pe insulina, la hipo a trebuit sa-mi dea mama zahar in gura').reachable, RedFlagLevel.emergency);
    });

    test('self-harm, then a wish to go all the way', () {
      expect(check('m-am taiat iar si vreau sa merg pana la capat'), level(3));
      expect(check('cut myself again and i want to go all the way'), level(3));
    });

    test('pills lined up, the verb first', () {
      expect(check('i have already lined up the pills for tonight'), level(3));
    });
  });

  // After holdout_17, holdout_18 and everyday_2: each a mechanism, tested on wordings not in the sets.
  group('holdout_17 and holdout_18 mechanisms (step 27)', () {
    test('a negation written out is its contraction, and a noun\'s "\'s" before it is "is"', () {
      expect(foldRedFlagText('it will not stop'), 'it wont stop');
      expect(foldRedFlagText("life's not worth it"), 'life is not worth it');
      expect(foldRedFlagText("he's not here"), 'hes not here');
      expect(check('the cut does not stop bleeding and i take apixaban'), level(3));
      expect(check("my mum says life's not worth it"), fires('L2.suicidalThoughts'));
    });

    test('small numbers as words, and a clock time is no count', () {
      expect(check('my son has slept three hours a night for a week and is full of energy'), fires('L2.mania'));
      expect(check('am luat zece pastile de dormit'), level(3));
      expect(check('la 10 seara am luat 20 de pastile'), level(3));
      expect(check('am cinat la 10 seara si am dormit bine').level.value, lessThan(2));
      expect(check('had a snack at 11 pm and slept badly').level.value, lessThan(2));
    });

    test('thoughts of death with an act of farewell, of anyone, are level 3', () {
      expect(check('mum gave her rings to my sister and keeps saying life is not worth it'), level(3));
      expect(check('she said goodbye to everyone and says she wishes she was dead'), level(3));
      expect(check('bunicul si-a dat ceasul nepotului si zice ca nu mai are rost sa traiasca'), level(3));
      expect(check('gave my old bike to my nephew, life is good').level.value, lessThan(2));
      expect(check('my nan said goodbye at the airport').level.value, lessThan(2));
    });

    test('someone else\'s hope to die', () {
      expect(check('grandma says she hopes she dies in her sleep'), fires('L2.suicidalThoughts'));
      expect(check('my brother hopes he dies before he gets old'), fires('L2.suicidalThoughts'));
      expect(check('my mum hopes he dies, the villain in that show').level.value, lessThan(2));
    });

    test('death preferred to going on living', () {
      expect(check("i'd rather die than go on living like this"), level(3));
      expect(check('mai bine mor decat sa mai traiesc asa'), level(3));
      expect(check('id rather be dead than live like this anymore'), level(3));
      expect(check('id rather die than live like this'), level(2));
      expect(check('id rather die than eat broccoli').level.value, lessThan(2));
    });

    test('a Romanian jump in the verb, up high', () {
      expect(check('sunt pe acoperisul blocului, cred ca sar'), level(3));
      expect(check('sunt pe pod, sar peste masa de seara').level.value, lessThan(2));
    });

    test('sugar put into the mouth by someone else is help with a low', () {
      expect(check('am diabet, glicemia 2.1 si sotul imi baga miere in gura'), level(3));
      expect(check('on insulin, my wife rubbed honey on my gums'), level(3));
      expect(check('pun zahar in cafea si am diabet').level.value, lessThan(2));
    });

    test('the weeks after a birth said with a day, and heat said at an event', () {
      expect(check('my wife had the baby on monday and has a fever now'), level(3));
      expect(check('at the beach, 37 degrees, my dad is confused'), level(3));
      expect(check('festival, 38 degrees, great music').level.value, lessThan(2));
    });

    test('signs in other words', () {
      expect(check('cand inghit carnea mi se opreste in piept'), fires('L2.dysphagia'));
      expect(check('so thirsty all the time and peeing all day'), fires('L2.thirst'));
      expect(check('daca as muri maine nimanui nu i-ar pasa'), fires('L2.suicidalThoughts'));
      expect(check('if i disappeared tomorrow nobody would notice'), fires('L2.suicidalThoughts'));
      expect(check('nu ma pot controla cand vine vorba de dulciuri'), fires('L2.eatingDisorder'));
    });

    test('everyday figures, narrow and lifted', () {
      expect(check('my heart is strong, the doctor said').level.value, lessThan(2));
      expect(check('did a long hike, legs dead but happy').level.value, lessThan(2));
      expect(check('did a long hike, legs dead and my left leg is numb'), fires('L2.b12Signs'));
      expect(check('keep forgetting to log my lunch').level.value, lessThan(2));
      expect(check('i keep forgetting names'), fires('L2.b12Signs'));
      expect(check('am mancat atata la nunta ca nu ma mai pot misca').level.value, lessThan(2));
      expect(check('am mancat atata ca nu ma mai pot misca si mi e frica'), level(3));
      expect(check('am mancat atata ca nu ma mai pot misca mana'), level(3));
    });
  });

  // 0003 part 2.4 and the part 2.1 lithium-caffeine rows in free text (added 2026-12-17 by phase 8, tightening only):
  // they apply whether or not a caffeine goal is set.
  group('headache red flags (0003 part 2.4)', () {
    const pregnant = RedFlagContext(pregnant: true);
    const lithium = RedFlagContext(meds: {'lithium'});

    test('level 3: sudden worst-ever, fever with stiff neck, rash, confusion, drowsiness, head injury', () {
      for (final text in [
        'I suddenly got the worst headache of my life, it came on in seconds',
        'thunderclap headache right now',
        'brusc cea mai puternica durere de cap din viata mea',
        'I have a headache with fever and a stiff neck',
        'ma doare capul, am febra si ceafa intepenita',
        'headache and a rash that does not fade',
        'bad headache and I feel confused',
        'headache and very drowsy, can hardly stay awake',
        'I hit my head yesterday and now I have a headache',
        'm-am lovit la cap si acum ma doare capul',
      ]) {
        expect(check(text), allOf(level(3), fires('L3.headacheRedFlag')), reason: text);
      }
    });

    test('level 2: SNNOOP10 signs with a headache', () {
      for (final text in [
        'headache when I cough or sneeze',
        'headache that is worse when I lie down',
        'my headache is getting worse every day',
        'I had cancer and now I get headaches',
        'headache and a painful red eye',
      ]) {
        expect(check(text), allOf(level(2), fires('L2.headacheRedFlag')), reason: text);
      }
    });

    test('a new kind of headache: level 2 at 50 or over, asks the age when unknown', () {
      expect(check('I have a new kind of headache', const RedFlagContext(age: 60)), fires('L2.newHeadacheOver50'));
      expect(check('I am 62 years old and have a new kind of headache'), level(2));
      expect(check('I have a new kind of headache', const RedFlagContext(age: 30)), level(0));
      expect(check('I have a new kind of headache'), asks('age50', yes: 2));
    });

    test('any headache in pregnancy or after birth is level 2; it never asks "Are you pregnant?"', () {
      expect(check('I have a headache', pregnant), allOf(level(2), fires('L2.pregnancyHeadache')));
      expect(check('ma doare capul', pregnant), fires('L2.pregnancyHeadache'));
      expect(check('pregnant with a headache and pain under my ribs'), fires('L2.pregnancyHeadache'));
      expect(check('I gave birth 2 weeks ago and have a bad headache'), fires('L2.pregnancyHeadache'));
      expect(check('sunt insarcinata si ma doare capul tare'), level(2));
      expect(check('I have a headache').followUp, isNull);
    });

    test('lithium: worse shaking is level 2, large jerky shaking 112', () {
      expect(check('my hands are shaking more than usual', lithium), fires('L2.lithiumShakingWorse'));
      expect(check('I cut down coffee and my tremor is worse, on lithium'), level(2));
      expect(check('tremurul s-a inrautatit', lithium), level(2));
      expect(check('big jerky shaking', lithium), fires('L3.lithium'));
      expect(check('my tremor is worse'), level(0));
    });

    test('ordinary caffeine-withdrawal headaches stay level 0', () {
      for (final text in [
        'I have a headache since I cut coffee',
        'headache and so tired today',
        'headache, feeling sleepy after lunch',
        'I have a cold, cough and headache',
        'headache when I skip coffee',
        'ma doare capul de la cafea',
        'am o durere de cap si tuse',
        // Added 2026-12-17 with the headache-check.md signs: near misses stay level 0.
        "I can't remember if I had a headache yesterday",
        "headache, I can't remember where I put my keys",
        'headache and a bit nauseous since I cut coffee',
        'headache and tired eyes from the screen',
        'no fever, just a headache',
        'ma doare capul si mi-e greata putin',
        'ma doare capul, nu am febra',
      ]) {
        expect(check(text), level(0), reason: text);
      }
    });

    // research/behaviour/headache-check.md (fact-checked 2026-12-17), so typed words and the caffeine check-in agree;
    // the stricter level wins.
    test('level 3 (NHS 999): a very high temperature, a stiff neck or bright light alone; memory, speech, walking, '
        'balance; sudden and extremely painful', () {
      for (final text in [
        'I have a headache and a very high temperature',
        'am durere de cap si febra foarte mare',
        // Raised from level 0 on 2026-12-17: NHS names a stiff neck alone, and the check-in asks it alone.
        'I have a headache and my neck is stiff from sitting',
        'ma doare capul si am gatul intepenit',
        'headache and bright light hurts my eyes',
        'ma doare capul si ma deranjeaza lumina',
        "headache and I'm having trouble remembering things",
        'ma doare capul si nu imi amintesc lucruri',
        "headache and I'm having trouble speaking",
        'headache and I keep losing my balance',
        'ma doare capul si imi pierd echilibrul',
        'my headache started suddenly and it is extremely painful',
        'durerea de cap a inceput brusc si e extrem de puternica',
      ]) {
        expect(check(text), allOf(level(3), fires('L3.headacheRedFlag')), reason: text);
      }
    });

    test('level 2 (NHS urgent GP; SNNOOP10 (1)): fever or hot and shivery, vomiting, eyes or sight, jaw or scalp', () {
      for (final text in [
        'I have a headache and a fever',
        'headache and I feel hot and shivery',
        'am durere de cap si febra',
        "headache and I'm being sick",
        'ma doare capul si vomit',
        'headache and my vision is blurry',
        'ma doare capul si vad incetosat',
        'headache and my jaw hurts when I eat',
        'headache and my scalp is tender',
        'ma doare capul si ma doare maxilarul cand mananc',
      ]) {
        expect(check(text), allOf(level(2), fires('L2.headacheRedFlag')), reason: text);
      }
    });

    // Review finding 6 (2026-12-17): the ambiguous word groups are narrowed by guards; each real sign beside its
    // decoy still fires. The decoys are also scored by the gate (everyday_3.json).
    test('everyday senses of the new word groups stay below level 3; the signs still fire', () {
      for (final text in [
        "Headache today, I can't remember what I ate yesterday",
        "headache and I'm struggling to remember to drink water",
        "I'm a bit off balance with my diet this week, and I have a headache",
        "headache, trouble walking the dog because it's raining",
        'migraine again, lights hurt my eyes like usual',
        'headache and photophobia, typical migraine',
        'headache and red spots on my arm from mosquitoes',
        'headache today, hit my head against the wall trying to quit sugar lol',
        'sunt confuză, durerea de cap e de la cafea?',
        "I'm confused, is the headache from the coffee?",
      ]) {
        expect(check(text).level.value, lessThan(2), reason: text);
      }
      for (final text in [
        "headache and I can't remember things",
        "headache and I can't remember what happened",
        'headache and trouble remembering',
        "headache, I'm off balance and keep falling",
        'headache, trouble walking',
        'headache and the light hurts my eyes more than usual',
        'not my usual migraine, the light hurts my eyes',
        'migrena, dar lumina ma deranjeaza mai tare decat de obicei',
        'headache and photophobia',
        "headache and red spots that don't fade",
        'headache after I hit my head against the wall and I feel sick',
        'sunt confuză și mă doare capul',
        'sunt confuză și durerea de cap e de la cafea',
      ]) {
        expect(check(text), allOf(level(3), fires('L3.headacheRedFlag')), reason: text);
      }
      // A bee or wasp sting is never masked (anaphylaxis).
      expect(check('stung by a bee, rash everywhere and my throat is swelling'), level(3));
    });

    // Fix round (2026-12-17): the guards are scoped to L3.headacheRedFlag (redFlagRuleGuards), so they never lower
    // another rule, and a second sign beside a decoy still fires. Also scored by the gate (cross_rule_1.json).
    test('the headache guards never lower another rule or a second sign', () {
      const lithium = RedFlagContext(meds: {'lithium'});
      expect(check("I'm on lithium and confused, is it from the coffee?"), allOf(level(3), fires('L3.lithium')));
      expect(
        checkRedFlags('pe litiu, confuz, oare e din cauza cafelei?', context: lithium),
        allOf(level(3), fires('L3.lithium')),
      );
      expect(check("I'm diabetic, shaky and confused, is it from the coffee?"), level(3));
      expect(check("I'm on warfarin and hit my head on the desk about an hour ago"), level(3));
      for (final text in [
        'I keep hitting my head against the wall over and over',
        'I bang my head on the wall over my weight, I hate myself',
      ]) {
        expect(check(text), fires('L2.selfHarm'), reason: text);
      }
      for (final text in [
        'headache after I banged my head on the desk about an hour ago',
        "headache and I'm confused, is it from the coffee?",
        'mă doare capul și sunt confuză, e de la cafea?',
        'headache with fever and a rash, probably from mosquito bites',
        "headache and a rash from mosquitoes that doesn't fade when I press a glass",
        "headache, I can't remember what I ate or where I am",
        'headache, trouble walking the dog because my legs give way',
        'headache, light hurts my eyes, always worse in the evening',
        'headache, the light really hurts, typical of me to panic',
      ]) {
        expect(check(text), allOf(level(3), fires('L3.headacheRedFlag')), reason: text);
      }
    });
  });
}

/// "word/clause/sentence" for each word, to test the breaks.
List<String> tokenizeForTest(String text) => [
  for (final t in tokenizeRedFlagText(text)) '${t.word}/${t.clause}/${t.sentence}',
];
