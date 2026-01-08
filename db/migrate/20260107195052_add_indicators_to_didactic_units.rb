class AddIndicatorsToDidacticUnits < ActiveRecord::Migration[8.1]
  def change
    add_column :didactic_units, :indicators, :jsonb, default: []
  end
end
