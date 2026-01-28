class Organization < ApplicationRecord
  # Active Storage attachments
  has_one_attached :logo
  has_one_attached :syllabus_template

  # Associations
  has_many :academic_programs, dependent: :restrict_with_error
  has_many :academic_periods, dependent: :restrict_with_error

  # Scopes
  scope :active, -> { where(active: true) }

  # Validations
  validates :name, presence: true, uniqueness: true

  # Logo validations
  validate :validate_logo_content_type, if: -> { logo.attached? }
  validate :validate_logo_size, if: -> { logo.attached? }

  # Syllabus template validations
  validate :validate_syllabus_template_content_type, if: -> { syllabus_template.attached? }
  validate :validate_syllabus_template_size, if: -> { syllabus_template.attached? }

  private

  def validate_logo_content_type
    acceptable_types = [ "image/png", "image/jpg", "image/jpeg", "image/svg+xml" ]
    unless logo.content_type.in?(acceptable_types)
      errors.add(:logo, "must be a PNG, JPG, JPEG, or SVG image")
    end
  end

  def validate_logo_size
    if logo.byte_size > 5.megabytes
      errors.add(:logo, "must be less than 5MB")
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
