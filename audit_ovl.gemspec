# frozen_string_literal: true

require_relative "lib/audit_ovl/version"

Gem::Specification.new do |spec|
  spec.name = "audit_ovl"
  spec.version = Audit::Ovl::VERSION
  spec.authors = ["arshdeep"]
  spec.email = ["arshtandon121@gmail.com"]

  spec.summary = "A middleware to count SQL queries per request and enforce performance budgets."
  spec.description = "Audit::Ovl provides a Rack middleware that tracks SQL queries using ActiveSupport::Notifications. It allows setting a query budget and warns or logs when the budget is exceeded."
  spec.homepage = "https://github.com/arshdeep/audit_ovl"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  # spec.metadata["allowed_push_host"] = "TODO: Set to your gem server 'https://example.com'"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/arshtandon121/the_owl_gem"
  spec.metadata["changelog_uri"] = "https://github.com/arshtandon121/the_owl_gem/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  spec.add_dependency "railties"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
