# frozen_string_literal: true

module Aura
  module Core
    module UI
      # Represents an Include node or module helper
      class Include
        attr_reader :path

        def initialize(path)
          @path = path
        end
      end
    end
  end
end
