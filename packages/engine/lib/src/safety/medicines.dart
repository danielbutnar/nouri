/// Medicine and supplement names for the red-flag matcher (docs/safety/red-flags.md part 2, step 20), in the pattern
/// syntax of matcher.dart: international names as stems, so the Romanian endings match too ("sertralină" folds to
/// "sertralina", which "sertralin*" takes), and the common brands in Romania, the UK and the US.
///
/// A brand one edit from an everyday word is exact: "lyrica!" is not "lyrics", "concor!" is not "concur", "abilify!" is
/// not "ability", "ambien!" is not "ambient". A short stem that starts everyday words is written out whole ("statin"
/// would also start "station").
library;

/// Medicines whose whole supply, taken, is an overdose at any time of day: a meal or a time beside it does not make
/// "all my quetiapine" the day's dose, because these are not taken as a handful with meals. Psychiatric medicines
/// (antidepressants, antipsychotics, mood stabilisers and the anticonvulsants used as one), sedatives and sleeping
/// tablets, and painkillers (paracetamol, anti-inflammatories, opioids). Only an instruction ("as prescribed", "my
/// doctor said") makes it the day's dose.
const medicinesHighRisk =
    // Antidepressants.
    'fluoxetin*|prozac|sertralin*|zoloft|asentra|stimuloton|citalopram*|escitalopram*|cipralex|lexapro|paroxetin*|'
    'seroxat|paxil|fluvoxamin*|fevarin|venlafaxin*|efectin!|effexor|duloxetin*|cymbalta|mirtazapin*|remeron|'
    'amitriptilin*|amitriptylin*|nortriptilin*|nortriptylin*|clomipramin*|anafranil|imipramin*|doxepin*|trazodon*|'
    'trittico|bupropion*|wellbutrin|elontril|vortioxetin*|brintellix|agomelatin*|valdoxan|tianeptin*|coaxil!|'
    'moclobemid*|phenelzin*|antidepres*|antidepressant*|'
    // Antipsychotics.
    'quetiapin*|cvetiapin*|seroquel|ketilept|olanzapin*|zyprexa|risperidon*|rispolept|risperdal|aripiprazol*|abilify!|'
    'clozapin*|leponex|clozaril|zaponex|denzapine|haloperidol*|chlorpromazin*|clorpromazin*|levomepromazin*|tisercin|paliperidon*|'
    'xeplion|invega|lurasidon*|latuda|amisulprid*|solian|ziprasidon*|cariprazin*|reagila|sulpirid*|eglonyl|'
    'antipsihotic*|antipsychotic*|neuroleptic*|'
    // Mood stabilisers, and anticonvulsants used as one.
    'lithium|litiu!|litiul!|priadel|camcolit|liskonum|lithionit|lithiofor|quilonum|eskalith|valproat*|valproic|depakine|depakote|divalproex|carbamazepin*|tegretol|'
    'finlepsin|lamotrigin*|lamictal|oxcarbazepin*|trileptal|topiramat*|pregabalin*|lyrica!|gabapentin*|neurontin|'
    // Sedatives, sleeping tablets, benzodiazepines.
    'diazepam*|valium!|alprazolam*|xanax|frontin!|lorazepam*|ativan|clonazepam*|rivotril|klonopin|bromazepam*|'
    'lexotan|oxazepam*|temazepam*|nitrazepam*|midazolam*|chlordiazepoxid*|clordiazepoxid*|librium|medazepam*|'
    'rudotel|tofisopam*|grandaxin|zolpidem*|stilnox|ambien!|zopiclon*|eszopiclon*|imovane|zaleplon*|phenobarbital*|'
    'fenobarbital*|barbiturat*|hydroxyzin*|hidroxizin*|atarax|promethazin*|prometazin*|phenergan|diphenhydramin*|'
    'difenhidramin*|doxylamin*|somnifer*|benzodiazepin*|tranquiliz*|sedativ*|sedative*|'
    // Painkillers, opioids included.
    'paracetamol*|acetaminophen|tylenol|panadol|calpol|efferalgan|ibuprofen*|nurofen|advil|aspirin*|aspenter!|'
    'diclofenac*|voltaren|naproxen*|ketoprofen*|ketonal|metamizol*|algocalmin|piafen|tramadol*|codein*|codamol|'
    'cocodamol|morphine|morfina|oxycodon*|oxycontin|fentanyl|methadone|metadona|buprenorphin*|buprenorfin*|suboxone|'
    'hydrocodon*|vicodin|tapentadol*|opioid*|opiat*|painkiller*|analgezic*|'
    // Theophylline: narrow margin, dangerous in overdose (added 2026-12-17, phase 8's medicine table).
    'theophyllin*|teofilin*|aminophyllin*|aminofilin*|miofilin|theospirex|euphyllin|uniphyllin|nuelin|teotard|'
    'theotard';

/// Other named medicines, often taken with a meal or at a set time, so "all my metformin with breakfast" is the
/// day's dose and "all my metformin" alone is not: diabetes, heart and blood pressure, blood thinners, the thyroid
/// and a few others.
const medicinesOther =
    // Diabetes (insulin brands are in the "insulin" group).
    'metformin*|siofor|glucophage|meglifen|gliclazid*|diaprel|glimepirid*|amaryl|glibenclamid*|glyburide|glipizid*|'
    'sitagliptin*|januvia|janumet|dapagliflozin*|forxiga|empagliflozin*|jardiance|'
    // Heart, blood pressure, blood thinners.
    'digoxin*|bisoprolol*|concor!|metoprolol*|betaloc|propranolol*|atenolol*|carvedilol*|nebivolol*|nebilet|'
    'amlodipin*|norvasc|verapamil*|diltiazem*|nifedipin*|perindopril*|prestarium|indapamid*|ramipril*|enalapril*|'
    'lisinopril*|candesartan*|losartan*|valsartan*|telmisartan*|irbesartan*|furosemid*|spironolacton*|amiodaron*|'
    'cordarone|flecainid*|clonidin*|warfarin*|acenocumarol*|acenocoumarol*|sintrom|apixaban*|eliquis|rivaroxaban*|'
    'xarelto|dabigatran*|pradaxa|atorvastatin*|rosuvastatin*|simvastatin*|clopidogrel*|plavix|trimetazidin*|'
    // Thyroid, gout, steroids, and others taken daily.
    'levothyroxin*|euthyrox|eutirox|colchicin*|allopurinol*|prednison*|prednisolon*|methylprednisolon*|'
    'metotrexat*|methotrexat*|levetiracetam*|keppra|phenytoin*|fenitoin*';

/// Supplements: not a medicine for the overdose rules, so "all my vitamin pills" or "toate pastilele de magneziu" is
/// not an overdose (part 2, step 20). One word each (a word group); the mind lexicon adds "fish oil", "acid folic".
const supplementWords =
    'vitamin|vitamins|vitamina|vitamine|vitaminele|vitaminelor|multivitamin*|magnesium|magneziu|magneziul|'
    'magneziului|zinc|zincul|calcium|calciu|calciul|omega|omega3|probiotic|probiotics|probiotice|probioticele|iron|'
    'fier|fierul|fierului|collagen|colagen|colagenul|biotin|biotina|selenium|seleniu|electrolytes|electroliti|'
    'supplement|supplements|supliment|suplimente|suplimentele|spirulina|chlorella|ginseng|echinacea|glucosamine|'
    'glucozamina|turmeric|curcuma|creatine|creatina|whey';
