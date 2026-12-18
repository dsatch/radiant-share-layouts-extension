module RadiantLayouts
  # Renders a Rails view inside a Radiant layout, from share_layouts
  # (legacy/lib/share_layouts/helpers/action_view.rb). The view's output
  # becomes the page's body part and each content_for block a part of the
  # same name, so the layout's <r:content part="..." /> tags place them.
  # The page is the RailsPage at the request's path, if there is one, or
  # a new one. See Captures for the rules.
  module Helper
    def radiant_layout(name = @radiant_layout)
      page = find_page
      assign_attributes!(page, name)
      page.build_parts_from_hash!(extract_captures)
      page.render.html_safe
    end

    def assign_attributes!(page, name = @radiant_layout)
      page.layout = ::Layout.find_by(name:) || page.layout
      values = Captures.attributes(
        ivars: { title: @title, breadcrumb: @breadcrumb, breadcrumbs: @breadcrumbs },
        captures: content_for_captures.slice(:title, :breadcrumb, :breadcrumbs),
        page_title: page.title, page_breadcrumb: page.breadcrumb
      )
      page.title = values[:title]
      page.breadcrumb = values[:breadcrumb]
      page.breadcrumbs = values[:breadcrumbs]
      page.url = request.path
      page.slug = Captures.slug(page.url)
      page.published_at ||= Time.now
      page.request = request
      page.response = response
    end

    def extract_captures = Captures.parts(content_for_captures)

    def find_page
      page = begin
        ::Page.find_by_path(request.path)
      rescue StandardError
        nil
      end
      page.is_a?(::RailsPage) ? page : ::RailsPage.new(class_name: "RailsPage")
    end

    private

    # The content_for blocks that were given, as plain strings. (Rails 2
    # kept each as an @content_for_name variable; Rails 8 keeps them in
    # the view flow, which answers an empty string for any name.)
    def content_for_captures
      view_flow.content.transform_values(&:to_str).transform_keys(&:to_sym)
    end
  end
end
