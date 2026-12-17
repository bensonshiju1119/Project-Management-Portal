class CreateTeams < ActiveRecord::Migration[7.0]
  def change
    create_table :teams do |t|
      t.string :name, null: false
      t.text :description
      t.references :parent, null: true, foreign_key: { to_table: :teams }

      t.timestamps
    end

    add_index :teams, [:parent_id, :name], unique: true
    add_index :teams, :name, unique: true, where: "parent_id IS NULL",
              name: "index_teams_on_top_level_name"
  end
end