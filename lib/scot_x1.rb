# frozen_string_literal: true

require_relative "scot_x1/version"
require_relative "scot_x1/errors"
require_relative "scot_x1/manifest"
require_relative "scot_x1/registry"
require_relative "scot_x1/validator"
require_relative "scot_x1/versioning"
require_relative "scot_x1/storage/base"
require_relative "scot_x1/storage/local"
require_relative "scot_x1/storage/s3"
require_relative "scot_x1/adapter/base"
require_relative "scot_x1/adapter/onnx"
require_relative "scot_x1/adapter/tensorflow"

module ScotX1
end

