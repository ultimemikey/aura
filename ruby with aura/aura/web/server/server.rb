# frozen_string_literal: true

require_relative "request"
require_relative "response"
require_relative "../../core/loader/page_loader"
require_relative "../../core/renderer/renderer"
require_relative "../../error/error"
require_relative "../../error/error_page"

module Aura
  module Web
    module Server
      class Server
        attr_reader :router

        def initialize(router)
          @router = router
          @sessions = {}
        end

        def call(env)
          req = Request.new(env)
          res = Response.new

          session_id = req.cookies["aura_session_id"]
          if session_id.nil? || session_id.empty?
            session_id = rand(36**16).to_s(36)
            res.headers["set-cookie"] = "aura_session_id=#{session_id}; Path=/; HttpOnly"
          end
          session_data = @sessions[session_id] ||= {}

          if req.path == "/_aura/live_reload"
            return handle_live_reload(req)
          end

          if req.path == "/_aura/action" && req.method == "POST"
            return handle_reactive_action(req, session_id, session_data)
          end

          if static_file?(req.path)
            return serve_static_file(req.path)
          end

          route_match = @router.resolve(req.path)
          unless route_match
            res.status = 404
            res.write(Aura::Error::ErrorPage.render(404, path: req.path))
            return res.finish
          end

          route, path_params = route_match

          page_path = find_page_file(route.target)
          unless page_path
            res.status = 500
            res.write(Aura::Error::ErrorPage.render(500))
            return res.finish
          end

          cookies_data = req.cookies

          doc, parser = Core::Loader::PageLoader.load(page_path, session_data, cookies_data)

          path_params.each do |k, v|
            parser.instance_variable_set("@#{k}", v)
          end

          if doc.handlers[:mount]
            doc.handlers[:mount].call(parser)
          end

          session_data[:aura_state] = parser.extract_state
          session_data[:aura_current_page] = page_path

          html = Core::Renderer::Renderer.render(doc, parser)
          res.write(html)
          res.finish
        rescue => e
          aura_env = ENV.fetch("AURA_ENV", "development")
          html = Aura::Error.handle(e, env: aura_env)
          res.status = 500
          res.write(html)
          res.finish
        end

        private

        def handle_reactive_action(req, session_id, session_data)
          page_path  = session_data[:aura_current_page]
          state_data = session_data[:aura_state] || {}

          unless page_path && File.file?(page_path)
            return [400, { "content-type" => "text/plain" }, ["Bad Request: No page loaded in session"]]
          end

          doc, parser = Core::Loader::PageLoader.load(page_path, session_data, req.cookies)
          parser.inject_state(state_data)

          json         = req.json_body
          handler_name = json[:handler]
          value        = json[:value]
          form_data    = json[:form]

          handler = doc.handlers[handler_name.to_sym]
          if handler
            if form_data
              handler.call(parser, form_data)
            elsif value
              handler.call(parser, value)
            else
              handler.call(parser)
            end
          end

          if doc.handlers[:update]
            doc.handlers[:update].call(parser)
          end

          session_data[:aura_state] = parser.extract_state

          html = Core::Renderer::Renderer.render(doc, parser)
          [200, { "content-type" => "text/html" }, [html]]
        rescue => e
          aura_env = ENV.fetch("AURA_ENV", "development")
          html = Aura::Error.handle(e, env: aura_env)
          [500, { "content-type" => "text/html; charset=utf-8" }, [html]]
        end

        def find_page_file(target)
          candidates = [
            File.expand_path("app/#{target}.rb"),
            File.expand_path("#{target}.rb"),
            File.expand_path("app/#{target}"),
            File.expand_path(target)
          ]
          candidates.find { |p| File.file?(p) }
        end

        def static_file?(path)
          file_path = File.join(Dir.pwd, path)
          File.file?(file_path) && !path.end_with?(".rb")
        end

        def serve_static_file(path)
          file_path = File.join(Dir.pwd, path)
          mime      = Rack::Mime.mime_type(File.extname(file_path), "text/plain")
          [200, { "content-type" => mime }, [File.read(file_path)]]
        end

        def handle_live_reload(req)
          body = Enumerator.new do |yielder|
            last_check = latest_mtime
            yielder << "data: ping\n\n"
            loop do
              sleep 0.4
              current = latest_mtime
              if current > last_check
                yielder << "data: reload\n\n"
                break
              end
            rescue
              break
            end
          end

          [200, {
            "content-type" => "text/event-stream",
            "cache-control" => "no-cache",
            "connection"    => "keep-alive"
          }, body]
        end

        def latest_mtime
          files = Dir.glob("{app,public,src,aura}/**/*.{rb,css,js,png,jpg,svg,html}") + ["index.rb"]
          files.map { |f| File.exist?(f) ? File.mtime(f) : Time.at(0) }.max || Time.at(0)
        end
      end
    end
  end
end