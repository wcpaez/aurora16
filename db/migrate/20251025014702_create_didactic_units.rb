class CreateDidacticUnits < ActiveRecord::Migration[8.1]
  def change
    create_table :didactic_units do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.integer :credits
      t.integer :total_hours
      t.integer :recommended_semester
      t.text :learning_outcomes
      t.references :modular_certification, null: false, foreign_key: true
      t.references :curriculum_plan, null: false, foreign_key: true

      t.timestamps
    end

    add_index :didactic_units, [ :curriculum_plan_id, :code ], unique: true
  end
end
