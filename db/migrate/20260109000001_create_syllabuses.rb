# frozen_string_literal: true

class CreateSyllabuses < ActiveRecord::Migration[8.1]
  def change
    create_table :syllabuses do |t|
      t.references :teaching_assignment, null: false, foreign_key: true, index: { unique: true }
      t.date :start_date, null: false
      t.text :academic_approach
      t.integer :status, default: 0, null: false
      t.string :llm_model
      t.integer :generation_duration_seconds
      t.datetime :completed_at

      t.timestamps
    end
  end
end
