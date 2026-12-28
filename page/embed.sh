#!/bin/sh
# Builds the mold as WebAssembly and writes it into page/index.html.
set -eu
cd "$(dirname "$0")/.."
blood build . --target wasm32-unknown-unknown --emit cdylib --opt 3 -o page/mold.wasm
python3 - <<'PY'
import base64, re, textwrap
wasm = base64.b64encode(open("page/mold.wasm", "rb").read()).decode()
page = open("page/index.html", encoding="utf-8").read()
text = '<script type="text/plain" id="wasm">\n' + "\n".join(textwrap.wrap(wasm, 160)) + "\n</script>"
page, count = re.subn(r'<script type="text/plain" id="wasm">.*?</script>', lambda _: text, page, flags=re.S)
assert count == 1
open("page/index.html", "w", encoding="utf-8").write(page)
PY
echo "page/index.html is up to date"
