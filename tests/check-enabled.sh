#!/usr/bin/env bash
# Render the fixtures and check that `enabled: false` leaves the headings untouched.
set -euo pipefail

cd "$(dirname "$0")"
rsync -a --delete ../_extensions/ _extensions/
QUARTO_SCHEMA_STRICT=1 quarto render . >/dev/null

fail=0
if ! grep -q '<h3[^>]*>.*Section heading' _enabled-fixture.html; then
  echo "FAIL: the enabled page did not offset the heading to level 3." >&2
  fail=1
fi
if ! grep -q '<h2[^>]*>.*Section heading' _disabled-fixture.html; then
  echo "FAIL: the disabled page changed the heading level." >&2
  fail=1
fi
if [ "${fail}" -eq 0 ]; then
  echo "OK: the enabled switch works."
fi
exit "${fail}"
