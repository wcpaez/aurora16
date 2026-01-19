# frozen_string_literal: true

class AddPartialUniqueIndexToTeachingAssignments < ActiveRecord::Migration[8.1]
  def change
    # Remove the current unique index if it exists
    if index_exists?(:teaching_assignments, name: "index_teaching_assignments_on_offering_and_user")
      remove_index :teaching_assignments, name: "index_teaching_assignments_on_offering_and_user"
    end

    # Add a partial unique index that only applies to active (not finished) assignments
    # This allows the same user to be assigned to the same offering multiple times,
    # but only one active assignment at a time
    unless index_exists?(:teaching_assignments, [ :course_offering_id, :user_id ],
                         name: "index_teaching_assignments_on_offering_user_active")
      add_index :teaching_assignments,
                [ :course_offering_id, :user_id ],
                unique: true,
                where: "finished = false",
                name: "index_teaching_assignments_on_offering_user_active"
    end
  end
end
