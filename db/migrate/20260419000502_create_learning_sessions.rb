class CreateLearningSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :learning_sessions do |t|
      t.references :syllabus_week, null: false, foreign_key: true, index: { unique: true }
      t.integer :status, default: 0, null: false
      t.integer :review_status, default: 0, null: false
      t.string :llm_model
      t.integer :generation_duration_seconds
      t.datetime :completed_at

      t.timestamps
    end
  end
end
