// Mutation check for the rules tests: weakens one rule at a time and expects the suite to catch it.
// A "survived" mutant means a deny case is not really tested. Run inside the emulator:
//   npm run test:mutants
// (Not a node:test file on purpose: it is not matched by test/*.test.js.)
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const original = readFileSync(join(root, 'firestore.rules'), 'utf8');

// [what the mutant does, text to find, replacement]. Each text must occur in the rules.
const mutants = [
  ['allow-lists accept extra keys', 'incoming().keys().hasAll(required) && incoming().keys().hasOnly(required.concat(optional))', 'incoming().keys().hasAll(required)'],
  ['users readable by any signed-in user', 'match /users/{uid} {\n      allow read: if isSelf(uid);', 'match /users/{uid} {\n      allow read: if signedIn();'],
  ['records readable by any signed-in user', "match /records/{key} {\n        allow read, delete: if isSelf(uid);", "match /records/{key} {\n        allow read, delete: if signedIn();"],
  ['records written by anyone signed in', "allow create, update: if isSelf(uid) && key.matches", "allow create, update: if signedIn() && key.matches"],
  ['tombstone may keep data', "&& (d.deleted == false || d.data == '')", ''],
  ['record time from device clock', '&& d.serverUpdatedAt == request.time', '&& d.serverUpdatedAt is timestamp'],
  ['household readable by anyone signed in', '// Members read; non-members cannot even learn the name (0014 decision 3).\n      allow read: if isMember(hid);', 'allow read: if signedIn();'],
  ['household without owner doc', '&& existsAfter(memberPath(hid, request.auth.uid));', ';'],
  ['any member renames', '|| (isOwner(hid) && incoming()', '|| (isMember(hid) && incoming()'],
  ['any member deletes household', 'allow delete: if isOwner(hid)\n', 'allow delete: if isMember(hid)\n'],
  ['members readable by anyone signed in', "match /members/{uid} {\n        allow read: if isMember(hid);", "match /members/{uid} {\n        allow read: if signedIn();"],
  ['member may change own role', "affectedKeys().hasOnly(['name', 'initials', 'labels', 'consentAt'])", "affectedKeys().hasOnly(['name', 'initials', 'labels', 'consentAt', 'role'])"],
  ['any member removes others', '|| (isOwner(hid) && request.auth.uid != uid && existsAfter(removedPath(hid, uid)));', '|| (isMember(hid) && request.auth.uid != uid);'],
  ['join ignores expiry', '&& get(invitePath(d.invite)).data.expiresAt > request.time\n', '\n'],
  ['join ignores household', '&& get(invitePath(d.invite)).data.householdId == hid\n', '\n'],
  ['join as someone else', 'allow create: if isSelf(uid) && validMember()', 'allow create: if signedIn() && validMember()'],
  ['join may claim owner', "return d.role == 'adult'", "return d.role in ['adult', 'owner']"],
  ['founding owner on existing household', '&& !exists(householdPath(hid))\n', '\n'],
  ['consent from device clock', '&& incoming().consentAt == request.time\n          // One household', '// One household'],
    ['expired invites readable', '&& (resource.data.expiresAt > request.time || isMember(resource.data.householdId));', ';'],
  ['invite by non-member', '&& isMember(incoming().householdId)\n', '\n'],
  ['invite longer than 7 days', "duration.value(7 * 24 * 60 + 10, 'm')", "duration.value(30, 'd')"],
  ['short invite codes', "code.matches('^[A-Z2-7]{26}$')", "code.size() > 0"],
  ['invites extendable', 'allow update: if false;', 'allow update: if signedIn();'],
  ['any member revokes invites', '|| isOwner(resource.data.householdId)\n', '|| isMember(resource.data.householdId)\n'],
  ['eater consent in another name', '&& d.consentBy == request.auth.uid', '&& d.consentBy is string'],
  ['eater consent from device clock', '&& d.consentAt == request.time;', '&& d.consentAt is timestamp;'],
  ['list writable by anyone signed in', 'allow create, update: if isMember(hid) && validListItem();', 'allow create, update: if signedIn() && validListItem();'],
  ['list readable by anyone signed in', "match /list/{itemId} {\n        allow read, delete: if isMember(hid);", "match /list/{itemId} {\n        allow read, delete: if signedIn();"],
  ['ticked any type', '&& d.ticked is bool', ''],
  ['price any type', "(d.price is int && d.price >= 0 && d.price <= 10000000)", 'true'],
  ['pantry state free text', "&& d.state in ['have', 'low', 'out']", '&& d.state is string'],
  ['plan slot free text', "&& d.slot in ['breakfast', 'lunch', 'dinner', 'snack']", '&& d.slot is string'],
  ['eaters readable by anyone signed in', "match /eaters/{id} {\n        allow read, delete: if isMember(hid);", "match /eaters/{id} {\n        allow read, delete: if signedIn();"],
  // Added by the review of B1.
  ['household id founded twice', '&& existsAfter(foundedPath(hid)) && !exists(foundedPath(hid))\n', '\n'],
  ['household id not tied to its creator', '&& isHouseholdIdOf(hid, request.auth.uid)\n', '\n'],
  ['household id check without uid guard', "return uid.matches('^[A-Za-z0-9]{1,128}$') && hid.matches", 'return hid.matches'],
  ['join with an invite whose maker left', '&& exists(memberPath(hid, get(invitePath(d.invite)).data.createdBy));', ';'],
  ['any signed-in user lists invites', 'allow list: if signedIn()\n        && (resource.data.createdBy == request.auth.uid || isMember(resource.data.householdId));', 'allow list: if signedIn();'],
  ['nobody lists invites (owner cannot revoke)', 'allow list: if signedIn()\n        && (resource.data.createdBy == request.auth.uid || isMember(resource.data.householdId));', 'allow list: if false;'],
  // Added by F1 (one household per person, removed means removed).
  ['join ignores the removed marker', '&& !exists(removedPath(hid, uid))\n', '\n'],
  ['owner removes without a marker', '&& request.auth.uid != uid && existsAfter(removedPath(hid, uid)));', '&& request.auth.uid != uid);'],
  ['member doc without the one-household index', '&& existsAfter(userPath(uid)) && householdOf(getAfter(userPath(uid)).data) == hid\n', '\n'],
  ['index moves while still a member', '|| (releasedAfter(householdOf(resource.data), uid) && claimedAfter', '|| (claimedAfter'],
  ['index update names any household', '&& claimedAfter(householdOf(incoming()), uid)));', '));'],
  ['index create names any household', 'validUser({}) && claimedAfter(householdOf(incoming()), uid);', 'validUser({});'],
  ['user doc deletable while a member', 'allow delete: if isSelf(uid) && releasedAfter(householdOf(resource.data), uid);', 'allow delete: if isSelf(uid);'],
  ['householdId any text', "d.householdId.matches('^[A-Za-z0-9_]{1,128}$')", 'd.householdId is string'],
  ['markers readable by every member', 'allow read, delete: if isOwner(hid) || ownerGone(hid);', 'allow read, delete: if isMember(hid);'],
  ['marker written by any member', "allow create: if isOwner(hid)\n          && request.auth.uid != uid", "allow create: if isMember(hid)\n          && request.auth.uid != uid"],
  ['marker for a non-member', '&& exists(memberPath(hid, uid))\n          && hasShape', '&& hasShape'],
  ['marker with extra fields', "hasShape(['removedAt'], [])", "incoming().keys().hasAll(['removedAt'])"],
  ['marker time from device clock', 'incoming().removedAt == request.time', 'incoming().removedAt is timestamp'],
  ['owner always counted as gone', 'return isMember(hid) && !exists(memberPath(hid, get(householdPath(hid)).data.createdBy));', 'return isMember(hid);'],
  ['anyone lists anyone\'s invites by maker', 'resource.data.createdBy == request.auth.uid || isMember', 'resource.data.createdBy is string || isMember'],
  ['live invites deletable by any member', '&& !exists(memberPath(resource.data.householdId, resource.data.createdBy))));', '));'],
  // Added by review round 2 (allow-lists inside list fields).
  ['labels free text', '&& isShortList(d.labels, 12) && d.labels.hasOnly(householdLabels())', '&& isShortList(d.labels, 12)'],
  ['age band free text', '&& d.ageBand in eaterAgeBands()', "&& isText(d.ageBand, 1, 16)"],
  ['open lists take bools and null', "&& (v.size() == 0 || (!v.hasAny([true, false, null])", '&& (v.size() == 0 || (true'],
  ['open list items unbounded', "&& v.join(',').matches('^' + sized + '(,' + sized + ')*$')", ''],
  ['food items may be numbers', "'([^,0-9+-][^,]*|[^,]*[^,0-9.E+-][^,]*)'", "'[^,]+'"],
  ['plan ids may be numbers', "'[A-Za-z0-9_-]*[A-Za-z_][A-Za-z0-9_-]*'", "'[A-Za-z0-9_.-]+'"],
  ['allergies any list', '&& isFoodList(d.allergies, 30)', '&& isShortList(d.allergies, 30)'],
  ['plan eaters any list', '&& isIdList(d.eaters, 20)', '&& isShortList(d.eaters, 20)'],
  ['markers readable by any signed-in user', 'allow get: if isSelf(uid);', 'allow get: if signedIn();'],
  ['records written with sync off', "&& get(userPath(uid)).data.get('syncConsentAt', null) != null\n", '\n'],
  ['health records of any kind written with some kind on', "&& healthRecordKinds()[key] in kinds)", "&& kinds.size() > 0)"],
  ['unstripped profile written without every kind', "(!(key in healthFieldKeys()) ||", "(true ||"],
  ['health tombstones refused with a kind off', "return incoming().deleted == true\n", "return false\n"],
  // Added by S5a (health consent per kind, docs/phases/phase-5-sync.md S5.5).
  ['kind mapping: days as food', "'days': 'notes'", "'days': 'food'"],
  ['kind mapping: chat as body', "'chat': 'notes'", "'chat': 'body'"],
  ['kind mapping: typedChat as food', "'typedChat': 'notes'", "'typedChat': 'food'"],
  ['kind mapping: foodPreferences as notes', "'foodPreferences': 'food'", "'foodPreferences': 'notes'"],
  ['kind mapping: approaches as body', "'approaches': 'conditions'", "'approaches': 'body'"],
  ['healthKinds any list', "&& d.healthKinds.hasOnly(allHealthKinds())))", '))'],
  ['healthKinds unbounded', 'd.healthKinds is list && d.healthKinds.size() <= 4', 'd.healthKinds is list'],
  // Not a mutant: dropping `d.healthKinds is list` alone is equivalent (a string or map value is still refused, since
  // hasOnly() errors on it); 'healthKinds any list' covers the list's content.
  ['kinds time from device clock', "&& (!kindsChanged || d.get('healthKindsAt', null) == request.time)", ''],
  ['all four shortcut for fewer', 'return kinds.hasAll(allHealthKinds())', 'return kinds.size() > 0'],
  ['plain marker refused', "|| data.matches('^[{](.*,)?\"@healthOmitted\":true[}]$')\n", '\n'],
  ['sent list ignores the account (body)', "&& sentKindOk(data, kinds, 'body') &&", '&&'],
  ['sent list ignores the account (conditions)', "&& sentKindOk(data, kinds, 'conditions')\n", '\n'],
  ['sent list ignores the account (food)', "&& sentKindOk(data, kinds, 'food') &&", '&&'],
  ['sent list ignores the account (notes)', "&& sentKindOk(data, kinds, 'notes'));", ');'],
  ['sent list any name', "return '\"(body|conditions|food|notes)\"';", "return '\"[a-z]+\"';"],
  ['single switch over partial kinds', "&& (d.get('healthSyncConsent', false) != true || !kindsCurrent(d) || d.healthKinds.hasAll(allHealthKinds()))", ''],
  ['old-client withdrawal ignored', "(u.healthKinds.hasAll(allHealthKinds()) && u.get('healthSyncConsent', false) != true ? [] : u.healthKinds)", 'u.healthKinds'],
  ['stale kinds count', '&& u.get(\'syncConsentAt\', null) is timestamp && u.healthKindsAt >= u.syncConsentAt;', ';'],
  ['legacy single switch ignored', "(u.get('healthSyncConsent', false) == true ? allHealthKinds() : [])", '[]'],
  ['legacy off as all four', "(u.get('healthSyncConsent', false) == true ? allHealthKinds() : [])", 'allHealthKinds()'],
  // Added by X2 (only the keys policy.dart syncs; docs/phases/phase-5-sync.md "X2 rules defence and check-in").
  ['any key carries data', '&& (key in syncedKeys() || incoming().deleted == true)', ''],
  ['device-only key listed', "return ['today', 'plan',", "return ['safety', 'eatingCheckIn', 'today', 'plan',"],
  ['tombstones only for synced keys', '&& (key in syncedKeys() || incoming().deleted == true)', '&& key in syncedKeys()'],
  ['a synced key missing', "'foodPreferences', 'days',", "'days',"],
  ['kind mapping: numbersHold as notes', "'numbersHold': 'conditions'", "'numbersHold': 'notes'"],
  ['numbersHold not synced', "'approaches', 'numbersHold'];", "'approaches'];"],
  ['catch-all open', "    // ---------- invites ----------", "    match /{p=**} { allow read, write: if signedIn(); }\n    // ---------- invites ----------"],
];

const dir = mkdtempSync(join(tmpdir(), 'nouri-rules-mutants-'));
let survived = 0;
for (const [name, from, to] of mutants) {
  if (!original.includes(from)) {
    console.log(`BROKEN  ${name}: text not found in rules`);
    survived++;
    continue;
  }
  const text = original.replace(from, to);
  const file = join(dir, 'mutant.rules');
  writeFileSync(file, text);
  const r = spawnSync('node', ['--test', '--test-concurrency=1', '--test-reporter=dot', ...testFiles()], {
    cwd: root,
    env: { ...process.env, RULES_FILE: file },
    encoding: 'utf8',
  });
  const killed = r.status !== 0;
  if (!killed) survived++;
  console.log(`${killed ? 'killed ' : 'SURVIVED'} ${name}`);
}
console.log(`\n${mutants.length - survived}/${mutants.length} mutants killed`);
process.exit(survived === 0 ? 0 : 1);

// Every *.test.js file (F1: a fixed list left a new file out, so its cases killed no mutant).
function testFiles() {
  return readdirSync(join(root, 'test'))
    .filter((n) => n.endsWith('.test.js'))
    .sort()
    .map((n) => `test/${n}`);
}
