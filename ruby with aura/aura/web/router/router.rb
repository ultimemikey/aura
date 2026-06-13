# frozen_string_literal: true

require_relative "route"
require_relative "matcher"

module Aura
  module Web
    module Router
      class Router
        attr_reader :routes

        def initialize
          @routes = []
        end

        def draw(&block)
          instance_eval(&block) if block
        end

        def route(map)
          map.each do |pattern, target|
            @routes << Route.new(pattern, target)
          end
        end

        def resolve(path)
          @routes.each do |r|
            params = Matcher.match(r.pattern, path)
            return [r, params] if params
          end
          nil
        end
      end
    end
  end
end
