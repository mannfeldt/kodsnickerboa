#!/bin/sh
# Prints the CV pages to the PDF files that the PDF links on /cv/ and /cv/sv/
# download. Run it after every change to the CV, and commit the two PDFs.
# Usage: scripts/build-cv-pdf.sh
# Needs Chrome and python3. Set CHROME to use another Chromium-based browser.
set -eu

site="$(cd "$(dirname "$0")/.." && pwd)"
chrome="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
port="${PORT:-8947}"

if [ ! -x "$chrome" ]; then
  echo "Chrome not found at $chrome. Set CHROME to the browser to use." >&2
  exit 1
fi

# The pages use root-relative paths, so they are served rather than opened as files.
(cd "$site" && exec python3 -m http.server "$port" --bind 127.0.0.1 >/dev/null 2>&1) &
server=$!
profile="$(mktemp -d)"
trap 'kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true; rm -rf "$profile"' EXIT
sleep 1

# The print styles give a light, plain page without the navigation. The time
# budget lets the web font load and script.js fill in the years of experience.
print() {
  "$chrome" --headless=new --disable-gpu --no-pdf-header-footer \
    --user-data-dir="$profile" --virtual-time-budget=8000 \
    --print-to-pdf="$site/cv/$2" "http://127.0.0.1:$port$1" >/dev/null 2>&1
  echo "Wrote cv/$2"
}

print /cv/ emil-mannfeldt-cv-en.pdf
print /cv/sv/ emil-mannfeldt-cv-sv.pdf
