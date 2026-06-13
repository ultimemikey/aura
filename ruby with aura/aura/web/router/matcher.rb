# frozen_string_literal: true

module Aura
  module Web
    module Router
      class Matcher
        def self.match(pattern, path)
          # Strip slashes and split
          pat_parts = pattern.split("/").reject(&:empty?)
          path_parts = path.split("/").reject(&:empty?)

          return nil if pat_parts.size != path_parts.size

          params = {}
          pat_parts.each_with_index do |part, idx|
            if part.start_with?(":")
              name = part[1..-1].to_sym
              params[name] = path_parts[idx]
            elsif part != path_parts[idx]
              return nil
            end
          end

          params
        end
      end
    end
  end
end
