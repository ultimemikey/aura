# frozen_string_literal: true

require_relative "collector"
require_relative "formatter"
require_relative "overlay"
require_relative "error_page"
require_relative "middleware"

module Aura
  module Error
    def self.handle(exception, env: "development")
      collector  = Collector.new(exception)
      error_data = Formatter.format(collector)

      if env == "development"
        Overlay.render(error_data)
      else
        ErrorPage.render(500)
      end
    end
  end
end