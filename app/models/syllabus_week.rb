# frozen_string_literal: true

class SyllabusWeek < ApplicationRecord
  # Associations
  belongs_to :syllabus

  # Enums
  enum :week_type, { regular: 0, recovery_process: 1, recovery_evaluation: 2 }
  enum :didactic_sequence_status, {
    pending: 0,
    generating: 1,
    completed: 2,
    error: 3
  }, prefix: :didactic_sequence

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
  scope :with_didactic_sequence, -> { where.not(didactic_sequence: nil) }
  scope :didactic_sequence_completed, -> { where(didactic_sequence_status: :completed) }

  # Public methods

  # Returns whether the didactic sequence is editable
  # The sequence is editable if the syllabus is editable and not currently generating
  def didactic_sequence_editable?
    syllabus.editable? && !didactic_sequence_generating?
  end

  # Returns the status of the learning session for this week
  # This is a temporary implementation for testing the UI
  # TODO: Replace this method when the LearningSession model is implemented
  # Expected return values: :pending, :in_development, :approved
  def learning_session_status
    # Temporary: Return :in_development for regular weeks to enable navigation
    # This allows testing the learning session detail view
    regular? ? :in_development : :pending
  end

  private

  def end_date_after_start_date
    return unless start_date && end_date

    if end_date < start_date
      errors.add(:end_date, "debe ser posterior a la fecha de inicio")
    end
  end
end
