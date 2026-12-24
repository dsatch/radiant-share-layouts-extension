module RadiantLayouts
  # The layouts extension's nested layout tags
  # (legacy/lib/nested_layouts/tags/core.rb), which took over the older
  # nested_layouts extension's (legacy/vendor_nested_layouts).
  #
  # Fix (Dean, 19 Dec 2026): r:content_for_layout with nothing nested
  # renders the body part, or nothing if there's none, like r:content.
  # The old tag was given the part instead of its name, so it always
  # rendered nothing, and the old sites loaded the nested_layouts
  # extension after this one to get the body back. That replaced
  # r:inside_layout too, which didn't remember the page's own layout, so
  # r:layout, r:if_layout, r:unless_layout and r:body in an outer layout
  # named the outer layout. With one set of tags they name the page's.
  module NestedLayouts
    include Radiant::Taggable

    class TagError < StandardError; end

    desc %{
      Renders the contents of the tag inside another, "parent" layout, chosen by the @name@
      attribute. They take the place of the @<r:content_for_layout />@ tag in the parent layout.
      This tag is for layouts, and should only appear once in each.

      *Usage:*

      <pre><code><r:inside_layout name="master">
        <div id="main-column">
          <r:content_for_layout />
        </div>
      </r:inside_layout></code></pre>
    }
    tag "inside_layout" do |tag|
      if (name = tag.attr["name"])
        tag.globals.nested_layouts_content_stack ||= []
        tag.globals.nested_layouts_layout_stack ||= []

        # Remember the original layout to support the +layout+ tag
        tag.globals.page_original_layout ||= tag.globals.page.layout

        name = name.strip
        if (layout = ::Layout.find_by(name:))
          tag.globals.nested_layouts_layout_stack << name
          tag.globals.nested_layouts_content_stack << tag.expand
          tag.globals.page.layout = layout
          tag.globals.page.render
        else
          raise TagError, %{Error (nested_layouts): Parent layout "#{name}" not found for "inside_layout" tag}
        end
      else
        raise TagError, %{Error (nested_layouts): "inside_layout" tag must contain a "name" attribute}
      end
    end

    desc %{
      Marks where a parent layout shows the contents of a layout nested in it with
      @<r:inside_layout>@. If a page uses the parent layout itself, this tag renders the page's
      body, as @<r:content />@ does. It is for layouts.

      *Usage:*

      <pre><code><html>
        <body>
          <r:content_for_layout />
        </body>
      </html></code></pre>
    }
    tag "content_for_layout" do |tag|
      tag.globals.nested_layouts_content_stack ||= []
      tag.globals.nested_layouts_content_stack.pop || tag.globals.page.render_part("body")
    end

    desc %{
      Renders the name of the current page's layout, even inside a parent layout. Useful as an id
      or class for stylesheets.

      *Usage:*

      <pre><code><body id="<r:layout />"></code></pre>
    }
    tag "layout" do |tag|
      current_layout_name(tag)
    end

    desc %{
      Renders the contained elements only if the name of the page's layout matches the regular
      expression in the @name@ attribute. It can match any part of the name, so @main@ is also
      for "main wide"; use @^main$@ for "main" alone. Capitals matter.

      *Usage:*

      <pre><code><r:if_layout name="^(parent|parent_of_child)$">
        one of those layouts
      </r:if_layout></code></pre>
    }
    tag "if_layout" do |tag|
      tag.expand if is_current_layout(tag)
    end

    desc %{
      Renders the contained elements unless the name of the page's layout matches the regular
      expression in the @name@ attribute, which works as on @<r:if_layout>@.

      *Usage:*

      <pre><code><r:unless_layout name="^parent$">
        not the parent layout
      </r:unless_layout></code></pre>
    }
    tag "unless_layout" do |tag|
      tag.expand unless is_current_layout(tag)
    end

    desc %{
      Renders the HTML @body@ element with the page's slug as its id and the name of the page's
      layout as its class, so that stylesheets can tell pages and layouts apart. The @class@
      attribute adds another class.

      *Usage:*

      <pre><code><r:body [class="name"]>...</r:body></code></pre>
    }
    tag "body" do |tag|
      %{<body id="#{tag.locals.page.slug.gsub('/', '')}" class="#{current_layout_name(tag)}#{tag.attr['class'].present? ? " #{tag.attr['class']}" : nil}">#{tag.expand}</body>}
    end

    protected

    def current_layout_name(tag)
      if (layout = tag.globals.page_original_layout)
        layout.name
      elsif (layout = tag.globals.page.layout)
        layout.name
      else
        ""
      end
    end

    def is_current_layout(tag)
      if tag.attr["name"].nil?
        raise TagError, %{Error (nested_layouts): "if_layout" tag must contain a "name" attribute}
      end

      layout = tag.globals.page_original_layout || tag.globals.page.layout
      search = /#{tag.attr['name']}/

      (layout.name =~ search).present?
    end
  end
end
