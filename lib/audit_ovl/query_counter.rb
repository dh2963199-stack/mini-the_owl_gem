# frozen_string_literal: true

require "active_support"
require "active_support/notifications"

module Audit
  module Ovl
    class QueryCounter
      THREAD_KEY = :audit_ovl_query_count

      class << self
        def start_tracking
          Thread.current[THREAD_KEY] = 0
          subscribe
        end

        def count
          Thread.current[THREAD_KEY] || 0
        end

        def reset
          Thread.current[THREAD_KEY] = 0
        end

        private

        def subscribe
          @subscriber ||= ActiveSupport::Notifications.subscribe("sql.active_record") do |*args|
            payload = args.last
            unless payload[:name] == "SCHEMA" || payload[:name] == "CACHE"
              increment_count
            end
          end
        end

        def increment_count
          return unless Thread.current[THREAD_KEY]

          Thread.current[THREAD_KEY] += 1
        end
      end
    end
  end
end
