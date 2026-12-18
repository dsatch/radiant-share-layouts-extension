require "rails/test_helper"

class NestedLayoutsTest < ActiveSupport::TestCase
  setup do
    @master = Layout.create!(name: "master", content: "<html><r:body class=\"x\"><r:content_for_layout /></r:body>[<r:layout />]</html>")
    @column = Layout.create!(name: "one column",
                             content: "<r:inside_layout name=\" master \"><div><r:content_for_layout /></div>" \
                                      "<r:if_layout name=\"^one\">is one</r:if_layout><r:unless_layout name=\"master\">not master</r:unless_layout>" \
                                      "{<r:layout />}</r:inside_layout>")
  end

  def page(layout, body = "BODY <r:title />")
    Page.new(title: "T", slug: "about", breadcrumb: "T", layout:).tap { _1.parts.build(name: "body", content: body) }
  end

  test "a layout inside another" do
    assert_equal %(<html><body id="about" class="one column x"><div>BODY T</div>is onenot master{one column}</body>[one column]</html>), page(@column).render
  end

  test "a page can use the outer layout directly: r:content_for_layout renders the body, or nothing" do
    assert_equal %(<html><body id="about" class="master x">BODY T</body>[master]</html>), page(@master).render
    bodyless = Page.new(title: "T", slug: "about", breadcrumb: "T", layout: @master)
    assert_equal %(<html><body id="about" class="master x"></body>[master]</html>), bodyless.render
  end

  test "r:layout in an outer layout names the page's own layout" do
    assert_equal "[one column]", page(@column).render[/\[[\w ]+\]/]
  end

  test "errors" do
    bad = Layout.create!(name: "bad", content: "<r:inside_layout name=\"nope\">x</r:inside_layout>")
    error = assert_raises(RadiantLayouts::NestedLayouts::TagError) { page(bad).render }
    assert_equal %{Error (nested_layouts): Parent layout "nope" not found for "inside_layout" tag}, error.message
    unnamed = Layout.create!(name: "unnamed", content: "<r:inside_layout>x</r:inside_layout>")
    error = assert_raises(RadiantLayouts::NestedLayouts::TagError) { page(unnamed).render }
    assert_equal %{Error (nested_layouts): "inside_layout" tag must contain a "name" attribute}, error.message
    nameless_if = Layout.create!(name: "if", content: "<r:if_layout>x</r:if_layout>")
    assert_raises(RadiantLayouts::NestedLayouts::TagError) { page(nameless_if).render }
  end

  test "every tag is on Page, from one set" do
    tags = Page.new.tags
    %w[inside_layout content_for_layout layout if_layout unless_layout body].each do
      assert_includes tags, _1
      assert_equal RadiantLayouts::NestedLayouts, Page.instance_method("tag:#{_1}").owner
    end
  end
end
