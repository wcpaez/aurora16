# frozen_string_literal: true

class SyllabusWeek < ApplicationRecord
  # Associations
  belongs_to :syllabus

  # Enums
  enum :week_type, { regular: 0, recovery_process: 1, recovery_evaluation: 2 }

  # Validations
  validates :week_number, presence: true,
            numericality: { greater_than: 0, less_than_or_equal_to: 18 }
  validates :week_number, uniqueness: { scope: :syllabus_id }
  validates :start_date, :end_date, presence: true
  validate :end_date_after_start_date

  # Scopes
  scope :ordered, -> { order(:week_number) }
  scope :regular_weeks, -> { where(week_type: :regular) }
  scope :recovery_weeks, -> { where(week_type: [ :recovery_process, :recovery_evaluation ]) }

  # Public methods

  # Returns the status of the learning session for this week
  # This is a temporary implementation that returns :pending by default
  # TODO: Replace this method when the LearningSession model is implemented
  # Expected return values: :pending, :in_development, :approved
  def learning_session_status
    :pending
  end

  private

  def end_date_after_start_date
    return unless start_date && end_date

    if end_date < start_date
      errors.add(:end_date, "debe ser posterior a la fecha de inicio")
    end
  end
end
