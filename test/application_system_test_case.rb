require "test_helper"
require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"

# capybara 3.40.0 はテストの後片付けで Storage.clearDataForOrigin に origin: "*" を渡すが、
# Chrome 158 はこれを拒否する。そのときは Cookie の削除だけ行う（このアプリは Cookie 以外を使わない）。
# capybara が対応したらこのモジュールは削除する。
module ChromeStorageResetWorkaround
  def execute_cdp(cmd, **params)
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin"

    browser.manage.delete_all_cookies
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetWorkaround)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
