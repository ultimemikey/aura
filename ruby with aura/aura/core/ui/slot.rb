# frozen_string_literal: true

require_relative "../parser/nodes/node"

module Aura
  module Core
    module UI
      class Slot < Node
        attr_reader :name

        def initialize(name = :content)
          super()
          @name = name.to_sym
        end
      end
    end
  end
end
