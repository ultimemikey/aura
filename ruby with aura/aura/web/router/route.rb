# frozen_string_literal: true

module Aura
  module Web
    module Router
      class Route
        attr_reader :pattern, :target

        def initialize(pattern, target)
          @pattern = pattern
          @target = target
        end
      end
    end
  end
end
