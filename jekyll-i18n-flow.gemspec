# frozen_string_literal: true

require_relative "lib/jekyll/i18n_flow/version"

Gem::Specification.new do |spec|
  spec.name = "jekyll-i18n-flow"
  spec.version = Jekyll::I18nFlow::VERSION
  spec.authors = ["Svend Gundestrup"]
  spec.email = ["svend@gundestrup.dk"]
  spec.summary = "Translated interface texts for Jekyll plugins"
  # NOTE: rubygems.org renders the description through RDoc::Markup only
  # when it starts with an == heading at column 0 — keep the heredoc
  # content flush-left or the page renders as one plain <p>.
  spec.description = <<~DESC
    == Translated interface texts for Jekyll plugins

    A small library for plugin authors. Each plugin ships its own locale
    files; this gem picks the language and finds the text.

    * Page language, then site language, then English
    * Sites can override any text, for all languages or per language
    * The same texts for Ruby and, as JSON, for JavaScript
    * A checker for missing keys, placeholders and plural forms
  DESC
  spec.homepage = "https://github.com/gundestrup/jekyll-i18n-flow"
  spec.license = "AGPL-3.0-or-later"
  spec.metadata = {
    "homepage_uri" => spec.homepage,
    "source_code_uri" => "https://github.com/gundestrup/jekyll-i18n-flow/tree/main",
    "changelog_uri" => "https://github.com/gundestrup/jekyll-i18n-flow/blob/main/CHANGELOG.md",
    "bug_tracker_uri" => "https://github.com/gundestrup/jekyll-i18n-flow/issues",
    "rubygems_mfa_required" => "true"
  }

  spec.required_ruby_version = ">= 3.3.0"
  spec.files = Dir["lib/**/*.rb", "README.md", "LICENSE.txt", "CHANGELOG.md"]
  spec.require_paths = ["lib"]

  # Liquid needs it, and Ruby 3.4 no longer ships it as a default gem.
  spec.add_dependency "bigdecimal", ">= 3.1", "< 5.0"
  spec.add_dependency "jekyll", ">= 4.0", "< 5.0"
end
