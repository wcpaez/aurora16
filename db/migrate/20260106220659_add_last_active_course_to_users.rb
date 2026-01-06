class AddLastActiveCourseToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :last_active_course_id, :bigint
    add_index :users, :last_active_course_id
    add_foreign_key :users, :teaching_assignments, column: :last_active_course_id, on_delete: :nullify
  end
end
