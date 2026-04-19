class AddDidacticSequenceToSyllabusWeeks < ActiveRecord::Migration[8.1]
  def change
    add_column :syllabus_weeks, :didactic_sequence, :text, if_not_exists: true
    add_column :syllabus_weeks, :didactic_sequence_status, :integer, default: 0, if_not_exists: true
    add_column :syllabus_weeks, :didactic_sequence_generated_at, :datetime, if_not_exists: true
    add_column :syllabus_weeks, :didactic_sequence_edited_at, :datetime, if_not_exists: true
  end
end
