# frozen_string_literal: true

require_relative "attribute_renderer"
require_relative "../ui/slot"

module Aura
  module Core
    module Renderer
      class HtmlRenderer
        def self.render(node)
          case node
          when Element
            if node.tag == "fragment"
              render_children(node)
            elsif node.self_closing?
              "<#{node.tag}#{AttributeRenderer.render(node.attrs)}>"
            else
              attrs = AttributeRenderer.render(node.attrs)
              "<#{node.tag}#{attrs}>#{render_children(node)}</#{node.tag}>"
            end
          when Text
            node.value
          when UI::Slot
            # Placeholder — should have been resolved, but if not render empty
            ""
          when Document
            render_children(node)
          else
            ""
          end
        end

        def self.render_children(node)
          return "" unless node.respond_to?(:children) && node.children
          node.children.map { |child| render(child) }.join
        end
      end
    end
  end
end
