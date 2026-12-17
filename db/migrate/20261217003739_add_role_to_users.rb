class AddRoleToUsers < ActiveRecord::Migration[7.0]
  def up
    add_column :users, :role, :integer, null: false, default: 0
    execute "UPDATE users SET role = 3 WHERE super_admin = TRUE"
    remove_column :users, :super_admin

    # The database itself refuses a second Super Admin
    add_index :users, :role, unique: true, where: "role = 3",
              name: "index_users_on_single_super_admin"
  end

  def down
    remove_index :users, name: "index_users_on_single_super_admin"
    add_column :users, :super_admin, :boolean, null: false, default: false
    execute "UPDATE users SET super_admin = TRUE WHERE role = 3"
    remove_column :users, :role
  end
end