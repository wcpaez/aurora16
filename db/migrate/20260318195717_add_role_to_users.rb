class AddRoleToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :role, :integer, default: 0, null: false
    add_index :users, :role

    # Set existing non-admin users to profesor role (0)
    reversible do |dir|
      dir.up do
        User.where(admin: false).update_all(role: 0)
      end
    end
  end
end
