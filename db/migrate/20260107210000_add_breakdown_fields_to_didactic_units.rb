class AddBreakdownFieldsToDidacticUnits < ActiveRecord::Migration[8.1]
  def change
    add_column :didactic_units, :theoretical_credits, :integer, default: 0
    add_column :didactic_units, :practical_credits, :integer, default: 0
    add_column :didactic_units, :theoretical_hours, :integer, default: 0
    add_column :didactic_units, :practical_hours, :integer, default: 0
  end
end
