# frozen_string_literal: true

module Aura
  module Core
    class State
      def initialize
        @variables = {}
      end

      def get(name)
        @variables[name.to_sym]
      end

      def set(name, value)
        @variables[name.to_sym] = value
      end

      def all
        @variables
      end

      def load(hash)
        return unless hash.is_a?(Hash)
        hash.each do |k, v|
          set(k, v)
        end
      end
    end
  end
end
