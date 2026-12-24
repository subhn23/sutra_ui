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
const light = theme('light');
const dark = theme('dark');
if (light.length !== 16 || dark.length !== 16) throw new Error('expected 16 colours per theme');

const kebab = (s) => s.replace(/[A-Z]/g, (c) => '-' + c.toLowerCase());
const vars = (t) => t.map(([k, v]) => `  --su-${kebab(k)}: ${v};`).join('\n');
const header = 'Generated from lib/src/tokens.dart by tool/gen_tokens.mjs. Do not edit.';

const css = `/* ${header} */
:root, [data-theme='light'] {
${vars(light)}
  color-scheme: light;
}
@media (prefers-color-scheme: dark) {
  :root:not([data-theme='light']) {
${vars(dark)}
    color-scheme: dark;
  }
}
[data-theme='dark'] {
${vars(dark)}
  color-scheme: dark;
}
`;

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

// Light and Dark are the two Sutra themes.
var (
\tLight = Palette{
${goTheme(light).replace(/^/gm, '\t')}
\t}
\tDark = Palette{
${goTheme(dark).replace(/^/gm, '\t')}
\t}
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
