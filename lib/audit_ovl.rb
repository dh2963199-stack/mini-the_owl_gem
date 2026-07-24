# frozen_string_literal: true

require_relative "audit_ovl/version"
require_relative "audit_ovl/configuration"
require_relative "audit_ovl/query_counter"
require_relative "audit_ovl/middleware"
require_relative "audit_ovl/railtie" if defined?(Rails)

module Audit
  module Ovl
    class Error < StandardError; end

    class << self
      def configuration
        @configuration ||= Configuration.new
      end

      def configure
        yield(configuration)
      end
    end
  end
end
