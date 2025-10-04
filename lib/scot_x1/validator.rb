# frozen_string_literal: true

require_relative "errors"
require_relative "manifest"
require_relative "utils/checksum"

module ScotX1
  class Validator
    def initialize(manifest)
      @manifest = manifest.is_a?(Manifest) ? manifest : Manifest.new(manifest)
    end

    def validate_manifest!
      @manifest.validate!
      true
    end

    def validate_file!(path)
      data = @manifest.to_h
      expected_sha = data.dig("digest", "sha256")
      expected_size = data["size_bytes"]
      if expected_sha
        actual_sha = Utils::Checksum.sha256_file(path)
        raise ValidationError, "SHA256 mismatch" unless actual_sha == expected_sha
      end
      if expected_size
        actual_size = File.size(path)
        raise ValidationError, "Size mismatch" unless actual_size == expected_size
      end
      true
    end

    def validate_runtime!(adapter)
      adapter.validate_io(@manifest.to_h)
      true
    end
  end
end
