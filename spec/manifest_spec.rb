require "spec_helper"
require "tempfile"

RSpec.describe ScotX1::Manifest do
  it "validates required keys and semver" do
    m = described_class.new({ name: "mnist", version: "0.1.0", framework: "onnx", uri: "file://x" })
    expect(m.validate!).to be true
  end

  it "computes sha256 and size" do
    Tempfile.create("model.bin") do |tf|
      tf.write("hello")
      tf.flush
      m = described_class.new({ name: "x", version: "1.2.3", framework: "onnx", uri: tf.path })
      m.compute_and_set_digest!(tf.path)
      expect(m.to_h.dig("digest", "sha256")).to match(/[0-9a-f]{64}/)
      expect(m.to_h["size_bytes"]).to eq 5
    end
  end
end
