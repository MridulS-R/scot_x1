# frozen_string_literal: true

require "fileutils"
require_relative "base"

module ScotX1
  module Storage
    class Local < Base
      # Supports plain file paths and file:// URIs
      def upload(src, dest_uri)
        dest = normalize(dest_uri)
        FileUtils.mkdir_p(File.dirname(dest))
        FileUtils.cp(src, dest)
        dest
      end

      def download(uri, dest_path: nil)
        path = normalize(uri)
        raise NotFound, "File not found: #{path}" unless File.exist?(path)
        return path unless dest_path
        FileUtils.mkdir_p(File.dirname(dest_path))
        FileUtils.cp(path, dest_path)
        dest_path
      end

      def exists?(uri)
        File.exist?(normalize(uri))
      end

      def delete(uri)
        path = normalize(uri)
        File.delete(path) if File.exist?(path)
        true
      end

      def presign_get(uri, expires: 900)
        { type: :file, uri: uri, expires_in: expires }
      end

      def presign_put(uri, expires: 900)
        { type: :file, uri: uri, expires_in: expires }
      end

      private

      def normalize(uri)
        uri.to_s.start_with?("file://") ? uri.to_s.sub("file://", "") : uri.to_s
      end
    end
  end
end
