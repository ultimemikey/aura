# frozen_string_literal: true

require_relative "collector"
require_relative "formatter"
require_relative "overlay"
require_relative "error_page"

module Aura
  module Error
    class Middleware
      def initialize(app, env: "development")
        @app = app
        @env = env
      end

      def call(rack_env)
        @app.call(rack_env)
      rescue => exception
        handle(exception, rack_env)
      end

      private

      def handle(exception, _rack_env)
        collector  = Collector.new(exception)
        error_data = Formatter.format(collector)

        if @env == "development"
          html = Overlay.render(error_data)
        else
          html = ErrorPage.render(500)
        end

        [500, { "content-type" => "text/html; charset=utf-8" }, [html]]
      end
    end
  end
end