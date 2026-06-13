# frozen_string_literal: true

module Aura
  module Error
    class Collector
      attr_reader :type, :message, :file, :line, :backtrace, :bad_paths

      def initialize(exception)
        @exception  = exception
        @type       = exception.class.name
        @message    = exception.message
        @backtrace  = exception.backtrace || []
        @bad_paths  = []

        extract_location
        extract_bad_paths
      end

      private

      def extract_location
        # Cherche la première ligne du backtrace qui appartient au projet (pas aux gems)
        relevant = @backtrace.find { |l| l.include?(Dir.pwd) } || @backtrace.first
        return unless relevant

        if relevant =~ /^(.+):(\d+):in/
          @file = $1.sub(Dir.pwd + "/", "")
          @line = $2.to_i
        end
      end

      def extract_bad_paths
        # LoadError / Errno::ENOENT exposent directement un chemin
        case @exception
        when LoadError
          if @message =~ /cannot load such file -- (.+)/
            @bad_paths << $1
          end
        when Errno::ENOENT
          if @message =~ /No such file or directory.*?[—-]\s*(.+)/
            @bad_paths << $1
          elsif @message =~ /No such file or directory @ \S+ - (.+)/
            @bad_paths << $1
          end
        end

        # Scan aussi le backtrace pour des chemins qui n'existent pas
        @backtrace.each do |line|
          if line =~ /^(.+\.rb):\d+/
            path = $1
            @bad_paths << path unless File.exist?(path)
          end
        end

        # Scan le message lui-même pour des chemins entre guillemets ou après ":"
        @message.scan(/['"`]([^'"`]+\.rb[^'"`]*)['"`]/).each do |match|
          @bad_paths << match.first
        end

        @bad_paths.uniq!
        @bad_paths.reject! { |p| p.include?("gems") || p.include?("ruby/") }
      end
    end
  end
end