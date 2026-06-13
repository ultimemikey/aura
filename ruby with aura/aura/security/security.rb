# frozen_string_literal: true

require_relative "sanitizer"
require_relative "csrf"
require_relative "headers"
require_relative "session"
require_relative "errors"

module Aura
  module Security
    module_function

    # Escape HTML (XSS protection)
    def escape(value)
      Sanitizer.escape(value)
    end

    # CSRF
    def csrf_token(session)
      CSRF.generate(session)
    end

    def valid_csrf?(session, token)
      CSRF.valid?(session, token)
    end

    # Headers
    def secure_headers(response)
      Headers.apply(response)
    end

    # Session helpers
    def session_get(session, key)
      Session.get(session, key)
    end

    def session_set(session, key, value)
      Session.set(session, key, value)
    end
  end
end