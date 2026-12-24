# frozen_string_literal: true

require "test_helper"

class LocaleCheckTest < I18nFlowTest
  EN = <<~YAML
    a: "Hi %{name}"
    n: { one: one, other: "%{count} many" }
  YAML

  def problems(**files)
    LocaleCheck.new(catalog_from(en: EN, **files)).problems
  end

  def test_complete_locales_have_no_problems
    assert_empty problems(
      da: "a: Hej %{name}\nn: { one: en, other: \"%{count} flere\" }",
      zh: "a: \"%{name}\"\nn: { other: \"%{count}\" }"
    )
  end

  def test_reports_missing_and_unknown_keys
    assert_equal ["da: n is missing", "da: b is not in English"],
                 problems(da: "a: \"%{name}\"\nb: B")
  end

  def test_reports_placeholder_mistakes
    assert_equal ['da: a must use the placeholders ["name"]',
                  'da: n must use the placeholders ["count"]'],
                 problems(da: "a: Hej %{navn}\nn: { one: \"%{x}\", other: \"%{count}\" }")
  end

  def test_reports_text_and_plural_mix_ups
    assert_equal ["da: a has plural forms, English has none", "da: n needs plural forms"],
                 problems(da: "a: { other: x }\nn: x")
  end

  def test_reports_missing_plural_forms_for_the_language
    assert_equal ["ar-eg: n lacks the plural forms zero, two, few, many"],
                 problems("ar-EG": "a: \"%{name}\"\nn: { one: x, other: \"%{count}\" }")
  end

  def test_languages_without_known_rules_only_need_other
    assert_empty problems(ja: "a: \"%{name}\"\nn: { other: \"%{count}\" }")
  end
end
