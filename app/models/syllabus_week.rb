# frozen_string_literal: true

class SyllabusWeek < ApplicationRecord
  # Associations
  belongs_to :syllabus
  has_one :learning_session_record, class_name: "LearningSession", foreign_key: "syllabus_week_id", dependent: :destroy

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

  private

  def end_date_after_start_date
    return unless start_date && end_date

    if end_date < start_date
      errors.add(:end_date, "debe ser posterior a la fecha de inicio")
    end
  end
end
