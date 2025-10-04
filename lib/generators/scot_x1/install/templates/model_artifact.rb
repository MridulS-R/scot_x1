# frozen_string_literal: true

class ModelArtifact < ApplicationRecord
  # name:string, version:string, framework:string, uri:string, stage:string
  validates :name, :version, :framework, :uri, presence: true
end

