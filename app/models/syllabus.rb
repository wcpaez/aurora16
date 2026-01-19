# frozen_string_literal: true

class Syllabus < ApplicationRecord
  # Associations
  belongs_to :teaching_assignment
  has_many :syllabus_sections, dependent: :destroy
  has_many :syllabus_weeks, dependent: :destroy

  # Enums
  enum :status, { pending: 0, generating: 1, completed: 2, failed: 3 }
  enum :review_status, { draft: 0, finalized: 1 }, prefix: :review

  # Validations
  validates :teaching_assignment_id, uniqueness: true
  validates :start_date, presence: true
  validates :academic_approach, length: { maximum: 2000 }, allow_blank: true

  # Delegations
  delegate :didactic_unit, :course_offering, :academic_period, :user, to: :teaching_assignment
  delegate :organization, to: :course_offering

  # Check if syllabus can be edited (only in draft status and course is active)
  def editable?
    review_draft? && teaching_assignment.active?
  end

  # Finalize the syllabus (mark as accepted)
  def finalize!
    update!(review_status: :finalized)
  end

  # Get the current week number based on today's date
  # Returns 1 if before start date, or the week number if within the period
  def current_week_number
    return 1 if Date.current < start_date

    weeks = syllabus_weeks.ordered
    current_week = weeks.find { |week| Date.current.between?(week.start_date, week.end_date) }

    current_week&.week_number || weeks.last&.week_number || 1
  end
end
