# frozen_string_literal: true

require "rails/generators"

module ScotX1
  module Generators
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      def create_initializer
        template "initializer.rb", "config/initializers/scot_x1.rb"
      end

      def create_model
        template "model_artifact.rb", "app/models/model_artifact.rb"
      end

      def create_service
        template "scot_loader.rb", "app/services/scot_x1_loader.rb"
      end

      def create_migration
        timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
        template "create_model_artifacts.rb", "db/migrate/#{timestamp}_create_model_artifacts.rb"
      end
    end
  end
end
