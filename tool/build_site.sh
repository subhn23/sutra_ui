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
sed 's|<nav \(.*\)>|<nav \1>\
    <a href="./">Home</a>|' webcomponents/demo.html > _site/components.html

(cd example && flutter build web --release --base-href "${BASE}gallery/")
cp -R example/build/web _site/gallery
