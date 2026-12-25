import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { examples } from './examples.js';

const designs = ['sharp', 'retro'];
const modal = ['dialog', 'sheet', 'drawer', 'command-palette', 'view-settings'];

async function mount(page, name, design = 'sharp') {
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  await page.goto('/test/blank.html');
  await page.evaluate((d) => (document.documentElement.dataset.style = d), design);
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

for (const design of designs) for (const name of Object.keys(examples)) {
  for (const scheme of ['light', 'dark']) {
    test(`${design} ${name}: no accessibility violations, ${scheme}`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme, reducedMotion: 'reduce' });
      const errors = await mount(page, name, design);
      // Page-level landmark rules do not apply to a lone component.
      const { violations } = await new AxeBuilder({ page }).disableRules(['region', 'page-has-heading-one', 'landmark-one-main']).analyze();
      expect(violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`)).toEqual([]);
      expect(errors).toEqual([]);
    });
  }

  test(`${design} ${name}: ${design === 'sharp' ? 'square, flat, ' : ''}fits 320px at 200% text`, async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 640 });
    await mount(page, name, design);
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
    if (design === 'sharp') expect(bad).toEqual([]);
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
    expect(overflow).toBeLessThanOrEqual(0);
  });
}

// Text needs 4.5:1; outlines, indicators and focus need 3:1.
for (const design of designs) for (const theme of ['light', 'dark']) {
  test(`${design} palette contrast, ${theme}`, async ({ page }) => {
    await page.goto('/test/blank.html');
    const low = await page.evaluate(([d, th]) => {
      Object.assign(document.documentElement.dataset, { style: d, theme: th });
      const css = getComputedStyle(document.documentElement);
      const lum = (name) => {
        const hex = css.getPropertyValue(`--su-${name}`).trim();
        const [r, g, b] = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255)
          .map((c) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
        return 0.2126 * r + 0.7152 * g + 0.0722 * b;
      };
      const ratio = (a, b) => (Math.max(lum(a), lum(b)) + 0.05) / (Math.min(lum(a), lum(b)) + 0.05);
      const surfaces = ['background', 'layer'];
      const pairs = [
        ...surfaces.flatMap((s) => ['text', 'text-subtle', 'accent-text', 'positive', 'notice', 'negative'].map((f) => [f, s, 4.5])),
        ...surfaces.flatMap((s) => ['accent', 'focus'].map((f) => [f, s, 3])),
        ['border-strong', 'layer', 3], ['on-accent', 'accent', 4.5], ['on-secondary', 'secondary', 4.5],
      ];
      return pairs.filter(([a, b, min]) => ratio(a, b) < min).map(([a, b]) => `${a} on ${b}: ${ratio(a, b).toFixed(2)}`);
    }, [design, theme]);
    expect(low).toEqual([]);
  });
}
