#!/usr/bin/env ruby
# frozen_string_literal: true

require 'json'
require 'optparse'

begin
  require 'onnxruntime'
rescue LoadError
  abort 'onnxruntime gem not installed. Please: gem install onnxruntime'
end

opts = { inputs: nil, print_only: false }
op = OptionParser.new do |o|
  o.banner = "Usage: examples/onnx_predict.rb --model path.onnx --inputs inputs.json [--print-only]"
  o.on('--model PATH', 'Path to ONNX model') { |v| opts[:model] = v }
  o.on('--inputs JSON', 'Path to JSON mapping input_name -> array') { |v| opts[:inputs] = v }
  o.on('--print-only', 'Only print metadata, do not predict') { opts[:print_only] = true }
end
op.parse!

abort op.to_s unless opts[:model]

model = OnnxRuntime::Model.new(opts[:model])
meta = {
  inputs: model.inputs.map { |i| { name: i.name, type: i.type, shape: i.shape } },
  outputs: model.outputs.map { |o| { name: o.name, type: o.type, shape: o.shape } }
}
puts JSON.pretty_generate(meta)

if !opts[:print_only] && opts[:inputs]
  input_hash = JSON.parse(File.read(opts[:inputs]))
  out = model.predict(input_hash)
  normalized = out.transform_values { |v| v.respond_to?(:to_a) ? v.to_a : v }
  puts JSON.pretty_generate(normalized)
else
  warn 'Skipping predict (missing --inputs or --print-only given)'
end

