# frozen_string_literal: true

module Aura
  module Security
    module Session
      module_function

      def get(session, key)
        session[key]
      end

      def set(session, key, value)
        session[key] = value
      end

      def delete(session, key)
        session.delete(key)
      end

      def clear(session)
        session.clear
      end
    end
  end
end