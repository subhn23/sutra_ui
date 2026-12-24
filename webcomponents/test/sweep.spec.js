import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { examples } from './examples.js';

const modal = ['dialog', 'sheet', 'drawer', 'command-palette', 'view-settings'];

async function mount(page, name) {
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  await page.goto('/test/blank.html');
  await page.evaluate(async ([html, open]) => {
    document.querySelector('#root').innerHTML = html;
    await customElements.whenDefined('su-button');
    if (open) document.querySelector('#root').firstElementChild.show();
    await document.fonts.ready;
  }, [examples[name], modal.includes(name)]);
  return errors;
}

test('every element in the package has an example', async ({ page }) => {
  await page.goto('/test/blank.html');
  const sources = await Promise.all(['inputs', 'display', 'navigation', 'overlays', 'advanced', 'data', 'business'].map(
    async (f) => (await page.request.get(`/src/${f}.js`)).text()));
  const defined = sources.join('').match(/define\('su-[a-z-]+'/g).map((m) => m.slice(11, -1));
  expect(Object.keys(examples).sort()).toEqual(defined.sort());
});

for (const name of Object.keys(examples)) {
  for (const scheme of ['light', 'dark']) {
    test(`${name}: no accessibility violations, ${scheme}`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme, reducedMotion: 'reduce' });
      const errors = await mount(page, name);
      // Page-level landmark rules do not apply to a lone component.
      const { violations } = await new AxeBuilder({ page }).disableRules(['region', 'page-has-heading-one', 'landmark-one-main']).analyze();
      expect(violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`)).toEqual([]);
      expect(errors).toEqual([]);
    });
  }

  test(`${name}: square, flat, fits 320px at 200% text`, async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 640 });
    await mount(page, name);
    await page.addStyleTag({ content: 'html { font-size: 200% }' });
    const bad = await page.evaluate(() => {
      const all = (root) => [...root.querySelectorAll('*')].flatMap((e) => [e, ...(e.shadowRoot ? all(e.shadowRoot) : [])]);
      return all(document.body).filter((e) => {
        const s = getComputedStyle(e);
        // Native radios, checkboxes and pickers are drawn by the browser.
        // An element that is not rendered has no computed radius.
        if (e.tagName === 'OPTION' || !s.borderRadius) return false;
        // Radios, checkboxes and ranges are only square if we draw them.
        if (['radio', 'checkbox', 'range'].includes(e.type) && s.appearance !== 'none') return true;
        return s.borderRadius !== '0px' || s.boxShadow !== 'none';
      }).map((e) => e.tagName);
    });
    expect(bad).toEqual([]);
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
    expect(overflow).toBeLessThanOrEqual(0);
  });
}
