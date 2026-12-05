require "test_helper"
require "capybara/selenium/driver"

# Capybara 3.40 (the latest release) resets the browser between tests by clearing data
# for the CDP origin "*". Chrome 158+ rejects "*" as an invalid URL, so every system test
# errors in teardown even when it passed. Fall back to clearing cookies, which is all
# this app stores. Remove this once Capybara ships a fix.
module ChromeResetFix
  private

  def execute_cdp(cmd, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetFix)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
