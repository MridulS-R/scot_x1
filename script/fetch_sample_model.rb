#!/usr/bin/env ruby
# frozen_string_literal: true

require 'uri'
require 'open-uri'
require 'fileutils'

# Fetch a tiny ONNX sample model for demos.
# Usage: script/fetch_sample_model.rb [dest_dir]

DEST_DIR = ARGV[0] || File.join(Dir.pwd, 'samples', 'onnx')
URL = ENV['SCOT_SAMPLE_ONNX_URL'] || 'https://github.com/onnx/models/raw/main/vision/classification/mnist/model/mnist-8.onnx'

FileUtils.mkdir_p(DEST_DIR)
dest = File.join(DEST_DIR, 'mnist-8.onnx')

URI.open(URL) do |io|
  File.open(dest, 'wb') { |f| IO.copy_stream(io, f) }
end

puts "Downloaded to #{dest}"

