import { SuElement, SuControl, define, esc, json } from './base.js';
import { Dialog } from './overlays.js';

/** Why there is nothing to show, and what to do next. */
class EmptyState extends SuElement {
  static styles = `.box { display: grid; justify-items: center; gap: 8px; padding: 32px; text-align: center; }
    .icon { font-size: 3rem; line-height: 1; color: var(--su-text-subtle); } .error .icon { color: var(--su-negative); } .success .icon { color: var(--su-positive); }
    h2 { font-size: 1.25rem; margin: 8px 0 0; } p { margin: 0; color: var(--su-text-subtle); }`;
  render() {
    const kind = this.getAttribute('kind') ?? 'no-data';
    const icon = { 'no-results': '⌕', error: '✗', success: '✓' }[kind] ?? '▭';
    const message = this.getAttribute('message');
    return `<div class="box ${esc(kind)}" ${kind === 'error' ? 'role="alert"' : ''}><div class="icon" aria-hidden="true">${icon}</div>
      <h2>${esc(this.getAttribute('heading'))}</h2>${message ? `<p>${esc(message)}</p>` : ''}<div class="inline"><slot></slot></div></div>`;
  }
}
define('su-empty-state', EmptyState, ['kind', 'heading', 'message']);

const empty = () => ({ sortBy: '', descending: false, groupBy: '', filters: {} });

/** Filters, sorts and groups rows by the settings. Returns a Map of groups. */
export function applyView(rows, settings) {
  const { sortBy, descending, groupBy, filters = {} } = settings;
  const kept = rows.filter((r) => Object.entries(filters).every(([k, v]) => !v.length || v.includes(String(r[k]))));
  if (sortBy) {
    kept.sort((a, b) => {
      const x = a[sortBy], y = b[sortBy];
      const n = typeof x === 'number' && typeof y === 'number' ? x - y : String(x ?? '').localeCompare(String(y ?? ''));
      return descending ? -n : n;
    });
  }
  const groups = new Map();
  for (const r of kept) {
    const name = groupBy ? String(r[groupBy]) : '';
    if (!groups.has(name)) groups.set(name, []);
    groups.get(name).push(r);
  }
  return groups;
}

/**
 * The sort, group and filter dialog. Call show(); su-apply carries the new
 * settings. sorts and groups are [["key","Label"]].
 */
class ViewSettings extends Dialog {
  static styles = `${Dialog.styles} dialog { max-height: 85vh; } fieldset { border: 0; margin: 0 0 12px; padding: 0; } legend { font-size: 1.25rem; font-weight: 600; }
    label { cursor: pointer; } .foot button { border-color: var(--su-border-strong); } .foot .apply { background: var(--su-accent); border-color: var(--su-accent); color: var(--su-on-accent); }`;
  get value() {
    return (this._value ??= empty());
  }
  set value(v) {
    this._value = { ...empty(), ...v };
  }
  render() {
    const d = this._draft ?? this.value;
    const radios = (name, legend, none, options, chosen) => options.length ? `<fieldset><legend>${legend}</legend>${[['', none], ...options].map(([k, l]) =>
      `<label class="row"><input type="radio" name="${name}" data-key="${name}${esc(k)}" value="${esc(k)}" ${k === chosen ? 'checked' : ''}><span>${esc(l)}</span></label>`).join('')}` : '';
    const sorts = json(this, 'sorts', []);
    return `<dialog aria-label="View settings"><div class="head"><h2>View settings</h2></div>
      ${radios('sortBy', 'Sort by', 'Original order', sorts, d.sortBy)}
      ${sorts.length ? `<label class="row"><input type="checkbox" data-key="desc" data-desc ${d.descending ? 'checked' : ''} ${d.sortBy ? '' : 'disabled'}><span>Descending</span></label></fieldset>` : ''}
      ${radios('groupBy', 'Group by', 'No grouping', json(this, 'groups', []), d.groupBy)}${json(this, 'groups', []).length ? '</fieldset>' : ''}
      ${json(this, 'filters', []).map((f) => `<fieldset><legend>Filter by ${esc(f.label)}</legend>${f.values.map((v) =>
        `<label class="row"><input type="checkbox" data-key="f${esc(f.key)}:${esc(v)}" data-filter="${esc(f.key)}" value="${esc(v)}" ${d.filters[f.key]?.includes(v) ? 'checked' : ''}><span>${esc(v)}</span></label>`).join('')}</fieldset>`).join('')}
      <div class="foot"><button type="button" data-key="reset" class="reset">Reset</button><button type="button" data-key="cancel" class="cancel">Cancel</button><button type="button" data-key="apply" class="apply">Apply</button></div></dialog>`;
  }
  wire() {
    const d = this.$('dialog');
    const draft = () => (this._draft ??= structuredClone(this.value));
    this.$$('input[type=radio]').forEach((r) => (r.onchange = () => {
      draft()[r.name] = r.value;
      const desc = this.$('[data-desc]');
      if (r.name === 'sortBy') desc.disabled = !r.value;
    }));
    const desc = this.$('[data-desc]');
    if (desc) desc.onchange = () => (draft().descending = desc.checked);
    this.$$('[data-filter]').forEach((box) => (box.onchange = () => {
      const set = new Set(draft().filters[box.dataset.filter] ?? []);
      box.checked ? set.add(box.value) : set.delete(box.value);
      draft().filters[box.dataset.filter] = [...set];
    }));
    this.$('.reset').onclick = () => { this._draft = empty(); this.update(); this.$('dialog').showModal(); this.$('.reset').focus(); };
    this.$('.cancel').onclick = () => this.close();
    this.$('.apply').onclick = () => {
      this._value = draft();
      this.close();
      this.emit('su-apply', structuredClone(this._value));
    };
    d.onclose = () => this.emit('su-close');
  }
  show() {
    this._draft = undefined;
    this.update();
    super.show();
  }
  update() {
    // Re-rendering replaces the dialog, so reopen it if it was open.
    const open = this.$('dialog')?.open;
    super.update();
    if (open) this.$('dialog').showModal();
  }
}
define('su-view-settings', ViewSettings, ['sorts', 'groups', 'filters']);

/**
 * A multi-step form. Step content goes in slots named 0, 1, 2…
 * `el.validate = async (step) => 'what is wrong' | ''` guards each step.
 */
class Wizard extends SuElement {
  static styles = `ol { display: flex; flex-wrap: wrap; list-style: none; margin: 0; padding: 0; }
    ol button { border-bottom: 3px solid var(--su-border); color: var(--su-text-subtle); } ol button:disabled { color: var(--su-text-subtle); }
    ol [aria-current=step] { border-bottom-color: var(--su-accent); color: var(--su-text); font-weight: 600; }
    .body { padding: 16px 0; } .error { font-size: 1rem; padding: 12px 16px; margin-bottom: 12px; background: var(--su-layer-raised); border-inline-start: 4px solid var(--su-negative); }
    .nav { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 8px; }
    .nav button { border-color: var(--su-border-strong); } .nav .next { background: var(--su-accent); border-color: var(--su-accent); color: var(--su-on-accent); }`;
  get step() {
    return this._step ?? 0;
  }
  render() {
    const steps = json(this, 'steps', []);
    const at = this.step;
    const last = at === steps.length - 1;
    return `<ol>${steps.map((title, i) => `<li><button type="button" data-key="s${i}" data-step="${i}" ${i === at ? 'aria-current="step"' : ''}
        ${i < at && !this._busy ? '' : 'disabled'}>${i < at ? '✓' : i + 1} ${esc(title)}${i < at ? '<span class="sr">, done</span>' : ''}</button></li>`).join('')}</ol>
      <div class="body"><slot name="${at}"></slot></div>
      ${this._error ? `<div class="error" role="alert">✗ ${esc(this._error)}</div>` : ''}
      <div class="nav"><button type="button" class="back" data-key="back" ${at === 0 || this._busy ? 'disabled' : ''}>Back</button>
      <button type="button" class="next" data-key="next" ${this._busy ? 'disabled' : ''}>${this._busy ? 'Checking…' : last ? esc(this.getAttribute('finish-label') ?? 'Finish') : 'Next'}</button></div>`;
  }
  wire() {
    this.$$('[data-step]').forEach((b) => (b.onclick = () => this.go(Number(b.dataset.step))));
    this.$('.back').onclick = () => this.go(this.step - 1);
    this.$('.next').onclick = () => this.next();
  }
  go(i) {
    this._step = i;
    this._error = '';
    this.update();
    this.emit('su-step', { step: i });
  }
  async next() {
    if (this._busy) return;
    const at = this.step;
    this._busy = true;
    this.update();
    let error = '';
    try {
      error = (await this.validate?.(at)) ?? '';
    } catch {
      error = 'Something went wrong. Please try again.';
    }
    this._busy = false;
    if (error) {
      this._error = error;
      return this.update();
    }
    if (at < json(this, 'steps', []).length - 1) return this.go(at + 1);
    this._error = '';
    this.update();
    this.emit('su-finish');
  }
}
define('su-wizard', Wizard, ['steps', 'finish-label']);

/**
 * A field for picking one record: type its code, or search a table of records.
 * columns='[{"key":"code","title":"Code"}]'; the key column (default "code")
 * is the value. Set `el.search = async (query) => rows` to ask a server.
 */
class ValueHelp extends SuControl {
  static styles = `.box { display: flex; } button.open { flex: none; border-bottom-color: var(--su-border-strong); background: var(--su-layer-raised); }
    dialog { color: var(--su-text); background: var(--su-layer); border: var(--su-line, 1px) solid var(--su-frame, var(--su-border-strong)); border-radius: var(--su-radius, 0); box-shadow: var(--su-shadow, none); padding: 24px; width: min(640px, calc(100vw - 32px)); max-height: 85vh; }
    dialog::backdrop { background: color-mix(in srgb, var(--su-background) 72%, transparent); }
    h2 { margin: 0 0 12px; font-size: 1.75rem; font-weight: 400; } .wrap { overflow-x: auto; }
    table { width: 100%; border-collapse: collapse; font-size: .875rem; } th, td { text-align: start; padding: 0 12px; height: 48px; border-bottom: 1px solid var(--su-border); }
    th { background: var(--su-layer-raised); } td button { width: 100%; padding: 0; } tbody tr:hover { background: var(--su-layer-raised); }`;
  get keyName() {
    return this.getAttribute('key') ?? 'code';
  }
  /** The chosen record, if known. */
  get record() {
    const v = this.value.toLowerCase();
    if (!v) return null;
    return [this._record, ...json(this, 'rows', [])].find((r) => r && String(r[this.keyName]).toLowerCase() === v) ?? null;
  }
  async find(query) {
    if (this.search) return this.search(query);
    const q = query.toLowerCase();
    return json(this, 'rows', []).filter((r) => Object.values(r).some((v) => String(v).toLowerCase().includes(q)));
  }
  detail() {
    const r = this.record;
    return r ? json(this, 'columns', []).filter((c) => c.key !== this.keyName).map((c) => r[c.key]).join(' · ') : '';
  }
  render() {
    const label = esc(this.getAttribute('label'));
    const columns = json(this, 'columns', []);
    return `<label class="caption" for="c">${label}</label><div class="box">
      <input id="c" data-key="c" autocomplete="off" value="${esc(this._typed ?? this.value)}" aria-describedby="n" ${this._error ? 'aria-invalid="true"' : ''}>
      <button type="button" class="open" data-key="o" aria-label="Search ${label}" aria-haspopup="dialog">⧉</button></div>
      <div id="n" class="${this._error ? 'error' : 'caption'}" role="status">${esc(this._error || this.detail())}</div>
      <dialog aria-label="${label}"><h2>${label}</h2><input type="search" data-key="q" aria-label="Search" autocomplete="off">
        <div class="caption note" role="status"></div>
        <div class="wrap"><table><thead><tr>${columns.map((c) => `<th scope="col">${esc(c.title)}</th>`).join('')}</tr></thead><tbody></tbody></table></div>
        <button type="button" class="quiet cancel">Cancel</button></dialog>`;
  }
  wire() {
    const input = this.$('#c');
    const dialog = this.$('dialog');
    const query = this.$('[type=search]');
    input.oninput = () => (this._typed = input.value);
    input.onchange = () => this.resolve(input.value);
    input.onkeydown = (e) => e.key === 'Enter' && (e.preventDefault(), this.resolve(input.value));
    this.$('.open').onclick = () => {
      query.value = '';
      dialog.showModal();
      this.list('', true);
    };
    this.$('.cancel').onclick = () => dialog.close();
    query.oninput = () => this.list(query.value);
    query.onkeydown = (e) => e.key === 'Enter' && e.preventDefault();
  }
  list(query, now = false) {
    clearTimeout(this._timer);
    const request = (this._request = (this._request ?? 0) + 1);
    this.$('.note').textContent = 'Loading…';
    this._timer = setTimeout(async () => {
      let found = [], note = '';
      try {
        found = await this.find(query);
        note = !found.length ? 'No results' : found.length > 50 ? `First 50 of ${found.length}. Search to narrow.` : '';
      } catch {
        note = 'Could not load results';
      }
      // A slower, older answer must not replace a newer one.
      if (request !== this._request) return;
      found = found.slice(0, 50);
      const columns = json(this, 'columns', []);
      this.$('.note').textContent = note;
      this.$('tbody').innerHTML = found.map((r) => `<tr>${columns.map((c, i) =>
        `<td>${i === 0 ? `<button type="button" class="quiet">${esc(r[c.key])}</button>` : esc(r[c.key])}</td>`).join('')}</tr>`).join('');
      this.$$('tbody tr').forEach((tr, i) => (tr.onclick = () => {
        this.$('dialog').close();
        this.pick(found[i]);
        this.$('#c').focus();
      }));
    }, !now && this.search ? 250 : 0);
  }
  /** Turns a typed code into its record. Nothing else is accepted. */
  async resolve(typed) {
    typed = typed.trim();
    if (typed.toLowerCase() === this.value.toLowerCase() && !this._error) return;
    const request = (this._check = (this._check ?? 0) + 1);
    let match = null, error = '';
    if (typed) {
      try {
        match = (await this.find(typed)).find((r) => String(r[this.keyName]).toLowerCase() === typed.toLowerCase()) ?? null;
        if (!match) error = `No ${this.getAttribute('label')} with code ${typed}`;
      } catch {
        error = 'Could not check the code';
      }
    }
    if (request !== this._check) return;
    this.pick(match, error, match ? undefined : typed);
  }
  pick(record, error = '', typed) {
    this._record = record;
    this._error = error;
    this._typed = typed;
    // A wrong code leaves no value selected.
    this.choose(record ? record[this.keyName] : '');
    this.internals.setValidity(error ? { customError: true } : this.hasAttribute('required') && !record ? { valueMissing: true } : {},
      error || 'Please fill in this field', this.$('#c'));
    this.$('#c').value = typed ?? this.value;
    this.$('#c').toggleAttribute('aria-invalid', !!error);
    if (error) this.$('#c').setAttribute('aria-invalid', 'true');
    const n = this.$('#n');
    n.className = error ? 'error' : 'caption';
    n.textContent = error || this.detail();
  }
}
define('su-value-help', ValueHelp, ['label', 'columns', 'rows', 'value', 'key']);
