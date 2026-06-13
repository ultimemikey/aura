# frozen_string_literal: true

module Aura
  module Components
    class Component
      attr_reader :name, :props, :block

      def initialize(name, props = {}, block = nil)
        @name = name.to_sym
        @props = props
        @block = block
      end
    end
  end
end