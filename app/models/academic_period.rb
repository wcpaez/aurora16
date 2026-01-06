# frozen_string_literal: true

class AcademicPeriod < ApplicationRecord
  # Associations
  belongs_to :organization
  has_many :course_offerings, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :organization_id }
  validates :start_date, presence: true
  validates :end_date, presence: true
  validate :validate_date_coherence

  # Enums
  enum :status, { planned: 0, active: 1, finished: 2 }, default: :planned

  # Scopes
  scope :by_organization, ->(org_id) { where(organization_id: org_id) }
  scope :active_periods, -> { where(status: :active) }
  scope :recent_first, -> { order(start_date: :desc) }

  private

  def validate_date_coherence
    return unless start_date.present? && end_date.present?

    if start_date >= end_date
      errors.add(:end_date, "debe ser posterior a la fecha de inicio")
    end
  end
end
