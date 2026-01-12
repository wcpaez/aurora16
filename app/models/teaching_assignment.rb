# frozen_string_literal: true

class TeachingAssignment < ApplicationRecord
  # Associations
  belongs_to :course_offering
  belongs_to :user
  has_one :syllabus, dependent: :destroy

  # Delegations
  delegate :organization, :didactic_unit, :academic_period, to: :course_offering
  delegate :name, to: :organization, prefix: true
  delegate :name, to: :didactic_unit, prefix: true
  delegate :name, to: :academic_period, prefix: true

  # Validations
  validates :user_id, uniqueness: {
    scope: :course_offering_id,
    message: "ya está asignado a esta oferta de curso"
  }
  validates :work_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validate :course_offering_must_be_in_active_period, on: :create

  # Instructor info methods (fallback to user data if not set)
  def display_shift
    shift.presence || I18n.t("app.syllabus.general_info.shifts.#{course_offering.modality}")
  end

  def display_formal_name
    formal_name.presence || user.display_name
  end

  def display_work_email
    work_email.presence || user.email
  end

  # Scopes
  scope :for_user, ->(user_id) { where(user_id: user_id) }
  scope :for_period, ->(period_id) { joins(:course_offering).where(course_offerings: { academic_period_id: period_id }) }

  scope :active, -> {
    joins(course_offering: :academic_period)
      .where(academic_periods: { status: :active })
  }

  scope :finished, -> {
    joins(course_offering: :academic_period)
      .where(academic_periods: { status: :finished })
  }

  # Helper methods
  def active?
    academic_period&.active?
  end

  def finished?
    academic_period&.finished?
  end

  def display_name
    didactic_unit_name
  end

  private

  def course_offering_must_be_in_active_period
    return unless course_offering.present?

    unless course_offering.academic_period&.active?
      errors.add(:course_offering, "debe estar en un periodo activo")
    end
  end
end
