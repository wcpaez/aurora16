class CreateAcademicPrograms < ActiveRecord::Migration[8.1]
  def change
    create_table :academic_programs do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.text :description
      t.boolean :active, default: true, null: false
      t.references :organization, null: false, foreign_key: true

      t.timestamps
    end

    add_index :academic_programs, :code, unique: true
    add_index :academic_programs, [ :organization_id, :active ]
  end
end
