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

  # Serialize all learning session data for document generation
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
      week_number: syllabus_week.week_number,
      week_start_date: I18n.l(syllabus_week.start_date, format: :long),
      week_end_date: I18n.l(syllabus_week.end_date, format: :long),
      learning_session_title: syllabus_week.learning_session,
      capacity_indicator: syllabus_week.capacity_indicator,
      academic_period_name: academic_period.name,
      sections: learning_session_sections.ordered.map do |section|
        {
          type: section.section_type,
          type_label: I18n.t("activerecord.attributes.learning_session_section.section_types.#{section.section_type}"),
          content: section.content,
          position: section.position
        }
      end
    }
  end
end
