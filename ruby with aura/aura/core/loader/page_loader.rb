# frozen_string_literal: true

require_relative "../parser/parser"

module Aura
  module Core
    module Loader
      class PageLoader
        def self.load(path, session = {}, cookies = {})
          parser = Parser.new(session, cookies)
          doc = parser.parse(path)
          [doc, parser]
        end
      end
    end
  end
end
