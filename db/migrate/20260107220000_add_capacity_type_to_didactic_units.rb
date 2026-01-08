class AddCapacityTypeToDidacticUnits < ActiveRecord::Migration[8.1]
  def change
    add_column :didactic_units, :capacity_type, :integer, default: 0, null: false
    rename_column :didactic_units, :learning_outcomes, :capacity_description
  end
end
