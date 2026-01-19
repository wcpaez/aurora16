class AddFinishedToTeachingAssignments < ActiveRecord::Migration[8.1]
  def change
    add_column :teaching_assignments, :finished, :boolean, default: false, null: false
  end
end
