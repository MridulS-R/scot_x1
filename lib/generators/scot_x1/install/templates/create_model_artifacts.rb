class CreateModelArtifacts < ActiveRecord::Migration[7.0]
  def change
    create_table :model_artifacts do |t|
      t.string :name, null: false
      t.string :version, null: false
      t.string :framework, null: false
      t.string :uri, null: false
      t.string :stage, null: false, default: "staging"
      t.jsonb :metadata
      t.timestamps
    end
    add_index :model_artifacts, [:name, :stage]
    add_index :model_artifacts, [:name, :version]
  end
end

