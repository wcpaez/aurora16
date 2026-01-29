# frozen_string_literal: true

class Syllabus < ApplicationRecord
  # Active Storage attachments
  has_one_attached :generated_document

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

  # Serialize all syllabus data for document generation
  def to_document_data
    {
      organization_name: organization.name,
      academic_program_name: didactic_unit.curriculum_plan.academic_program.name,
      curriculum_plan_name: didactic_unit.curriculum_plan.name,
      modular_certification_name: didactic_unit.modular_certification&.name,
      didactic_unit_name: didactic_unit.name,
      didactic_unit_code: didactic_unit.code,
      theoretical_credits: didactic_unit.theoretical_credits,
      practical_credits: didactic_unit.practical_credits,
      total_credits: didactic_unit.credits,
      theoretical_hours: didactic_unit.theoretical_hours,
      practical_hours: didactic_unit.practical_hours,
      total_hours: didactic_unit.total_hours,
      section_code: course_offering.section_code,
      full_code: course_offering.full_code,
      modality: I18n.t("activerecord.attributes.course_offering.modalities.#{course_offering.modality}"),
      capacity: course_offering.capacity,
      instructor_name: teaching_assignment.display_formal_name,
      instructor_email: teaching_assignment.display_work_email,
      shift: teaching_assignment.display_shift,
      start_date: I18n.l(start_date, format: :long),
      academic_period_name: academic_period.name,
      academic_approach: academic_approach,
      sections: syllabus_sections.ordered.map do |section|
        {
          type: section.section_type,
          type_label: I18n.t("activerecord.attributes.syllabus_section.section_types.#{section.section_type}"),
          content: section.content,
          position: section.position
        }
      end,
      weeks: syllabus_weeks.ordered.map do |week|
        {
          week_number: week.week_number,
          week_type: week.week_type,
          week_type_label: I18n.t("activerecord.attributes.syllabus_week.week_types.#{week.week_type}"),
          start_date: I18n.l(week.start_date, format: :long),
          end_date: I18n.l(week.end_date, format: :long),
          capacity_indicator: week.capacity_indicator,
          learning_session: week.learning_session,
          content_description: week.content_description,
          session_indicators: week.session_indicators,
          evaluation_instrument: week.evaluation_instrument
        }
      end
    }
  end
end
