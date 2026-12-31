#!/usr/bin/env bash
# Render the fixtures and check the level of each heading in HTML and Typst,
# and when the warning about the shift of Quarto appears, also for LaTeX.
# The expected levels follow the rules in docs/reference.qmd.
set -euo pipefail

cd "$(dirname "$0")"
rsync -a --delete ../_extensions/ _extensions/
# Level and text of each heading, in document order.
expected="3 Plain
2 Negative
3 Negative child
1 Floor
4 Depth
5 Within depth
5 Beyond depth
5 Alone
4 Alone child
6 Over cap
6 Over cap child
4 Own cap
4 Own cap child
3 Sibling
6 Deep without attribute
4 Marker parent
5 Marker only
6 Marker child
4 Callout parent
5 In callout
3 Stop in callout
4 After stop in callout
5 After callout
6 In tab
5 After tabset"

# The second fixture sets `recursive: false` and `depth: 1` for the document.
expected_defaults="3 Plain
4 Alone by default
4 Alone by default child
4 Cascade
5 Within document depth
5 Beyond document depth
4 Own depth
5 One below
6 Two below
6 Loose cap
6 Loose cap child"

fail=0

# Render one fixture, and set the number of shift warnings in `warnings`.
render() {
  local log
  rm -f "$1.html" "$1.typ" "$1.tex"
  if ! log=$(QUARTO_SCHEMA_STRICT=1 quarto render "$1.qmd" 2>&1); then
    echo "${log}" >&2
    exit 1
  fi
  warnings=$(grep -c 'Quarto applies "shift-heading-level-by: -1"' <<<"${log}" || true)
}

# The title block has its own h1, which is not a heading of the document.
html_levels() {
  perl -0777 -ne 'while (/<h([1-6])\b([^>]*)>(.*?)<\/h\1>/sg) {
    my ($level, $attributes, $text) = ($1, $2, $3);
    next if $attributes =~ /class="title"/;
    $text =~ s/<[^>]*>//g;
    print "$level $text\n";
  }' "$1.html"
}

# Quarto, not the extension, sets the level of a tab name in Typst: at most 4.
# HTML shows the tab name as a tab, so neither list holds it.
typst_levels() {
  perl -ne 'print length($1), " $2\n" if /^\s*(=+) (.+?)\s*$/' "$1.typ" |
    grep -v ' Tab name$'
}

check_levels() {
  if ! diff <(echo "$2") <(html_levels "$1") >&2; then
    echo "FAIL: $1: the HTML heading levels differ (< expected, > rendered)." >&2
    fail=1
  fi
  if ! diff <(echo "$2") <(typst_levels "$1") >&2; then
    echo "FAIL: $1: the Typst heading levels differ (< expected, > rendered)." >&2
    fail=1
  fi
  if grep -q 'offset-headings-' "$1.html" "$1.typ"; then
    echo "FAIL: $1: a heading attribute of the extension reached the output." >&2
    fail=1
  fi
}

render _levels-fixture
check_levels _levels-fixture "${expected}"
if [ "${warnings}" -ne 0 ]; then
  echo "FAIL: the shift warning appeared with quarto-shift-warning: false." >&2
  fail=1
fi

# This fixture renders HTML and Typst, and only Typst can get the shift.
render _levels-defaults-fixture
check_levels _levels-defaults-fixture "${expected_defaults}"
if [ "${warnings}" -ne 1 ]; then
  echo "FAIL: expected the shift warning once, for Typst, got ${warnings}." >&2
  fail=1
fi

# LaTeX gets the shift with numbered sections, unless a top-level division is set.
render _shift-latex-fixture
if [ "${warnings}" -ne 1 ]; then
  echo "FAIL: expected the shift warning once, for numbered LaTeX, got ${warnings}." >&2
  fail=1
fi
render _shift-division-fixture
if [ "${warnings}" -ne 0 ]; then
  echo "FAIL: the shift warning appeared with a top-level division." >&2
  fail=1
fi

if [ "${fail}" -eq 0 ]; then
  echo "OK: the heading levels and the shift warning match the reference."
fi
exit "${fail}"
