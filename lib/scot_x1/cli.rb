# frozen_string_literal: true

require "thor"
require "time"
require "json"
require "fileutils"
require_relative "manifest"
require_relative "registry"
require_relative "validator"
require_relative "storage/local"
require_relative "storage/s3"
require_relative "adapter/onnx"

module ScotX1
  class CLI < Thor
    class_option :format, type: :string, default: "text", desc: "Output format: text|json|yaml"

    desc "init MODEL_PATH", "Scaffold a manifest from a model file"
    option :name, type: :string, required: true
    option :version, type: :string, required: true
    option :framework, type: :string, enum: %w[onnx tf tflite], required: true
    option :uri, type: :string, required: false, desc: "Destination URI (file path or s3://bucket/key)"
    option :manifest, type: :string, default: "model.manifest.yml"
    def init(model_path)
      raise Error, "Model file not found: #{model_path}" unless File.exist?(model_path)
      data = {
        "name" => options[:name],
        "version" => options[:version],
        "framework" => options[:framework],
        "uri" => options[:uri] || model_path,
        "created_at" => Time.now.utc.iso8601,
      }
      manifest = Manifest.new(data)
      manifest.compute_and_set_digest!(model_path)
      Manifest.dump(manifest, options[:manifest])
      say "Manifest written to #{options[:manifest]}"
    end

    # Adapter subcommands
    class AdapterCLI < Thor
      desc "info FILE", "Show adapter metadata (inputs/outputs)"
      option :framework, type: :string, enum: %w[onnx], default: "onnx"
      def info(file)
        case options[:framework]
        when "onnx"
          adapter = ScotX1::Adapter::ONNX.new(file)
          md = adapter.metadata
          puts JSON.pretty_generate(md)
        else
          raise ScotX1::Unsupported, "Framework not supported: #{options[:framework]}"
        end
      end

      desc "predict FILE", "Run a single predict call with JSON inputs"
      option :framework, type: :string, enum: %w[onnx], default: "onnx"
      option :inputs, type: :string, required: true, desc: "Path to JSON file mapping input_name to array"
      def predict(file)
        case options[:framework]
        when "onnx"
          adapter = ScotX1::Adapter::ONNX.new(file)
          input_hash = JSON.parse(File.read(options[:inputs]))
          out = adapter.predict(input_hash)
          # Convert any Numo arrays to Ruby arrays if present
          normalized = out.transform_values do |v|
            if v.respond_to?(:to_a)
              v.to_a
            else
              v
            end
          end
          puts JSON.pretty_generate(normalized)
        else
          raise ScotX1::Unsupported, "Framework not supported: #{options[:framework]}"
        end
      end
    end

    register(AdapterCLI, 'adapter', 'adapter <command>', 'Adapter helpers (info, predict)')

    desc "register MODEL_PATH", "Register a model by uploading and writing manifest digest"
    option :manifest, type: :string, default: "model.manifest.yml"
    option :dest, type: :string, required: true, desc: "Destination URI (file path or s3://bucket/key)"
    option :storage, type: :string, enum: %w[local s3], default: "local"
    def register(model_path)
      mpath = options[:manifest]
      manifest = if File.exist?(mpath)
                   Manifest.load(mpath)
                 else
                   Manifest.new({
                     name: File.basename(model_path, ".*")
                   })
                 end
      manifest.compute_and_set_digest!(model_path)
      storage = storage_from(options[:storage])
      dest_uri = options[:dest]
      uploaded = storage.upload(model_path, dest_uri)
      # Update manifest URI to uploaded destination
      manifest.to_h["uri"] = dest_uri
      Manifest.dump(manifest, mpath)
      say format_output({ status: "ok", uploaded: uploaded, manifest: mpath })
    end

    desc "validate TARGET", "Validate manifest and optionally file/runtime"
    option :manifest, type: :string, default: "model.manifest.yml"
    option :file, type: :string, desc: "Path to model file for checksum/size validation"
    option :runtime, type: :string, enum: %w[onnx], desc: "Runtime adapter to use"
    def validate(_target = nil)
      manifest = Manifest.load(options[:manifest])
      validator = Validator.new(manifest)
      validator.validate_manifest!
      if options[:file]
        validator.validate_file!(options[:file])
      end
      if options[:runtime]
        case options[:runtime]
        when "onnx"
          adapter = Adapter::ONNX.new(options[:file] || manifest["uri"])
          validator.validate_runtime!(adapter)
        end
      end
      say format_output({ status: "ok", checks: ["manifest", ("file" if options[:file]), ("runtime" if options[:runtime])].compact })
    end

    desc "promote NAME:VERSION", "Promote a model version to a stage"
    option :stage, type: :string, default: "staging"
    def promote(name_version)
      name, version = parse_nv(name_version)
      reg = Registry.new
      reg.set_stage(name, options[:stage], version)
      reg.push_history(name, version)
      say format_output({ status: "ok", name: name, stage: options[:stage], version: version })
    end

    desc "rollback NAME", "Rollback the given model to the previous version"
    option :stage, type: :string, default: "staging"
    def rollback(name)
      reg = Registry.new
      prev = reg.rollback(name)
      reg.set_stage(name, options[:stage], prev)
      say format_output({ status: "ok", name: name, stage: options[:stage], version: prev })
    end

    desc "bump VERSION", "Prints next semantic version (major|minor|patch) and optionally updates manifest"
    option :part, type: :string, enum: %w[major minor patch], default: "patch"
    option :manifest, type: :string, desc: "Manifest to update in-place"
    def bump(version)
      v = Semver.new(version)
      next_v = v.bump(options[:part])
      if options[:manifest]
        m = Manifest.load(options[:manifest])
        m.to_h["version"] = next_v.to_s
        Manifest.dump(m, options[:manifest])
      end
      say next_v.to_s
    end

    desc "show NAME", "Show stages and history for a model"
    def show(name)
      reg = Registry.new
      out = { stages: reg.stages(name), history: reg.history(name) }
      say format_output(out)
    end

    desc "storage TEST_URI", "Test storage access to a URI"
    option :storage, type: :string, enum: %w[local s3], default: "local"
    def storage(test_uri)
      s = storage_from(options[:storage])
      exists_flag = begin
        s.exists?(test_uri)
      rescue StandardError
        false
      end
      res = { exists: exists_flag }
      say format_output(res)
    end

    no_commands do
      def storage_from(kind)
        case kind
        when "local" then Storage::Local.new
        when "s3" then Storage::S3.new
        else raise Unsupported, "Unknown storage: #{kind}"
        end
      end

      def parse_nv(nv)
        if nv.include?(":")
          nv.split(":", 2)
        else
          raise Error, "Expected NAME:VERSION"
        end
      end

      def format_output(obj)
        case options[:format]
        when "json" then JSON.pretty_generate(obj)
        when "yaml" then Psych.dump(obj)
        else
          obj.map { |k, v| "#{k}: #{v}" }.join("\n")
        end
      end
    end
  end
end
