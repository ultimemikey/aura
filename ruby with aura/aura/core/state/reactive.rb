# frozen_string_literal: true

module Aura
  module Core
    module Reactive
      INTERNAL_VARS = [:@doc, :@current, :@handlers, :@layouts, :@current_layout, :@components].freeze

      # Extract reactive state (all instance variables except internal parser ones)
      def extract_state
        state = {}
        instance_variables.each do |var|
          next if INTERNAL_VARS.include?(var)
          state[var.to_s.sub("@", "").to_sym] = instance_variable_get(var)
        end
        state
      end

      # Inject state back as instance variables
      def inject_state(state_hash)
        return unless state_hash.is_a?(Hash)
        state_hash.each do |k, v|
          instance_variable_set("@#{k}", v)
        end
      end
    end
  end
end
