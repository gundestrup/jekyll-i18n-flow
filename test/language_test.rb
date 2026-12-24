# frozen_string_literal: true

require "test_helper"

class LanguageTest < I18nFlowTest
  def test_normalizes_case_and_separator
    assert_equal "da-dk", Language.normalize("da_DK")
    assert_equal "da", Language.normalize(" DA ")
  end

  def test_rejects_values_that_are_not_language_tags
    [nil, false, true, 1, "", "d", "../da", "da dk", "da\nx", %w[da], { "da" => 1 }].each do |value|
      assert_nil Language.normalize(value), value.inspect
    end
  end

  def test_candidates_go_from_specific_to_general
    assert_equal %w[zh-hant-tw zh-hant zh], Language.candidates("zh-Hant-TW")
    assert_empty Language.candidates(nil)
  end

  def test_page_beats_site_beats_english
    site = make_site("lang" => "da")

    assert_equal "de", Language.resolve(site: site, page: { "lang" => "de" })
    assert_equal "da", Language.resolve(site: site, page: {})
    assert_equal "da", Language.resolve(site: site, page: { "lang" => false })
    assert_equal "en", Language.resolve(site: make_site, page: {})
    assert_equal "en", Language.resolve
  end

  def test_reads_the_language_from_a_liquid_context
    context = Liquid::Context.new
    context.registers[:site] = make_site("lang" => "da")

    assert_equal "da", Language.for_context(context)

    context.registers[:page] = { "lang" => "en" }

    assert_equal "en", Language.for_context(context)
  end
end
