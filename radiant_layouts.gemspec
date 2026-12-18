require_relative "lib/radiant_layouts/version"

Gem::Specification.new do |spec|
  spec.name        = "radiant_layouts"
  spec.version     = RadiantLayouts::VERSION
  spec.authors     = [ "Michael Klett", "Jim Gay", "William Ross", "Tony Issakov", "Dirk Kelly", "Sean Cribbs", "Dean Satchell" ]
  spec.homepage    = "https://github.com/dsatch/radiant-share-layouts-extension"
  spec.summary     = "Radiant layouts for Rails controllers, and nested layouts, for Radiant CMS."
  spec.description = "The Radiant layouts extension (share_layouts and nested_layouts), on Rails 8."
  spec.license     = "MIT"

  spec.required_ruby_version = ">= 3.3"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config}/**/*", "lib/radiant_layouts.rb", "lib/radiant_layouts/**/*", "MIT-LICENSE", "README.md"]
  end
end
