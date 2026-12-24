# frozen_string_literal: true

require "test_helper"

class OverridesTest < I18nFlowTest
  def with(raw)
    catalog.with_overrides(raw, source: "client_search.labels")
  end

  def test_one_set_applies_to_every_language
    texts = with("search" => "Find")

    assert_equal "Find", texts.text("search", "da")
    assert_equal "Find", texts.text("search", "en")
  end

  def test_one_set_per_language
    texts = with("da" => { "search" => "Find" }, "en" => { "search" => "Look up" })

    assert_equal "Find", texts.text("search", "da-DK")
    assert_equal "Look up", texts.text("search", "en")
  end

  def test_language_text_beats_shared_text
    texts = with("search" => "Shared", "da" => { "search" => "Find" })

    assert_equal "Find", texts.text("search", "da")
    assert_equal "Shared", texts.text("search", "de")
  end

  def test_english_override_only_fills_gaps_in_other_languages
    texts = with("en" => { "search" => "Look up", "read_more" => "Continue" })

    assert_equal "Søg", texts.text("search", "da")
    assert_equal "Continue", texts.text("read_more", "da")
  end

  def test_can_add_a_language_the_plugin_does_not_ship
    assert_equal "Sök", with("sv" => { "search" => "Sök" }).text("search", "sv")
  end

  def test_plural_forms_are_told_apart_from_languages
    texts = with("results" => { "one" => "1 hit", "other" => "%{count} hits" })

    assert_equal "1 hit", texts.table("da").dig("results", "one")
  end

  def test_original_catalog_is_unchanged
    with("search" => "Find")

    assert_equal "Søg", catalog.text("search", "da")
  end

  def test_nothing_configured_keeps_the_plugins_texts
    [nil, {}, { "search" => nil }, { "search" => "" }, { "da" => {} }].each do |raw|
      assert_equal "Søg", with(raw).text("search", "da"), raw.inspect
    end
  end

  def test_symbol_keys_and_numbers_are_accepted
    assert_equal "404", with(da: { search: 404 }).text("search", "da")
  end

  def test_typos_are_ignored_with_a_warning
    output = warnings do
      texts = with("serach" => "x", "da" => { "serach" => "x" }, "not a tag" => {})

      assert_equal "Søg", texts.text("search", "da")
    end.join

    assert_includes output, "client_search.labels.serach is not a known text"
    assert_includes output, "client_search.labels.da.serach is not a known text"
    assert_includes output, "client_search.labels.not a tag is not a text or a language"
  end

  def test_wrong_shapes_stop_the_build_with_the_config_key
    {
      "text" => /client_search\.labels must be a mapping/,
      { "search" => true } => /client_search\.labels\.search must be a text/,
      { "search" => { "other" => "x" } } => /search must be one text/,
      { "results" => { "one" => "x" } } => /results needs the plural form "other"/,
      { "results" => { "few" => "x", "lots" => "y" } } => /unknown plural forms: lots/,
      { "results" => { "other" => { "a" => "b" } } } => /results\.other must be a text/
    }.each do |raw, message|
      error = assert_raises(Error, raw.inspect) { with(raw) }

      assert_match message, error.message
      assert_kind_of Jekyll::Errors::FatalException, error
    end
  end
end
