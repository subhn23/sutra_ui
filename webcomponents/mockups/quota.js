import { toast } from '../src/index.js';

// ---------- Sample data (made up) ----------
const TODAY = new Date(2026, 11, 24);
const day = (offset) => new Date(TODAY.getFullYear(), TODAY.getMonth(), TODAY.getDate() - offset);
const iso = (d) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const gb = (mb) => (mb >= 1024 ? `${(mb / 1024).toFixed(1)} GB` : `${Math.round(mb)} MB`);

/** A repeatable pseudo-random sequence, so that the page looks the same each time. */
function random(seed) {
  return () => ((seed = (seed * 48271) % 2147483647) / 2147483647);
}

function makeUser(id, name, email, seed, devices, quota) {
  const next = random(seed);
  const sessions = [];
  for (let ago = 0; ago < 365; ago++) {
    devices.forEach((device, i) => {
      if (next() > device.often) return;
      const minutes = Math.round(10 + next() * 180);
      sessions.push({ date: iso(day(ago)), device: i, minutes, mb: Math.round(minutes * device.rate * (0.4 + next())) });
    });
  }
  return { id, name, email, devices, sessions, quota };
}
const device = (name, kind, mac, ip, seen, often, rate) => ({ name, kind, mac, ip, seen, often, rate, blocked: false });

const users = [
  makeUser('u1', 'Asha Rao', 'asha@example.com', 7, [
    device('Asha’s phone', 'Phone', '3C:22:FB:10:4A:91', '10.0.4.21', 'Now', 0.9, 2.2),
    device('Work laptop', 'Laptop', 'A4:83:E7:52:0C:1D', '10.0.4.35', '2 hours ago', 0.6, 4),
    device('Living room TV', 'TV', '70:2A:D5:9B:66:02', '10.0.4.58', 'Yesterday', 0.3, 9),
    device('Unknown device', 'Unknown', 'DA:41:6F:03:BE:77', '10.0.4.90', 'Now', 0.12, 6),
  ], { period: 'month', amount: 18 }),
  makeUser('u2', 'Ravi Kumar', 'ravi@example.com', 41, [
    device('Ravi’s phone', 'Phone', '58:CB:52:77:31:AF', '10.0.4.22', 'Now', 0.8, 1.6),
    device('Tablet', 'Tablet', '8C:85:90:1E:D4:60', '10.0.4.41', '3 days ago', 0.25, 3),
  ], { period: 'week', amount: 20 }),
  makeUser('u3', 'Meena Das', 'meena@example.com', 97, [
    device('Laptop', 'Laptop', 'F0:18:98:2C:7A:13', '10.0.4.77', '10 minutes ago', 0.7, 3),
  ], { period: 'unlimited', amount: 0 }),
];

users[0].devices[3].isNew = true;

// ---------- Quota periods ----------
const PERIODS = [['day', 'Per day'], ['week', 'Per week'], ['month', 'Per month'], ['year', 'Per year'], ['custom', 'Selected period'], ['unlimited', 'Unlimited']];

/** The first and last day that count against a quota. */
function windowOf(quota) {
  const monday = day((TODAY.getDay() + 6) % 7);
  switch (quota.period) {
    case 'day': return { from: iso(TODAY), to: iso(TODAY), label: 'today' };
    case 'week': return { from: iso(monday), to: iso(TODAY), label: 'this week' };
    case 'year': return { from: `${TODAY.getFullYear()}-01-01`, to: iso(TODAY), label: 'this year' };
    case 'custom': return { from: quota.from, to: quota.to, label: `${quota.from} to ${quota.to}` };
    default: return { from: iso(new Date(TODAY.getFullYear(), TODAY.getMonth(), 1)), to: iso(TODAY), label: 'this month' };
  }
}
const between = (sessions, from, to) => sessions.filter((s) => s.date >= from && s.date <= to);
const total = (sessions) => sessions.reduce((sum, s) => sum + s.mb, 0);

const parse = (s) => new Date(`${s}T00:00`);
/** Whole days from one date to another, unaffected by clock changes. */
const daysBetween = (a, b) => Math.round((Date.UTC(b.getFullYear(), b.getMonth(), b.getDate()) - Date.UTC(a.getFullYear(), a.getMonth(), a.getDate())) / 864e5);
const niceDate = (d) => d.toLocaleDateString('en-GB', { day: 'numeric', month: 'long' });

/** The last day of the period that is running now. */
function endOf(quota) {
  switch (quota.period) {
    case 'week': return day(((TODAY.getDay() + 6) % 7) - 6);
    case 'month': return new Date(TODAY.getFullYear(), TODAY.getMonth() + 1, 0);
    case 'year': return new Date(TODAY.getFullYear(), 11, 31);
    case 'custom': return parse(quota.to);
    default: return TODAY;
  }
}

/**
 * Projects the average daily use so far to the end of the period. Returns null
 * where that says nothing: no limit, a daily limit, a period that is not
 * running, or an allowance already used up.
 */
function forecast(user) {
  const { w, used, limit } = usageSummary(user);
  if (limit === null || user.quota.period === 'day' || used >= limit) return null;
  const from = parse(w.from);
  const end = endOf(user.quota);
  if (TODAY < from || TODAY > end) return null;
  const rate = used / (daysBetween(from, TODAY) + 1);
  if (!rate) return null;
  const left = daysBetween(TODAY, end);
  const days = Math.ceil((limit - used) / rate);
  return days <= left
    ? { runsOut: day(-days), early: left - days, rate }
    : { expected: used + rate * left, end, rate };
}

// ---------- Rendering ----------
const app = document.querySelector('#app');
const header = document.querySelector('#header');
let role = 'user';
let range = '30';

/** Builds an element. Text is set as text, never parsed as markup. */
function el(tag, attrs = {}, ...children) {
  const node = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) v != null && node.setAttribute(k, v);
  node.append(...children.filter((c) => c != null));
  return node;
}
const card = (title, ...children) => el('su-card', {}, el('h2', {}, title), ...children);
const tile = (label, value) => el('div', { class: 'tile' }, el('span', {}, label), el('strong', {}, value));

function usageSummary(user) {
  const w = windowOf(user.quota);
  const used = total(between(user.sessions, w.from, w.to));
  // Approved extra data counts only in the period it was granted for.
  const extra = user.extra?.period === `${w.from}/${w.to}` ? user.extra.gb : 0;
  const limit = user.quota.period === 'unlimited' ? null : (user.quota.amount + extra) * 1024;
  return { w, used, limit };
}

function quotaCard(user) {
  const { w, used, limit } = usageSummary(user);
  const name = PERIODS.find(([k]) => k === user.quota.period)[1];
  const tiles = el('div', { class: 'tiles' },
    tile(`Used ${w.label}`, gb(used)),
    tile('Allowance', limit === null ? 'Unlimited' : `${gb(limit)} · ${name.toLowerCase()}`),
    tile(limit !== null && used > limit ? 'Over by' : 'Remaining', limit === null ? '—' : gb(Math.abs(limit - used))));
  const parts = [tiles];
  if (limit !== null) {
    const share = used / limit;
    parts.push(el('su-progress', { label: `${Math.round(share * 100)}% of allowance used`, value: Math.min(share, 1) }));
    if (share >= 0.8) {
      parts.push(el('su-notification', { status: share >= 1 ? 'error' : 'warning', heading: share >= 1 ? 'Allowance used up' : 'Close to the allowance' }));
    }
  }
  const f = forecast(user);
  if (f) {
    const early = f.early === 0 ? 'on the last day' : `${f.early} ${f.early === 1 ? 'day' : 'days'} early`;
    parts.push(el('su-notification', f.runsOut
      ? { status: 'warning', heading: `At this rate the data runs out on ${niceDate(f.runsOut)}, ${early}` }
      : { status: 'info', heading: `On track: about ${gb(f.expected)} of ${gb(limit)} by ${niceDate(f.end)}` },
    `Based on an average of ${gb(f.rate)} a day.`));
  }
  if (limit !== null) parts.push(requestArea(user));
  if (role === 'admin') parts.push(el('h2', { style: 'margin-top:16px' }, 'Change allowance'), quotaForm(user));
  return card('Quota', ...parts);
}

function quotaForm(user) {
  const draft = { ...user.quota };
  const period = el('su-select', { label: 'Period', options: JSON.stringify(PERIODS), value: draft.period });
  const amount = el('su-text-field', { label: 'Allowance (GB)', type: 'number', value: draft.amount || '' });
  const dates = el('su-date-range-picker', { label: 'Counts from and to', value: draft.from ? `${draft.from}/${draft.to}` : null });
  const show = () => {
    amount.hidden = draft.period === 'unlimited';
    dates.hidden = draft.period !== 'custom';
  };
  period.addEventListener('su-change', (e) => { draft.period = e.detail.value; show(); });
  amount.addEventListener('su-change', (e) => (draft.amount = Number(e.detail.value)));
  dates.addEventListener('su-change', (e) => ([draft.from, draft.to] = e.detail.value.split('/')));
  const save = el('su-button', {}, 'Save allowance');
  save.addEventListener('click', () => {
    if (draft.period !== 'unlimited' && !(draft.amount > 0)) return toast('Enter an allowance above 0 GB', { status: 'error' });
    if (draft.period === 'custom' && !draft.from) return toast('Choose the first and last day', { status: 'error' });
    user.quota = draft;
    user.extra = null;
    render();
    toast(`Allowance saved for ${user.name}`, { status: 'success' });
  });
  show();
  return el('div', {}, el('div', { class: 'row' }, period, amount, save), dates);
}

function devicesCard(user) {
  const { w, used } = usageSummary(user);
  const current = between(user.sessions, w.from, w.to);
  const list = el('ul', { class: 'devices' });
  user.devices.forEach((d, i) => {
    const mine = total(current.filter((s) => s.device === i));
    const button = el('su-button', { kind: d.blocked ? 'secondary' : 'tertiary', 'data-device': i }, d.blocked ? 'Unblock' : 'Block');
    button.setAttribute('label', `${d.blocked ? 'Unblock' : 'Block'} ${d.name}`);
    button.addEventListener('click', () => (d.blocked ? setBlocked(user, d, false) : askToBlock(user, d)));
    list.append(el('li', {},
      el('div', {},
        el('strong', {}, `${d.name} `),
        d.isNew ? el('su-tag', { status: 'warning' }, 'New') : null,
        el('su-tag', { status: d.blocked ? 'error' : d.seen === 'Now' ? 'success' : null }, d.blocked ? 'Blocked' : d.seen === 'Now' ? 'Online' : 'Offline'),
        el('div', { class: 'meta' }, `${d.kind} · ${d.mac} · ${d.ip}`),
        el('div', { class: 'meta' }, `Last seen: ${d.blocked ? 'blocked just now' : d.seen} · ${gb(mine)} ${w.label}`)),
      el('div', { class: 'row' }, renameButton(d), button),
      el('su-progress', { label: `${used ? Math.round((mine / used) * 100) : 0}% of usage`, value: used ? mine / used : 0 })));
  });
  return card('Devices using this quota', list);
}

function historyCard(user) {
  const months = range === '365';
  const from = iso(day(Number(range) - 1));
  const sessions = between(user.sessions, from, iso(TODAY));
  // One bar per day, or per month for a year.
  const keys = months
    ? Array.from({ length: 12 }, (_, i) => iso(new Date(TODAY.getFullYear(), TODAY.getMonth() - 11 + i, 1)).slice(0, 7))
    : Array.from({ length: Number(range) }, (_, i) => iso(day(Number(range) - 1 - i)));
  const sums = keys.map((k) => total(sessions.filter((s) => s.date.startsWith(k))));
  const max = Math.max(...sums, 1);
  const chart = el('div', { class: 'chart', role: 'img', 'aria-label': `Data used per ${months ? 'month' : 'day'}. Highest ${gb(max)}. Every session is listed below.` });
  keys.forEach((k, i) => chart.append(el('div', { style: `height:${(sums[i] / max) * 100}%`, title: `${k}: ${gb(sums[i])}` })));
  const picker = el('su-segmented', { label: 'History range', value: range, options: '[["7","7 days"],["30","30 days"],["365","12 months"]]' });
  picker.addEventListener('su-change', (e) => { range = e.detail.value; render(); });

  const rows = sessions.map((s) => ({ date: s.date, device: user.devices[s.device].name, minutes: s.minutes, mb: s.mb }));
  const grid = el('su-data-grid', {
    label: 'Usage sessions', filterable: '', 'page-size': '8',
    columns: JSON.stringify([
      { key: 'date', title: 'Date', sortable: true, pinned: true },
      { key: 'device', title: 'Device', sortable: true },
      { key: 'minutes', title: 'Minutes', sortable: true, type: 'number' },
      { key: 'mb', title: 'Data used', sortable: true, type: 'number' },
    ]),
    rows: JSON.stringify(rows),
  });
  grid.renderers = { mb: (v) => document.createTextNode(gb(v)) };
  return card('Past usage', picker,
    el('div', { class: 'axis' }, el('span', {}, `Total ${gb(total(sessions))}`), el('span', {}, `Highest ${gb(max)}`)),
    chart,
    el('div', { class: 'axis' }, el('span', {}, keys[0]), el('span', {}, keys.at(-1))),
    el('h2', { style: 'margin-top:16px' }, 'Every session'), grid);
}

// ---------- Blocking ----------
const dialog = document.querySelector('#confirm');
let pending = null;
function askToBlock(user, d) {
  pending = [user, d];
  document.querySelector('#confirm-text').textContent = `${d.name} (${d.mac}) will lose Wi-Fi access until it is unblocked.`;
  dialog.show();
}
function setBlocked(user, d, blocked) {
  d.blocked = blocked;
  if (blocked) d.isNew = false;
  render();
  toast(`${d.name} ${blocked ? 'blocked' : 'unblocked'}`, { status: blocked ? 'warning' : 'success' });
}
document.querySelector('#confirm-no').addEventListener('click', () => dialog.close());
document.querySelector('#confirm-yes').addEventListener('click', () => { dialog.close(); setBlocked(...pending, true); });

// ---------- New devices ----------
function newDeviceAlerts(user) {
  return user.devices.filter((d) => d.isNew).map((d) => {
    const allow = el('su-button', { kind: 'secondary', label: `Allow ${d.name}` }, 'Allow');
    const block = el('su-button', { label: `Block new device ${d.name}` }, 'Block');
    allow.addEventListener('click', () => {
      d.isNew = false;
      render();
      toast(`${d.name} allowed`, { status: 'success' });
    });
    block.addEventListener('click', () => askToBlock(user, d));
    return el('su-notification', { status: 'warning', heading: `A new device joined: ${d.name}` },
      el('div', {}, `${d.mac} · ${d.ip}. Block it if you don’t recognise it.`),
      el('div', { class: 'row' }, allow, block));
  });
}

// ---------- Renaming ----------
const renameDialog = document.querySelector('#rename');
const nameField = document.querySelector('#rename-name');
let renaming = null;
function renameButton(d) {
  const button = el('su-button', { kind: 'ghost', label: `Rename ${d.name}` }, 'Rename');
  button.addEventListener('click', () => {
    renaming = d;
    nameField.removeAttribute('error');
    nameField.value = d.name;
    renameDialog.show();
  });
  return button;
}
function saveName() {
  const name = nameField.value.trim();
  if (!name || name.length > 40) return nameField.setAttribute('error', 'Enter a name of 1 to 40 characters');
  renaming.name = name;
  // Naming a device is a sign that it is recognised.
  renaming.isNew = false;
  renameDialog.close();
  render();
  toast(`Renamed to ${name}`, { status: 'success' });
}
document.querySelector('#rename-save').addEventListener('click', saveName);
document.querySelector('#rename-cancel').addEventListener('click', () => renameDialog.close());
nameField.addEventListener('keydown', (e) => e.key === 'Enter' && saveName());

// ---------- Requests for more data ----------
const requestDialog = document.querySelector('#request');
const requestAmount = document.querySelector('#request-amount');
const requestReason = document.querySelector('#request-reason');
let requester = null;
function answer(user, approve) {
  const { w } = usageSummary(user);
  const period = `${w.from}/${w.to}`;
  if (approve) {
    const before = user.extra?.period === period ? user.extra.gb : 0;
    user.extra = { period, gb: before + user.request.gb };
  }
  user.answer = `${approve ? 'Approved' : 'Declined'}: your request for ${user.request.gb} GB`;
  user.approved = approve;
  user.request = null;
  render();
  toast(`Request ${approve ? 'approved' : 'declined'}`, { status: approve ? 'success' : 'info' });
}
function requestArea(user) {
  const box = el('div', { class: 'request' });
  if (user.request) {
    const { gb: amount, reason } = user.request;
    const buttons = el('div', { class: 'row' });
    if (role === 'admin') {
      const approve = el('su-button', {}, 'Approve');
      const decline = el('su-button', { kind: 'secondary' }, 'Decline');
      approve.addEventListener('click', () => answer(user, true));
      decline.addEventListener('click', () => answer(user, false));
      buttons.append(decline, approve);
    } else {
      const cancel = el('su-button', { kind: 'ghost' }, 'Cancel request');
      cancel.addEventListener('click', () => { user.request = null; render(); });
      buttons.append(cancel);
    }
    box.append(el('su-notification', { status: 'info', heading: `${amount} GB more requested, waiting for the admin` },
      reason ? el('div', {}, `Reason: ${reason}`) : null, buttons));
    return box;
  }
  if (user.answer && role === 'user') box.append(el('su-notification', { status: user.approved ? 'success' : 'warning', heading: user.answer }));
  if (role === 'user') {
    const ask = el('su-button', { kind: 'tertiary' }, 'Request more data');
    ask.addEventListener('click', () => {
      requester = user;
      requestAmount.removeAttribute('error');
      requestAmount.value = '5';
      requestReason.value = '';
      requestDialog.show();
    });
    box.append(ask);
  }
  return box;
}
document.querySelector('#request-send').addEventListener('click', () => {
  const amount = Number(requestAmount.value);
  if (!(amount > 0 && amount <= 1000)) return requestAmount.setAttribute('error', 'Enter between 1 and 1000 GB');
  requester.request = { gb: amount, reason: requestReason.value.trim() };
  requester.answer = null;
  requestDialog.close();
  render();
  toast('Request sent', { status: 'success' });
});
document.querySelector('#request-cancel').addEventListener('click', () => requestDialog.close());

// ---------- Pages ----------
function userPage(user) {
  header.setAttribute('heading', user.name);
  header.setAttribute('subtitle', `${user.email} · Wi-Fi usage and devices`);
  const back = role === 'admin' ? el('su-link', { href: '#' }, '‹ All users') : null;
  return [back, ...newDeviceAlerts(user), quotaCard(user), devicesCard(user), historyCard(user)];
}
function dashboard() {
  header.setAttribute('heading', 'Dashboard');
  header.setAttribute('subtitle', 'Choose a user to see their usage and devices');
  const list = el('ul', { class: 'users' });
  for (const user of users) {
    const { w, used, limit } = usageSummary(user);
    const item = el('su-list-item', {
      clickable: '', heading: user.name,
      detail: `${gb(used)} ${w.label} · ${limit === null ? 'Unlimited' : `of ${gb(limit)}`} · ${user.devices.length} devices${user.request ? ` · asks for ${user.request.gb} GB` : ''}`,
    });
    item.addEventListener('click', () => (location.hash = user.id));
    list.append(el('li', {}, item));
  }
  return [card('Users', list)];
}
function render() {
  // The user sees their own page; the admin starts at the dashboard.
  const chosen = users.find((u) => u.id === location.hash.slice(1));
  const page = role === 'user' ? userPage(users[0]) : chosen ? userPage(chosen) : dashboard();
  app.replaceChildren(...page.filter(Boolean));
}
document.querySelector('#role').addEventListener('su-change', (e) => { role = e.detail.value; history.replaceState(null, '', '#'); render(); });
addEventListener('hashchange', render);
render();
