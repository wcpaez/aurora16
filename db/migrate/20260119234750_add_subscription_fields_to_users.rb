class AddSubscriptionFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :active_courses_limit, :integer, default: 1, null: false
    add_column :users, :access_expires_at, :datetime
  end
end
