Gem::Specification.new do |spec|
  spec.name          = "scot_x1"
  spec.version       = "0.1.0"
  spec.authors       = ["Your Name"]
  spec.email         = ["you@example.com"]

  spec.summary       = "Universal model versioning & deployment framework for Ruby/Rails"
  spec.description   = "Standardizes model manifests, versioning, validation, storage, and rollout. Supports local and S3 storage, ONNX/TensorFlow adapters (stubs), and a Thor-based CLI."
  spec.homepage      = "https://example.com/scot_x1"
  spec.license       = "MIT"

  spec.files         = Dir.glob("{bin,lib,docs}/**/*", File::FNM_DOTMATCH).select { |f| File.file?(f) } + [
    "README.md",
  ]
  spec.bindir        = "bin"
  spec.executables   = ["scot_x1"]
  spec.require_paths = ["lib"]

  spec.required_ruby_version = ">= 3.1"

  spec.add_dependency "thor", ">= 1.2"
  spec.add_dependency "psych"
  spec.add_dependency "json"
  spec.add_dependency "aws-sdk-s3", ">= 1.0"

  spec.add_development_dependency "rspec", ">= 3.12"
end

