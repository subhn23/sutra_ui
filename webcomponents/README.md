# Sutra UI web components

Plain HTML custom elements. No framework and no build step.

```html
<link rel="stylesheet" href="sutra-ui/src/sutra.css">
<script type="module" src="sutra-ui/src/index.js"></script>

<su-text-field label="Name" name="name" required></su-text-field>
<su-button type="submit">Save</su-button>
```

* **Examples:** `test/examples.js` has one of every element. `npm start`, then
  open <http://127.0.0.1:4173/demo.html>.
* **Theme:** follows the system. Force it with `data-theme="light"` or `"dark"`
  on `<html>`.
* **Lists and tables** take JSON attributes (`options`, `items`, `rows`).
* **Events** are `su-change`, `su-select`, `su-run`, `su-remove`, `su-reorder`,
  `su-refresh` (call `detail.done()`), `su-close` and `su-toggle`.
* **Toasts:** `import { toast } from 'sutra-ui'`.
* **Forms:** inputs work with native `<form>` submit, reset and `required`.

## Differences from the Flutter package
* Date, time and combo box use the browser's own controls, so their pop-ups
  look like the browser's, not Sutra's.
* There is no accent colour derivation. Overriding `--su-accent` and friends is
  up to you, including their contrast.

## Test
```bash
npm install
npm test     # needs Google Chrome locally; in CI: npx playwright install chromium
```
