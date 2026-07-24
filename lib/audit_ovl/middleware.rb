# frozen_string_literal: true

module Audit
  module Ovl
    class Middleware
      def initialize(app)
        @app = app
      end

      def call(env)
        QueryCounter.start_tracking
        status, headers, response = @app.call(env)
        
        check_budget
        
        [status, headers, response]
      ensure
        QueryCounter.reset
      end

      private

      def check_budget
        count = QueryCounter.count
        config = Audit::Ovl.configuration

        if count > config.budget
          message = "Audit::Ovl: Query budget exceeded! Count: #{count}, Budget: #{config.budget}"
          
          if config.action == :raise
            raise message
          else
            config.logger.warn(message)
          end
        end
      end
    end
  end
end
