class RenameSessionNameToLearningSessionInSyllabusWeeks < ActiveRecord::Migration[8.1]
  def change
    rename_column :syllabus_weeks, :session_name, :learning_session
  end
end
