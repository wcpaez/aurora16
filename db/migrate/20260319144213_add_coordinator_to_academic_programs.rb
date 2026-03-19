class AddCoordinatorToAcademicPrograms < ActiveRecord::Migration[8.1]
  def change
    add_reference :academic_programs, :coordinator, foreign_key: { to_table: :users, on_delete: :nullify }, null: true
  end
end
