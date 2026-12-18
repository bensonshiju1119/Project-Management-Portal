class RebuildServersForXaasio < ActiveRecord::Migration[7.0]
  def up
    # The old simulated-VM table is replaced by a tracking table
    drop_table :servers

    create_table :servers do |t|
      t.string  :name, null: false
      t.integer :kind, null: false, default: 1
      t.integer :environment, null: false, default: 0
      t.string  :hostname
      t.string  :ip_address
      t.integer :status, null: false, default: 0
      t.text    :notes

      t.timestamps
    end

    add_index :servers, "lower(name)", unique: true, name: "index_servers_on_lower_name"
    add_index :servers, "lower(hostname)", unique: true,
              where: "hostname IS NOT NULL", name: "index_servers_on_lower_hostname"
    add_index :servers, :environment
    add_index :servers, :status

    create_table :project_servers do |t|
      t.references :project, null: false, foreign_key: true
      t.references :server, null: false, foreign_key: true

      t.timestamps
    end

    add_index :project_servers, [:project_id, :server_id], unique: true
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          "Restore from your pg_dump backup to undo this migration"
  end
end