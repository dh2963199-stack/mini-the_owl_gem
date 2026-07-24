# frozen_string_literal: true

RSpec.describe Audit::Ovl do
  it "has a version number" do
    expect(Audit::Ovl::VERSION).not_to be nil
  end

  describe "Configuration" do
    it "has a default budget of 50" do
      expect(Audit::Ovl.configuration.budget).to eq(50)
    end

    it "allows configuration" do
      Audit::Ovl.configure do |config|
        config.budget = 100
      end
      expect(Audit::Ovl.configuration.budget).to eq(100)
    end
  end

  describe "QueryCounter" do
    before do
      Audit::Ovl::QueryCounter.start_tracking
    end

    after do
      Audit::Ovl::QueryCounter.reset
    end

    it "starts with 0 queries" do
      expect(Audit::Ovl::QueryCounter.count).to eq(0)
    end

    it "increments on sql.active_record notification" do
      ActiveSupport::Notifications.instrument("sql.active_record", { name: "Load" }) do
        # simulate query
      end
      expect(Audit::Ovl::QueryCounter.count).to eq(1)
    end

    it "ignores SCHEMA queries" do
      ActiveSupport::Notifications.instrument("sql.active_record", { name: "SCHEMA" }) do
      end
      expect(Audit::Ovl::QueryCounter.count).to eq(0)
    end

    it "ignores CACHE queries" do
      ActiveSupport::Notifications.instrument("sql.active_record", { name: "CACHE" }) do
      end
      expect(Audit::Ovl::QueryCounter.count).to eq(0)
    end
  end

  describe "Middleware" do
    let(:app) { ->(env) { [200, {}, ["OK"]] } }
    let(:middleware) { Audit::Ovl::Middleware.new(app) }
    let(:logger) { instance_double(Logger) }

    before do
      Audit::Ovl.configuration.logger = logger
      allow(logger).to receive(:warn)
    end

    it "calls the app" do
      expect(middleware.call({})).to eq([200, {}, ["OK"]])
    end

    it "resets counter after request" do
      middleware.call({})
      expect(Audit::Ovl::QueryCounter.count).to eq(0)
    end

    context "when budget is exceeded" do
      let(:app) do
        ->(env) {
          # Simulate exceeding budget
          (Audit::Ovl.configuration.budget + 1).times do
            ActiveSupport::Notifications.instrument("sql.active_record", { name: "Load" })
          end
          [200, {}, ["OK"]]
        }
      end

      context "with :log action" do
        before do
          Audit::Ovl.configuration.action = :log
        end

        it "logs a warning" do
          expect(logger).to receive(:warn).with(/Query budget exceeded/)
          middleware.call({})
        end
      end

      context "with :raise action" do
        before do
          Audit::Ovl.configuration.action = :raise
        end

        it "raises an error" do
          expect { middleware.call({}) }.to raise_error(RuntimeError, /Query budget exceeded/)
        end
      end
    end
  end
end
