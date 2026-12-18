require "test_helper"
require "support/stubs"
require "support/cases"
require "radiant_layouts/captures"
require "radiant_layouts/helper"
require "radiant_layouts/nested_layouts"

# Runs the old code (legacy/) in a separate Ruby, and the new on the same
# stand-ins here, and compares them case by case.
class OldAndNewTest < Minitest::Test
  Page.include(RadiantLayouts::NestedLayouts)

  # The new helper, with Rails' view flow given the content_for blocks.
  class NewView
    include RadiantLayouts::Helper
    attr_reader :request, :response, :view_flow

    def initialize(ivars, captures, layout, path)
      ivars.each { |k, v| instance_variable_set("@#{k}", v) }
      @view_flow = Struct.new(:content).new(captures.transform_keys(&:to_sym))
      @radiant_layout = layout
      @request = Struct.new(:path).new(path)
      @response = "response"
    end
  end

  def old = @@old ||= begin
    out, err, status = Open3.capture3(RbConfig.ruby, File.join(ROOT, "test/support/run_old.rb"), ROOT)
    assert status.success?, err
    JSON.parse(out)
  end

  def test_rails_views_become_the_same_pages
    Cases::SHARED.each_with_index do |(ivars, captures, layout, found, path), i|
      Stubs.layouts(Cases::SHARED_LAYOUTS)
      Stubs.found_page(found)
      view = NewView.new(ivars, captures, layout, path)
      page = view.find_page
      view.assign_attributes!(page)
      page.build_parts_from_hash!(view.extract_captures)
      assert_equal old["shared"][i], Stubs.describe(page).merge("request" => page.request.path), "case #{i}"
    end
  end

  # The layouts extension's tags, with the issue #6 fix (Dean, 19 Dec
  # 2026), in place of the two sets the old sites loaded.
  def test_nested_layouts_render_as_the_layouts_extension_with_the_fix
    Cases::NESTED.each_with_index do |(layout, body), i|
      assert_equal old["fixed"][i], Stubs.nested(Cases::NESTED_LAYOUTS, layout, body), "case #{i}: #{layout}"
    end
  end

  # What changes from the old sites' pages.
  def test_what_changes_from_the_old_sites
    site, fixed = old["site"], old["fixed"]
    changed = (0...site.size).reject { site[_1] == fixed[_1] }.map { Cases::NESTED[_1] }
    assert_equal [["one", "BODY"], ["inner", "BODY"], ["bodyless", nil]], changed

    # In an outer layout, r:layout and r:body name the page's own layout.
    assert_equal %(<html><body id="about" class="master x"><div>BODY</div>is onenot master{one}</body>[master]</html>), site[0]
    assert_equal %(<html><body id="about" class="one x"><div>BODY</div>is onenot master{one}</body>[one]</html>), fixed[0]
    # A layout used directly by a page with no body part renders nothing
    # there instead of failing.
    assert_match(/\ANoMethodError: undefined method [`']content' for nil/, site[9])
    assert_equal "", fixed[9]
    # The body still renders when nothing is nested.
    assert_equal %(<html><body id="about" class="master x">BODY</body>[master]</html>), fixed[1]
  end

  def test_the_cases_cover_what_they_should
    shared = old["shared"]
    assert shared.any? { _1["found"] }, "a RailsPage found in the tree"
    assert shared.any? { !_1["found"] && _1["layout"].nil? }, "no layout"
    assert shared.any? { _1["title"] == "" }, "a blank title"
    assert old["fixed"].count { _1.start_with?("TagError") } >= 4
  end
end
