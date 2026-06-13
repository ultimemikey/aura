# frozen_string_literal: true

module Aura
  module Core
    class Handler
      attr_reader :name, :block

      def initialize(name, block)
        @name = name.to_sym
        @block = block
      end

      def call(context, *args)
        context.instance_exec(*args, &@block)
      end
    end
  end
end
