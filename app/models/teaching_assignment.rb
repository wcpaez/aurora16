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
  validates :work_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validate :course_offering_must_be_in_active_period, on: :create
  validate :user_cannot_have_active_assignment_for_same_offering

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
      .where(finished: false)
      .where(academic_periods: { status: :active })
  }

  scope :finished, -> {
    left_joins(course_offering: :academic_period)
      .where("teaching_assignments.finished = ? OR academic_periods.status = ?", true, AcademicPeriod.statuses[:finished])
  }

  # Helper methods
  def active?
    !finished? && academic_period&.active?
  end

  def finished?
    finished || academic_period&.finished?
  end

  def display_name
    didactic_unit_name
  end

  def mark_as_finished!
    update!(finished: true)
  end

  private

  def course_offering_must_be_in_active_period
    return unless course_offering.present?

    unless course_offering.academic_period&.active?
      errors.add(:course_offering, "debe estar en un periodo activo")
    end
  end

  def user_cannot_have_active_assignment_for_same_offering
    return unless user_id.present? && course_offering_id.present?
    return if finished? # Si este assignment ya está terminado, no validar

    # Buscar si existe otro assignment activo del mismo usuario para la misma oferta
    existing = TeachingAssignment
      .where(user_id: user_id, course_offering_id: course_offering_id, finished: false)
      .where.not(id: id) # Excluir el registro actual si es update
      .exists?

    if existing
      errors.add(:user_id, "ya tiene un curso activo para esta oferta")
    end
  end
end
