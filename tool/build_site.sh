#!/usr/bin/env bash
# Builds the website into _site/. Serve that folder to preview it.
# BASE is the path the site is served under.
set -euo pipefail
cd "$(dirname "$0")/.."
BASE="${BASE:-/sutra_ui/}"

rm -rf _site
mkdir -p _site/test
cp -R site/. _site/
cp -R webcomponents/src webcomponents/fonts _site/
cp webcomponents/test/examples.js _site/test/
# The components page is the demo, with the site's top bar in place of its menus.
python3 -I - <<'PY'
import pathlib, re
page = pathlib.Path('webcomponents/demo.html').read_text()
page, menus = re.subn(r'<nav .*?</nav>', '<header class="bar"></header>', page, flags=re.S)
assert menus == 1, 'demo.html no longer has one <nav>'
page = page.replace('</body>', '  <footer class="foot"></footer>\\n</body>')
page = page.replace('</head>', '  <link rel="stylesheet" href="header.css">\n</head>')
page = page.replace("import './src/index.js';", "import './src/index.js';\n    import './header.js';")
pathlib.Path('_site/components.html').write_text(page)
PY

(cd example && flutter build web --release --base-href "${BASE}gallery/")
cp -R example/build/web _site/gallery
