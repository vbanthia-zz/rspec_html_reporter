require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

# Unit tests of the reporter itself, kept out of the Cucumber fixtures in spec/.
# -O ignores the repo .rspec, which formats every run as an HTML report.
RSpec::Core::RakeTask.new(:spec) do |task|
  task.rspec_opts = ['-O', '.rspec-unit']
  task.pattern = 'spec/unit/**/*_spec.rb'
end
