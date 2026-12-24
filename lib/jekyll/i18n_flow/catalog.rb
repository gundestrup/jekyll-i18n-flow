# frozen_string_literal: true

module Jekyll
  module I18nFlow
    # A plugin's texts in every language it ships, plus the site's overrides.
    # Keeps its own data: Ruby's global I18n settings are shared with Jekyll
    # and other plugins, and are neither read nor changed.
    class Catalog
      # @param directory [String] the plugin's folder of `<language>.yml` files
      def initialize(directory)
        @locales = LocaleFile.load_directory(directory)
        apply_overrides(nil, "labels")
      end

      # @param raw [Hash, nil] the site's texts, as configured
      # @param source [String] their config key, for messages
      # @return [Catalog] a copy that prefers the site's texts
      def with_overrides(raw, source: "labels")
        dup.tap { |copy| copy.apply_overrides(raw, source) }
      end

      # @return [Array<String>] shipped languages
      def languages
        @locales.keys.sort
      end

      # @return [Hash] the plugin's own texts for one shipped language
      def locale(language)
        @locales.fetch(Language.normalize(language))
      end

      # One text, not HTML-escaped.
      # @param values [Hash{Symbol => Object}] replacements for %{name}
      # @raise [KeyError] for a key the plugin does not define
      def text(key, language, **values)
        entry = table(language).fetch(key.to_s)
        raise ArgumentError, "#{key} has plural forms; read it from #table" if entry.is_a?(Hash)

        Entry.interpolate(entry, values)
      end

      # Every text for one language, gaps filled with English. Ready for
      # JSON, so a plugin's JavaScript gets the same texts as its Ruby.
      # @return [Hash{String => String, Hash}]
      def table(language)
        candidates = Language.candidates(language)
        candidates = [Language::DEFAULT] if candidates.empty?
        @tables[candidates.first] ||= layers(candidates.reverse).reduce({}, :merge).freeze
      end

      protected

      def apply_overrides(raw, source)
        @overrides = Overrides.new(raw, base: @locales.fetch(Language::DEFAULT), source: source)
        @tables = {}
      end

      private

      # Later layers win: English, the page's language, the site's shared
      # texts, the site's texts for that language.
      def layers(languages)
        [
          @locales.fetch(Language::DEFAULT),
          @overrides.for_language(Language::DEFAULT),
          *languages.map { |language| @locales.fetch(language, {}) },
          @overrides.shared,
          *languages.map { |language| @overrides.for_language(language) }
        ]
      end
    end
  end
end
