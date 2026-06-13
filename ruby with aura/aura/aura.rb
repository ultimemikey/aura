# frozen_string_literal: true

# 1. AST Nodes
require_relative "core/parser/nodes/node"
require_relative "core/parser/nodes/document"
require_relative "core/parser/nodes/element"
require_relative "core/parser/nodes/text"

# 2. State & Reactivity
require_relative "core/state/state"
require_relative "core/state/reactive"
require_relative "core/events/events"
require_relative "core/events/handler"

# 3. Assets
require_relative "assets/assets"

# 4. UI Elements
require_relative "core/ui/slot"
require_relative "core/ui/component"
require_relative "core/ui/include"
require_relative "core/ui/layout"

# 5. Parser & Renderer
require_relative "core/parser/context"
require_relative "core/parser/parser"
require_relative "core/renderer/attribute_renderer"
require_relative "core/renderer/html_renderer"
require_relative "core/renderer/renderer"

# 6. Loaders
require_relative "core/loader/page_loader"
require_relative "core/loader/include_loader"
require_relative "core/loader/component_loader"

# 7. Web Router & Server
require_relative "web/router/route"
require_relative "web/router/matcher"
require_relative "web/router/router"
require_relative "web/server/request"
require_relative "web/server/response"
require_relative "web/server/server"


# 8. Error system
require_relative "error/error"

module Aura
  module Engine
    # Direct render helper for command line or test compilation
    def self.render(file, session = {}, cookies = {})
      doc, parser = Core::Loader::PageLoader.load(file, session, cookies)
      
      if doc.handlers[:mount]
        doc.handlers[:mount].call(parser)
      end

      Core::Renderer::Renderer.render(doc, parser)
    end
  end

  def self.new_app
    router = Web::Router::Router.new
    server = Web::Server::Server.new(router)
    [router, server]
  end
end
