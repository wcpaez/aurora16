# frozen_string_literal: true

class AllowMultipleTeachersPerCourseOffering < ActiveRecord::Migration[8.1]
  def change
    # Remove the unique index on course_offering_id alone
    remove_index :teaching_assignments, :course_offering_id

    # Add a composite unique index on course_offering_id and user_id
    # This allows multiple teachers per offering, but prevents duplicate assignments
    add_index :teaching_assignments, [ :course_offering_id, :user_id ], unique: true, name: "index_teaching_assignments_on_offering_and_user"
  end
end
