# frozen_string_literal: true

class CreateTeachingAssignments < ActiveRecord::Migration[8.1]
  def change
    create_table :teaching_assignments do |t|
      t.references :course_offering, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.datetime :assigned_at, null: false

      t.timestamps
    end

    add_index :teaching_assignments, :course_offering_id, unique: true
  end
end
