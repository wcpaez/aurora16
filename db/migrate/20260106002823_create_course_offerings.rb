# frozen_string_literal: true

class CreateCourseOfferings < ActiveRecord::Migration[8.1]
  def change
    create_table :course_offerings do |t|
      t.string :section_code, null: false
      t.integer :capacity
      t.integer :modality, default: 0, null: false
      t.references :academic_period, null: false, foreign_key: true
      t.references :didactic_unit, null: false, foreign_key: true

      t.timestamps
    end

    add_index :course_offerings, [ :academic_period_id, :didactic_unit_id, :section_code ],
              unique: true, name: "idx_course_offerings_unique"
  end
end
