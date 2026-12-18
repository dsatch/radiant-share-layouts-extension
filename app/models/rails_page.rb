# The page a Rails view is rendered as, inside a Radiant layout, from
# share_layouts (legacy/app/models/rails_page.rb). A RailsPage can also be
# saved in the page tree: Rails pages at or below its path are rendered as
# it, so they take its layout and parts and appear in its place in
# navigation. Its class name stays RailsPage, as the old site's pages
# table names it.
class RailsPage < Page
  display_name "Application"
  attr_accessor :breadcrumbs

  def find_by_url(url, live = true, clean = true)
    found_page = super
    if found_page.nil? || found_page.is_a?(FileNotFoundPage)
      url = clean_url(url) if clean
      self if url.start_with?(self.url)
    else
      found_page
    end
  end

  def url=(path)
    @url = path
  end

  def url
    @url || super
  end

  def build_parts_from_hash!(content)
    content.each do |k, v|
      (part(k) || parts.build(name: k.to_s, filter_id: "")).content = v
    end
  end

  # r:breadcrumbs gives a Rails view's own breadcrumbs, if it set any.
  alias_method "tag:old_breadcrumbs", "tag:breadcrumbs"
  tag "breadcrumbs" do |tag|
    if tag.locals.page.is_a?(RailsPage) && tag.locals.page.breadcrumbs
      tag.locals.page.breadcrumbs
    else
      render_tag("old_breadcrumbs", tag)
    end
  end
end
