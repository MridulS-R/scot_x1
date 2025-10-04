# frozen_string_literal: true

module ScotX1
  class Semver
    include Comparable

    attr_reader :major, :minor, :patch

    def initialize(str)
      unless str.to_s =~ /^\d+\.\d+\.\d+$/
        raise ArgumentError, "Invalid semver: #{str}"
      end
      @major, @minor, @patch = str.split(".").map(&:to_i)
    end

    def to_s
      [major, minor, patch].join(".")
    end

    def <=>(other)
      other = other.is_a?(Semver) ? other : Semver.new(other.to_s)
      [major, minor, patch] <=> [other.major, other.minor, other.patch]
    end

    def bump(part)
      case part.to_s
      when "major" then self.class.new("#{major + 1}.0.0")
      when "minor" then self.class.new("#{major}.#{minor + 1}.0")
      when "patch" then self.class.new("#{major}.#{minor}.#{patch + 1}")
      else
        raise ArgumentError, "Unknown part: #{part}"
      end
    end
  end
end
