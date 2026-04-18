class LearningSession < ApplicationRecord
  # Associations
  belongs_to :syllabus_week
  has_many :learning_session_sections, dependent: :destroy

  # Delegations
  delegate :syllabus, to: :syllabus_week
  delegate :teaching_assignment, to: :syllabus
  delegate :organization, :didactic_unit, :course_offering, to: :teaching_assignment

  # Enums
  enum :status, { pending: 0, generating: 1, completed: 2, failed: 3 }

  # Validations
  validates :syllabus_week_id, uniqueness: true

  # Methods
  def to_context_data
    {
      organization_name: organization.name,
      didactic_unit_name: didactic_unit.name,
      session_name: syllabus_week.learning_session,
      achievement_indicator: syllabus_week.capacity_indicator,
      session_indicators: syllabus_week.session_indicators,
      evaluation_instrument: syllabus_week.evaluation_instrument,
      theoretical_hours: didactic_unit.theoretical_hours,
      practical_hours: didactic_unit.practical_hours,
      syllabus_summary: syllabus.syllabus_sections.find_by(section_type: :summary)&.content,
      syllabus_competency: syllabus.syllabus_sections.find_by(section_type: :competency_unit)&.content,
      syllabus_methodology: syllabus.syllabus_sections.find_by(section_type: :methodology)&.content
    }
  end

  def editable?
    syllabus.editable?
  end
end
