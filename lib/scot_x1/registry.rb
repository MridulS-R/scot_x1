# frozen_string_literal: true

require "psych"
require_relative "errors"

module ScotX1
  # Minimal local registry storing stage -> version mappings per model name.
  class Registry
    DEFAULT_PATH = ".scot_x1/registry.yml"

    def initialize(path = DEFAULT_PATH)
      @path = path
      @data = load_file
    end

    def stages(name)
      (@data["stages"][name.to_s] || {}).dup
    end

    def set_stage(name, stage, version)
      @data["stages"][name.to_s] ||= {}
      @data["stages"][name.to_s][stage.to_s] = version.to_s
      save!
    end

    def history(name)
      (@data["history"][name.to_s] || []).dup
    end

    def push_history(name, version)
      @data["history"][name.to_s] ||= []
      @data["history"][name.to_s] << version.to_s
      @data["history"][name.to_s] = @data["history"][name.to_s].uniq.last(50)
      save!
    end

    def rollback(name)
      h = @data["history"][name.to_s] || []
      raise NotFound, "No history for #{name}" if h.size < 2
      h.pop # current
      prev = h.last
      save!
      prev
    end

    def save!
      dir = File.dirname(@path)
      Dir.mkdir(dir) unless Dir.exist?(dir)
      File.write(@path, Psych.dump(@data))
    end

    private

    def load_file
      if File.exist?(@path)
        Psych.safe_load(File.read(@path), permitted_classes: [], aliases: false) || default_structure
      else
        default_structure
      end
    end

    def default_structure
      { "stages" => {}, "history" => {} }
    end
  end
end
