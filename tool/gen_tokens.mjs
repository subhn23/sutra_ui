// Generates the web and TUI colour tokens from lib/src/tokens.dart.
// Run: node tool/gen_tokens.mjs          (write)
//      node tool/gen_tokens.mjs --check  (fail if out of date)
import { readFileSync, writeFileSync } from 'node:fs';

const root = new URL('..', import.meta.url);
const dart = readFileSync(new URL('lib/src/tokens.dart', root), 'utf8');

function theme(name) {
  const block = dart.match(new RegExp(`static const ${name} = SuColors\\(([\\s\\S]*?)\\n  \\);`))[1];
  return [...block.matchAll(/(\w+): Color\(0xFF([0-9A-F]{6})\)/g)].map((m) => [m[1], `#${m[2]}`]);
}
// Each design is a pair of palettes. `sharp` is the default.
const designs = { sharp: ['light', 'dark'], retro: ['retroLight', 'retroDark'] };
const palettes = Object.fromEntries(Object.entries(designs).map(([name, pair]) => [name, pair.map(theme)]));
if (Object.values(palettes).flat().some((t) => t.length !== 16)) throw new Error('expected 16 colours per theme');
const [light, dark] = palettes.sharp;

const kebab = (s) => s.replace(/[A-Z]/g, (c) => '-' + c.toLowerCase());
const vars = (t) => t.map(([k, v]) => `  --su-${kebab(k)}: ${v};`).join('\n');
const header = 'Generated from lib/src/tokens.dart by tool/gen_tokens.mjs. Do not edit.';

function block(name, [l, d]) {
  const base = name === 'sharp';
  const sel = base ? '' : `[data-style='${name}']`;
  return `${base ? ":root, [data-theme='light']" : sel} {
${vars(l)}
  color-scheme: light;
}
@media (prefers-color-scheme: dark) {
  ${base ? ':root' : sel}:not([data-theme='light']) {
${vars(d)}
    color-scheme: dark;
  }
}
${sel}[data-theme='dark'] {
${vars(d)}
  color-scheme: dark;
}
`;
}

const css = `/* ${header} */
${Object.entries(palettes).map(([n, p]) => block(n, p)).join('')}`;

const pascal = (s) => s[0].toUpperCase() + s.slice(1);
const goTheme = (t) => t.map(([k, v]) => `\t${pascal(k)}: lipgloss.Color("${v}"),`).join('\n');
const go = `// ${header}

package sutra

import (
	"image/color"

	"charm.land/lipgloss/v2"
)

// Palette holds the colours of one theme.
type Palette struct {
${light.map(([k]) => `\t${pascal(k)} color.Color`).join('\n')}
}

// One light and dark palette for each design. See design.go.
var (
${Object.entries(designs).flatMap(([n, pair]) => pair.map((_, i) => {
  const name = (n === 'sharp' ? '' : pascal(n)) + ['Light', 'Dark'][i];
  return `\t${name} = Palette{\n${goTheme(palettes[n][i]).replace(/^/gm, '\t')}\n\t}`;
})).join('\n')}
)
`;

const outputs = [['webcomponents/src/tokens.css', css], ['tui/tokens.go', go]];
let stale = false;
for (const [path, text] of outputs) {
  const url = new URL(path, root);
  if (process.argv.includes('--check')) {
    let have = '';
    try { have = readFileSync(url, 'utf8'); } catch {}
    // gofmt realigns columns, so compare without regard to spacing.
    const norm = (s) => s.replace(/\s+/g, ' ');
    if (norm(have) !== norm(text)) { console.error(`${path} is out of date`); stale = true; }
  } else writeFileSync(url, text);
}
process.exit(stale ? 1 : 0);
