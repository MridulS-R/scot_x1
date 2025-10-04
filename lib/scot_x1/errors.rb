# frozen_string_literal: true

module ScotX1
  class Error < StandardError; end
  class ConfigError < Error; end
  class NotFound < Error; end
  class ValidationError < Error; end
  class Unsupported < Error; end
end
