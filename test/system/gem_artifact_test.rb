# frozen_string_literal: true

require "test_helper"
require "bundler"
require "rubygems/package"

# Verifies the packaged artifact, not just lib/: builds a site with a small
# plugin that uses the extracted gem. Run via `rake test:system`.
class GemArtifactTest < Minitest::Test
  GEMSPEC = File.join(PROJECT_ROOT, "jekyll-i18n-flow.gemspec")
  PLUGIN = <<~RUBY
    require "jekyll-i18n-flow"

    class HelloTag < Liquid::Tag
      TEXTS = Jekyll::I18nFlow::Catalog.new(File.expand_path("../locales", __dir__))

      def render(context)
        labels = context.registers[:site].config["labels"]
        TEXTS.with_overrides(labels)
             .text("search", Jekyll::I18nFlow::Language.for_context(context))
      end
    end
    Liquid::Template.register_tag("hello", HelloTag)
  RUBY

  def setup
    @tmp = Dir.mktmpdir
    @gem_path = File.join(@tmp, "jekyll-i18n-flow.gem")
    Dir.chdir(PROJECT_ROOT) do
      system("gem", "build", GEMSPEC, "--output", @gem_path, out: File::NULL, exception: true)
    end
  end

  def teardown
    FileUtils.remove_entry(@tmp)
  end

  def test_package_contents_and_metadata
    spec = Gem::Package.new(@gem_path).spec
    libraries = Dir[File.join(PROJECT_ROOT, "lib/**/*.rb")]
                .map { |path| path.delete_prefix("#{PROJECT_ROOT}/") }

    assert_empty (libraries + %w[README.md LICENSE.txt CHANGELOG.md]) - spec.files
    assert_equal %w[bigdecimal jekyll], spec.runtime_dependencies.map(&:name)
  end

  def test_tag_follows_page_language_in_layouts_and_includes
    installed = File.join(@tmp, "installed")
    Gem::Package.new(@gem_path).extract_files(installed)
    FileUtils.cp GEMSPEC, installed
    site = File.join(@tmp, "site")
    write_site(site, installed)
    build_site(site)

    assert_equal "Søg|Søg|Søg", read_page(site, "index.html")
    assert_equal "Find|Find|Find", read_page(site, "en.html")
  end

  private

  def write_site(site, gem_path)
    {
      "Gemfile" => "source \"https://rubygems.org\"\ngem \"jekyll\"\n" \
                   "gem \"jekyll-i18n-flow\", path: \"#{gem_path}\"\n",
      "_config.yml" => "lang: da\nlabels: { en: { search: Find } }\n",
      "_plugins/hello.rb" => PLUGIN,
      "_includes/hello.html" => "{% hello %}",
      "_layouts/default.html" => "{% hello %}|{{ content }}",
      "index.html" => "---\nlayout: default\n---\n{% hello %}|{% include hello.html %}",
      "en.html" => "---\nlayout: default\nlang: en\n---\n{% hello %}|{% include hello.html %}"
    }.each do |name, content|
      path = File.join(site, name)
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, content)
    end
    FileUtils.cp_r LOCALES, File.join(site, "locales")
  end

  def build_site(site)
    Bundler.with_unbundled_env do
      Dir.chdir(site) do
        system("bundle", "install", "--quiet", exception: true)
        system("bundle", "exec", "jekyll", "build", "--quiet", exception: true)
      end
    end
  end

  def read_page(site, name)
    File.read(File.join(site, "_site", name)).strip
  end
end
