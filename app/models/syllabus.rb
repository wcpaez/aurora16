# frozen_string_literal: true

class Syllabus < ApplicationRecord
  # Associations
  belongs_to :teaching_assignment
  has_many :syllabus_sections, dependent: :destroy
  has_many :syllabus_weeks, dependent: :destroy

  # Enums
  enum :status, { pending: 0, generating: 1, completed: 2, failed: 3 }

  # Validations
  validates :teaching_assignment_id, uniqueness: true
  validates :start_date, presence: true
  validates :academic_approach, length: { maximum: 2000 }, allow_blank: true

  # Delegations
  delegate :didactic_unit, :course_offering, :academic_period, :user, to: :teaching_assignment
  delegate :organization, to: :course_offering
end
