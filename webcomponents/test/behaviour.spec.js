import { test, expect } from '@playwright/test';

async function mount(page, html) {
  await page.goto('/test/blank.html');
  await page.evaluate(async (h) => {
    await customElements.whenDefined('su-button');
    document.querySelector('#root').innerHTML = h;
    window.events = [];
    for (const n of ['su-change', 'su-select', 'su-remove', 'su-run', 'su-reorder', 'su-refresh']) {
      document.addEventListener(n, (e) => window.events.push([n, e.detail]));
    }
  }, html);
}
const events = (page) => page.evaluate(() => window.events);
const value = (page, tag) => page.locator(tag).evaluate((e) => e.value);

test('controls take part in forms: values, required, reset, submit', async ({ page }) => {
  await mount(page, `<form><su-text-field label="Name" name="name" required></su-text-field>
    <su-checkbox name="pin">Pin</su-checkbox><su-slider label="L" name="len" value="10"></su-slider>
    <su-button type="submit">Send</su-button></form>`);
  await page.evaluate(() => {
    document.querySelector('form').onsubmit = (e) => {
      e.preventDefault();
      window.sent = Object.fromEntries(new FormData(e.target));
    };
  });
  await page.getByRole('button', { name: 'Send' }).click();
  expect(await page.evaluate(() => window.sent)).toBeUndefined();
  await page.getByLabel('Name').fill('Asha');
  await page.getByRole('checkbox', { name: 'Pin' }).check();
  await page.getByRole('button', { name: 'Send' }).click();
  expect(await page.evaluate(() => window.sent)).toEqual({ name: 'Asha', pin: 'on', len: '10' });
  await page.evaluate(() => document.querySelector('form').reset());
  await expect(page.getByLabel('Name')).toHaveValue('');
  await expect(page.getByRole('checkbox', { name: 'Pin' })).not.toBeChecked();
});

test('password reveals on request', async ({ page }) => {
  await mount(page, `<su-text-field label="Password" type="password"></su-text-field>`);
  await page.getByLabel('Password').fill('hunter2');
  await page.getByRole('button', { name: 'Show' }).click();
  await expect(page.getByLabel('Password')).toHaveAttribute('type', 'text');
  await expect(page.getByLabel('Password')).toHaveValue('hunter2');
  await expect(page.getByRole('button', { name: 'Hide' })).toBeFocused();
});

test('attribute text is never parsed as markup', async ({ page }) => {
  await mount(page, '');
  await page.evaluate(() => {
    const t = document.createElement('su-data-table');
    t.setAttribute('columns', JSON.stringify(['<img src=x onerror="window.pwned=1">']));
    t.setAttribute('rows', '[]');
    const l = document.createElement('su-link');
    l.setAttribute('href', 'javascript:window.pwned=1');
    l.textContent = 'bad';
    document.querySelector('#root').append(t, l);
  });
  await expect(page.getByRole('link', { name: 'bad' })).toHaveAttribute('href', '#');
  await expect(page.getByRole('columnheader')).toContainText('<img');
  expect(await page.evaluate(() => window.pwned)).toBeUndefined();
});

test('a button can have a longer accessible name than its text', async ({ page }) => {
  await mount(page, `<su-button label="Block Laptop">Block</su-button>`);
  await expect(page.getByRole('button', { name: 'Block Laptop' })).toBeVisible();
});

test('spin button stays in range', async ({ page }) => {
  await mount(page, `<su-spin-button label="Qty" value="2" max="3"></su-spin-button>`);
  const up = page.getByRole('button', { name: 'Increase Qty' });
  await up.click();
  await up.click();
  expect(await value(page, 'su-spin-button')).toBe('3');
});

test('range slider bounds cannot cross', async ({ page }) => {
  await mount(page, `<su-range-slider label="Age" start="20" end="30"></su-range-slider>`);
  await page.getByLabel('Age minimum').fill('80');
  expect(await value(page, 'su-range-slider')).toBe('30,30');
});

test('tabs follow arrow keys', async ({ page }) => {
  await mount(page, `<su-tabs tabs='["One","Two"]'><p slot="0">first</p><p slot="1">second</p></su-tabs>`);
  await page.getByRole('tab', { name: 'One' }).focus();
  await page.keyboard.press('ArrowRight');
  await expect(page.getByRole('tab', { name: 'Two' })).toBeFocused();
  await expect(page.getByText('second')).toBeVisible();
});

test('menu: opens, arrows, selects, returns focus', async ({ page }) => {
  await mount(page, `<su-menu items='["Copy","Move"]'><su-button slot="trigger">Actions</su-button></su-menu>`);
  await page.getByRole('button', { name: 'Actions' }).click();
  await expect(page.getByRole('menuitem', { name: 'Copy' })).toBeFocused();
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('Enter');
  expect(await events(page)).toContainEqual(['su-select', { item: 'Move' }]);
  await expect(page.getByRole('menu')).toBeHidden();
});

test('popover closes on Escape and outside press', async ({ page }) => {
  await mount(page, `<su-popover><su-button slot="trigger">Open</su-button><span>Inside</span></su-popover><p>outside</p>`);
  const open = page.getByRole('button', { name: 'Open' });
  await open.click();
  await expect(page.getByText('Inside')).toBeVisible();
  await page.keyboard.press('Escape');
  await expect(page.getByText('Inside')).toBeHidden();
  await open.click();
  await page.getByText('outside').click();
  await expect(page.getByText('Inside')).toBeHidden();
});

test('dialog closes on Escape and backdrop', async ({ page }) => {
  await mount(page, `<su-dialog heading="Sure?">Body</su-dialog>`);
  const show = () => page.locator('su-dialog').evaluate((d) => d.show());
  await show();
  await page.keyboard.press('Escape');
  await expect(page.getByRole('dialog')).toBeHidden();
  await show();
  await page.mouse.click(5, 5);
  await expect(page.getByRole('dialog')).toBeHidden();
});

test('command palette filters and Enter runs the match', async ({ page }) => {
  await mount(page, `<su-command-palette commands='["New item","Lock vault"]'></su-command-palette>`);
  await page.locator('su-command-palette').evaluate((d) => d.show());
  await page.getByLabel('Search commands').fill('lock');
  await page.keyboard.press('Enter');
  expect(await events(page)).toContainEqual(['su-run', { command: 'Lock vault' }]);
});

test('calendar respects min and changes month', async ({ page }) => {
  await mount(page, `<su-calendar value="2026-12-24" min="2026-12-05"></su-calendar>`);
  await expect(page.getByRole('button', { name: '4 December 2026', exact: true })).toBeDisabled();
  await page.getByRole('button', { name: '29 December 2026' }).click();
  expect(await value(page, 'su-calendar')).toBe('2026-12-29');
  await page.getByRole('button', { name: 'Next month' }).click();
  await expect(page.getByText('January 2027')).toBeVisible();
});

test('tree, stepper, carousel and reorderable list', async ({ page }) => {
  await mount(page, `<su-tree nodes='[{"id":"a","label":"Folder","children":[{"id":"b","label":"File"}]}]'></su-tree>
    <su-stepper steps='["A","B"]'><p slot="0">step a</p><p slot="1">step b</p></su-stepper>
    <su-carousel><p>one</p><p>two</p></su-carousel>
    <su-reorderable-list items='["x","y"]'></su-reorderable-list>`);
  await page.getByRole('button', { name: 'Folder' }).click();
  await expect(page.getByRole('button', { name: 'File' })).toBeVisible();
  await page.keyboard.press('ArrowLeft');
  await expect(page.getByRole('button', { name: 'File' })).toBeHidden();
  await page.getByRole('button', { name: /B$/ }).click();
  await expect(page.getByText('step b')).toBeVisible();
  await page.getByRole('button', { name: 'Next slide' }).click();
  await expect(page.getByText('two', { exact: true })).toBeVisible();
  await page.getByRole('button', { name: 'Move x down' }).click();
  expect(await events(page)).toContainEqual(['su-reorder', { items: ['y', 'x'] }]);
});

test('table pages, tag picker adds, chip removes, toast dismisses', async ({ page }) => {
  await mount(page, `<su-data-table page-size="2" columns='["N"]' rows='[["r1"],["r2"],["r3"]]'></su-data-table>
    <su-tag-picker label="Tags" options='["Home","Work"]'></su-tag-picker><su-chip label="Old" removable></su-chip>`);
  await page.getByRole('button', { name: 'Next page' }).click();
  await expect(page.getByText('3-3 of 3')).toBeVisible();
  await page.getByLabel('Add to Tags').selectOption('Work');
  expect(await value(page, 'su-tag-picker')).toBe('Work');
  await page.getByRole('button', { name: 'Remove Old' }).click();
  expect((await events(page)).map((e) => e[0])).toContain('su-remove');
  await page.evaluate(async () => (await import('/src/index.js')).toast('Saved'));
  await expect(page.getByRole('status').filter({ hasText: 'Saved' })).toBeVisible();
  await page.getByRole('button', { name: 'Close' }).click();
  await expect(page.getByText('Saved')).toHaveCount(0);
});

for (const [width, layout] of [[390, 'column-reverse'], [700, 'row'], [1280, 'row']]) {
  test(`scaffold adapts at ${width}px`, async ({ page }) => {
    await page.setViewportSize({ width, height: 700 });
    await mount(page, `<su-scaffold destinations='["Home","Settings"]'>Body</su-scaffold>`);
    await expect(page.locator('su-scaffold')).toHaveCSS('flex-direction', layout);
  });
}
