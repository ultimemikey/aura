# frozen_string_literal: true

module Aura
  module Security
    module Sanitizer
      module_function

      def escape(str)
        str.to_s
           .gsub("&", "&amp;")
           .gsub("<", "&lt;")
           .gsub(">", "&gt;")
           .gsub('"', "&quot;")
           .gsub("'", "&#39;")
      end
    end
  end
end