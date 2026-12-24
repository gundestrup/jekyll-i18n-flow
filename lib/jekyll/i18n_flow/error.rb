# frozen_string_literal: true

module Jekyll
  module I18nFlow
    # A broken locale file or site override. Fatal, so Jekyll stops the build
    # with the message instead of publishing half-translated pages.
    class Error < Jekyll::Errors::FatalException; end
  end
end
