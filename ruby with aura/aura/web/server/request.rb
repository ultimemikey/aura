# frozen_string_literal: true

require "rack"
require "json"

module Aura
  module Web
    module Server
      class Request
        attr_reader :rack_req

        def initialize(env)
          @rack_req = Rack::Request.new(env)
        end

        def path
          @rack_req.path_info
        end

        def method
          @rack_req.request_method
        end

        def params
          @rack_req.params
        end

        def session
          @rack_req.session || {}
        end

        def cookies
          @rack_req.cookies || {}
        end

        def json_body
          @json_body ||= begin
            body = @rack_req.body.read
            @rack_req.body.rewind
            body.empty? ? {} : JSON.parse(body, symbolize_names: true)
          rescue
            {}
          end
        end
      end
    end
  end
end
