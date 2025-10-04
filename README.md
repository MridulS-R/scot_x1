# scot_x1

Universal model versioning and deployment framework for Ruby/Rails.

Features (MVP):
- Manifest creation and validation (YAML)
- Local and S3 storage adapters
- Basic ONNX adapter (runtime optional)
- CLI for init/register/validate/promote/rollback/show
- Minimal Rails install generator

## Quickstart

1) Add to your Gemfile:

```
gem "scot_x1", path: "."
```

2) Build a manifest from a model file:

```
bin/scot_x1 init path/to/model.onnx \
  --name mnist --version 0.1.0 --framework onnx \
  --manifest model.manifest.yml
```

3) Register (upload) the model:

```
bin/scot_x1 register path/to/model.onnx --dest file://./models/mnist/0.1.0/model.onnx
```

4) Validate:

```
bin/scot_x1 validate --manifest model.manifest.yml --file path/to/model.onnx
# Optional runtime validation (requires onnxruntime gem)
bin/scot_x1 validate --manifest model.manifest.yml --file path/to/model.onnx --runtime onnx
```

5) Promote and manage stages:

```
bin/scot_x1 promote mnist:0.1.0 --stage staging
bin/scot_x1 show mnist
bin/scot_x1 rollback mnist --stage staging
```

## CLI Commands

- `scot_x1 init MODEL_PATH` — Create manifest and compute digest/size.
- `scot_x1 register MODEL_PATH --dest <uri> [--storage local|s3]` — Upload and update manifest URI.
- `scot_x1 validate [--manifest <path>] [--file <path>] [--runtime onnx]` — Validate manifest/file/runtime.
- `scot_x1 promote NAME:VERSION --stage <stage>` — Set stage alias to version and record history.
- `scot_x1 rollback NAME --stage <stage>` — Set stage to previous version.
- `scot_x1 show NAME` — Print stages and history.
- `scot_x1 storage TEST_URI --storage local|s3` — Test storage access to a URI.

## Storage

- Local: use `file://` URIs or plain paths.
- S3: use `s3://bucket/key` URIs; requires `aws-sdk-s3` and AWS creds.

## ONNX Runtime

Runtime validation and prediction requires the `onnxruntime` gem. The adapter will raise an error if not installed.

## Rails Integration

```
rails g scot_x1:install
```

Generates a simple model `ModelArtifact`, initializer, and `ScotX1Loader` service. Extend to load and run models in your app.

## Development

```
ruby -v   # must be >= 3.2
gem install bundler -v 2.7.2
bundle install
bundle exec rake build
bundle exec rspec
```

If your system Ruby is older or Bundler mismatches, use a Ruby version manager (rbenv/rvm/asdf) to install Ruby 3.2+, then install bundler 2.7.2 and run the above commands.
## Adapter helpers

- Print ONNX IO metadata for a model file:

```
bin/scot_x1 adapter info samples/onnx/mnist-8.onnx --framework onnx
```

- Run a predict (requires `onnxruntime` and a JSON file mapping input name to an array):

```
bin/scot_x1 adapter predict samples/onnx/mnist-8.onnx --framework onnx --inputs examples/mnist_input.json
```

Example JSON (shape must match the model):

```
{
  "Input3": [[[0,0,0,0,0,0,0,0,0,0], [0,0,0,0,0,0,0,0,0,0]]]
}
```

## Samples

Fetch a sample MNIST ONNX model (requires network, not used in CI):

```
ruby script/fetch_sample_model.rb
```

Inspect it:

```
bin/scot_x1 adapter info samples/onnx/mnist-8.onnx
```

Optional: try the example script (predict only runs if inputs given):

```
examples/onnx_predict.rb --model samples/onnx/mnist-8.onnx --print-only
```
