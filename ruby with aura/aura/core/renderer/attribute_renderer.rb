# frozen_string_literal: true

module Aura
  module Core
    module Renderer
      class AttributeRenderer
        BOOLEAN_ATTRIBUTES = %w[
          disabled checked readonly required multiple autofocus loop autoplay controls muted
        ].freeze

        def self.render(attrs)
          return "" if attrs.nil? || attrs.empty?

          rendered = attrs.map do |k, v|
            key = k.to_s

            # Wire up event handlers for Reactivity
            if key.start_with?("on")
              # e.g., onclick: "handleClick" -> onclick="auraCall('handleClick', event)"
              "#{key}=\"auraCall('#{v}', event)\""
            elsif BOOLEAN_ATTRIBUTES.include?(key)
              v ? key : nil
            else
              "#{key}=\"#{escape_html(v)}\""
            end
          end.compact.join(" ")

          rendered.empty? ? "" : " #{rendered}"
        end

        def self.escape_html(str)
          str.to_s
             .gsub('&', '&amp;')
             .gsub('"', '&quot;')
             .gsub("'", '&#39;')
             .gsub('<', '&lt;')
             .gsub('>', '&gt;')
        end
      end
    end
  end
end
