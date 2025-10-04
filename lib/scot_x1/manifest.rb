# frozen_string_literal: true

require "psych"
require_relative "utils/checksum"
require_relative "errors"

module ScotX1
  class Manifest
    REQUIRED_KEYS = %w[name version framework uri].freeze

    attr_reader :data

    def initialize(hash)
      @data = deep_stringify(hash)
    end

    def self.load(path)
      raise NotFound, "Manifest not found: #{path}" unless File.exist?(path)
      new(Psych.safe_load(File.read(path), permitted_classes: [], aliases: false) || {})
    end

    def self.dump(manifest, path)
      File.write(path, Psych.dump(manifest.to_h))
    end

    def to_h
      data
    end

    def [](key)
      data[key.to_s]
    end

    def validate!
      missing = REQUIRED_KEYS.reject { |k| data.key?(k) && data[k].to_s.strip != "" }
      raise ValidationError, "Missing required manifest keys: #{missing.join(", ")}" unless missing.empty?
      unless data["version"] =~ /^\d+\.\d+\.\d+$/
        raise ValidationError, "Version must be semantic (MAJOR.MINOR.PATCH)"
      end
      unless %w[onnx tf tflite].include?(data["framework"])
        raise ValidationError, "Unsupported framework: #{data["framework"]}"
      end
      true
    end

    def compute_and_set_digest!(path)
      sha = Utils::Checksum.sha256_file(path)
      size = File.size(path)
      data["digest"] ||= {}
      data["digest"]["sha256"] = sha
      data["size_bytes"] = size
    end

    private

    def deep_stringify(obj)
      case obj
      when Hash
        obj.each_with_object({}) { |(k, v), h| h[k.to_s] = deep_stringify(v) }
      when Array
        obj.map { |v| deep_stringify(v) }
      else
        obj
      end
    end
  end
end
