// Prints a new VAPID key pair for the push Worker. The public key goes into
// wrangler.toml (VAPID_PUBLIC_KEY) and the app build; the private key goes
// only into `npx wrangler secret put VAPID_PRIVATE_KEY`, never into a file
// in this repository.
import { b64url } from '../src/bytes.js';

const pair = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, ['sign', 'verify']);
const pub = new Uint8Array(await crypto.subtle.exportKey('raw', pair.publicKey));
const jwk = await crypto.subtle.exportKey('jwk', pair.privateKey);
console.log(`VAPID_PUBLIC_KEY=${b64url(pub)}`);
console.log(`VAPID_PRIVATE_KEY=${jwk.d}`);
