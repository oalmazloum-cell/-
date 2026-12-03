import {
  describeLines,
  formatDateTime,
  formatMoney,
  ledgerUrl,
  toLedger,
  tokenFromPath,
} from './ledger.js';

const $ = (id) => document.getElementById(id);

function show(state) {
  for (const id of ['loading', 'message', 'ledger']) {
    $(id).hidden = id !== state;
  }
}

function showMessage(title, text, retry) {
  $('message-title').textContent = title;
  $('message-text').textContent = text;
  $('retry').hidden = !retry;
  show('message');
}

const ICONS = {
  debt:
    '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.5"/><circle cx="18" cy="20" r="1.5"/></svg>',
  payment:
    '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="2" y="6" width="20" height="13" rx="3"/><path d="M2 10h20"/><path d="M16 15h2"/></svg>',
};

function renderTransaction(tx) {
  const li = document.createElement('li');
  li.className = 'tx ' + tx.type;
  const icon = document.createElement('div');
  icon.className = 'tx-icon';
  icon.innerHTML = ICONS[tx.type];
  const body = document.createElement('div');
  body.className = 'tx-body';
  const title = document.createElement('div');
  title.className = 'tx-title';
  title.textContent = tx.type === 'payment' ? 'دفعة' : 'مشتريات (دين)';
  body.append(title);
  const details = describeLines(tx.lines) || tx.note;
  if (details) {
    const d = document.createElement('div');
    d.className = 'tx-details';
    d.textContent = details;
    body.append(d);
  }
  const date = document.createElement('div');
  date.className = 'tx-date';
  date.textContent = formatDateTime(tx.createdAt);
  body.append(date);
  const amount = document.createElement('div');
  amount.className = 'tx-amount';
  amount.dir = 'ltr';
  amount.textContent = (tx.type === 'payment' ? '− ' : '+ ') + formatMoney(tx.amount);
  li.append(icon, body, amount);
  return li;
}

function render(ledger) {
  document.title = `${ledger.shopName} · حساب ${ledger.customerName}`;
  $('shop-name').textContent = ledger.shopName;
  $('customer-name').textContent = ledger.customerName;
  $('balance-label').textContent = ledger.balance < 0 ? 'رصيد لك عند المحل' : 'المتبقي عليك';
  $('balance').textContent = formatMoney(Math.abs(ledger.balance));
  $('total-purchases').textContent = formatMoney(ledger.totalPurchases);
  $('total-paid').textContent = formatMoney(ledger.totalPaid);
  $('updated-at').textContent = ledger.updatedAt
    ? 'آخر تحديث: ' + formatDateTime(ledger.updatedAt)
    : '';
  const list = $('transactions');
  list.replaceChildren(...ledger.transactions.map(renderTransaction));
  $('empty').hidden = ledger.transactions.length > 0;
  show('ledger');
}

async function load() {
  const token = tokenFromPath(location.pathname);
  if (!token) {
    showMessage(
      'افتح رابط حسابك',
      'هذه الصفحة تعرض حسابك فقط من خلال الرابط الذي أرسله لك المحل.',
      false,
    );
    return;
  }
  show('loading');
  try {
    const res = await fetch(ledgerUrl(token), { cache: 'no-store' });
    if (res.status === 404 || res.status === 403) {
      showMessage(
        'الرابط غير صالح',
        'هذا الرابط غير صحيح أو تم تغييره. اطلب الرابط الجديد من المحل.',
        false,
      );
      return;
    }
    if (!res.ok) throw new Error('HTTP ' + res.status);
    render(toLedger(await res.json()));
  } catch (_) {
    showMessage('تعذّر التحميل', 'تحقق من اتصال الإنترنت ثم حاول مرة أخرى.', true);
  }
}

$('retry').addEventListener('click', load);
$('refresh').addEventListener('click', load);
load();
