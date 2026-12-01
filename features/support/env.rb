# frozen_string_literal: true

require 'byebug'
require 'capybara'
require 'capybara/cucumber'
require 'capybara/selenium/driver_specializations/chrome_driver'
require 'cucumber'
require 'fig_newton'
require 'selenium-webdriver'
require_relative 'test_helper'

# Chrome 158 rejects the '*' origin that Capybara 3.40 sends to Storage.clearDataForOrigin when
# it resets a session, so every scenario that opens a page fails in the after hook with
# "invalid argument: * is not a valid URL". Nothing survives a file:// report page, so ignore
# that one rejection and leave every other CDP error loud. Drop this when Capybara sends a real origin.
module StorageOriginWildcardWorkaround
  def execute_cdp(cmd, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == 'Storage.clearDataForOrigin'
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(StorageOriginWildcardWorkaround)

Fig = FigNewton
Fig.yml_directory = 'fixtures'

TestHelper.remove_report_dir(FigNewton.reports_dir)
# The unit tests live under spec/unit and are run by `rake spec`; the report must only cover the fixtures.
system("REPORT_PATH=#{FigNewton.test_report_path} bundle exec rspec --format RspecPrettyHtmlReporter " \
       "--exclude-pattern \"spec/unit/**/*_spec.rb\" spec")
