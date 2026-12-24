import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { examples } from './examples.js';

async function mount(page, html) {
  await page.goto('/test/blank.html');
  await page.evaluate(async (h) => {
    await customElements.whenDefined('su-value-help');
    document.querySelector('#root').innerHTML = h;
    window.events = [];
    for (const n of ['su-apply', 'su-step', 'su-finish']) {
      document.addEventListener(n, (e) => window.events.push([n, e.detail]));
    }
  }, html);
}
const events = (page) => page.evaluate(() => window.events);
const value = (page, tag) => page.locator(tag).evaluate((e) => e.value);

test('view settings apply, reset and cancel', async ({ page }) => {
  await mount(page, examples['view-settings']);
  const show = () => page.locator('su-view-settings').evaluate((e) => e.show());
  await show();
  await expect(page.getByRole('checkbox', { name: 'Descending' })).toBeDisabled();
  await page.getByRole('radio', { name: 'Name' }).check();
  await page.getByRole('checkbox', { name: 'Descending' }).check();
  await page.getByRole('checkbox', { name: 'Card' }).check();
  await page.getByRole('button', { name: 'Apply' }).click();
  const chosen = { sortBy: 'name', descending: true, groupBy: '', filters: { kind: ['Card'] } };
  expect(await events(page)).toEqual([['su-apply', chosen]]);
  await show();
  await page.getByRole('button', { name: 'Reset' }).click();
  await expect(page.getByRole('checkbox', { name: 'Card' })).not.toBeChecked();
  await page.getByRole('button', { name: 'Cancel' }).click();
  await expect(page.getByRole('dialog')).toBeHidden();
  expect(await value(page, 'su-view-settings')).toEqual(chosen);
});

test('applyView filters, sorts numbers and groups', async ({ page }) => {
  await mount(page, '');
  const out = await page.evaluate(async () => {
    const { applyView } = await import('/src/business.js');
    const rows = [{ n: 'a', uses: 30, kind: 'x' }, { n: 'b', uses: 9, kind: 'x' }, { n: 'c', uses: 100, kind: 'y' }];
    return [...applyView(rows, { sortBy: 'uses', descending: true, groupBy: 'kind', filters: { kind: ['x'] } })]
      .map(([g, r]) => [g, r.map((x) => x.n)]);
  });
  expect(out).toEqual([['x', ['a', 'b']]]);
});

test('wizard validates, goes back and keeps input', async ({ page }) => {
  await mount(page, examples.wizard);
  await page.evaluate(() => {
    document.querySelector('su-wizard').validate = async () => {
      const name = document.querySelector('su-text-field').value;
      return name === 'taken' ? 'Name is taken' : '';
    };
  });
  await page.getByLabel('Name').fill('taken');
  await page.getByRole('button', { name: 'Next' }).click();
  await expect(page.getByRole('alert')).toContainText('Name is taken');
  await page.getByLabel('Name').fill('Asha');
  await page.getByRole('button', { name: 'Next' }).click();
  await expect(page.getByText('Ready')).toBeVisible();
  await page.getByRole('button', { name: 'Back' }).click();
  await expect(page.getByLabel('Name')).toHaveValue('Asha');
  await page.getByRole('button', { name: 'Next' }).click();
  await page.getByRole('button', { name: 'Finish' }).click();
  expect((await events(page)).at(-1)[0]).toBe('su-finish');
});

test('value help accepts a known code only and submits it', async ({ page }) => {
  await mount(page, `<form>${examples['value-help'].replace('value="S01"', 'name="supplier"')}</form>`);
  const field = page.getByRole('textbox', { name: 'Supplier', exact: true });
  const sent = () => page.evaluate(() => new FormData(document.querySelector('form')).get('supplier'));
  await field.fill('s02');
  await field.press('Enter');
  await expect(page.getByText('Bharat', { exact: true }).first()).toBeVisible();
  expect(await sent()).toBe('S02');
  await field.fill('S0');
  await field.press('Enter');
  await expect(page.getByText('No Supplier with code S0')).toBeVisible();
  await expect(field).toHaveValue('S0');
  expect(await sent()).toBe('');
  expect(await page.evaluate(() => document.querySelector('form').checkValidity())).toBe(false);
});

test('value help dialog searches, picks and is accessible', async ({ page }) => {
  await mount(page, examples['value-help']);
  await page.getByRole('button', { name: 'Search Supplier' }).click();
  await expect(page.getByRole('row')).toHaveCount(3);
  await page.getByRole('searchbox').fill('bhar');
  await expect(page.getByRole('row')).toHaveCount(2);
  const { violations } = await new AxeBuilder({ page }).disableRules(['region', 'page-has-heading-one', 'landmark-one-main']).analyze();
  expect(violations.map((v) => v.id)).toEqual([]);
  await page.getByRole('button', { name: 'S02' }).click();
  expect(await value(page, 'su-value-help')).toBe('S02');
  await expect(page.getByRole('dialog')).toBeHidden();
});
