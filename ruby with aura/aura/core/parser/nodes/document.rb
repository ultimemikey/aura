# frozen_string_literal: true

module Aura
  module Core
    # Root document node — holds metadata + the rendered tree
    class Document < Node
      attr_accessor :title, :lang, :meta_tags, :assets,
                    :handlers, :state, :layout, :seo

      def initialize
        super
        @title     = nil
        @lang      = "en"
        @meta_tags = []
        @assets    = AssetList.new
        @handlers  = {}
        @state     = {}
        @layout    = nil
        @seo       = {}
      end

      # Convenience struct for assets attached to the document
      AssetList = Struct.new(:css, :scripts, :favicon, keyword_init: true) do
        def initialize(css: [], scripts: [], favicon: nil)
          super
        end
      end
    end
  end
end