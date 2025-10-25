class AcademicProgram < ApplicationRecord
  # Associations
  belongs_to :organization
  has_many :curriculum_plans, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :organization, presence: true

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_organization, ->(org_id) { where(organization_id: org_id) }
end
