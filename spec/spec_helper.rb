# frozen_string_literal: true

require "audit_ovl"

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.before do
    Audit::Ovl.configuration.budget = 50
    Audit::Ovl.configuration.action = :log
    Audit::Ovl.configuration.logger = Logger.new(nil)
  end
end
