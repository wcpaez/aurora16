# frozen_string_literal: true

class CreateSyllabusWeeks < ActiveRecord::Migration[8.1]
  def change
    create_table :syllabus_weeks do |t|
      t.references :syllabus, null: false, foreign_key: true
      t.integer :week_number, null: false
      t.integer :week_type, default: 0, null: false
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.text :capacity_indicator
      t.string :learning_session
      t.text :content_description
      t.text :session_indicators
      t.string :evaluation_instrument
      t.datetime :edited_at

      t.timestamps
    end

    add_index :syllabus_weeks, [ :syllabus_id, :week_number ], unique: true
  end
end
