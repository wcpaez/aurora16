# frozen_string_literal: true

class CreateAcademicPeriods < ActiveRecord::Migration[8.1]
  def change
    create_table :academic_periods do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.integer :status, default: 0, null: false
      t.text :description
      t.references :organization, null: false, foreign_key: true

      t.timestamps
    end

    add_index :academic_periods, [ :organization_id, :code ], unique: true
    add_index :academic_periods, [ :organization_id, :status ]
    add_index :academic_periods, :start_date
  end
end
