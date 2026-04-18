class RenameLearningSessionToSessionNameInSyllabusWeeks < ActiveRecord::Migration[8.1]
  def change
    rename_column :syllabus_weeks, :learning_session, :session_name
  end
end
