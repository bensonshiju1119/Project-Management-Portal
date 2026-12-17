class CreateServers < ActiveRecord::Migration[7.0]
  def change
    create_table :servers do |t|
      t.references :project, null: false, foreign_key: true
      t.string :name, null: false
      t.string :region, null: false
      t.string :size, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :servers, [:project_id, :name], unique: true
  end
end
