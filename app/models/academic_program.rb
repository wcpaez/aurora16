class AcademicProgram < ApplicationRecord
  # Active Storage attachments
  has_one_attached :syllabus_template

  # Associations
  belongs_to :organization
  belongs_to :coordinator, class_name: "User", optional: true
  has_many :curriculum_plans, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :organization, presence: true

  validate :coordinator_uniqueness_with_context, if: :coordinator_id?
  validate :coordinator_must_have_coordinator_role, if: :coordinator_id?

  # Syllabus template validations
  validate :validate_syllabus_template_content_type, if: -> { syllabus_template.attached? }
  validate :validate_syllabus_template_size, if: -> { syllabus_template.attached? }

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_organization, ->(org_id) { where(organization_id: org_id) }
  scope :with_coordinator, -> { where.not(coordinator_id: nil) }
  scope :without_coordinator, -> { where(coordinator_id: nil) }

  # JSONB attribute accessors with defaults
  def specific_competencies
    super || []
  end

  def employability_competencies
    super || []
  end

  def performance_scopes
    super || []
  end

  # Coordinator helper methods
  def has_coordinator?
    coordinator_id.present?
  end

  def coordinator_name
    coordinator&.full_name || coordinator&.display_name
  end

  def coordinator_email
    coordinator&.email
  end

  private

  def coordinator_uniqueness_with_context
    return unless coordinator_id.present?

    existing_program = AcademicProgram.where(coordinator_id: coordinator_id)
                                      .where.not(id: id)
                                      .first

    if existing_program
      errors.add(:coordinator_id, "ya está asignado al programa '#{existing_program.name}'")
    end
  end

  def coordinator_must_have_coordinator_role
    if coordinator && !coordinator.coordinator?
      errors.add(:coordinator_id, "debe ser un usuario con rol de coordinador")
    end
  end

  def validate_syllabus_template_content_type
    acceptable_types = [ "application/vnd.openxmlformats-officedocument.wordprocessingml.document" ]
    unless syllabus_template.content_type.in?(acceptable_types)
      errors.add(:syllabus_template, "debe ser un archivo .docx")
    end
  end

  def validate_syllabus_template_size
    if syllabus_template.byte_size > 10.megabytes
      errors.add(:syllabus_template, "debe ser menor a 10MB")
    end
  end
end
