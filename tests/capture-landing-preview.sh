#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
fixture="$(mktemp -d)"
profile="$(mktemp -d)"
server_pid=""
trap 'if [[ -n "$server_pid" ]]; then kill "$server_pid" 2>/dev/null || true; fi; rm -rf "$fixture" "$profile"' EXIT
mkdir -p "$fixture/styles" artifacts
# Render the unchanged landing page once via CLI. No database or application
# handler is mounted or served. The resulting server serves static files only.
php -l index.php
php index.php > "$fixture/index.html"
cp styles/bootstrap.css styles/style.css "$fixture/styles/"
python3 -m http.server 8765 --bind 127.0.0.1 --directory "$fixture" >/dev/null 2>&1 &
server_pid="$!"
for _ in $(seq 1 30); do
  if curl --fail -s --max-time 2 http://127.0.0.1:8765/ >/dev/null; then break; fi
  sleep 1
done
status="$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8765/signin_sub.php)"
test "$status" = 404
status="$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8765/signup_sub.php)"
test "$status" = 404
browser_flags=(--headless --no-sandbox --disable-gpu --disable-dev-shm-usage --disable-background-networking --disable-default-apps --no-first-run "--user-data-dir=$profile" --window-size=1365,960)
google-chrome "${browser_flags[@]}" --dump-dom http://127.0.0.1:8765/ > "$fixture/dom.html"
python3 - "$fixture/dom.html" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.forms, self.fields = [], []
    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        if tag == 'form':
            self.forms.append(values.get('action'))
        if tag == 'input':
            self.fields.append(values)
p = Page()
source=Path(sys.argv[1]).read_text()
p.feed(source)
assert 'Online Examination Tool' in source
assert p.forms == ['signin_sub.php','signup_sub.php']
assert len([x for x in p.fields if x.get('type') == 'password']) == 2
assert all(not x.get('value') for x in p.fields if x.get('type') in ('text','password','file'))
print('PASS: unchanged landing page rendered; blank input fields and no PHP handlers served')
PY
google-chrome "${browser_flags[@]}" "--screenshot=$PWD/artifacts/oet-landing-page.png" http://127.0.0.1:8765/
python3 - <<'PY'
import struct
from pathlib import Path
p=Path('artifacts/oet-landing-page.png').read_bytes()
assert p[:8] == b'\x89PNG\r\n\x1a\n'
assert struct.unpack('>II', p[16:24]) == (1365,960)
assert len(p) > 1024
print('PASS: 1365x960 screenshot captured, no entries submitted')
PY
