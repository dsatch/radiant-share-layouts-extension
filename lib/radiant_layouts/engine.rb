require "radiant/extension"
require "radiant_layouts/controller"
require "radiant_layouts/helper"

module RadiantLayouts
  # The layouts extension as a Radiant extension (Rails engine): Rails
  # controllers can render inside Radiant layouts (share_layouts), and
  # layouts can be nested (nested_layouts).
  class Engine < Rails::Engine
    include Radiant::Extension

    extension_name "Layouts"
    description    "Rails controllers rendered inside Radiant layouts, and " \
                   "layouts nested inside other layouts."
    version        RadiantLayouts::VERSION
    url            "https://github.com/dsatch/radiant-share-layouts-extension"

    # Where the extension reaches into Rails and Radiant:
    # - every controller gains radiant_layout, and every view the helper
    #   that renders it (RadiantLayouts::Controller, RadiantLayouts::Helper);
    # - RailsPage, the page a Rails view is rendered as, is a ::Page;
    # - the nested layout tags are added to ::Page.
    initializer "radiant_layouts.controllers" do
      ActiveSupport.on_load(:action_controller) { include RadiantLayouts::Controller }
      ActiveSupport.on_load(:action_view) { include RadiantLayouts::Helper }
    end

    config.to_prepare do
      require "radiant_layouts/nested_layouts"
      ::Page.include(RadiantLayouts::NestedLayouts) unless ::Page < RadiantLayouts::NestedLayouts
    end
  end
end
