# Boots Radiant, from the radiant gem, with this extension loaded, on an
# empty database. The database is a file in a temporary folder (an
# in-memory one would be a separate database for each connection),
# removed when the tests finish.
require "tmpdir"
require "fileutils"
ENV["RAILS_ENV"] = "test"
database_dir = Dir.mktmpdir("radiant_layouts_test")
at_exit { FileUtils.remove_entry(database_dir) }
ENV["DATABASE_URL"] = "sqlite3:#{database_dir}/test.sqlite3"

radiant = Gem.loaded_specs.fetch("radiant").full_gem_path
require File.join(radiant, "config/environment")

# Radiant's tables. Rails' own test schema upkeep is turned off, since it
# would reload the schema again.
ActiveRecord.maintain_test_schema = false
ActiveRecord::Schema.verbose = false
load File.join(radiant, "db/schema.rb")

require "rails/test_help"
