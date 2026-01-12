# frozen_string_literal: true

class AddInstructorInfoToTeachingAssignments < ActiveRecord::Migration[8.1]
  def change
    add_column :teaching_assignments, :shift, :string
    add_column :teaching_assignments, :formal_name, :string
    add_column :teaching_assignments, :work_email, :string
  end
end
