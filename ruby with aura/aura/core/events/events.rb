# frozen_string_literal: true

require_relative "handler"

module Aura
  module Core
    module Events
      # EventRegistry to hold events
      class EventRegistry
        def initialize
          @handlers = {}
        end

        def register(name, block)
          @handlers[name.to_sym] = Handler.new(name, block)
        end

        def find(name)
          @handlers[name.to_sym]
        end

        def all
          @handlers
        end
      end
    end
  end
end
