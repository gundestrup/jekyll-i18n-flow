# frozen_string_literal: true

module Jekyll
  module I18nFlow
    # Language tags: which one a page uses, and which ones it falls back to.
    module Language
      DEFAULT = "en"
      TAG = /\A[a-z]{2,8}(-[a-z0-9]{1,8})*\z/

      module_function

      # @return [String, nil] lowercase tag with dashes ("da_DK" -> "da-dk"),
      #   or nil when the value is not a language tag
      def normalize(value)
        tag = value.to_s.strip.downcase.tr("_", "-")
        tag if value.is_a?(String) && tag.match?(TAG)
      end

      # @return [Array<String>] the tag and its parents, most specific first:
      #   "zh-Hant-TW" -> ["zh-hant-tw", "zh-hant", "zh"]
      def candidates(value)
        parts = normalize(value).to_s.split("-")
        parts.length.downto(1).map { |length| parts.first(length).join("-") }
      end

      # The page's `lang`, then the site's `lang`, then English.
      # @param site [Jekyll::Site, nil]
      # @param page [#[], nil] page data, a page or a drop
      def resolve(site: nil, page: nil)
        normalize(page && page["lang"]) || normalize(site && site.config["lang"]) || DEFAULT
      end

      # The language of the page a Liquid tag or filter is rendering.
      # @param context [Liquid::Context]
      def for_context(context)
        resolve(site: context.registers[:site], page: context.registers[:page])
      end
    end
  end
end
