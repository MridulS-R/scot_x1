# frozen_string_literal: true

require_relative "base"

module ScotX1
  module Adapter
    class TensorFlow < Base
      def initialize(source)
        @source = source
      end

      def ensure_runtime!
        begin
          require "tensorflow"
        rescue LoadError
          raise Unsupported, "tensorflow gem not installed; TensorFlow adapter is unavailable"
        end
      end

      def metadata
        ensure_runtime!
        # Placeholder: metadata extraction depends on TF APIs; not implemented in MVP
        { inputs: [], outputs: [] }
      end

      def validate_io(_manifest)
        raise Unsupported, "TensorFlow runtime validation is not implemented in this MVP"
      end

      def predict(_inputs)
        raise Unsupported, "TensorFlow prediction is not implemented in this MVP"
      end
    end
  end
end
