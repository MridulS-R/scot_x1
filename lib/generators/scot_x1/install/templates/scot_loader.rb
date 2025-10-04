# frozen_string_literal: true

class ScotX1Loader
  def self.load(name, stage: "production")
    artifact = ModelArtifact.find_by!(name: name, stage: stage)
    # For demo: return the artifact info; app can pass to ScotX1 adapters
    artifact
  end
end
