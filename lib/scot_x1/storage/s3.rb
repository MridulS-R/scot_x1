# frozen_string_literal: true

require_relative "base"

module ScotX1
  module Storage
    class S3 < Base
      def initialize(client: nil, bucket: nil)
        @client = client || default_client
        @bucket = bucket
      end

      def upload(src, dest_uri)
        bucket, key = parse(dest_uri)
        @client.put_object(bucket: bucket, key: key, body: File.open(src, "rb"))
        "s3://#{bucket}/#{key}"
      end

      def download(uri, dest_path: nil)
        bucket, key = parse(uri)
        io = @client.get_object(bucket: bucket, key: key, response_target: dest_path || StringIO.new)
        dest_path || io
      end

      def exists?(uri)
        bucket, key = parse(uri)
        @client.head_object(bucket: bucket, key: key)
        true
      rescue ::Aws::S3::Errors::NotFound, ::Aws::S3::Errors::NoSuchKey
        false
      end

      def delete(uri)
        bucket, key = parse(uri)
        @client.delete_object(bucket: bucket, key: key)
        true
      end

      def presign_get(uri, expires: 900)
        bucket, key = parse(uri)
        presigner = ::Aws::S3::Presigner.new(client: @client)
        url = presigner.presigned_url(:get_object, bucket: bucket, key: key, expires_in: expires)
        { type: :presigned_url, method: :get, url: url, expires_in: expires }
      end

      def presign_put(uri, expires: 900)
        bucket, key = parse(uri)
        presigner = ::Aws::S3::Presigner.new(client: @client)
        url = presigner.presigned_url(:put_object, bucket: bucket, key: key, expires_in: expires)
        { type: :presigned_url, method: :put, url: url, expires_in: expires }
      end

      private

      def parse(uri)
        s = uri.to_s
        unless s.start_with?("s3://")
          raise ConfigError, "S3 URI must start with s3://"
        end
        no_scheme = s.sub("s3://", "")
        bucket, *rest = no_scheme.split("/")
        key = rest.join("/")
        [bucket, key]
      end

      def default_client
        begin
          require "aws-sdk-s3"
        rescue LoadError
          raise Unsupported, "aws-sdk-s3 is not installed. Add it to your Gemfile."
        end
        ::Aws::S3::Client.new
      end
    end
  end
end
