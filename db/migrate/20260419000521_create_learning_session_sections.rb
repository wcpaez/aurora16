class CreateLearningSessionSections < ActiveRecord::Migration[8.1]
  def change
    create_table :learning_session_sections do |t|
      t.references :learning_session, null: false, foreign_key: true
      t.integer :section_type, null: false
      t.integer :position, null: false
      t.integer :status, default: 0, null: false
      t.text :content
      t.text :error_message
      t.datetime :generated_at
      t.datetime :edited_at

      t.timestamps
    end

    add_index :learning_session_sections, [ :learning_session_id, :section_type ], unique: true, name: "index_learning_session_sections_on_session_and_type"
    add_index :learning_session_sections, [ :learning_session_id, :position ], name: "index_learning_session_sections_on_session_and_position"
  end
end
