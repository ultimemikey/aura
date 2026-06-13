# frozen_string_literal: true

module Aura
  module Error
    class Formatter
      def self.format(collector)
        {
          type:      collector.type,
          message:   collector.message,
          file:      collector.file || "inconnu",
          line:      collector.line || "?",
          bad_paths: collector.bad_paths,
          backtrace: format_backtrace(collector.backtrace)
        }
      end

      private

      def self.format_backtrace(backtrace)
        backtrace
          .first(15)
          .map { |l| l.sub(Dir.pwd + "/", "") }
          .reject { |l| l.include?("/gems/") && !l.include?(Dir.pwd) }
      end
    end
  end
end