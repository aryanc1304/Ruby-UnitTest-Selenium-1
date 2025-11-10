require 'rubygems'
require 'selenium-webdriver'
require 'test/unit'
require_relative  "readConf"

class AdvanceTest < Test::Unit::TestCase

    def setup
		config = ReadConfig.new()
		lt_user = ENV['LT_USERNAME']
		lt_appkey = ENV['LT_ACCESS_KEY']
		lt_os = ENV['LT_OPERATING_SYSTEM']
		lt_browser = ENV['LT_BROWSER']
		lt_browser_version = ENV['LT_BROWSER_VERSION']

      lt_user = config.getDetails('LT_USERNAME') if lt_user.nil? || lt_user.empty?
      lt_appkey = config.getDetails('LT_ACCESS_KEY') if lt_appkey.nil? || lt_appkey.empty?
      lt_browser = config.getDetails('LT_BROWSER') if lt_browser.nil? || lt_browser.empty?
      lt_os = config.getDetails('LT_OPERATING_SYSTEM') if lt_os.nil? || lt_os.empty?
      lt_browser_version = config.getDetails('LT_BROWSER_VERSION') if lt_browser_version.nil? || lt_browser_version.empty?

      # Build capabilities using browser-specific options
      case lt_browser.downcase
      when 'chrome'
        options = Selenium::WebDriver::Chrome::Options.new
      when 'firefox'
        options = Selenium::WebDriver::Firefox::Options.new
      when 'safari'
        options = Selenium::WebDriver::Safari::Options.new
      when 'edge'
        options = Selenium::WebDriver::Edge::Options.new
      else
        options = Selenium::WebDriver::Chrome::Options.new # default to Chrome
      end

      # Set LambdaTest capabilities as desired capabilities proxy
      capabilities = {
        'browserName' => lt_browser,
        'version' => lt_browser_version,
        'platform' => lt_os,
        'name' => 'RubyRSpecTestSample',
        'build' => 'LambdaTestSampleApp'
      }

      options.add_option('LT:Options', capabilities) # add LambdaTest specific options

      puts capabilities

      @driver = Selenium::WebDriver.for(:remote,
        url: "https://#{lt_user}:#{lt_appkey}@hub.lambdatest.com/wd/hub",
        capabilities: options
      )

      @driver.manage.window.maximize
      @driver.get('https://lambdatest.github.io/sample-todo-app/')
    end


    def test_Login
        item_name = "Yey, Lets add it to list"

        #Click on First Checkbox
        fCheckbox = @driver.find_element(:name, 'li1')
        fCheckbox.click

        #Click on Second Checkbox
        sCheckbox = @driver.find_element(:name, 'li2')
        sCheckbox.click
    
        #Enter Item Name 
        itemNameInput = @driver.find_element(:id, 'sampletodotext')
        itemNameInput.send_keys item_name
        
        #Click on Add Button
        addButton = @driver.find_element(:id, 'addbutton')
        addButton.submit

        # Verify Added Item
        getItemName = @driver.find_element(:xpath, '/html/body/div/div/div/ul/li[6]/span').text
		assert_equal(getItemName, item_name )
    end
    
    def teardown
		@driver.quit
	end
	
end
