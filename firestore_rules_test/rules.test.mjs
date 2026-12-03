// Tests for firestore.rules against the local Firestore emulator.
// Run: npm test   (inside firestore_rules_test/)
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
  deleteDoc,
  writeBatch,
  increment,
} from 'firebase/firestore';

const OWNER = 'owner-uid';
const STRANGER = 'stranger-uid';
const TOKEN = 'a'.repeat(40);

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-hisabi',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `shops/${OWNER}`), { name: 'محلات السلام', ownerUid: OWNER });
    await setDoc(doc(db, `shops/${OWNER}/customers/c1`), { name: 'أحمد', publicToken: TOKEN, balance: 50 });
    await setDoc(doc(db, `publicLedgers/${TOKEN}`), {
      ownerUid: OWNER, shopName: 'محلات السلام', customerName: 'أحمد',
      balance: 50, totalPurchases: 50, totalPaid: 0, transactions: {},
    });
  });
});

const ownerDb = () => env.authenticatedContext(OWNER).firestore();
const strangerDb = () => env.authenticatedContext(STRANGER).firestore();
const anonDb = () => env.unauthenticatedContext().firestore();

// --- shops/** ---------------------------------------------------------------

test('owner can read and write their shop data', async () => {
  const db = ownerDb();
  await assertSucceeds(getDoc(doc(db, `shops/${OWNER}`)));
  await assertSucceeds(getDocs(collection(db, `shops/${OWNER}/customers`)));
  await assertSucceeds(setDoc(doc(db, `shops/${OWNER}/customers/c2`), { name: 'سمير' }));
  await assertSucceeds(setDoc(doc(db, `shops/${OWNER}/items/i1`), { name: 'دجاج', price: 25 }));
  await assertSucceeds(setDoc(doc(db, `shops/${OWNER}/transactions/t1`), { customerId: 'c1', amount: 5 }));
});

test('a new owner can create their own shop document', async () => {
  const db = strangerDb();
  await assertSucceeds(setDoc(doc(db, `shops/${STRANGER}`), { name: 'x', ownerUid: STRANGER }));
});

test('nobody can create a shop with someone else as owner', async () => {
  await assertFails(setDoc(doc(strangerDb(), `shops/${STRANGER}`), { name: 'x', ownerUid: OWNER }));
  await assertFails(setDoc(doc(strangerDb(), `shops/new-shop`), { name: 'x', ownerUid: STRANGER }));
});

test('another signed-in user cannot read or write the shop', async () => {
  const db = strangerDb();
  await assertFails(getDoc(doc(db, `shops/${OWNER}`)));
  await assertFails(getDocs(collection(db, `shops/${OWNER}/customers`)));
  await assertFails(getDoc(doc(db, `shops/${OWNER}/customers/c1`)));
  await assertFails(setDoc(doc(db, `shops/${OWNER}/customers/c9`), { name: 'x' }));
  await assertFails(updateDoc(doc(db, `shops/${OWNER}`), { ownerUid: STRANGER }));
});

test('signed-out visitors cannot touch shops', async () => {
  const db = anonDb();
  await assertFails(getDoc(doc(db, `shops/${OWNER}`)));
  await assertFails(getDocs(collection(db, `shops/${OWNER}/transactions`)));
  await assertFails(setDoc(doc(db, `shops/${OWNER}/items/i9`), { name: 'x' }));
});

test('the owner cannot hand the shop to another uid', async () => {
  await assertFails(updateDoc(doc(ownerDb(), `shops/${OWNER}`), { ownerUid: STRANGER }));
});

// --- publicLedgers ------------------------------------------------------------

test('anyone with the token can GET the ledger', async () => {
  await assertSucceeds(getDoc(doc(anonDb(), `publicLedgers/${TOKEN}`)));
  await assertSucceeds(getDoc(doc(strangerDb(), `publicLedgers/${TOKEN}`)));
});

test('nobody can LIST the ledgers (not even the owner)', async () => {
  await assertFails(getDocs(collection(anonDb(), 'publicLedgers')));
  await assertFails(getDocs(collection(strangerDb(), 'publicLedgers')));
  await assertFails(getDocs(collection(ownerDb(), 'publicLedgers')));
});

test('visitors and strangers cannot write a ledger', async () => {
  await assertFails(updateDoc(doc(anonDb(), `publicLedgers/${TOKEN}`), { balance: 0 }));
  await assertFails(updateDoc(doc(strangerDb(), `publicLedgers/${TOKEN}`), { balance: 0 }));
  await assertFails(deleteDoc(doc(strangerDb(), `publicLedgers/${TOKEN}`)));
  await assertFails(setDoc(doc(strangerDb(), `publicLedgers/${'b'.repeat(40)}`), { ownerUid: OWNER }));
});

test('the owner can create and update ledgers', async () => {
  const db = ownerDb();
  await assertSucceeds(setDoc(doc(db, `publicLedgers/${'c'.repeat(40)}`), { ownerUid: OWNER, balance: 0 }));
  await assertSucceeds(setDoc(doc(db, `publicLedgers/${TOKEN}`), { balance: increment(10) }, { merge: true }));
});

test('the owner cannot give a ledger away or use a short token', async () => {
  const db = ownerDb();
  await assertFails(updateDoc(doc(db, `publicLedgers/${TOKEN}`), { ownerUid: STRANGER }));
  await assertFails(setDoc(doc(db, 'publicLedgers/short'), { ownerUid: OWNER }));
});

test('the app\'s atomic batch (transaction + customer + ledger) is allowed', async () => {
  const db = ownerDb();
  const batch = writeBatch(db);
  batch.set(doc(db, `shops/${OWNER}/transactions/t2`), { customerId: 'c1', type: 'debt', amount: 20, deleted: false });
  batch.update(doc(db, `shops/${OWNER}/customers/c1`), { balance: increment(20), totalPurchases: increment(20) });
  batch.set(doc(db, `publicLedgers/${TOKEN}`), {
    balance: increment(20), totalPurchases: increment(20),
    transactions: { t2: { type: 'debt', amount: 20 } },
  }, { merge: true });
  await assertSucceeds(batch.commit());
});

test('other top-level collections are closed', async () => {
  await assertFails(getDoc(doc(ownerDb(), 'other/x')));
  await assertFails(setDoc(doc(ownerDb(), 'other/x'), { a: 1 }));
});
