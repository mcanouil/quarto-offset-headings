#!/usr/bin/env bash
# Render the fixture and check the level of each heading in HTML and Typst.
# The expected levels follow the rules in docs/reference.qmd.
set -euo pipefail

cd "$(dirname "$0")"
rsync -a --delete ../_extensions/ _extensions/
rm -f _levels-fixture.html _levels-fixture.typ
QUARTO_SCHEMA_STRICT=1 quarto render _levels-fixture.qmd >/dev/null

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

# The title block has its own h1, which is not a heading of the document.
actual_html=$(perl -0777 -ne 'while (/<h([1-6])\b([^>]*)>(.*?)<\/h\1>/sg) {
  my ($level, $attributes, $text) = ($1, $2, $3);
  next if $attributes =~ /class="title"/;
  $text =~ s/<[^>]*>//g;
  print "$level $text\n";
}' _levels-fixture.html)
actual_typst=$(perl -ne 'print length($1), " $2\n" if /^\s*(=+) (.+?)\s*$/' _levels-fixture.typ)
# Quarto, not the extension, sets the level of a tab name in Typst: at most 4.
# HTML shows the tab name as a tab, so neither list holds it.
actual_typst=$(grep -v ' Tab name$' <<<"${actual_typst}")

fail=0
if ! diff <(echo "${expected}") <(echo "${actual_html}") >&2; then
  echo "FAIL: the HTML heading levels differ (< expected, > rendered)." >&2
  fail=1
fi
if ! diff <(echo "${expected}") <(echo "${actual_typst}") >&2; then
  echo "FAIL: the Typst heading levels differ (< expected, > rendered)." >&2
  fail=1
fi
if grep -q 'offset-headings-' _levels-fixture.html _levels-fixture.typ; then
  echo "FAIL: a heading attribute of the extension reached the output." >&2
  fail=1
fi
if [ "${fail}" -eq 0 ]; then
  echo "OK: the heading levels match the reference."
  rm -rf _levels-fixture.typ _levels-fixture_files
fi
exit "${fail}"
