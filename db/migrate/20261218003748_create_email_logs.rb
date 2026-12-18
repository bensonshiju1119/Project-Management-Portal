class CreateEmailLogs < ActiveRecord::Migration[7.0]
  def change
    create_table :email_logs do |t|
      t.integer :kind, null: false
      t.integer :status, null: false, default: 0
      t.string  :recipient_email, null: false
      t.references :recipient, null: true, foreign_key: { to_table: :users, on_delete: :nullify }
      t.references :sent_by,   null: true, foreign_key: { to_table: :users, on_delete: :nullify }
      t.references :project,   null: true, foreign_key: { on_delete: :nullify }
      t.references :task,      null: true, foreign_key: { on_delete: :nullify }
      t.string  :subject, null: false
      t.text    :body
      t.jsonb   :data, null: false, default: {}
      t.text    :error_message
      t.string  :dedupe_key
      t.datetime :sent_at

      t.timestamps
    end

    add_index :email_logs, :created_at
    add_index :email_logs, [:kind, :status]
    add_index :email_logs, [:dedupe_key, :recipient_email], unique: true,
              where: "dedupe_key IS NOT NULL", name: "index_email_logs_on_dedupe"
  end
end