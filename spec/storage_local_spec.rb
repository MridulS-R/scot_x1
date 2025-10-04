require "spec_helper"
require "tempfile"

RSpec.describe ScotX1::Storage::Local do
  let(:storage) { described_class.new }

  it "uploads and downloads files" do
    Tempfile.create("src") do |src|
      src.write("data")
      src.flush
      dest = File.join(Dir.mktmpdir, "dest.bin")
      storage.upload(src.path, dest)
      expect(File.exist?(dest)).to be true
      out = File.join(Dir.mktmpdir, "out.bin")
      storage.download(dest, dest_path: out)
      expect(File.read(out)).to eq "data"
    end
  end
end
