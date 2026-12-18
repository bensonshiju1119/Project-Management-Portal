class CreateProjectDocuments < ActiveRecord::Migration[7.0]
  def change
    create_table :project_documents do |t|
      t.references :project, null: false, foreign_key: true
      t.references :uploaded_by, null: true, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.text :description
      t.integer :category, null: false, default: 5

      t.timestamps
    end

    add_index :project_documents, [:project_id, :created_at]
    add_index :project_documents, :category
  end
end