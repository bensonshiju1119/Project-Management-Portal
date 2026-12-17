class CreateProgressUpdates < ActiveRecord::Migration[7.0]
  def change
    create_table :progress_updates do |t|
      t.references :task, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :note
      t.string :from_status
      t.string :to_status

      t.timestamps
    end

    add_index :progress_updates, [:task_id, :created_at]
  end
end