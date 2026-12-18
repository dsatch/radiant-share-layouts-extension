module RadiantLayouts
  # The rules share_layouts used to turn a Rails page into a Radiant page,
  # from the old helper (legacy/lib/share_layouts/helpers/action_view.rb).
  # Plain Ruby, so they can be checked against the old code.
  module Captures
    module_function

    # The page parts from a view's content_for blocks: the action's own
    # output (:layout) is the body; :title and :breadcrumbs aren't parts.
    def parts(captures)
      captures.each_with_object({}) do |(name, content), parts|
        key = name.to_sym
        key = :body if key == :layout
        parts[key] = content unless key == :title || key == :breadcrumbs
      end
    end

    # The title, breadcrumb and breadcrumbs the page gets, from the
    # controller's @title, @breadcrumb and @breadcrumbs, the view's
    # content_for blocks, and what the page already has. As before, a
    # value that's set counts even if it's blank.
    def attributes(ivars:, captures:, page_title:, page_breadcrumb:)
      title = first_set(ivars[:title], captures[:title], page_title) || ""
      {
        title: title,
        breadcrumb: first_set(ivars[:breadcrumb], captures[:breadcrumb], page_breadcrumb) || title,
        breadcrumbs: first_set(ivars[:breadcrumbs], captures[:breadcrumbs])
      }
    end

    # The page's slug: the last part of the request path.
    def slug(path) = path.split("/").last

    def first_set(*values) = values.find { |value| value }
  end
end
