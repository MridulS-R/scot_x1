# frozen_string_literal: true

require "digest"

module ScotX1
  module Utils
    module Checksum
      module_function

      def sha256_file(path)
        digest = Digest::SHA256.new
        File.open(path, "rb") do |f|
          while (chunk = f.read(1024 * 1024))
            digest.update(chunk)
          end
        end
        digest.hexdigest
      end
    end
  end
end
