module RadiantLayouts
  # radiant_layout for Rails controllers, from share_layouts
  # (legacy/lib/share_layouts/controllers/action_controller.rb):
  #
  #   class AccountsController < ApplicationController
  #     radiant_layout "Main"
  #     # or
  #     radiant_layout { |controller| Radiant::Config["reader.layout"] }
  #   end
  #
  # The controller's views are then rendered inside that Radiant layout
  # (see Helper). An action can set @radiant_layout to choose another.
  # options are the same as Rails' layout's, such as only: and except:.
  module Controller
    extend ActiveSupport::Concern

    included do
      class_attribute :radiant_layout_source, instance_accessor: false
    end

    class_methods do
      def radiant_layout(name = nil, options = {}, &block)
        raise ArgumentError, "A layout name or block is required!" unless name || block

        self.radiant_layout_source = name || block
        before_action :set_radiant_layout
        layout "radiant", **options
      end
    end

    def set_radiant_layout
      @radiant_layout = self.class.radiant_layout_source
      @radiant_layout = @radiant_layout.call(self) if @radiant_layout.is_a?(Proc)
    end
  end
end
