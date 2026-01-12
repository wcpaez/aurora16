# frozen_string_literal: true

class AddCompetenciesToAcademicPrograms < ActiveRecord::Migration[8.0]
  def change
    add_column :academic_programs, :graduation_profile, :text
    add_column :academic_programs, :specific_competencies, :jsonb, default: []
    add_column :academic_programs, :employability_competencies, :jsonb, default: []
    add_column :academic_programs, :performance_scopes, :jsonb, default: []
  end
end
