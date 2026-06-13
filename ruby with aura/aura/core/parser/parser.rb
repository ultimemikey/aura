# frozen_string_literal: true

require_relative "nodes/node"
require_relative "nodes/document"
require_relative "nodes/element"
require_relative "nodes/text"
require_relative "../state/reactive"
require_relative "../ui/component"
require_relative "../ui/include"
require_relative "../ui/layout"
require_relative "../ui/slot"
require_relative "../events/events"


module Aura
  module Core
    class Parser
      include Reactive

      attr_reader :doc, :current, :layouts, :components, :session, :cookies, :store_data

      def initialize(session = {}, cookies = {})
        @doc = Document.new
        @current = @doc
        @layouts = {}
        @components = {}
        @session = session
        @cookies = cookies
        @store_data = {}
      end

      # Load and evaluate an Aura file with pre-processing
      def parse(file)
        code = File.read(file, encoding: 'utf-8')
        parse_code(code, file)
      end

      def parse_code(code, filename = "(eval)")
        processed_code = preprocess(code)
        instance_eval(processed_code, filename)
        @doc
      end

      # Pre-process syntax that isn't native Ruby
      def preprocess(code)
        # 1. Remove use aura statements
        # use aura from ".aura"
        code = code.gsub(/use\s+aura\s+from\s+['"][^'"]+['"]/, "# use aura loaded")

        # 2. Support Fragments
        # Replace <> with fragment do
        code = code.gsub(/<>/, "fragment do")
        # Replace </> with end
        code = code.gsub(/<\/>/, "end")

        # 3. Support inline string literals on their own line inside blocks
        processed_lines = code.lines.map do |line|
          if line =~ /^\s*("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')\s*$/
            line.sub($1, "text(#{$1})")
          else
            line
          end
        end
        processed_lines.join
      end

      # -------------------
      # METADATA & SEO
      # -------------------

      def title(value)
        @doc.title = value
      end

      def lang(value)
        @doc.lang = value
      end

      def meta(attrs = {})
        @doc.meta_tags << attrs
      end

      def seo(&block)
        context = SeoContext.new
        context.instance_eval(&block) if block
        @doc.seo = context.data
      end

      # -------------------
      # ASSETS
      # -------------------

      def css(path)
        [:css, path]
      end

      def script(path)
        [:script, path]
      end

      def favicon(path)
        [:favicon, path]
      end

      def asset(arg)
        type, path = arg
        case type.to_sym
        when :css
          @doc.assets.css << path
        when :script
          @doc.assets.scripts << path
        when :favicon
          @doc.assets.favicon = path
        end
      end

      # -------------------
      # STRUCTURE & DSL
      # -------------------

      def render(&block)
        if block
          instance_eval(&block)
        end
        @doc
      end

      def fragment(&block)
        node = Element.new("fragment")
        @current.add(node)
        if block
          old = @current
          @current = node
          instance_eval(&block)
          @current = old
        end
        node
      end

      def text(value)
        @current.add(Text.new(value))
      end

      # -------------------
      # LAYOUTS
      # -------------------

      def layout(name, &block)
        if block_given?
          @layouts[name.to_sym] = UI::Layout.new(name, block)
        else
          name.to_sym
        end
      end

      def use(layout_ref)
        # E.g. use layout :main
        # If layout_ref is :main, we set layout on doc
        @doc.layout = layout_ref
      end

      # -------------------
      # INCLUDES & COMPONENTS
      # -------------------

      def include(path)
        # Find and load the include file
        # Check app/includes/path.rb or includes/path.rb or path.rb
        resolved_path = find_include_file(path)
        if resolved_path
          code = File.read(resolved_path, encoding: 'utf-8')
          processed = preprocess(code)
          instance_eval(processed, resolved_path)
        else
          raise "Include file not found: #{path}"
        end
      end

      def define(name, **kwargs, &block)
        @components[name.to_sym] = UI::Component.new(name, kwargs, block)
      end

      def component(name, **props, &block)
        comp = @components[name.to_sym]
        raise "Component not defined: #{name}" unless comp

        # Merge defaults from comp.props with passed props
        merged_props = comp.props.merge(props)

        # Create execution context for the component
        ctx = UI::ComponentContext.new(self, merged_props, block, &comp.block)
        ctx.run
      end

      # -------------------
      # EVENTS & HANDLERS
      # -------------------

      def on(event_name, &block)
        @doc.handlers[event_name.to_sym] = Handler.new(event_name, block)
      end

      # -------------------
      # FORM BUILDERS
      # -------------------

      def field(name, type: "text", label: nil, **attrs)
        div class: "field-group" do
          label name.to_s.capitalize if label
          input type: type, name: name, **attrs
        end
      end

      def submit(value, **attrs)
        input type: "submit", value: value, **attrs
      end

      # -------------------
      # ACCESSIBILITY & UTILS
      # -------------------

      def aria(role: nil, label: nil, &block)
        attrs = {}
        attrs[:role] = role if role
        attrs["aria-label"] = label if label
        
        node = Element.new("div", attrs)
        @current.add(node)
        if block
          old = @current
          @current = node
          instance_eval(&block)
          @current = old
        end
      end

      def toast
        @toast_helper ||= ToastHelper.new(self)
      end

      def slot(name = :content)
        node = UI::Slot.new(name)
        @current.add(node)
        node
      end

      # -------------------
      # STATE & STORE
      # -------------------

      def cookie(name, value: nil, **options)
        if value
          @cookies[name.to_sym] = value
        else
          @cookies[name.to_sym]
        end
      end

      def store(name, value = nil)
        if value
          @store_data[name.to_sym] = value
        else
          @store_data[name.to_sym]
        end
      end

      # Override conflicting Kernel methods to force HTML tag generation
      def p(*args, &block)
        method_missing(:p, *args, &block)
      end

      def select(*args, &block)
        method_missing(:select, *args, &block)
      end

      def link(*args, &block)
        method_missing(:link, *args, &block)
      end

      def open(*args, &block)
        method_missing(:open, *args, &block)
      end

      # -------------------
      # METHOD MISSING (HTML TAGS & PUNNING)
      # -------------------

      def method_missing(tag, *args, &block)
        tag_str = tag.to_s

        # Support keyword punning: e.g. define :Card, title:, body: do ...
        # If tag is called with no arguments and no block inside a define call (or in general)
        # we return nil to satisfy title: title() -> title: nil
        if args.empty? && !block_given?
          # Check if calling within define arguments evaluation (which we can assume if caller has define)
          return nil
        end

        # Check if tag matches a component name
        if @components.key?(tag.to_sym)
          props = args.first.is_a?(Hash) ? args.first : {}
          return component(tag, **props, &block)
        elsif @components.key?(tag_str.capitalize.to_sym)
          props = args.first.is_a?(Hash) ? args.first : {}
          return component(tag_str.capitalize.to_sym, **props, &block)
        end

        # HTML Tag creation
        attrs = args.first.is_a?(Hash) ? args.first : {}
        text_content = nil

        if args.size > 0 && !args.first.is_a?(Hash)
          text_content = args.first
          attrs = args[1].is_a?(Hash) ? args[1] : {}
        end

        node = Element.new(tag_str, attrs)
        @current.add(node)

        if text_content
          node.add(Text.new(text_content))
        end

        if block
          old = @current
          @current = node
          res = instance_eval(&block)
          # If block returns a string and node has no children, append it as text node
          if res.is_a?(String) && node.children.empty?
            node.add(Text.new(res))
          end
          @current = old
        end

        node
      end

      def respond_to_missing?(name, include_private = false)
        true
      end

      private

      def find_include_file(path)
        # Candidates:
        # 1. app/{path}.rb
        # 2. {path}.rb
        # 3. app/{path}
        # 4. {path}
        candidates = [
          File.expand_path("app/#{path}.rb"),
          File.expand_path("#{path}.rb"),
          File.expand_path("app/#{path}"),
          File.expand_path(path)
        ]
        candidates.find { |p| File.file?(p) }
      end
    end

    # SEO sub-context helper
    class SeoContext
      attr_reader :data

      def initialize
        @data = {}
      end

      def title(val)
        @data[:title] = val
      end

      def description(val)
        @data[:description] = val
      end

      def og(attrs = {})
        @data[:og] ||= {}
        @data[:og].merge!(attrs)
      end

      def canonical(val)
        @data[:canonical] = val
      end
    end

    # Toast helper
    class ToastHelper
      def initialize(parser)
        @parser = parser
      end

      def success(message)
        @parser.doc.meta_tags << { type: "toast", status: "success", message: message }
      end

      def error(message)
        @parser.doc.meta_tags << { type: "toast", status: "error", message: message }
      end
    end
  end
end