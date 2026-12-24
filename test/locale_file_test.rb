# frozen_string_literal: true

require "test_helper"

class LocaleFileTest < I18nFlowTest
  def assert_broken(message, **files)
    error = assert_raises(Error) { catalog_from(**files) }

    assert_match message, error.message
  end

  def test_english_is_required
    assert_broken(/no en\.yml/, da: "a: A")
  end

  def test_reports_broken_files
    assert_broken(/must be a mapping/, en: "- a")
    assert_broken(/must be a mapping/, en: "")
    assert_broken(/not valid YAML/, en: "a: [")
    assert_broken(/not valid YAML/, en: "a: !ruby/object:Object {}")
    assert_broken(/"Bad Key" is not a valid text key/, en: "Bad Key: x")
    assert_broken(/true is not a valid text key/, en: "yes: x")
    assert_broken(/a must be a text/, en: "a: no")
    assert_broken(/"not a tag" is not a language tag/, en: "a: A", "not a tag": "a: A")
  end

  # A bare `no:` key is false in YAML; as a file name it is safe.
  def test_norwegian_is_a_language
    assert_equal "Å", catalog_from(en: "a: A", no: "a: Å").text("a", "no")
  end
end
