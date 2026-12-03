import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  describeLines,
  formatDateTime,
  formatMoney,
  formatQuantity,
  ledgerUrl,
  toLedger,
  tokenFromPath,
} from '../customer_web/ledger.js';

const TOKEN = 'a'.repeat(20) + 'B'.repeat(20);

test('token from path', () => {
  assert.equal(tokenFromPath('/c/' + TOKEN), TOKEN);
  assert.equal(tokenFromPath('/c/' + TOKEN + '/'), TOKEN);
  assert.equal(tokenFromPath('/c/short'), null);
  assert.equal(tokenFromPath('/c/' + TOKEN + '/x'), null);
  assert.equal(tokenFromPath('/c/' + TOKEN.slice(1) + '-'), null);
  assert.equal(tokenFromPath('/'), null);
});

test('ledger url', () => {
  assert.equal(
    ledgerUrl(TOKEN),
    'https://firestore.googleapis.com/v1/projects/hisabi-alsalam/databases/(default)/documents/publicLedgers/' + TOKEN,
  );
});

test('money', () => {
  assert.equal(formatMoney(50), '50 ₪');
  assert.equal(formatMoney(1250.5), '1,250.5 ₪');
  assert.equal(formatMoney(0.1 + 0.2), '0.3 ₪');
  assert.equal(formatMoney(12.25), '12.25 ₪');
  assert.equal(formatMoney(-20), '-20 ₪');
});

test('quantities and lines', () => {
  assert.equal(formatQuantity(0.5), '½');
  assert.equal(formatQuantity(1.5), '1½');
  assert.equal(formatQuantity(2), '2');
  assert.equal(
    describeLines([
      { itemName: 'بندورة', quantity: 1, unit: 'كيلو' },
      { itemName: 'خيار', quantity: 0.5, unit: 'كيلو' },
    ]),
    '1 كيلو بندورة، ½ كيلو خيار',
  );
});

test('date', () => {
  assert.equal(formatDateTime(new Date(2026, 11, 3, 16, 5)), '3/12/2026 · 4:05 م');
  assert.equal(formatDateTime(new Date(2026, 0, 1, 0, 30)), '1/1/2026 · 12:30 ص');
});

test('decodes a Firestore REST document, newest first', () => {
  const doc = {
    fields: {
      ownerUid: { stringValue: 'secret-owner' },
      shopName: { stringValue: 'محلات السلام' },
      customerName: { stringValue: 'أحمد' },
      balance: { doubleValue: 30 },
      totalPurchases: { integerValue: '50' },
      totalPaid: { integerValue: '20' },
      updatedAt: { timestampValue: '2026-12-03T10:00:00Z' },
      transactions: {
        mapValue: {
          fields: {
            t1: {
              mapValue: {
                fields: {
                  type: { stringValue: 'debt' },
                  amount: { integerValue: '50' },
                  note: { stringValue: '' },
                  createdAt: { timestampValue: '2026-12-01T10:00:00Z' },
                  lines: {
                    arrayValue: {
                      values: [
                        {
                          mapValue: {
                            fields: {
                              itemName: { stringValue: 'كفتة' },
                              quantity: { doubleValue: 1 },
                              unit: { stringValue: 'وقية' },
                              price: { doubleValue: 12 },
                            },
                          },
                        },
                      ],
                    },
                  },
                },
              },
            },
            t2: {
              mapValue: {
                fields: {
                  type: { stringValue: 'payment' },
                  amount: { doubleValue: 20 },
                  note: { stringValue: 'تسوية' },
                  createdAt: { timestampValue: '2026-12-02T10:00:00Z' },
                  lines: { arrayValue: {} },
                },
              },
            },
          },
        },
      },
    },
  };
  const l = toLedger(doc);
  assert.equal(l.customerName, 'أحمد');
  assert.equal(l.balance, 30);
  assert.equal(l.totalPurchases, 50);
  assert.equal(l.totalPaid, 20);
  assert.deepEqual(l.transactions.map((t) => t.id), ['t2', 't1']);
  assert.equal(l.transactions[1].lines[0].itemName, 'كفتة');
  assert.equal(l.transactions[0].type, 'payment');
  assert.equal('ownerUid' in l, false);
});

test('empty ledger', () => {
  const l = toLedger({ fields: {} });
  assert.equal(l.balance, 0);
  assert.deepEqual(l.transactions, []);
});
