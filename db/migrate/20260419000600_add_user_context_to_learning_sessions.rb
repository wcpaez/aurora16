class AddUserContextToLearningSessions < ActiveRecord::Migration[8.1]
  def change
    add_column :learning_sessions, :user_context, :text
  end
end
