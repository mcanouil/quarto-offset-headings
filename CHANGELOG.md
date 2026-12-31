# Changelog

## Unreleased

- fix: A wrong option no longer makes Quarto 2 end with an error. Both versions of Quarto now show a warning and write the page. (#52)
- fix: Quarto 2 now shows the warning about its automatic heading shift for LaTeX and PDF with numbered sections, as Quarto 1 does. (#53)

## 0.7.0 (2026-12-02)

- feat: Add the `enabled` option to switch the extension off on a page. (#47)

## 0.6.3 (2026-12-01)

- build: Update the vendored Lua modules to 2.15.0 and the schema module to 2.5.0.
- fix: Stop declaring `true` and `0` as the defaults of the `offset-headings-recursive` and `offset-headings-depth` heading attributes. A heading that omits them takes the document-level `recursive` and `depth` options, as the documentation says.

## 0.6.2 (2026-11-28)

- build: Update the vendored Lua modules to 2.14.0 and the schema module to 2.4.0.

## 0.6.1 (2026-11-27)

- fix: Strip the `offset-headings-recursive`, `offset-headings-max-level` and `offset-headings-depth` attributes from a heading that has no `offset-headings-by`, so they no longer leak into the output. (#38)

## 0.6.0 (2026-11-27)

- feat: Headings have no upper level unless `max-level` is set, so a format can style a heading deeper than six. Set `max-level: 6` to keep the old cap. (#36)
- feat: `max-level` caps every heading, including headings with no offset, and `offset-headings-max-level` can only tighten it. (#36)

## 0.5.2 (2026-11-17)

- fix: Give each nested block, such as a div, a `.notes` div or a block quote, its own cascade scope. A heading inside it no longer stops the cascade for the headings that come after the block. (#34)
- build: Require Quarto 1.11.9 or later.

## 0.5.1 (2026-09-23)

### Bug Fixes

- fix: Read the offset-headings-recursive, offset-headings-max-level and offset-headings-depth attributes through the schema, so an explicit value on the heading is trusted over its document-level default only when the heading actually wrote it, and an invalid value is named once. (#29)
- fix: Reject an offset-headings-by value that is not a whole number, instead of silently rounding it down and applying it. (#29)
- fix: Read the by, max-level and depth document-level options through the schema, so a fractional or otherwise non-integer value is rejected instead of silently applied, and an invalid value is named once. (#29)
- fix: Report a key nested inside an option as a warning rather than an error, so one nested typo does not invalidate the whole configuration. This matches how the extension already reports an unknown key at the top of its own block. (#29)

### Documentation

- docs: Serve the extension's social card as the Open Graph image, so a shared link shows the card rather than the first image on the page. (#25)
- docs: Add worked examples for the range limits, the end of a cascade, the document-level cascade defaults, the messages the filter reports, and Quarto's automatic heading shift. (#30)

### Refactoring

- build: Update the vendored Lua modules to 2.3.0, which includes the `schema-check` fix for an extension whose entry points are in a subdirectory. A module no longer carries a version line in its header, so its checksum changes only when its code changes. (#26)
- build: Fetch the schema validator from a Quarto Wizard release asset rather than a raw path inside its repository, which a refactor could move without notice. The vendored file is unchanged. (#28)
- build: Update the vendored Lua modules to 2.5.0, which adds the accessors that read what the schema resolves an option, an element's attributes and a format's options to. The schema validator moves to its own release train and is pinned at `schema-v2.2.0`, which accepts only `true` and `false` as a boolean. (#29)

## 0.5.0 (2026-09-07)

### New Features

- feat: Check the document configuration against the extension schema and report what it does not accept. (#21)

## 0.4.2 (2026-08-01)

### Bug Fixes

- fix: Raise `quarto-required` to `>=1.9.38`. The extension manifest registers the filter at `pre-ast`, and the `_extension.yml` schema only accepts a filter entry point from that version; below it the render fails validation.

## 0.4.1 (2026-08-01)

### Documentation

- docs: Add a documentation website under `docs/`, built on the `atelier` project type and published to <https://m.canouil.dev/quarto-offset-headings/>.
- docs: Trim `README.md` to a landing page pointing at the website, and `example.qmd` to a short starting point to copy.
- docs: Add the Pages workflow, which renders `docs/` on pull requests and deploys it from the release tag.
- docs: Add the Quarto Extensions Updates workflow, scanning `docs` for the website's own dependencies.

## 0.4.0 (2026-07-23)

### Breaking Changes

- feat!: Remove the `quarto-shift` option and the compensation for Quarto's automatic `shift-heading-level-by: -1`. The compensation could not detect an explicit `shift-heading-level-by` and silently produced wrong levels when one was set. The filter now only warns when Quarto's automatic shift can apply, recommending `shift-heading-level-by: 0` in the front matter, which disables the shift at the source.

### New Features

- feat: Add the `quarto-shift-warning` option (default `true`) to silence the automatic heading shift warning once `shift-heading-level-by: 0` is set explicitly, since an explicit `shift-heading-level-by` is invisible to Lua filters.

### Documentation

- docs: Rewrite the automatic heading shift section around the explicit `shift-heading-level-by: 0` fix.
- docs: Set `shift-heading-level-by: 0` in the Typst format of both example fixtures.

## 0.3.0 (2026-07-23)

### New Features

- feat: Add the `quarto-shift` option to state or disable the `shift-heading-level-by` Quarto applies after the filter runs.

### Bug Fixes

- fix: Compensate for the `shift-heading-level-by: -1` Quarto applies to Typst and PDF/LaTeX output when a document has no level-1 heading, so heading levels match across formats. Previously a heading left at level 1 was destroyed by that shift: the first one replaced the document title and the others became plain paragraphs.

### Documentation

- docs: Document the interaction with Quarto's automatic heading shift, including the AsciiDoc book and explicit `shift-heading-level-by` limitations.

## 0.2.2 (2026-06-08)

- fix: move lua filter to pre-ast to ensure it runs before any filters (e.g., `cascade`).

## 0.2.1 (2026-05-31)

### Bug Fixes

- fix: Warn and clamp when `max-level` (document option or per-heading attribute) is outside the global heading range `[1, 6]` instead of silently clamping.

### Documentation

- docs: State explicit cross-format support (HTML, PDF/LaTeX, Typst, DOCX).
- docs: Document the combine rule: document-level offset and per-heading offsets always add together before clamping.
- docs: Clarify that `max-level` caps the combined level (original level + document offset + per-heading or cascade offset), not the per-heading offset on its own.
- docs: Add a worked example combining cascade, `max-level`, and `depth` on a single heading.
- docs: Add `example-combine.qmd` fixture exercising the combine rules, cap, and depth.

## 0.2.0 (2026-05-24)

### New Features

- feat: Add `offset-headings-max-level` attribute and `extensions.offset-headings.max-level` option to cap how deep a positive offset may push a heading.
- feat: Add `offset-headings-depth` attribute and `extensions.offset-headings.depth` option to bound how many descendant levels inherit a cascading offset.

## 0.1.0 (2026-05-22)

### New Features

- feat: Initial release.
