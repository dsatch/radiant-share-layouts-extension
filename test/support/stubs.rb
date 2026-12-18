# Stand-ins for the Radiant classes the layouts code uses, so the old code
# (legacy/) and the new (lib/) can run side by side on the same cases,
# without Rails. Each run loads one of them over these.
require "json"
require "radius"
require "active_support"
require "active_support/core_ext/object/blank"

module Radiant
  # Radiant's Taggable: each tag is a "tag:name" method.
  module Taggable
    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def desc(_text) = nil
      def tag(name, &block) = define_method("tag:#{name}", &block)
    end
  end
end

class Layout
  attr_reader :name, :content

  def initialize(name, content) = (@name, @content = name, content)

  def self.all = @all ||= {}
  def self.find_by_name(name) = all[name]
  def self.find_by(name:) = all[name]
end

class Part
  attr_accessor :name, :content

  def initialize(name, content) = (@name, @content = name, content)
end

# A page, rendered as Radiant renders one: one Radius context for the
# whole render, whose tags are the page's "tag:" methods.
class BasePage
  attr_accessor :layout, :slug, :title, :breadcrumb, :breadcrumbs, :url, :published_at, :request, :response, :parts

  def initialize(attrs = {})
    @parts = []
    attrs.each { |k, v| public_send(:"#{k}=", v) }
  end

  def part(name) = parts.find { _1.name == name.to_s }
  def render = layout ? parse(layout.content) : render_part(:body)
  def render_part(name) = (p = part(name)) ? parse(p.content) : ""
  def render_snippet(snippet) = parse(snippet.content)

  def build_parts_from_hash!(content)
    content.each { |k, v| (part(k) || (parts << Part.new(k.to_s, nil)).last).content = v }
  end

  def parse(text)
    @parser ||= begin
      page = self
      context = Radius::Context.new
      context.globals.page = page
      page.class.instance_methods.grep(/\Atag:/).each do |m|
        context.define_tag(m.to_s.delete_prefix("tag:")) { |tag| page.send(m, tag) }
      end
      context.globals.page = page
      Radius::Parser.new(context, tag_prefix: "r")
    end
    @parser.context.globals.page = self
    @parser.parse(text)
  end

  def self.found = Page.instance_variable_get(:@found)
  def self.found=(page)
    @found = page
  end

  def self.find_by_url(_path) = found == :raise ? raise("no root page") : found
  def self.find_by_path(path) = find_by_url(path)
end

class Page < BasePage; end

# A second kind of page, so the old code can be run with another set of
# tags.
class OtherPage < BasePage; end

class RailsPage < Page
  def initialize(attrs = {})
    attrs = attrs.dup
    @class_name = attrs.delete(:class_name)
    super
  end
end

# Builds the world for one case and describes the page a helper produced.
module Stubs
  module_function

  def layouts(list)
    Layout.all.clear
    list.each { |name, content| Layout.all[name] = Layout.new(name, content) }
  end

  def found_page(spec)
    Page.found =
      case spec
      when nil then nil
      when "raise" then :raise
      else
        klass = spec["rails"] ? RailsPage : Page
        klass.new(title: spec["title"], breadcrumb: spec["breadcrumb"], layout: Layout.all[spec["layout"]]).tap do |p|
          (spec["parts"] || {}).each { |n, c| p.parts << Part.new(n, c) }
        end
      end
  end

  def describe(page)
    { "found" => page.equal?(Page.found), "layout" => page.layout&.name, "title" => page.title,
      "breadcrumb" => page.breadcrumb, "breadcrumbs" => page.breadcrumbs, "url" => page.url, "slug" => page.slug,
      "published" => !page.published_at.nil?, "request" => page.request, "response" => page.response,
      "parts" => page.parts.to_h { [_1.name, _1.content] } }
  end

  # The nested layout cases: layouts, then a page's layout and body.
  def nested(layout_list, page_layout, body, page_class = Page)
    layouts(layout_list)
    page = page_class.new(slug: "about/", layout: Layout.all[page_layout])
    page.parts << Part.new("body", body) if body
    page.render
  rescue StandardError => e
    "#{e.class.name.split('::').last}: #{e.message}"
  end
end
