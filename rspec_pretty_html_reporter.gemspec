# frozen_string_literal: true

lib = File.expand_path('lib', __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)

Gem::Specification.new do |spec|
  spec.name          = 'rspec_pretty_html_reporter'
  spec.version       = '1.3.1'
  spec.authors       = ['Carlos Gutierrez']
  spec.email         = ['testing@spartan-testsolutions.co.uk']
  spec.summary       = 'RSpec Pretty HTML Reporter'
  spec.description   = 'A custom reporter for RSpec which generates pretty HTML reports'
  spec.homepage      = 'https://github.com/TheSpartan1980/rspec_pretty_html_reporter'
  spec.licenses      = ['MIT']

  spec.required_ruby_version = '>= 3.3.0'
  spec.files = Dir['{lib,resources,templates}/**/*', 'README*', 'LICENSE*'] & `git ls-files -z`.split("\0")

  spec.add_runtime_dependency('activesupport', '>= 4.1.4', '< 9.0')
  spec.add_runtime_dependency('bundler', '>= 2.2', '< 5')
  spec.add_runtime_dependency('rouge', '~> 5.0')
  spec.add_runtime_dependency('rspec-core', %w[>=3.4 <4.0])

  spec.add_development_dependency('byebug', '~> 13.0')
  spec.add_development_dependency('capybara', '>= 3.39', '< 4')
  spec.add_development_dependency('cucumber', '>= 7.0', '< 12')
  spec.add_development_dependency('rake', '~> 13.0')
  spec.add_development_dependency('rdoc', '>= 6.4', '< 9')
  spec.add_development_dependency('rspec', '>= 3.11', '< 4.0')
  spec.add_development_dependency('turnip', '>= 2.0.2')
  spec.add_development_dependency('selenium-webdriver', '>= 4.16.0')
end
