# frozen_string_literal: true

require_relative "html_renderer"
require_relative "../ui/slot"

module Aura
  module Core
    module Renderer
      class Renderer
        def self.render(doc, parser)
          # 1. Resolve layouts and slots
          resolved_doc = resolve_layouts(doc, parser)

          # 2. Render AST
          body_content = HtmlRenderer.render(resolved_doc)

          # 3. If html tag is already present in body_content, return it directly
          # (But normally we wrap it in layout/boilerplate)
          if body_content.include?("<html")
            # If html tag is present, inject head elements
            head_elements = head_html(resolved_doc)
            body_content.sub!("</head>", "#{head_elements}\n</head>") || body_content.sub!("<head>", "<head>\n#{head_elements}")
            "<!DOCTYPE html>\n#{body_content}"
          else
            # Wrap in boilerplate
            <<~HTML
              <!DOCTYPE html>
              <html lang="#{resolved_doc.lang || 'en'}">
              <head>
                #{head_html(resolved_doc)}
              </head>
              <body>
                #{body_content}
              </body>
              </html>
            HTML
          end
        end

        private

        def self.resolve_layouts(doc, parser)
          return doc unless doc.layout

          layout_obj = parser.layouts[doc.layout.to_sym]
          raise "Layout not defined: #{doc.layout}" unless layout_obj

          # Create a layout parser running in the same state context
          # To avoid circular dependency, load Parser dynamically
          layout_parser = Aura::Core::Parser.new(parser.session, parser.cookies)
          layout_parser.components.merge!(parser.components)
          layout_parser.layouts.merge!(parser.layouts)

          # Execute the layout definition block to build layout AST
          layout_doc = layout_parser.parse_code("render do\nend", "(layout)")
          layout_parser.instance_eval(&layout_obj.block)

          # Merge metadata from page into layout doc
          layout_doc.title = doc.title || layout_doc.title
          layout_doc.lang = doc.lang || layout_doc.lang
          layout_doc.meta_tags = layout_doc.meta_tags + doc.meta_tags
          layout_doc.assets.css = layout_doc.assets.css + doc.assets.css
          layout_doc.assets.scripts = layout_doc.assets.scripts + doc.assets.scripts
          layout_doc.assets.favicon = doc.assets.favicon || layout_doc.assets.favicon
          layout_doc.seo = doc.seo.merge(layout_doc.seo)

          # Find slot and replace
          replaced = replace_slot(layout_doc, doc.children)
          unless replaced
            body_node = find_element(layout_doc, "body")
            if body_node
              doc.children.each { |c| body_node.add(c) }
            else
              doc.children.each { |c| layout_doc.add(c) }
            end
          end

          # Save components and layouts back to parser
          parser.components.merge!(layout_parser.components)
          parser.layouts.merge!(layout_parser.layouts)

          layout_doc
        end

        def self.replace_slot(node, replacement_nodes)
          return false unless node.respond_to?(:children) && node.children

          node.children.each_with_index do |child, index|
            if child.is_a?(UI::Slot)
              node.children.delete_at(index)
              node.children.insert(index, *replacement_nodes)
              replacement_nodes.each { |rn| rn.parent = node if rn.respond_to?(:parent=) }
              return true
            elsif child.respond_to?(:children) && child.children && !child.children.empty?
              return true if replace_slot(child, replacement_nodes)
            end
          end
          false
        end

        def self.find_element(node, tag)
          return node if node.is_a?(Element) && node.tag == tag
          if node.respond_to?(:children) && node.children
            node.children.each do |child|
              found = find_element(child, tag)
              return found if found
            end
          end
          nil
        end

        def self.head_html(doc)
          tags = []
          tags << "<meta charset=\"UTF-8\">"
          tags << "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">"
          tags << "<title>#{doc.title}</title>" if doc.title
          
          if doc.seo
            tags << "<meta name=\"description\" content=\"#{doc.seo[:description]}\">" if doc.seo[:description]
            tags << "<link rel=\"canonical\" href=\"#{doc.seo[:canonical]}\">" if doc.seo[:canonical]
            if doc.seo[:og]
              doc.seo[:og].each do |k, v|
                tags << "<meta property=\"og:#{k}\" content=\"#{v}\">"
              end
            end
          end

          doc.meta_tags.each do |m|
            if m.is_a?(Hash)
              attrs = m.map { |k, v| "#{k}=\"#{v}\"" }.join(" ")
              tags << "<meta #{attrs}>"
            end
          end

          tags << "<link rel=\"icon\" type=\"image/png\" href=\"#{doc.assets.favicon}\">" if doc.assets.favicon

          doc.assets.css.each do |css|
            tags << "<link rel=\"stylesheet\" href=\"/#{css}\">"
          end

          doc.assets.scripts.each do |s|
            tags << "<script src=\"/#{s}\"></script>"
          end

          # Inject reactive auraCall scripts and Live Reload client
          tags << <<~JS
            <script>
              function auraCall(handler, event) {
                let value = event ? event.target.value : null;
                let data = { handler: handler, value: value };
                
                if (event && event.target && event.target.form) {
                  const formData = new FormData(event.target.form);
                  data.form = Object.fromEntries(formData.entries());
                }
                
                fetch('/_aura/action', {
                  method: 'POST',
                  headers: { 'Content-Type': 'application/json' },
                  body: JSON.stringify(data)
                })
                .then(res => res.text())
                .then(html => {
                  const parser = new DOMParser();
                  const newDoc = parser.parseFromString(html, 'text/html');
                  document.body.innerHTML = newDoc.body.innerHTML;
                  
                  // Re-execute any new dynamic scripts
                  newDoc.querySelectorAll('script').forEach(oldScript => {
                    const newScript = document.createElement('script');
                    Array.from(oldScript.attributes).forEach(attr => newScript.setAttribute(attr.name, attr.value));
                    newScript.appendChild(document.createTextNode(oldScript.innerHTML));
                    document.body.appendChild(newScript);
                  });
                });
              }

              // Live reload connection
              try {
                const lrs = new EventSource('/_aura/live_reload');
                lrs.onmessage = function(e) {
                  if (e.data === 'reload') {
                    console.log("[Aura] Live reload triggered!");
                    window.location.reload();
                  }
                };
              } catch(e) {
                console.error("[Aura] Live reload failed to initialize:", e);
              }
            </script>
          JS

          tags.join("\n    ")
        end
      end
    end
  end
end
