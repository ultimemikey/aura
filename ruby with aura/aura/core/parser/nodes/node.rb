# frozen_string_literal: true

module Aura
  module Core
    # Base class for all AST nodes
    class Node
      attr_accessor :children, :parent

      def initialize
        @children = []
        @parent   = nil
      end

      def add(node)
        node.parent = self if node.respond_to?(:parent=)
        @children << node
        node
      end

      def leaf?
        @children.empty?
      end
    end
  end
end