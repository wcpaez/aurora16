class Organization < ApplicationRecord
  # Active Storage attachment for logo
  has_one_attached :logo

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
end
