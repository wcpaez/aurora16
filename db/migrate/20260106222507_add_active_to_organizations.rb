class AddActiveToOrganizations < ActiveRecord::Migration[8.1]
  def change
    add_column :organizations, :active, :boolean, default: true, null: false
    add_index :organizations, :active
  end
end
