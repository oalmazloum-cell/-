// Pure helpers for the customer page: no DOM, no network (unit-tested).

export const PROJECT_ID = 'hisabi-alsalam';

/** The token from a path like "/c/<token>", or null when invalid. */
export function tokenFromPath(path) {
  const m = /^\/c\/([A-Za-z0-9]{32,128})\/?$/.exec(path || '');
  return m ? m[1] : null;
}

/** Firestore REST URL of a customer's public ledger. */
export function ledgerUrl(token) {
  return (
    'https://firestore.googleapis.com/v1/projects/' +
    PROJECT_ID +
    '/databases/(default)/documents/publicLedgers/' +
    encodeURIComponent(token)
  );
}

/** Converts one Firestore REST value to plain JS. */
export function decodeValue(v) {
  if (v == null) return null;
  if ('stringValue' in v) return v.stringValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return Number(v.doubleValue);
  if ('booleanValue' in v) return v.booleanValue;
  if ('timestampValue' in v) return new Date(v.timestampValue);
  if ('nullValue' in v) return null;
  if ('mapValue' in v) return decodeFields(v.mapValue.fields || {});
  if ('arrayValue' in v) return (v.arrayValue.values || []).map(decodeValue);
  return null;
}

export function decodeFields(fields) {
  const out = {};
  for (const [k, v] of Object.entries(fields || {})) out[k] = decodeValue(v);
  return out;
}

const num = (x) => (typeof x === 'number' && isFinite(x) ? x : 0);

/** The ledger as shown: totals and transactions, newest first. */
export function toLedger(doc) {
  const d = decodeFields(doc.fields || {});
  const txMap = d.transactions && typeof d.transactions === 'object'
    ? d.transactions
    : {};
  const transactions = Object.entries(txMap)
    .map(([id, t]) => ({
      id,
      type: t.type === 'payment' ? 'payment' : 'debt',
      amount: num(t.amount),
      note: typeof t.note === 'string' ? t.note : '',
      lines: Array.isArray(t.lines)
        ? t.lines.map((l) => ({
            itemName: String(l.itemName || ''),
            quantity: num(l.quantity),
            unit: String(l.unit || ''),
          }))
        : [],
      createdAt: t.createdAt instanceof Date ? t.createdAt : null,
    }))
    .sort((a, b) => (b.createdAt?.getTime() || 0) - (a.createdAt?.getTime() || 0));
  return {
    shopName: String(d.shopName || ''),
    customerName: String(d.customerName || ''),
    balance: num(d.balance),
    totalPurchases: num(d.totalPurchases),
    totalPaid: num(d.totalPaid),
    updatedAt: d.updatedAt instanceof Date ? d.updatedAt : null,
    transactions,
  };
}

/** "1,250 ₪", "12.5 ₪" (same as the app). */
export function formatMoney(value) {
  const v = Math.round(num(value) * 100) / 100;
  const neg = v < 0;
  const abs = Math.abs(v);
  const whole = Math.trunc(abs);
  const cents = Math.round((abs - whole) * 100);
  let s = String(whole).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  if (cents) s += '.' + String(cents).padStart(2, '0').replace(/0$/, '');
  return (neg ? '-' : '') + s + ' ₪';
}

/** "¼", "½", "1½", "2", "0.3". */
export function formatQuantity(q) {
  const whole = Math.trunc(q);
  const frac = Math.round((q - whole) * 100);
  const glyphs = { 25: '¼', 50: '½', 75: '¾' };
  if (frac === 0) return String(whole);
  const g = glyphs[frac];
  if (g) return whole === 0 ? g : whole + g;
  return String(Math.round(q * 100) / 100);
}

/** "1 كيلو بندورة، ½ كيلو خيار". */
export function describeLines(lines) {
  return lines
    .map((l) => `${formatQuantity(l.quantity)} ${l.unit} ${l.itemName}`.trim())
    .join('، ');
}

const pad = (n) => String(n).padStart(2, '0');

/** "3/12/2026 · 4:05 م". */
export function formatDateTime(date) {
  if (!(date instanceof Date)) return '';
  const h = date.getHours();
  const h12 = h % 12 === 0 ? 12 : h % 12;
  const period = h < 12 ? 'ص' : 'م';
  return `${date.getDate()}/${date.getMonth() + 1}/${date.getFullYear()} · ${h12}:${pad(date.getMinutes())} ${period}`;
}
