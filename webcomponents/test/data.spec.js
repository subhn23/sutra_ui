import { test, expect } from '@playwright/test';
import { examples } from './examples.js';

async function mount(page, html) {
  await page.goto('/test/blank.html');
  await page.evaluate(async (h) => {
    await customElements.whenDefined('su-tree-table');
    document.querySelector('#root').innerHTML = h;
  }, html);
}
const value = (page, tag) => page.locator(tag).evaluate((e) => e.value);
const file = (name, size = 3, mimeType = 'application/pdf') => ({ name, mimeType, buffer: Buffer.alloc(size) });

test('date range takes two days in either order and submits them', async ({ page }) => {
  await mount(page, `<form><su-date-range-picker label="Stay" name="stay" value="2026-12-01/2026-12-02"></su-date-range-picker></form>`);
  await page.getByRole('button', { name: '20 December 2026' }).click();
  await expect(page.getByText('Choose the last day')).toBeVisible();
  await page.getByRole('button', { name: '10 December 2026' }).click();
  expect(await value(page, 'su-date-range-picker')).toBe('2026-12-10/2026-12-20');
  await expect(page.getByRole('button', { name: '10 December 2026, range start' })).toHaveAttribute('aria-pressed', 'true');
  expect(await page.evaluate(() => new FormData(document.querySelector('form')).get('stay'))).toBe('2026-12-10/2026-12-20');
});

test('file upload checks type and size and submits only accepted files', async ({ page }) => {
  await mount(page, `<form><su-file-upload label="Docs" name="doc" accept=".pdf" max-size="10" multiple></su-file-upload></form>`);
  const chooser = page.waitForEvent('filechooser');
  await page.getByRole('button', { name: 'Choose files for Docs' }).click();
  await (await chooser).setFiles([file('ok.pdf'), file('big.pdf', 20), file('no.txt', 1, 'text/plain')]);
  await expect(page.getByText('Larger than 10 B')).toBeVisible();
  await expect(page.getByText('Only .pdf files are accepted')).toBeVisible();
  const sent = () => page.evaluate(() => new FormData(document.querySelector('form')).getAll('doc').map((f) => f.name));
  expect(await sent()).toEqual(['ok.pdf']);
  await page.getByRole('button', { name: 'Remove ok.pdf' }).click();
  expect(await sent()).toEqual([]);
});

test('file upload takes a drop, shows progress, retries and aborts', async ({ page }) => {
  await mount(page, `<su-file-upload label="Docs" multiple></su-file-upload>`);
  await page.evaluate(() => {
    const el = document.querySelector('su-file-upload');
    window.tries = 0;
    el.upload = (f, progress, signal) => new Promise((resolve, reject) => {
      window.tries += 1;
      window.finish = resolve;
      window.fail = () => reject(new Error('offline'));
      window.signal = signal;
      progress(0.5);
    });
    const data = new DataTransfer();
    data.items.add(new File(['abc'], 'a.txt'));
    el.shadowRoot.querySelector('.zone').dispatchEvent(new DragEvent('drop', { dataTransfer: data, bubbles: true, cancelable: true }));
  });
  await expect(page.getByText('50%')).toBeVisible();
  await page.evaluate(() => window.fail());
  await expect(page.getByText('Upload failed')).toBeVisible();
  await page.getByRole('button', { name: 'Retry a.txt' }).click();
  await page.evaluate(() => window.finish());
  await expect(page.getByText('Uploaded')).toBeVisible();
  expect(await page.evaluate(() => window.tries)).toBe(2);
  await page.getByRole('button', { name: 'Remove a.txt' }).click();
  expect(await page.evaluate(() => window.signal.aborted)).toBe(true);
});

test('tree table sorts siblings and follows the keyboard', async ({ page }) => {
  await mount(page, examples['tree-table']);
  const first = page.locator('su-tree-table tbody tr td:first-child');
  await page.getByRole('button', { name: /Total/ }).click();
  await expect(first).toHaveText(['Debts', '▾Assets', 'Cash']);
  await page.getByRole('row', { name: /Assets/ }).focus();
  await page.keyboard.press('ArrowLeft');
  await expect(first).toHaveText(['Debts', '▸Assets']);
  await page.keyboard.press('ArrowRight');
  await page.keyboard.press('ArrowDown');
  await expect(page.getByRole('row', { name: /Cash/ })).toBeFocused();
});
