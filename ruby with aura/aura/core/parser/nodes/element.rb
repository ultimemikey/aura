# frozen_string_literal: true

module Aura
  module Core
    # HTML element node
    class Element < Node
      VOID_ELEMENTS = %w[
        area base br col embed hr img input link meta param source track wbr
      ].freeze

      attr_accessor :tag, :attrs

      def initialize(tag, attrs = {})
        super()
        @tag   = tag.to_s.downcase
        @attrs = attrs
      end

      def self_closing?
        VOID_ELEMENTS.include?(@tag)
      end
    end
  end
end