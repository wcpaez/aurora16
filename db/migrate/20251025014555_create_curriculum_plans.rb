class CreateCurriculumPlans < ActiveRecord::Migration[8.1]
  def change
    create_table :curriculum_plans do |t|
      t.string :name, null: false
      t.integer :duration_years, null: false
      t.integer :total_credits, null: false
      t.date :active_from, null: false
      t.date :active_until, null: false
      t.boolean :active, default: false, null: false
      t.string :approved_by
      t.date :approval_date
      t.references :academic_program, null: false, foreign_key: true

      t.timestamps
    end

    add_index :curriculum_plans, [ :academic_program_id, :active ]
  end
end
