# frozen_string_literal: true

require_relative "base"

module ScotX1
  module Adapter
    class ONNX < Base
      def initialize(source)
        @source = source
        @session = nil
      end

      def ensure_runtime!
        begin
          require "onnxruntime"
        rescue LoadError
          raise Unsupported, "onnxruntime gem not installed; cannot run ONNX adapter"
        end
      end

      def session
        return @session if @session
        ensure_runtime!
        path = @source
        @session = ::OnnxRuntime::Model.new(path)
      end

      def metadata
        ensure_runtime!
        s = session
        {
          inputs: s.inputs.map { |i| { name: i.name, dtype: normalize_dtype(i.type), shape: normalize_shape(i.shape) } },
          outputs: s.outputs.map { |o| { name: o.name, dtype: normalize_dtype(o.type), shape: normalize_shape(o.shape) } }
        }
      end

      def validate_io(manifest)
        md = metadata
        mi = (manifest["inputs"] || [])
        mo = (manifest["outputs"] || [])

        unless mi.size == md[:inputs].size && mo.size == md[:outputs].size
          raise ValidationError, "Input/Output count mismatch"
        end
        mi.each_with_index do |exp, idx|
          got = md[:inputs][idx]
          check_io!(exp, got, :input, idx)
        end
        mo.each_with_index do |exp, idx|
          got = md[:outputs][idx]
          check_io!(exp, got, :output, idx)
        end
        true
      end

      def predict(inputs)
        session.predict(inputs)
      end

      def close
        @session = nil
      end

      private

      def normalize_dtype(t)
        t.to_s.downcase.sub(/^tensor\(/, "").sub(/\)$/, "")
      end

      def normalize_shape(shape)
        Array(shape).map { |d| d.nil? ? -1 : d.to_i rescue -1 }
      end

      def shapes_compatible?(expected, actual)
        return true if expected.nil? || expected.empty?
        return false unless expected.size == actual.size
        expected.zip(actual).all? { |e, a| e == -1 || e == a }
      end

      def check_io!(expected, actual, kind, idx)
        exp_dtype = expected["dtype"]&.to_s&.downcase
        exp_shape = Array(expected["shape"]).map { |d| d.nil? ? -1 : d.to_i rescue -1 }
        if exp_dtype && exp_dtype != actual[:dtype]
          raise ValidationError, "#{kind} #{idx} dtype mismatch: expected #{exp_dtype} got #{actual[:dtype]}"
        end
        unless shapes_compatible?(exp_shape, actual[:shape])
          raise ValidationError, "#{kind} #{idx} shape mismatch: expected #{exp_shape.inspect} got #{actual[:shape].inspect}"
        end
      end
    end
  end
end
