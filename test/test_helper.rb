# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

unless ENV["COVERAGE"] == "false"
  require "simplecov"
  if ENV["CI"]
    require "simplecov-cobertura"
    SimpleCov.formatter SimpleCov::Formatter::MultiFormatter.new(
      [SimpleCov::Formatter::CoberturaFormatter, SimpleCov::Formatter::JSONFormatter]
    )
  end
  SimpleCov.start do
    command_name ENV.fetch("COVERAGE_RUN", "Unit Tests")
    enable_coverage :branch
    cover "lib/**/*.rb"
    minimum_coverage line: 98, branch: 90 if ENV["CI"]
  end
end

PROJECT_ROOT = File.expand_path("..", __dir__)
LOCALES = File.expand_path("fixtures/locales", __dir__)

require "jekyll-i18n-flow"
require "fileutils"
require "minitest/autorun"
require "tmpdir"

# Jekyll writes a cache folder into the source, so keep it out of the repo.
SITE_SOURCE = Dir.mktmpdir("i18n_flow")
Minitest.after_run { FileUtils.remove_entry(SITE_SOURCE) }

class I18nFlowTest < Minitest::Test
  include Jekyll::I18nFlow

  def catalog
    @catalog ||= Catalog.new(LOCALES)
  end

  # A catalog from inline YAML: catalog_from(en: "a: A", da: "a: Å")
  def catalog_from(**files)
    Dir.mktmpdir do |directory|
      files.each { |name, yaml| File.write(File.join(directory, "#{name}.yml"), yaml) }
      Catalog.new(directory)
    end
  end

  def make_site(config = {})
    Jekyll::Site.new(Jekyll.configuration(
                       { "source" => SITE_SOURCE, "destination" => File.join(SITE_SOURCE, "_site"),
                         "quiet" => true, "disable_disk_cache" => true }.merge(config)
                     ))
  end

  # @return [Array<String>] warnings logged while the block runs
  def warnings
    original = Jekyll.logger.writer
    io = StringIO.new
    Jekyll.logger = Logger.new(io)
    yield
    io.string.lines
  ensure
    Jekyll.logger = original
  end
end
