# frozen_string_literal: true

module Jekyll
  module I18nFlow
    # Reads a plugin's `locales/<language>.yml`: a flat mapping of text keys.
    # The file name is the language, so the file has no language key inside.
    module LocaleFile
      KEY = /\A[a-z][a-z0-9_]*\z/

      module_function

      # @return [Hash{String => Hash}] texts by normalized language
      def load_directory(directory)
        locales = Dir[File.join(directory, "*.yml")].to_h { |path| [language(path), load(path)] }
        return locales.freeze if locales.key?(Language::DEFAULT)

        raise Error, "no #{Language::DEFAULT}.yml in #{directory}"
      end

      def language(path)
        name = File.basename(path, ".yml")
        Language.normalize(name) || raise(Error, "#{path}: #{name.inspect} is not a language tag")
      end

      def load(path)
        texts = YAML.safe_load_file(path)
        raise Error, "#{path} must be a mapping of texts" unless texts.is_a?(Hash)

        texts.to_h { |key, value| [text_key(key, path), Entry.build(value, "#{path}: #{key}")] }
             .freeze
      rescue Psych::Exception => e
        raise Error, "#{path} is not valid YAML: #{e.message}"
      end

      def text_key(key, path)
        return key if key.is_a?(String) && key.match?(KEY)

        raise Error, "#{path}: #{key.inspect} is not a valid text key (use snake_case)"
      end
    end
  end
end
