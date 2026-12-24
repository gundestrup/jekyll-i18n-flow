# frozen_string_literal: true

module Jekyll
  module I18nFlow
    # A site's own texts from `_config.yml`: one set for every language, one
    # set per language, or both. A key the plugin knows is a text; any other
    # key holding a mapping is a language.
    class Overrides
      # @return [Hash] texts that apply to every language
      attr_reader :shared

      # @param raw [Hash, nil] the configured value
      # @param base [Hash] the plugin's English texts, which define the keys
      # @param source [String] the config key, for messages
      def initialize(raw, base:, source:)
        @base = base
        @source = source
        @shared = {}
        @by_language = {}
        return if raw.nil?
        raise Error, "#{source} must be a mapping" unless raw.is_a?(Hash)

        raw.each { |key, value| add(key.to_s, value) }
      end

      # @return [Hash] texts for exactly this normalized language
      def for_language(language)
        @by_language.fetch(language, {})
      end

      private

      def add(key, value)
        if value.is_a?(Hash) && !@base.key?(key)
          add_language(key, value)
        else
          store(@shared, key, value, "#{@source}.#{key}")
        end
      end

      def add_language(name, texts)
        language = Language.normalize(name)
        return warn_ignored("#{@source}.#{name}", "is not a text or a language") unless language

        target = (@by_language[language] ||= {})
        texts.each { |key, value| store(target, key.to_s, value, "#{@source}.#{name}.#{key}") }
      end

      def store(target, key, value, source)
        return warn_ignored(source, "is not a known text") unless @base.key?(key)
        return if value.nil? || value == ""

        entry = Entry.build(value, source)
        if entry.is_a?(Hash) && @base[key].is_a?(String)
          raise Error, "#{source} must be one text, not plural forms"
        end

        target[key] = entry
      end

      def warn_ignored(source, reason)
        Jekyll.logger.warn("i18n_flow:", "#{source} #{reason}; ignored")
      end
    end
  end
end
