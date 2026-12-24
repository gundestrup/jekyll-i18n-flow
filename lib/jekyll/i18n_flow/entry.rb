# frozen_string_literal: true

module Jekyll
  module I18nFlow
    # One text: a string, or a mapping of plural categories to strings.
    module Entry
      PLURAL_CATEGORIES = %w[zero one two few many other].freeze
      PLACEHOLDER = /%\{(\w+)\}/

      module_function

      # @return [String, Hash{String => String}] the frozen text
      # @raise [Error] when the value is neither; `source` says where it is
      def build(value, source)
        case value
        when Hash then build_plural(value, source)
        when String, Numeric then value.to_s.freeze
        else raise Error, "#{source} must be a text (quote it if it is a word like yes or no)"
        end
      end

      def build_plural(value, source)
        forms = value.transform_keys(&:to_s)
        unknown = forms.keys - PLURAL_CATEGORIES
        raise Error, "#{source} has unknown plural forms: #{unknown.join(', ')}" if unknown.any?
        raise Error, "#{source} needs the plural form \"other\"" unless forms.key?("other")

        forms.to_h { |name, text| [name, build_form(text, "#{source}.#{name}")] }.freeze
      end

      def build_form(text, source)
        raise Error, "#{source} must be a text" if text.is_a?(Hash)

        build(text, source)
      end

      # Replaces %{name}. An unknown name stays visible in the output, so a
      # typo in a site's own text never breaks its build.
      def interpolate(text, values)
        text.gsub(PLACEHOLDER) { |match| values.fetch(Regexp.last_match(1).to_sym, match).to_s }
      end

      # @return [Array<String>] placeholder names used in a text or any form
      def placeholders(entry)
        texts = entry.is_a?(Hash) ? entry.values : [entry]
        # Linear: a match starts only at "%{", which \w cannot run across.
        # nosemgrep: ruby-redos-string-scan
        texts.flat_map { |text| text.scan(PLACEHOLDER).flatten }.uniq.sort
      end
    end
  end
end
