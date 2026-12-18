require "rails/test_helper"

class SharedPagesController < ActionController::Base
  prepend_view_path File.expand_path("views", __dir__)
  radiant_layout { |controller| controller.params[:layout] || "Main" }

  def show
    @title = params[:title] if params[:title]
    @breadcrumb = params[:breadcrumb] if params[:breadcrumb]
    @radiant_layout = params[:override] if params[:override]
  end
end

class NamedLayoutController < ActionController::Base
  prepend_view_path File.expand_path("views", __dir__)
  radiant_layout "Main", only: :show

  def show = render("shared_pages/show")
  def plain = render("shared_pages/show")
end

class ShareLayoutsTest < ActionDispatch::IntegrationTest
  MAIN = "<html><title><r:title /></title><main><r:content /></main><aside><r:content part=\"sidebar\" /></aside>" \
         "<nav><r:breadcrumb />|<r:breadcrumbs /></nav><r:slug /></html>"

  setup do
    Layout.create!(name: "Main", content: MAIN)
    Layout.create!(name: "Other", content: "other <r:content />")
  end

  def draw(&block)
    with_routing do |set|
      set.draw do
        get "/members/*rest", to: "shared_pages#show"
        get "/named/show", to: "named_layout#show"
        get "/named/plain", to: "named_layout#plain"
      end
      yield
    end
  end

  test "a Rails view renders inside the controller's Radiant layout" do
    draw do
      get "/members/welcome", params: { who: "Ann", title: "Welcome" }
      assert_response :success
      assert_equal "<html><title>Welcome</title><main><p>Hello Ann</p>\n</main><aside><em>side</em></aside>" \
                   "<nav>Welcome|Welcome</nav>welcome</html>\n", response.body, "the layout view adds a newline, as the Haml one did"
    end
  end

  test "the title comes from @title, then content_for :title, else blank; the breadcrumb defaults to the title" do
    draw do
      get "/members/a", params: { content_title: "From view" }
      assert_match "<title>From view</title>", response.body
      get "/members/a", params: { title: "From controller", content_title: "From view", breadcrumb: "Crumb" }
      assert_match "<title>From controller</title>", response.body
      assert_match "<nav>Crumb|", response.body
      get "/members/a"
      assert_match "<title></title>", response.body
    end
  end

  test "content_for :breadcrumbs replaces r:breadcrumbs" do
    draw do
      get "/members/a", params: { crumbs: 1, title: "T" }
      assert_match "<nav>T|<a>crumbs</a></nav>", response.body
    end
  end

  test "the block, or @radiant_layout, chooses the layout; with no such layout, just the body" do
    draw do
      get "/members/a", params: { layout: "Other" }
      assert_equal "other <p>Hello you</p>\n\n", response.body
      get "/members/a", params: { override: "Other" }
      assert_equal "other <p>Hello you</p>\n\n", response.body
      get "/members/a", params: { layout: "Missing" }
      assert_equal "<p>Hello you</p>\n\n", response.body
    end
  end

  test "a layout name, and Rails' layout options" do
    draw do
      get "/named/show"
      assert_match "<html><title></title><main><p>Hello you</p>", response.body
      get "/named/plain"
      assert_equal "<p>Hello you</p>\n", response.body, "only: :show"
    end
  end

  test "radiant_layout needs a name or a block" do
    assert_raises(ArgumentError) { Class.new(ActionController::Base) { radiant_layout } }
  end

  test "a RailsPage in the tree gives Rails pages under it its layout, parts and place" do
    home = Page.create!(title: "Home", slug: "/", breadcrumb: "Home", status_id: 100, layout: Layout.find_by(name: "Main"))
    section = RailsPage.create!(title: "Members area", slug: "members", breadcrumb: "Members", status_id: 100, parent: home,
                                layout: Layout.create!(name: "Section", content: "section <r:title />: <r:content /> <r:content part=\"extra\" /> <r:breadcrumbs />"))
    section.parts.create!(name: "extra", content: "<b>extra</b>")
    assert_equal "RailsPage", section.reload.class_name
    assert_instance_of RailsPage, Page.find(section.id)

    draw do
      get "/members/deep/page", params: { layout: "Missing", title: "Deep" }
      assert_equal %(section Deep: <p>Hello you</p>\n <b>extra</b> <a href="/">Home</a> &gt; Members\n), response.body, "the saved page's breadcrumb"
      get "/members/deep/page", params: { title: "Deep" }
      assert_match %r{\A<html><title>Deep</title>}, response.body, "a layout the controller names wins"
    end
  end
end
