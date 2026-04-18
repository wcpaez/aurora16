class AddDidacticSequenceToSyllabusWeeks < ActiveRecord::Migration[8.1]
  def change
    add_column :syllabus_weeks, :didactic_sequence, :text
    add_column :syllabus_weeks, :didactic_sequence_status, :integer, default: 0
    add_column :syllabus_weeks, :didactic_sequence_generated_at, :datetime
    add_column :syllabus_weeks, :didactic_sequence_edited_at, :datetime
  end
end
