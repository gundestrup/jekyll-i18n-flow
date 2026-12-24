# Changelog

## [Unreleased]

## [0.1.0] - 2026-12-24

### Added

- `Language`: picks the page's `lang`, then the site's, then English, and
  falls back from a region to its language (`da-DK` → `da`).
- `Catalog`: loads a plugin's `locales/<language>.yml`, applies a site's own
  texts and returns single texts or a whole language for JavaScript.
- `LocaleCheck`: finds missing keys, placeholder mistakes and missing plural
  forms, for use in a plugin's test suite.
