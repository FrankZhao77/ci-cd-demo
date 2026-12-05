namespace :coverage do
  desc "Merge the unit and system test coverage results downloaded by CI"
  task :merge do
    require "simplecov"
    results = Dir["coverage-parts/**/.resultset.json"]
    abort "No coverage results found in coverage-parts/" if results.empty?

    SimpleCov.collate results, "rails" do
      enable_coverage :branch
    end
  end
end
