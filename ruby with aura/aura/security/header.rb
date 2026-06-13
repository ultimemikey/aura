# frozen_string_literal: true

module Aura
  module Security
    module Headers
      module_function

      def default
        {
          "X-Frame-Options" => "DENY",
          "X-Content-Type-Options" => "nosniff",
          "Referrer-Policy" => "strict-origin-when-cross-origin",
          "Permissions-Policy" => "camera=(), microphone=(), geolocation=()",
          "Content-Security-Policy" =>
            "default-src 'self'; img-src 'self' data: https:; script-src 'self'; style-src 'self' 'unsafe-inline';"
        }
      end

      def apply(response)
        return unless response.respond_to?(:headers)

        default.each do |k, v|
          response.headers[k] ||= v
        end
      end
    end
  end
end