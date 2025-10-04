require "bundler/setup" rescue nil
require "scot_x1"

RSpec.configure do |config|
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
