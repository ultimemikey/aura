# frozen_string_literal: true

module Aura
  module Components
    class Context
      def initialize(parser, props = {}, slot_block = nil, &component_block)
        @parser = parser
        @props = props
        @slot_block = slot_block
        @component_block = component_block

        props.each do |name, value|
          instance_variable_set("@#{name}", value)
        end
      end

      def run
        instance_eval(&@component_block) if @component_block
      end

      def slot
        @parser.instance_eval(&@slot_block) if @slot_block
      end

      def method_missing(name, *args, &block)
        if @props.key?(name)
          @props[name]
        else
          @parser.send(name, *args, &block)
        end
      end

      def respond_to_missing?(_name, _private = false)
        true
      end
    end
  end
end