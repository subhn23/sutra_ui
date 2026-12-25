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
* **Design:** `sharp` is the default. Set `data-style="retro"` on `<html>` for
  the soft-brutalist look. To add a design, add a light and dark palette to
  `lib/src/tokens.dart`, list it in `tool/gen_tokens.mjs`, run that script, then
  add `src/styles/<name>.css` for shape and type, import it in `sutra.css` and
  add it to `designs` in `test/sweep.spec.js` and the menu in `demo.html`.
* **Lists and tables** take JSON attributes (`options`, `items`, `rows`).
* **Events** are `su-change`, `su-select`, `su-run`, `su-remove`, `su-reorder`,
  `su-refresh` (call `detail.done()`), `su-close` and `su-toggle`.
* **Toasts:** `import { toast } from 'sutra-ui'`.
* **Forms:** inputs work with native `<form>` submit, reset and `required`.

## Advanced components
* `su-search-select`: add `multiple` for several values (`value` is then a
  JSON array). Set `el.load = async (query) => options` to fetch matches.
* `su-data-grid`: `selectable`, `filterable`, `page-size`. Set
  `el.renderers = { key: (value, row) => Node }` for custom cells. Listen for
  `su-select-change`.
* `su-event-calendar`: `events`, `date`, `view` (`month`, `week`, `day`).
  Dates without a time zone are local time.

* `su-date-range-picker`: `value` is `2026-12-24/2026-12-28`.
* `su-file-upload`: `accept`, `max-size` (bytes), `multiple`. Set
  `el.upload = async (file, onProgress, signal) => {}` to upload as files are
  added. Without it, they are submitted with the form. The checks are a
  convenience; the server must check again.
* `su-tree-table`: `rows` is nested through `children`; each row needs an `id`.

* `su-empty-state`: `kind` is `no-data`, `no-results`, `error` or `success`.
* `su-view-settings`: call `show()`; `su-apply` carries the settings.
  `applyView(rows, settings)` filters, sorts and groups.
* `su-wizard`: step content goes in slots `0`, `1`, …; set
  `el.validate = async (step) => 'what is wrong' | ''`.
* `su-value-help`: the value is the `code` column (or `key`). Set
  `el.search = async (query) => rows` to ask a server.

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
