# frozen_string_literal: true

require "logger"

module Audit
  module Ovl
    class Configuration
      attr_accessor :budget, :logger, :action

      def initialize
        @budget = 50
        @logger = Logger.new($stdout)
        @action = :log # :log or :raise
      end
    end
  end
end
