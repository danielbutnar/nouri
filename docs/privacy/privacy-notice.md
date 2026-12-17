# Nouri privacy notice (DRAFT)

> **Draft for Daniel, not in force.** Written 2026-12-17 (phase 5, slice X3) because 0009 ("Consequences": "a privacy notice and a consent step") asks for one and none existed; it blocks the first live build (`NOURI_FIREBASE=live`, docs/phases/phase-5-sync.md, "Before the first live build" item 3). It covers accounts, sync, households and reminders (push). It is not legal advice and was not reviewed by a lawyer.
>
> **How to read this draft (editor's notes, not shown to users):**
> - `[controller name]`, `[controller contact]` and `[date]` are placeholders Daniel fills. No name or email goes into this public repository; the filled version lives in the app build or the private store.
> - **[check when the project exists]** marks every statement that depends on the live Firebase project, the deployed push Worker or a console setting that does not exist yet. Each one is checked against the live project before the notice ships, and the mark removed.
> - **[to build]** marks a promise the app does not keep yet. Either it is built before the notice ships or the sentence is removed. Never ship a promise the app does not keep.
> - Everything here is based on the code and docs listed in "Sources" at the end. Where the docs and this text disagree, the docs (and the code) win and this text is fixed.
> - The Romanian text is Claude's translation, not reviewed by a native speaker.
> - Behaviour evidence: none exists on the form of privacy notices in research/behaviour/. Two files ask that profiling be explained in the privacy notice (01-disengagement-attrition.md and 04-lapse-relapse.md, "Ethical risks"); account-and-consent-timing.md K7–K9 support per-kind choices, which this notice describes. The plain-language, short-section style follows the house rules for copy, not a study.
>
> **Where it shows in the app (plan, not wired):** the app has no About or legal screen today (checked: no such route in `app/lib/router.dart`, no such row in Me). Plan: (1) a "Privacy" row in Me (below Account) that opens the notice as a full-screen page, English or Romanian with the app language; (2) a "How Nouri handles your data" link on the sign-in sheet next to the `signInWhere` line, in the sync consent sheet (`SyncConsentSheet`), in the household consent step, and on the push card (`push_card.dart`, design doc section 11.6); (3) the same text on the website at `/nouri/privacy` so it can be read before installing. The notice ships inside the app (no network needed). Not wired in this slice: it touches shared files (router.dart, me_screen.dart) and the text is a draft.

---

## English

### Who is responsible
Nouri is a free, private nutrition app made by **[controller name]**, a private individual, for family and friends. It is not sold and carries no advertising. For the data described here, [controller name] is the **controller** (the person who decides why and how it is used).

Contact: **[controller contact]**. Write in English or Romanian. You will get an answer within one month.

### The short version
- Nouri works **without an account**. Then everything stays on your device and nothing described below happens.
- An account lets you **sync** between your devices, share a **household** shopping list, and get **reminders** on an iPhone home-screen app. Each of these is your choice and can be switched off.
- **Signing in syncs nothing.** Sync starts only after you agree, and **health answers sync only kind by kind**, each with its own switch, all off until you switch them on.
- Your synced data is stored **in the EU (Warsaw, Poland)**. Your sign-in is processed **in the US** by Google.
- Nothing is sold, nothing is used for advertising, and there is no analytics or tracking.
- You can **export** everything, **switch off** any part, and **delete** your account at any time, from the app.

### What Nouri stores, where, and why

**1. Your sign-in (Firebase Authentication, Google, in the US).**
- What: your email address and password (stored by Google in a protected form), or, with "Sign in with Google", the identifier, email and name Google gives for your account; the time of creation and last sign-in; and, for security, your IP address and browser details at sign-in. [check when the project exists: which Google profile fields Firebase keeps]
- Why: so you can sign in and reach your own data from each device.
- Legal basis: providing the service you asked for (GDPR Art. 6(1)(b)); for the security logs, keeping accounts safe (Art. 6(1)(f)). [check: basis wording]
- Where: Firebase Authentication runs only in data centres in the United States. Google LLC is certified under the EU–US Data Privacy Framework.
- No health information ever goes into sign-in fields.

**2. What you sync (Cloud Firestore, Google, in the EU).**
Only after you switch sync on (Me › Account), and only what you chose:
- **Everyday data:** your name, birth date, place, goals and activity; which answers you agreed to keep, and whether you answered the eating questions (never the answers); meals, plan, shopping list, household choices, settings, water, habits and reminder settings.
- **Health answers, one switch per kind**, each off until you turn it on:
  - **Body:** sex, height, weight, pregnancy.
  - **Conditions, medicines and eating answers:** conditions, medicines, your clinician's limits, the approaches you chose, your answers to the eating questions (never a score), and whether numbers are hidden after an eating check-in (never why).
  - **Food, allergies and beliefs:** food preferences and allergies, eating pattern, fasting.
  - **Day notes and chat:** how your days went and what you typed.
- **Never synced:** your emergency (safety) state, what opened an eating check-in, cards for people who don't use Nouri until you choose to share them, and small per-device settings. They stay on the device.
- Why: so the same data is on each of your devices.
- Legal basis: your consent (Art. 6(1)(a)); for health answers, your **explicit consent** (Art. 9(2)(a)), given separately for each kind.
- Where: Google Cloud Firestore, region `europe-central2` (Warsaw, Poland). [check when the project exists: the database location; if Warsaw was not available the region is `eur3`, Belgium and the Netherlands, and this line changes]
- Security: sent encrypted (TLS) and stored encrypted (Google-managed keys). Security rules let each account read and write only its own data. **Nouri does not use end-to-end encryption:** the controller, as owner of the project, can technically see synced data in the Firebase console. They do not look at it except to fix a problem you report, and never share it.
- There are **no server backups** (the free plan has none). Your export file is your backup.

**3. Household (Cloud Firestore, in the EU, shared with the members you invite).**
If you create or join a household, after your own consent:
- Shared with the other members: the household name and the "hide prices" switch; your name, initials, role (owner or adult) and the rule labels you choose to show (for example "no pork"), never the reasons; the shared shopping list (item, pack, aisle, price, ticked or not, never who added or ticked it); shared pantry and plan items.
- **Cards for people who don't use Nouri** (children under 16, or adults without an account): nickname, age band, allergies, foods to avoid, and "avoids meat on some days". A card stays **only on your phone** unless you confirm that the person, or for a child their parent, agreed to share it with the household. For someone 16 or over only they can agree. The card records who confirmed it and when.
- **Never shared:** your numbers, logs, weight, health answers, screening results or your private shelf.
- Invites: a random code that expires after 7 days.
- Legal basis: your explicit consent (Art. 6(1)(a) and 9(2)(a)), because rule labels, allergies and fasting can reveal health or beliefs; each adult gives their own. For a child's card, the consent of their parent.

**4. Reminders on an iPhone home-screen app (push; a Cloudflare Worker).**
Only if you switch reminders on in the web app. Apple's Safari does not let a web app schedule its own notifications, so a small server sends them.
- What it holds, under a scrambled identifier (never your account id, name or email): your browser's push address and keys (up to 5 devices); your time zone; reminder times, how many a day (0–3), quiet hours and pauses; which meals were already logged or skipped today ("Not today"); the date of your last log and of your first subscription; which reminders were sent; and when your app last called it.
- What it never holds: food, amounts, calories, weight, mood, medicines, health answers, safety state, or the reason for a pause.
- Why: to send a reminder only when it is still useful, and never more than you chose.
- Legal basis: your consent (Art. 6(1)(a)) when you switch reminders on.
- Where: a Cloudflare Worker; its database is created in Cloudflare's EU jurisdiction. The Worker itself runs at the Cloudflare location nearest the request. [check when the project exists: the Worker deployed, D1 created with the EU jurisdiction, and whether the free plan allows it]
- Your phone's push service (Apple, Google, Mozilla or Microsoft, depending on the browser) delivers the message. It sees the push address, the time and an encrypted message it cannot read.

**5. The website itself.**
Nouri's web app is served by GitHub Pages. GitHub logs visitors' IP addresses for security. Nouri adds no cookies for tracking and no analytics.

**6. The AI helper.**
Nouri has an optional AI helper with its own switch and its own explanation in the app. It is **off**: nothing goes to it until Nouri has finished checking the AI provider's terms for health information. This notice will describe it before it is switched on. [check: update when phase 4 turns it on]

### Who else processes your data (processors)
| Who | For what | Their terms |
|---|---|---|
| Google (Firebase Authentication, Cloud Firestore) | sign-in (US); synced and household data (EU) | Google Cloud Platform Terms: https://cloud.google.com/terms/ · Cloud Data Processing Addendum: https://cloud.google.com/terms/data-processing-addendum · Subprocessors: https://cloud.google.com/terms/subprocessors · Firebase privacy: https://firebase.google.com/support/privacy |
| Cloudflare (Workers, D1) | reminders | Data Processing Addendum: https://www.cloudflare.com/cloudflare-customer-dpa/ · Subprocessors: https://www.cloudflare.com/gdpr/subprocessors/ · Privacy policy: https://www.cloudflare.com/privacypolicy/ [check when the Worker is deployed: that the DPA applies to the free account] |
| Your browser's push service (Apple, Google, Mozilla, Microsoft) | delivering reminders | their own terms; they see no readable content |
| GitHub (GitHub Pages) | serving the website | https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement |

With "Sign in with Google", Google also acts for your Google account under its own privacy policy (https://policies.google.com/privacy).

**Transfers outside the EU:** sign-in data goes to the US (Google LLC, EU–US Data Privacy Framework). Cloudflare relies on the Data Privacy Framework and EU standard contractual clauses.

### How long it is kept
- **Synced data:** until you switch sync (or that kind) off, or delete your account. Switching off deletes it from your account and keeps it on your devices.
- **Sign-in data:** until you delete your account. Google then removes it from its live systems and **from its backups within 180 days**. Sign-in IP addresses are kept a few weeks.
- **Household:** your member entry until you leave, are removed or delete your account. Shared list and pantry items until a member deletes them or the last member leaves (the household is then deleted). A shared card leaves with the adult who confirmed it. Invites expire after 7 days. If the owner removes someone, a note with only the date stays so they cannot rejoin, until the owner lifts it or the household ends.
- **Reminder server:** everything is deleted when you delete your account or turn reminders off on your last device (only the list of reminders already sent stays, at most 35 days, so you are not sent the same reminder twice). Records of sent and skipped reminders are deleted after 35 days. If your app has not been in touch for **60 days**, everything about you is deleted.
- **On your device:** until you delete it ("Delete all my data") or uninstall.

### Your rights, and how to use them
| Right | How |
|---|---|
| See and take your data (access, portability) | Me › **Export my data**: one readable JSON file. While syncing it includes the latest from every device and your household's shared data. The reminder server's records are not in the file yet: ask [controller contact] for them. [to build: export of the reminder server's records] |
| Correct it | Change it in the app; the change syncs. |
| Withdraw consent | Me › Account: switch sync off, or any one health kind off; switch reminders off on the device; leave the household. Each stops the processing and deletes that copy from the server. Withdrawing does not make earlier processing unlawful. |
| Delete it | **Delete all my data** (on this device, or everywhere while syncing), or **Delete my account** (server data, household membership, reminder server and sign-in). Google's backups of sign-in data clear within 180 days. If the reminder server cannot be reached at that moment, it deletes your records by itself within two months. |
| Object or restrict | Write to [controller contact]. |
| Complain | To the Romanian data protection authority (ANSPDCP, Autoritatea Națională de Supraveghere a Prelucrării Datelor cu Caracter Personal), or to the authority where you live. [check: ANSPDCP address and website] |

### Children
Accounts are for people **16 and over**. Children under 16 do not get an account: an adult in the household can keep a card for them with food facts only (allergies, foods to avoid), never numbers, weight or logs, and it is shared only with a parent's agreement. [to build: the app does not yet stop someone under 16 from creating an account] The AI helper is for adults (18 and over) only.

### Decisions made by the app
Nouri suggests things from your own data (for example a reminder time or a protection). These are worked out on your device by fixed rules, are suggestions you can ignore, and have no legal or similar effect on you. Nobody else sees them.

### No sale, no advertising
Your data is never sold, rented or used for advertising, and never shared except as described above.

### Changes
If this notice changes in a way that matters, the app tells you before the change applies. [to build: an in-app notice of changes] Version: draft, [date].

---

## Română

### Cine răspunde
Nouri este o aplicație de nutriție gratuită și privată, făcută de **[controller name]**, persoană fizică, pentru familie și prieteni. Nu se vinde și nu are reclame. Pentru datele descrise aici, [controller name] este **operatorul** (persoana care decide de ce și cum sunt folosite).

Contact: **[controller contact]**. Poți scrie în română sau în engleză. Primești răspuns în cel mult o lună.

### Pe scurt
- Nouri funcționează **fără cont**. Atunci totul rămâne pe dispozitivul tău și nimic din ce urmează nu se întâmplă.
- Un cont îți permite să **sincronizezi** între dispozitive, să ai o listă de cumpărături comună în **gospodărie** și să primești **mementouri** în aplicația de pe ecranul principal al iPhone-ului. Fiecare e alegerea ta și poate fi oprit.
- **Autentificarea nu sincronizează nimic.** Sincronizarea pornește doar după ce ești de acord, iar **răspunsurile despre sănătate se sincronizează doar pe categorii**, fiecare cu comutatorul ei, toate oprite până le pornești tu.
- Datele sincronizate sunt stocate **în UE (Varșovia, Polonia)**. Autentificarea este procesată **în SUA** de Google.
- Nimic nu se vinde, nimic nu e folosit pentru reclame și nu există analiză de trafic sau urmărire.
- Poți **exporta** totul, **opri** orice parte și **șterge** contul oricând, din aplicație.

### Ce stochează Nouri, unde și de ce

**1. Autentificarea (Firebase Authentication, Google, în SUA).**
- Ce: adresa de email și parola (păstrată de Google într-o formă protejată) sau, cu „Conectare cu Google”, identificatorul, emailul și numele pe care Google le dă pentru contul tău; data creării și a ultimei conectări; iar pentru securitate, adresa IP și detaliile browserului la conectare. [check when the project exists: ce câmpuri ale profilului Google păstrează Firebase]
- De ce: ca să te poți conecta și să ajungi la datele tale de pe fiecare dispozitiv.
- Temei legal: furnizarea serviciului pe care l-ai cerut (GDPR art. 6 alin. (1) lit. b); pentru jurnalele de securitate, protejarea conturilor (art. 6 alin. (1) lit. f). [check: formularea temeiului]
- Unde: Firebase Authentication rulează numai în centre de date din Statele Unite. Google LLC este certificată în cadrul EU–US Data Privacy Framework.
- Nicio informație despre sănătate nu ajunge în câmpurile de autentificare.

**2. Ce sincronizezi (Cloud Firestore, Google, în UE).**
Doar după ce pornești sincronizarea (Eu › Cont) și doar ce ai ales:
- **Date de zi cu zi:** numele, data nașterii, localitatea, obiectivele și activitatea; ce răspunsuri ai acceptat să fie păstrate și dacă ai răspuns la întrebările despre alimentație (niciodată răspunsurile); mesele, planul, lista de cumpărături, alegerile pentru gospodărie, setările, apa, obiceiurile și setările mementourilor.
- **Răspunsuri despre sănătate, câte un comutator pe categorie**, fiecare oprit până îl pornești:
  - **Corpul:** sexul, înălțimea, greutatea, sarcina.
  - **Afecțiuni, medicamente și răspunsuri despre alimentație:** afecțiuni, medicamente, limitele date de medic, abordările alese, răspunsurile la întrebările despre alimentație (niciodată un scor) și dacă numerele sunt ascunse după o verificare despre alimentație (niciodată de ce).
  - **Mâncare, alergii și convingeri:** preferințe și alergii, tipul de alimentație, postul.
  - **Notițele zilei și chatul:** cum ți-au mers zilele și ce ai scris.
- **Nu se sincronizează niciodată:** starea de urgență (siguranță), ce a deschis o verificare despre alimentație, fișele pentru persoane care nu folosesc Nouri până alegi să le partajezi și micile setări ale fiecărui dispozitiv. Rămân pe dispozitiv.
- De ce: ca aceleași date să fie pe fiecare dispozitiv al tău.
- Temei legal: consimțământul tău (art. 6 alin. (1) lit. a); pentru răspunsurile despre sănătate, **consimțământul tău explicit** (art. 9 alin. (2) lit. a), dat separat pentru fiecare categorie.
- Unde: Google Cloud Firestore, regiunea `europe-central2` (Varșovia, Polonia). [check when the project exists: locația bazei de date; dacă Varșovia nu a fost disponibilă, regiunea este `eur3`, Belgia și Țările de Jos, și acest rând se schimbă]
- Securitate: datele circulă criptat (TLS) și sunt stocate criptat (chei gestionate de Google). Regulile de securitate permit fiecărui cont să citească și să scrie doar propriile date. **Nouri nu folosește criptare end-to-end:** operatorul, ca proprietar al proiectului, poate vedea tehnic datele sincronizate în consola Firebase. Nu se uită la ele decât ca să rezolve o problemă semnalată de tine și nu le dă nimănui.
- **Nu există copii de rezervă pe server** (planul gratuit nu le are). Fișierul tău de export este copia ta de rezervă.

**3. Gospodăria (Cloud Firestore, în UE, partajată cu membrii pe care îi inviți).**
Dacă creezi o gospodărie sau intri într-una, după consimțământul tău:
- Partajat cu ceilalți membri: numele gospodăriei și comutatorul „ascunde prețurile”; numele, inițialele, rolul (proprietar sau adult) și etichetele de reguli pe care alegi să le arăți (de exemplu „fără porc”), niciodată motivele; lista de cumpărături comună (produs, ambalaj, raion, preț, bifat sau nu, niciodată cine l-a adăugat sau bifat); cămara și planul comune.
- **Fișe pentru persoane care nu folosesc Nouri** (copii sub 16 ani sau adulți fără cont): poreclă, grupă de vârstă, alergii, alimente evitate și „nu mănâncă carne în unele zile”. O fișă rămâne **doar pe telefonul tău** până confirmi că persoana, sau, pentru un copil, părintele ei, a fost de acord să fie partajată cu gospodăria. Pentru cineva de 16 ani sau mai mult, doar persoana însăși poate fi de acord. Fișa reține cine a confirmat și când.
- **Nu se partajează niciodată:** numerele, jurnalele, greutatea, răspunsurile despre sănătate, rezultatele chestionarelor sau raftul tău privat.
- Invitații: un cod aleatoriu care expiră după 7 zile.
- Temei legal: consimțământul tău explicit (art. 6 alin. (1) lit. a și art. 9 alin. (2) lit. a), pentru că etichetele de reguli, alergiile și postul pot dezvălui sănătatea sau convingerile; fiecare adult își dă propriul consimțământ. Pentru fișa unui copil, consimțământul părintelui.

**4. Mementouri în aplicația de pe ecranul principal al iPhone-ului (push; un Cloudflare Worker).**
Doar dacă pornești mementourile în aplicația web. Safari nu lasă o aplicație web să își programeze singură notificările, așa că le trimite un mic server.
- Ce păstrează, sub un identificator amestecat (niciodată id-ul contului, numele sau emailul): adresa de push și cheile browserului (până la 5 dispozitive); fusul orar; orele mementourilor, câte pe zi (0–3), orele de liniște și pauzele; ce mese au fost deja notate sau sărite azi („Nu azi”); data ultimei notări și a primei abonări; ce mementouri s-au trimis; și când a luat aplicația ultima dată legătura cu el.
- Ce nu păstrează niciodată: mâncare, cantități, calorii, greutate, stare, medicamente, răspunsuri despre sănătate, starea de siguranță sau motivul unei pauze.
- De ce: ca un memento să fie trimis doar când mai e util și niciodată mai des decât ai ales.
- Temei legal: consimțământul tău (art. 6 alin. (1) lit. a), când pornești mementourile.
- Unde: un Cloudflare Worker; baza lui de date este creată în jurisdicția UE a Cloudflare. Worker-ul rulează în locația Cloudflare cea mai apropiată de cerere. [check when the project exists: Worker-ul publicat, D1 creat cu jurisdicția UE și dacă planul gratuit o permite]
- Serviciul de push al telefonului (Apple, Google, Mozilla sau Microsoft, după browser) livrează mesajul. Vede adresa de push, ora și un mesaj criptat pe care nu îl poate citi.

**5. Site-ul.**
Aplicația web Nouri este servită de GitHub Pages. GitHub înregistrează adresele IP ale vizitatorilor, pentru securitate. Nouri nu adaugă cookie-uri de urmărire și nicio analiză de trafic.

**6. Asistentul AI.**
Nouri are un asistent AI opțional, cu comutatorul și explicația lui în aplicație. Este **oprit**: nimic nu ajunge la el până când Nouri termină de verificat condițiile furnizorului AI pentru informații despre sănătate. Această notă îl va descrie înainte de a fi pornit. [check: actualizare când faza 4 îl pornește]

### Cine mai prelucrează datele (persoane împuternicite)
| Cine | Pentru ce | Condițiile lor |
|---|---|---|
| Google (Firebase Authentication, Cloud Firestore) | autentificare (SUA); date sincronizate și ale gospodăriei (UE) | Google Cloud Platform Terms: https://cloud.google.com/terms/ · Cloud Data Processing Addendum: https://cloud.google.com/terms/data-processing-addendum · Subprocesatori: https://cloud.google.com/terms/subprocessors · Confidențialitate Firebase: https://firebase.google.com/support/privacy |
| Cloudflare (Workers, D1) | mementouri | Data Processing Addendum: https://www.cloudflare.com/cloudflare-customer-dpa/ · Subprocesatori: https://www.cloudflare.com/gdpr/subprocessors/ · Politica de confidențialitate: https://www.cloudflare.com/privacypolicy/ [check when the Worker is deployed: că DPA-ul se aplică contului gratuit] |
| Serviciul de push al browserului (Apple, Google, Mozilla, Microsoft) | livrarea mementourilor | condițiile proprii; nu văd conținut lizibil |
| GitHub (GitHub Pages) | servirea site-ului | https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement |

Cu „Conectare cu Google”, Google acționează și pentru contul tău Google, după propria politică de confidențialitate (https://policies.google.com/privacy).

**Transferuri în afara UE:** datele de autentificare ajung în SUA (Google LLC, EU–US Data Privacy Framework). Cloudflare se bazează pe Data Privacy Framework și pe clauzele contractuale standard ale UE.

### Cât timp se păstrează
- **Datele sincronizate:** până oprești sincronizarea (sau acea categorie) ori ștergi contul. Oprirea le șterge din cont și le păstrează pe dispozitivele tale.
- **Datele de autentificare:** până ștergi contul. Google le elimină apoi din sistemele active și **din copiile de rezervă în cel mult 180 de zile**. Adresele IP de la conectare se păstrează câteva săptămâni.
- **Gospodăria:** intrarea ta de membru până pleci, ești scos sau ștergi contul. Produsele din lista și cămara comune până le șterge un membru sau pleacă ultimul membru (atunci gospodăria se șterge). O fișă partajată pleacă odată cu adultul care a confirmat-o. Invitațiile expiră după 7 zile. Dacă proprietarul scoate pe cineva, rămâne o notă doar cu data, ca persoana să nu poată reintra, până o ridică proprietarul sau se încheie gospodăria.
- **Serverul de mementouri:** totul se șterge când îți ștergi contul sau oprești mementourile pe ultimul dispozitiv (rămâne doar lista mementourilor deja trimise, cel mult 35 de zile, ca să nu primești același memento de două ori). Înregistrările despre mementouri trimise și sărite se șterg după 35 de zile. Dacă aplicația ta nu a luat legătura cu el **60 de zile**, totul despre tine se șterge.
- **Pe dispozitiv:** până le ștergi („Șterge toate datele mele”) sau dezinstalezi aplicația.

### Drepturile tale și cum le folosești
| Dreptul | Cum |
|---|---|
| Să vezi și să iei datele (acces, portabilitate) | Eu › **Exportă datele mele**: un singur fișier JSON lizibil. Când sincronizezi, conține cele mai noi date de pe fiecare dispozitiv și datele comune ale gospodăriei. Înregistrările serverului de mementouri nu sunt încă în fișier: cere-le la [controller contact]. [to build: exportul înregistrărilor serverului de mementouri] |
| Să le corectezi | Le schimbi în aplicație; schimbarea se sincronizează. |
| Să îți retragi consimțământul | Eu › Cont: oprești sincronizarea sau oricare categorie de sănătate; oprești mementourile pe dispozitiv; ieși din gospodărie. Fiecare oprește prelucrarea și șterge acea copie de pe server. Retragerea nu face ilegală prelucrarea de dinainte. |
| Să le ștergi | **Șterge toate datele mele** (pe acest dispozitiv sau peste tot, când sincronizezi) sau **Șterge contul** (datele de pe server, apartenența la gospodărie, serverul de mementouri și autentificarea). Copiile de rezervă Google ale datelor de autentificare dispar în cel mult 180 de zile. Dacă serverul de mementouri nu poate fi contactat în acel moment, își șterge singur înregistrările în cel mult două luni. |
| Să te opui sau să restricționezi | Scrie la [controller contact]. |
| Să faci plângere | La Autoritatea Națională de Supraveghere a Prelucrării Datelor cu Caracter Personal (ANSPDCP) sau la autoritatea din țara în care locuiești. [check: adresa și site-ul ANSPDCP] |

### Copii
Conturile sunt pentru persoane de **16 ani sau mai mult**. Copiii sub 16 ani nu primesc cont: un adult din gospodărie poate păstra pentru ei o fișă doar cu informații despre mâncare (alergii, alimente evitate), niciodată numere, greutate sau jurnale, partajată doar cu acordul unui părinte. [to build: aplicația nu oprește încă pe cineva sub 16 ani să își facă cont] Asistentul AI este doar pentru adulți (18 ani sau mai mult).

### Decizii luate de aplicație
Nouri sugerează lucruri pe baza propriilor tale date (de exemplu ora unui memento sau o protecție). Sunt calculate pe dispozitivul tău după reguli fixe, sunt sugestii pe care le poți ignora și nu au asupra ta niciun efect juridic sau similar. Nimeni altcineva nu le vede.

### Nu vindem nimic, nu facem reclamă
Datele tale nu sunt niciodată vândute, închiriate sau folosite pentru reclame și nu sunt partajate decât așa cum e descris mai sus.

### Modificări
Dacă această notă se schimbă într-un mod care contează, aplicația îți spune înainte ca schimbarea să se aplice. [to build: anunțul modificărilor în aplicație] Versiune: ciornă, [date].

---

## Sources (for maintainers; not shown to users)
Repository (read 2026-12-17 on `claude/phase-5-sync`):
- docs/decisions/0009-storage-sync.md: Auth US-only, Firestore `europe-central2` (or `eur3`), Spark has no backups, client-driven deletion, 180-day Auth backups, opt-in sync per kind, "needs a privacy notice".
- docs/decisions/0003-safety-boundary.md part 6: explicit consent per kind, withdrawal deletes, export, one-tap deletion, no end-to-end encryption, the project owner can read synced data, Google as processor under the GCP Terms and the Cloud DPA.
- docs/decisions/0014-household.md: 16+ accounts, under-16 eater cards, members' consent, what members see, prices on the shared list, eater-card consent (only the person for 16+).
- docs/design/push-worker.md sections 5 (data held, retention: 35 days, 60 days, unsubscribe), 7, 12 (D1 `--jurisdiction=eu`), 13 (Cloudflare DPA not read then; export of the Worker's rows not built); `workers/push/src/sender.js` (`KEEP_DAYS = 35`, `STALE_DAYS = 60`).
- docs/phases/phase-5-sync.md: Firestore layout, consent model, S5a (four kinds), X1 (nothing written before consent), X2 (`numbersHold`, device-only keys), "Before the first live build", steps for Daniel (Analytics off, email enumeration protection).
- `firebase/firestore.rules`: user document fields, records, household, members, eaters, list, pantry, plan, `removed`, `founded`, invites (7 days).
- `packages/sync/lib/src/policy.dart` (`nouriKeyRules`: everyday, health kinds, device-only keys); `packages/sync/lib/src/household.dart` (`eaterAgeBands`).
- `app/lib/features/account/account_sheets.dart` (`everydaySummary`, `healthKindTitle`, `healthKindLine` EN and RO, `signInWhere`, `deletedToast`); `app/lib/features/chat_me/export/data_export.dart` (JSON export with household section; secrets not exported); `app/lib/features/household/household_panel.dart` (eater-card consent wording).
- AI helper: docs/phases/phase-4-ai.md (off: `aiHealthDataCleared = false`), `app/lib/features/ai/ai_helper_screen.dart`, `ai_settings.dart` (adults only). Not described further here because phase 4's own screen holds the disclosure and the helper is off.
- research/decision-audit/storage-sync.md item 5 (notice must state Auth deletion within 180 days and that the owner can read synced data); research/engine-hosting/README.md (privacy notice lists processors).
- No analytics: no analytics, crash-reporting or tracking package in `app/` (searched 2026-12-17).

Web pages opened 2026-12-17:
- https://firebase.google.com/terms: Authentication and Firestore are under the Google Cloud Platform Terms (https://cloud.google.com/terms/).
- https://firebase.google.com/support/privacy: Authentication runs only in US data centres; logged IP addresses kept a few weeks; deletion "removed from live and backup systems within 180 days"; Google LLC certified under the EU–US DPF; Cloud DPA link.
- https://cloud.google.com/terms/data-processing-addendum: Cloud Data Processing Addendum (Customers), current; subprocessors at https://cloud.google.com/terms/subprocessors (lists Firebase).
- https://www.cloudflare.com/cloudflare-customer-dpa/: Cloudflare DPA version 6.4, effective 2026-04-03; EU SCCs and DPF; attaches to self-serve agreements once agreed, not stated to apply automatically to the free plan.
- https://www.cloudflare.com/gdpr/subprocessors/ (Cloudflare Sub-Processors) and https://www.cloudflare.com/privacypolicy/ (effective 2025-11-04; a new version from 2027-01-15).
- https://developers.cloudflare.com/d1/configuration/data-location/: `eu` jurisdiction exists, set only at creation; free-plan availability not stated.
- https://docs.github.com/en/pages/getting-started-with-github-pages/about-github-pages: visitors' IP addresses logged for security.
- Not reachable from this session: the ANSPDCP site (dataprotection.ro); policies.google.com was not opened (URL from memory).
