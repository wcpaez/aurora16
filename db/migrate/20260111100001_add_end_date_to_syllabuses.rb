# frozen_string_literal: true

class AddEndDateToSyllabuses < ActiveRecord::Migration[8.1]
  def change
    add_column :syllabuses, :end_date, :date
  end
end
