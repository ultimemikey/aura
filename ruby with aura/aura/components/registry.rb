# frozen_string_literal: true

module Aura
  module Components
    class Registry
      def initialize
        @components = {}
      end

      def register(name, component)
        @components[name.to_sym] = component
      end

      def find(name)
        @components[name.to_sym]
      end

      def exists?(name)
        @components.key?(name.to_sym)
      end

      def all
        @components
      end
    end
  end
end