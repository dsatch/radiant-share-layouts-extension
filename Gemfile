source "https://rubygems.org"

gemspec name: "radiant_layouts"

# Radiant on Rails 8, from its rails8 branch.
# Radiant isn't on rubygems.org as a Rails 8 gem yet. To use a local
# checkout instead: bundle config set --local local.radiant ../radiant
gem "radiant", github: "radiant/radiant", branch: "rails8"
gem "sqlite3", ">= 2.1"

gem "minitest", "~> 5.25"
gem "rake"

# Radiant renders tags with Radius; the tests use it to render the old
# and new tags side by side.
gem "radius", "~> 0.7"
