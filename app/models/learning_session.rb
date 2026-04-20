# frozen_string_literal: true

class LearningSession < ApplicationRecord
  # Active Storage attachments
  has_one_attached :generated_document

  # Associations
  belongs_to :syllabus_week
  has_many :learning_session_sections, dependent: :destroy

  # Delegations
  delegate :syllabus, :week_number, to: :syllabus_week
  delegate :teaching_assignment, :didactic_unit, :course_offering, :academic_period, :user, :organization, to: :syllabus

  # Enums
  enum :status, { pending: 0, generating: 1, completed: 2, failed: 3 }
  enum :review_status, { draft: 0, finalized: 1 }, prefix: :review

  # Validations
  validates :syllabus_week_id, uniqueness: true

  # Check if learning session can be edited (only in draft status and course is active)
  def editable?
    review_draft? && teaching_assignment.active?
  end

  # Finalize the learning session (mark as accepted)
  def finalize!
    update!(review_status: :finalized)
  end
end
