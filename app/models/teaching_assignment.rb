# frozen_string_literal: true

class TeachingAssignment < ApplicationRecord
  # Associations
  belongs_to :course_offering
  belongs_to :user

  # Validations
  validates :user_id, uniqueness: {
    scope: :course_offering_id,
    message: "ya está asignado a esta oferta de curso"
  }
  validate :course_offering_must_be_in_active_period, on: :create

  # Scopes
  scope :for_user, ->(user_id) { where(user_id: user_id) }
  scope :for_period, ->(period_id) { joins(:course_offering).where(course_offerings: { academic_period_id: period_id }) }

  private

  def course_offering_must_be_in_active_period
    return unless course_offering.present?

    unless course_offering.academic_period&.active?
      errors.add(:course_offering, "debe estar en un periodo activo")
    end
  end
end
