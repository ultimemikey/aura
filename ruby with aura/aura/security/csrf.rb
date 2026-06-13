# frozen_string_literal: true

require "securerandom"

module Aura
  module Security
    module CSRF
      TOKEN_KEY = :_aura_csrf_token

      module_function

      def generate(session)
        session[TOKEN_KEY] ||= SecureRandom.hex(32)
      end

      def token(session)
        generate(session)
      end

      def valid?(session, token)
        return false if token.nil?
        session[TOKEN_KEY] == token
      end

      def verify!(session, token)
        raise Errors::CSRFError, "Missing CSRF token" if token.nil?
        raise Errors::CSRFError, "Invalid CSRF token" unless valid?(session, token)
        true
      end
    end
  end
end