# frozen_string_literal: true

module Aura
  module Core
    module UI
      class Component
        attr_reader :name, :props, :block

        def initialize(name, props, block)
          @name  = name.to_sym
          @props = props
          @block = block
        end
      end

      class ComponentContext
        def initialize(parser, props, children_block, &block)
          @parser         = parser
          @props          = props
          @children_block = children_block
          @block          = block
        end

        def method_missing(name, *args, &block)
          if @props.key?(name)
            value = @props[name]
            # Prop utilisée comme valeur dans un attribut (avec args) ou dans un bloc
            if args.any? || block
              value
            else
              # Prop standalone sur sa propre ligne — on retourne juste la valeur
              # pour qu'elle soit utilisable dans les interpolations #{...}
              # mais on ne l'injecte pas comme text node automatiquement
              value
            end

          elsif @parser.respond_to?(name)
            @parser.send(name, *args, &block)
          else
            @parser.send(:method_missing, name, *args, &block)
          end
        end

        def respond_to_missing?(name, include_private = false)
          @props.key?(name) || @parser.respond_to?(name) || super
        end

        # Affiche une prop comme nœud texte dans le DOM
        def prop(name)
          value = @props[name]
          @parser.send(:text, value.to_s) if value
        end

        # Retourne la valeur brute d'une prop sans l'injecter dans le DOM
        def prop_value(name)
          @props[name]
        end

        def yield_content
          if @children_block
            @parser.instance_eval(&@children_block)
          end
        end

        def slot(name = :content)
          yield_content
        end

        def run
          instance_eval(&@block)
        end
      end
    end
  end
end