<!-- markdownlint-disable MD013 MD033 -->
# jekyll-i18n-flow <a href="https://gundestrup.github.io/flow/"><img align="right" src="https://gundestrup.github.io/flow/assets/badges/part-of-flow.svg?v=2" alt="Part of Flow software" height="40"></a>
<!-- markdownlint-enable MD013 MD033 -->

[![CI](https://github.com/gundestrup/jekyll-i18n-flow/actions/workflows/ci.yml/badge.svg)](https://github.com/gundestrup/jekyll-i18n-flow/actions/workflows/ci.yml)
[![Gem Version](https://img.shields.io/gem/v/jekyll-i18n-flow)](https://rubygems.org/gems/jekyll-i18n-flow)
[![Ruby](https://img.shields.io/badge/ruby-%E2%89%A5%203.3-red.svg)](https://www.ruby-lang.org/)
[![Jekyll](https://img.shields.io/badge/jekyll-4.x-blue.svg)](https://jekyllrb.com/)
[![License: AGPL v3](https://img.shields.io/badge/license-AGPL--3.0--or--later-blue.svg)](LICENSE.txt)

Translated interface texts for Jekyll plugins: button labels, status messages
and texts for screen readers.

This is a library for plugin authors. Each plugin ships its own translations;
this gem picks the language and finds the text. It does not translate pages or
posts, and a site never needs to install it directly.

## Use it in a plugin

```ruby
# my-plugin.gemspec — also add "locales/*.yml" to spec.files
spec.add_dependency "jekyll-i18n-flow", "~> 0.1"
```

Add one file per language. The file name is the language, and `en.yml` is
required:

```yaml
# locales/da.yml
search: Søg
min_chars: Skriv mindst %{count} tegn.
results:
  one: 1 resultat
  other: "%{count} resultater"
```

Then look texts up in a tag:

```ruby
require "jekyll-i18n-flow"

TEXTS = Jekyll::I18nFlow::Catalog.new(File.expand_path("../locales", __dir__))

def render(context)
  site = context.registers[:site]
  language = Jekyll::I18nFlow::Language.for_context(context)
  texts = TEXTS.with_overrides(site.config.dig("my_plugin", "labels"),
                               source: "my_plugin.labels")

  "<button>#{CGI.escapeHTML(texts.text('search', language))}</button>"
end
```

| Call | Returns |
| --- | --- |
| `Language.for_context(context)` | The language of the page being rendered. |
| `Language.resolve(site:, page:)` | The same, outside Liquid. |
| `catalog.text(key, language, count: 3)` | One text, `%{count}` filled in. |
| `catalog.table(language)` | Every text for one language, ready for JSON. |
| `catalog.languages` | The languages the plugin ships. |

Texts are not HTML-escaped; escape them where you output them.

`text` raises an error for texts with plural forms. Send those to the browser
with `table` and pick the form there with `Intl.PluralRules`.

## Which text is used

The language is the page's `lang`, then `lang` in `_config.yml`, then English.
`da-DK` and `da_DK` use `da` when there is no file for the region.

For each text, the first match wins:

1. The site's text for that language.
2. The site's text for every language.
3. The plugin's text for that language.
4. English: the site's own, then the plugin's.

## What a site can override

A plugin that passes its config to `with_overrides` accepts one set of texts,
one set per language, or both:

```yaml
lang: da
my_plugin:
  labels:
    search: Find              # every language
    en: { search: Look up }   # English pages only
```

A site can also add a language the plugin does not ship. An unknown text key
is ignored with a warning; a value of the wrong type stops the build.

Quote Norwegian in YAML (`lang: "no"`), because a bare `no` means false.

## Check the translations

Add this to the plugin's test suite (Minitest shown):

```ruby
assert_empty Jekyll::I18nFlow::LocaleCheck.new(TEXTS).problems
```

It reports missing or unknown keys, placeholders that differ from English, and
missing plural forms. It knows the plural forms for Arabic, Chinese, Danish,
English, French, German, Hindi and Spanish.

## Why not the `i18n` gem?

Jekyll already loads `i18n`, but its list of languages is global. A plugin that
changes it can break Jekyll's `latin` slugs, and Jekyll can lock the list
before the plugin loads. This gem keeps its own data and leaves those settings alone.

## Development

Run `bundle exec rake` for RuboCop and the tests, or `bundle exec rake ci` to
add the dependency audit, Semgrep and a test of the packaged gem.
`bundle exec rake "version:bump[patch]"` updates the version; add a dated
changelog entry before `bundle exec rake version:pre_release`. Pushing a `v*`
tag publishes the gem, once the GitHub `release` environment and RubyGems
trusted publishing are set up.

## License

Copyright (C) 2026 Svend Gundestrup.
AGPL-3.0-or-later — see [LICENSE.txt](LICENSE.txt).
