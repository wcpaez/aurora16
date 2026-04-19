class DropExistingLearningSessions < ActiveRecord::Migration[8.1]
  def change
    drop_table :learning_session_sections, if_exists: true
    drop_table :learning_sessions, if_exists: true
  end
end
