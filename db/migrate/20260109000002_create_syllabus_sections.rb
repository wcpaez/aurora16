# frozen_string_literal: true

class CreateSyllabusSections < ActiveRecord::Migration[8.1]
  def change
    create_table :syllabus_sections do |t|
      t.references :syllabus, null: false, foreign_key: true
      t.integer :section_type, null: false
      t.integer :position, null: false
      t.integer :status, default: 0, null: false
      t.text :content
      t.text :error_message
      t.datetime :generated_at
      t.datetime :edited_at

      t.timestamps
    end

    add_index :syllabus_sections, [ :syllabus_id, :section_type ], unique: true
    add_index :syllabus_sections, [ :syllabus_id, :position ]
  end
end
