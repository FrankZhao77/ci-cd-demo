ENV["RAILS_ENV"] ||= "test"

# Coverage must start before the app loads. COVERAGE_NAME tells unit and system runs apart,
# so the CI "coverage" job can merge both results into one report.
require "simplecov"
SimpleCov.start "rails" do
  command_name ENV.fetch("COVERAGE_NAME", "unit")
  enable_coverage :branch
end

require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors, with: :threads)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all
  end
end
