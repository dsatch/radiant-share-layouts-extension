# Runs the old layouts code on the cases and prints the results as JSON:
# the old share_layouts helper; the nested layout tags as the old sites
# had them ("site": the layouts extension's, then the nested_layouts
# extension's over them); and the layouts extension's alone with the one
# fix the port makes ("fixed": r:content_for_layout given the body part's
# name, as issue #6 meant).
root = ARGV.fetch(0)
require File.join(root, "test/support/stubs")
require File.join(root, "test/support/cases")
require File.join(root, "legacy/lib/share_layouts/helpers/action_view")
require File.join(root, "legacy/lib/nested_layouts/tags/core")
require File.join(root, "legacy/vendor_nested_layouts/lib/nested_layout_tags")

Page.send(:include, NestedLayouts::Tags::Core)
Page.send(:include, NestedLayoutTags)

source = File.read(File.join(root, "legacy/lib/nested_layouts/tags/core.rb"))
bug = "render_part(tag.locals.page.part('body'))"
raise "the old fallback has changed" unless source.scan(bug).size == 1
eval(source.sub(bug, "render_part('body')").sub("module Core", "module FixedCore"), TOPLEVEL_BINDING)
OtherPage.send(:include, NestedLayouts::Tags::FixedCore)

class OldView
  include ShareLayouts::Helpers::ActionView
  attr_reader :request, :response

  def initialize(ivars, captures, layout, path)
    ivars.each { |k, v| instance_variable_set("@#{k}", v) }
    captures.each { |k, v| instance_variable_set("@content_for_#{k}", v) }
    @radiant_layout = layout
    @request = Struct.new(:path).new(path)
    @response = "response"
  end
end

shared = Cases::SHARED.map do |ivars, captures, layout, found, path|
  Stubs.layouts(Cases::SHARED_LAYOUTS)
  Stubs.found_page(found)
  view = OldView.new(ivars, captures, layout, path)
  page = view.find_page
  view.assign_attributes!(page)
  page.build_parts_from_hash!(view.extract_captures)
  Stubs.describe(page).merge("request" => page.request.path)
end

nested = Cases::NESTED.map { |layout, body| Stubs.nested(Cases::NESTED_LAYOUTS, layout, body) }
fixed = Cases::NESTED.map { |layout, body| Stubs.nested(Cases::NESTED_LAYOUTS, layout, body, OtherPage) }
puts JSON.generate("shared" => shared, "site" => nested, "fixed" => fixed)
