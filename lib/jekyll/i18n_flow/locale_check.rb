# frozen_string_literal: true

module Jekyll
  module I18nFlow
    # Finds translation mistakes in a plugin's locale files. For the plugin's
    # own test suite, in any framework:
    #
    #   assert_empty Jekyll::I18nFlow::LocaleCheck.new(catalog).problems
    class LocaleCheck
      # Plural forms each language needs (Unicode CLDR). Spanish and French
      # also have "many", used for millions; it is optional here.
      PLURAL_FORMS = {
        "ar" => %w[zero one two few many other], "da" => %w[one other], "de" => %w[one other],
        "en" => %w[one other], "es" => %w[one other], "fr" => %w[one other],
        "hi" => %w[one other], "zh" => %w[other]
      }.freeze

      def initialize(catalog)
        @catalog = catalog
        @base = catalog.locale(Language::DEFAULT)
      end

      # @return [Array<String>] one line per problem; empty when all is well
      def problems
        @catalog.languages.flat_map do |language|
          texts = @catalog.locale(language)
          key_problems(language, texts) + text_problems(language, texts)
        end
      end

      private

      def key_problems(language, texts)
        (@base.keys - texts.keys).map { |key| "#{language}: #{key} is missing" } +
          (texts.keys - @base.keys).map { |key| "#{language}: #{key} is not in English" }
      end

      def text_problems(language, texts)
        texts.slice(*@base.keys).filter_map do |key, entry|
          problem = kind_problem(key, entry) || placeholder_problem(key, entry) ||
                    plural_problem(language, entry)
          "#{language}: #{key} #{problem}" if problem
        end
      end

      def kind_problem(key, entry)
        return if entry.is_a?(Hash) == @base[key].is_a?(Hash)

        entry.is_a?(Hash) ? "has plural forms, English has none" : "needs plural forms"
      end

      # "other" covers most numbers, so it must use every placeholder. The
      # rest may leave the number out ("one result") but not add names.
      def placeholder_problem(key, entry)
        expected = Entry.placeholders(@base[key])
        main = entry.is_a?(Hash) ? entry["other"] : entry
        return if Entry.placeholders(main) == expected &&
                  (Entry.placeholders(entry) - expected).empty?

        "must use the placeholders #{expected.inspect}"
      end

      def plural_problem(language, entry)
        return unless entry.is_a?(Hash)

        missing = PLURAL_FORMS.fetch(language.split("-").first, []) - entry.keys
        "lacks the plural forms #{missing.join(', ')}" if missing.any?
      end
    end
  end
end
