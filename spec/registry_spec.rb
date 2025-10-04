require "spec_helper"

RSpec.describe ScotX1::Registry do
  it "tracks stages and history" do
    path = File.join(Dir.mktmpdir, "registry.yml")
    reg = described_class.new(path)
    reg.set_stage("mnist", "staging", "0.1.0")
    reg.push_history("mnist", "0.1.0")
    expect(reg.stages("mnist")).to eq({"staging"=>"0.1.0"})
    reg.set_stage("mnist", "staging", "0.1.1")
    reg.push_history("mnist", "0.1.1")
    prev = reg.rollback("mnist")
    expect(prev).to eq "0.1.0"
  end
end
