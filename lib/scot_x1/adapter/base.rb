# frozen_string_literal: true

module ScotX1
  module Adapter
    class Base
      def initialize(_source)
      end

      def metadata
        raise NotImplementedError
      end

      def validate_io(_manifest)
        raise NotImplementedError
      end

      def predict(_inputs)
        raise NotImplementedError
      end

      def warmup; end
      def close; end
    end
  end
end
