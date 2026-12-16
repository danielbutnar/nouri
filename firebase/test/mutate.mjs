// Mutation check for the rules tests: weakens one rule at a time and expects the suite to catch it.
// A "survived" mutant means a deny case is not really tested. Run inside the emulator:
//   npm run test:mutants
// (Not a node:test file on purpose: it is not matched by test/*.test.js.)
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const original = readFileSync(join(root, 'firestore.rules'), 'utf8');

// [what the mutant does, text to find, replacement]. Each text must occur in the rules.
const mutants = [
  ['allow-lists accept extra keys', 'incoming().keys().hasAll(required) && incoming().keys().hasOnly(required.concat(optional))', 'incoming().keys().hasAll(required)'],
  ['users readable by any signed-in user', 'allow read, delete: if isSelf(uid);\n      allow create, update: if isSelf(uid) && validUser();', 'allow read, delete: if signedIn();\n      allow create, update: if isSelf(uid) && validUser();'],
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
  ['any member removes others', '(isOwner(hid) && request.auth.uid != uid)', '(isMember(hid) && request.auth.uid != uid)'],
  ['join ignores expiry', '&& get(invitePath(d.invite)).data.expiresAt > request.time\n', '\n'],
  ['join ignores household', '&& get(invitePath(d.invite)).data.householdId == hid\n', '\n'],
  ['join as someone else', 'allow create: if isSelf(uid) && validMember()', 'allow create: if signedIn() && validMember()'],
  ['join may claim owner', "return d.role == 'adult'", "return d.role in ['adult', 'owner']"],
  ['founding owner on existing household', '&& !exists(householdPath(hid))\n', '\n'],
  ['consent from device clock', '&& incoming().consentAt == request.time\n          && (foundingOwner', '&& (foundingOwner'],
    ['expired invites readable', '&& (resource.data.expiresAt > request.time || isMember(resource.data.householdId));', ';'],
  ['invite by non-member', '&& isMember(incoming().householdId)\n', '\n'],
  ['invite longer than 7 days', "duration.value(7 * 24 * 60 + 10, 'm')", "duration.value(30, 'd')"],
  ['short invite codes', "code.matches('^[A-Z2-7]{26}$')", "code.size() > 0"],
  ['invites extendable', 'allow update: if false;', 'allow update: if signedIn();'],
  ['any member revokes invites', '(resource.data.createdBy == request.auth.uid || isOwner(resource.data.householdId))', '(resource.data.createdBy == request.auth.uid || isMember(resource.data.householdId))'],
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
  ['household id not tied to its creator', '&& isHouseholdIdOf(hid, request.auth.uid)\n', '\n'],
  ['household id check without uid guard', "return uid.matches('^[A-Za-z0-9]{1,128}$') && hid.matches", 'return hid.matches'],
  ['join with an invite whose maker left', '&& exists(memberPath(hid, get(invitePath(d.invite)).data.createdBy));', ';'],
  ['any signed-in user lists invites', 'allow list: if signedIn() && isMember(resource.data.householdId);', 'allow list: if signedIn();'],
  ['nobody lists invites (owner cannot revoke)', 'allow list: if signedIn() && isMember(resource.data.householdId);', 'allow list: if false;'],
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

function testFiles() {
  return ['households', 'invites', 'shared', 'users'].map((n) => `test/${n}.test.js`);
}
