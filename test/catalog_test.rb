# frozen_string_literal: true

require "test_helper"

class CatalogTest < I18nFlowTest
  def test_lists_shipped_languages
    assert_equal %w[da de de-at en], catalog.languages
  end

  def test_returns_text_in_the_language
    assert_equal "Søg", catalog.text("search", "da")
    assert_equal "Search", catalog.text(:search, "en")
  end

  def test_region_falls_back_to_its_language
    assert_equal "Søg", catalog.text("search", "da-DK")
    assert_equal "Suche", catalog.text("search", "de_AT")
    assert_equal "Weiterlesen", catalog.text("read_more", "de-AT")
  end

  def test_missing_text_and_unknown_language_fall_back_to_english
    assert_equal "Read more", catalog.text("read_more", "da")
    assert_equal "Search", catalog.text("search", "ja")
    assert_equal "Search", catalog.text("search", nil)
  end

  def test_fills_placeholders_and_leaves_unknown_ones
    assert_equal "Skriv mindst 3 tegn.", catalog.text("min_chars", "da", count: 3)
    assert_equal "Type at least %{count} characters.", catalog.text("min_chars", "en")
  end

  def test_replacement_values_are_not_expanded_again
    assert_equal 'Type at least %{count} \0 characters.',
                 catalog.text("min_chars", "en", count: '%{count} \0')
  end

  def test_unknown_key_and_plural_key_are_programming_errors
    assert_raises(KeyError) { catalog.text("nope", "da") }
    error = assert_raises(ArgumentError) { catalog.text("results", "da") }

    assert_match(/plural/, error.message)
  end

  def test_table_has_every_key_and_survives_json
    table = catalog.table("da")

    assert_equal %w[min_chars read_more results search], table.keys.sort
    assert_equal({ "one" => "1 resultat", "other" => "%{count} resultater" }, table["results"])
    assert_equal "Read more", table["read_more"]
    assert_equal table, JSON.parse(JSON.generate(table))
    assert_predicate table, :frozen?
  end

  def test_leaves_the_global_i18n_settings_alone
    before = [I18n.load_path.dup, I18n.locale, I18n.config.available_locales.to_a]
    Catalog.new(LOCALES).text("search", "da")

    assert_equal before, [I18n.load_path, I18n.locale, I18n.config.available_locales.to_a]
    assert_equal "aero", Jekyll::Utils.slugify("Ærø", mode: "latin")
  end
end
