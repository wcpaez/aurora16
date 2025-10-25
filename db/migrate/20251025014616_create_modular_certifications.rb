class CreateModularCertifications < ActiveRecord::Migration[8.1]
  def change
    create_table :modular_certifications do |t|
      t.string :name, null: false
      t.integer :position, null: false
      t.integer :duration_hours
      t.text :competencies
      t.references :curriculum_plan, null: false, foreign_key: true

      t.timestamps
    end

    add_index :modular_certifications, [ :curriculum_plan_id, :position ], unique: true
  end
end
