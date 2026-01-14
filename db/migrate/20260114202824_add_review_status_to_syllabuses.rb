class AddReviewStatusToSyllabuses < ActiveRecord::Migration[8.1]
  def change
    add_column :syllabuses, :review_status, :integer, default: 0, null: false
  end
end
