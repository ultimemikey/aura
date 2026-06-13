# frozen_string_literal: true

module Aura
  module Security
    class Error < StandardError; end

    class CSRFError < Error; end

    class ValidationError < Error; end

    class UnsafeContentError < Error; end
  end
end