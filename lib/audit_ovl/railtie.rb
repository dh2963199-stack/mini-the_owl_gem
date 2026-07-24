# frozen_string_literal: true

require "rails/railtie"

module Audit
  module Ovl
    class Railtie < Rails::Railtie
      initializer "audit_ovl.configure_rails_initialization" do |app|
        app.middleware.use Audit::Ovl::Middleware
      end
    end
  end
end
