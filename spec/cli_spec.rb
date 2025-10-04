require "spec_helper"
require "stringio"
require "scot_x1/cli"

RSpec.describe ScotX1::CLI do
  def capture_stdout
    old = $stdout
    $stdout = StringIO.new
    yield
    $stdout.string
  ensure
    $stdout = old
  end

  it "bumps versions" do
    out = capture_stdout { described_class.start(["bump", "1.2.3"]) }
    expect(out.strip).to eq "1.2.4"
    out2 = capture_stdout { described_class.start(["bump", "1.2.3", "--part", "minor"]) }
    expect(out2.strip).to eq "1.3.0"
  end

  it "initializes manifest" do
    model = File.join(Dir.mktmpdir, "m.bin")
    File.write(model, "data")
    manifest = File.join(Dir.mktmpdir, "model.manifest.yml")
    capture_stdout do
      described_class.start(["init", model, "--name", "m", "--version", "0.1.0", "--framework", "onnx", "--manifest", manifest])
    end
    expect(File.exist?(manifest)).to be true
  end
end
