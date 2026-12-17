class ChangeProjectsForXaasio < ActiveRecord::Migration[7.0]
  def up
    # Projects no longer belong to an organization
    remove_reference :projects, :organization, foreign_key: true, index: true

    add_column :projects, :description, :text
    add_column :projects, :start_date, :date
    add_column :projects, :due_date, :date
    add_column :projects, :status, :integer, null: false, default: 0
    add_column :projects, :archived_at, :datetime
    add_reference :projects, :created_by, null: true, foreign_key: { to_table: :users }

    add_index :projects, "lower(name)", unique: true, name: "index_projects_on_lower_name"
    add_index :projects, :status
    add_index :projects, :due_date

    # The audit log becomes company-wide, so it no longer needs an organization
    change_column_null :audit_logs, :organization_id, true
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          "Restore from your pg_dump backup to undo this migration"
  end
end