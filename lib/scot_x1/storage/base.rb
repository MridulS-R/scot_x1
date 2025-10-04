# frozen_string_literal: true

module ScotX1
  module Storage
    class Base
      def upload(_src, _dest_uri)
        raise NotImplementedError
      end

      def download(_uri, _dest_path: nil)
        raise NotImplementedError
      end

      def exists?(_uri)
        raise NotImplementedError
      end

      def delete(_uri)
        raise NotImplementedError
      end

      def presign_get(_uri, _expires: 900)
        raise NotImplementedError
      end

      def presign_put(_uri, _expires: 900)
        raise NotImplementedError
      end
    end
  end
end
