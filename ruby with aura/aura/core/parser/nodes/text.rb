# frozen_string_literal: true

module Aura
  module Core
    # Leaf text node
    class Text < Node
      attr_accessor :value

      def initialize(value)
        super()
        @value = value.to_s
      end

      def leaf?
        true
      end
    end
  end
end