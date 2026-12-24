import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { examples } from './examples.js';

async function mount(page, html) {
  await page.goto('/test/blank.html');
  await page.evaluate(async (h) => {
    await customElements.whenDefined('su-event-calendar');
    document.querySelector('#root').innerHTML = h;
    window.events = [];
    for (const n of ['su-change', 'su-select', 'su-select-change']) {
      document.addEventListener(n, (e) => window.events.push([n, e.detail]));
    }
  }, html);
}
const value = (page, tag) => page.locator(tag).evaluate((e) => e.value);

async function noViolations(page) {
  const { violations } = await new AxeBuilder({ page }).disableRules(['region', 'page-has-heading-one', 'landmark-one-main']).analyze();
  expect(violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`)).toEqual([]);
}

test('search select: filters, keyboard picks, rejects unlisted text', async ({ page }) => {
  await mount(page, `<su-search-select label="Owner" options='[{"value":"1","label":"Asha"},{"value":"2","label":"Ravi"},{"value":"3","label":"Meena"}]'></su-search-select>`);
  await page.getByRole('button', { name: 'Owner: Select' }).click();
  const search = page.getByRole('combobox');
  await search.fill('zzz');
  await page.keyboard.press('Enter');
  await expect(page.getByText('No results')).toBeVisible();
  expect(await value(page, 'su-search-select')).toBe('');
  await search.fill('a');
  await noViolations(page);
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('Enter');
  expect(await value(page, 'su-search-select')).toBe('2');
  await expect(page.getByRole('button', { name: 'Owner: Ravi' })).toBeFocused();
});

test('search select: multiple stays open, Escape closes', async ({ page }) => {
  await mount(page, examples['search-select']);
  await page.getByRole('button', { name: /^Owner:/ }).click();
  await page.getByRole('option', { name: 'Ravi' }).click();
  expect(await value(page, 'su-search-select')).toBe('["1","2"]');
  await expect(page.getByRole('option', { name: 'Ravi' })).toBeVisible();
  await page.keyboard.press('Escape');
  await expect(page.getByRole('option', { name: 'Ravi' })).toBeHidden();
  await page.getByRole('button', { name: 'Remove Asha' }).click();
  expect(await value(page, 'su-search-select')).toBe('["2"]');
});

test('search select: async drops stale answers and reports failure', async ({ page }) => {
  await mount(page, `<su-search-select label="Owner" debounce="0"></su-search-select>`);
  await page.evaluate(() => {
    document.querySelector('su-search-select').load = async (q) => {
      if (q === 'x') throw new Error('offline');
      await new Promise((r) => setTimeout(r, q === 'a' ? 600 : 10));
      return [{ value: q, label: `for ${q}` }];
    };
  });
  await page.getByRole('button', { name: 'Owner: Select' }).click();
  await page.getByRole('combobox').fill('a');
  await page.waitForTimeout(50);
  await page.getByRole('combobox').fill('ab');
  await page.waitForTimeout(800);
  await expect(page.getByRole('option')).toHaveText(['for ab']);
  await page.getByRole('combobox').fill('x');
  await expect(page.getByText('Could not load results')).toBeVisible();
});

test('data grid: sorts numbers, filters, selects and draws custom cells', async ({ page }) => {
  await mount(page, examples['data-grid']);
  const names = page.locator('su-data-grid tbody td[data-cell=name]');
  await page.getByRole('button', { name: /Uses/ }).click();
  await expect(names).toHaveText(['Bank', 'Mail']);
  await page.getByRole('button', { name: /Uses/ }).click();
  await expect(names).toHaveText(['Wifi', 'Mail']);
  await expect(page.getByRole('button', { name: /Uses/ })).toBeFocused();
  await page.getByRole('checkbox', { name: 'Select all rows on this page' }).check();
  await page.getByLabel('Filter rows').fill('ban');
  await expect(names).toHaveText(['Bank']);
  await expect(page.getByText('2 selected')).toBeVisible();
  await page.evaluate(() => {
    const g = document.querySelector('su-data-grid');
    g.renderers = { uses: (v) => Object.assign(document.createElement('strong'), { textContent: `${v} times` }) };
    g.update();
  });
  await expect(page.getByText('9 times')).toBeVisible();
});

test('data grid: pinned column stays while the rest scroll', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 640 });
  const long = 'x'.repeat(40);
  await mount(page, `<su-data-grid columns='[{"key":"a","title":"Name","pinned":true},{"key":"b","title":"B"},{"key":"c","title":"C"}]' rows='[{"a":"n","b":"${long}","c":"${long}"}]'></su-data-grid>`);
  const x = async (name) => (await page.getByRole('columnheader', { name, exact: true }).boundingBox()).x;
  const before = [await x('Name'), await x('C')];
  await page.locator('su-data-grid .wrap').evaluate((e) => (e.scrollLeft = 300));
  expect(await x('Name')).toBe(before[0]);
  expect(await x('C')).toBeLessThan(before[1]);
});

test('event calendar: lanes, views, paging and taps', async ({ page }) => {
  await mount(page, `<su-event-calendar date="2026-12-24" events='[{"id":"a","title":"Standup","start":"2026-12-24T09:00","end":"2026-12-24T10:00"},{"id":"b","title":"Review","start":"2026-12-24T09:30","end":"2026-12-24T11:00","status":"warning"}]'></su-event-calendar>`);
  const lanes = await page.evaluate(async () => {
    const { layoutDay } = await import('/src/advanced.js');
    const at = (id, a, b) => ({ id, start: new Date(2026, 11, 24, a), end: new Date(2026, 11, 24, b) });
    return layoutDay([at('a', 9, 11), at('b', 10, 12), at('c', 11, 12), at('d', 14, 15)], new Date(2026, 11, 24))
      .map((l) => [l.event.id, l.lane, l.lanes]);
  });
  expect(lanes).toEqual([['a', 0, 2], ['b', 1, 2], ['c', 0, 2], ['d', 0, 1]]);
  await page.getByRole('button', { name: 'Standup, 09:00 to 10:00' }).click();
  await page.getByRole('button', { name: 'Next month' }).click();
  await expect(page.getByText('January 2027')).toBeVisible();
  await page.getByRole('button', { name: 'Previous month' }).click();
  await page.getByRole('button', { name: '24 December 2026, 2 events' }).click();
  await expect(page.getByRole('button', { name: 'Day', exact: true })).toHaveAttribute('aria-pressed', 'true');
  expect((await page.evaluate(() => window.events))[0]).toEqual(['su-select', { id: 'a' }]);
  await noViolations(page);
});

test('event calendar: week view shows the chosen day on a phone', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 700 });
  await mount(page, `<su-event-calendar date="2026-12-24" view="week"></su-event-calendar>`);
  await expect(page.getByRole('button', { name: /24 December/ })).toBeInViewport();
  await noViolations(page);
});
