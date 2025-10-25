class ModularCertification < ApplicationRecord
  # Associations
  belongs_to :curriculum_plan
  has_many :didactic_units, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :position, presence: true, uniqueness: { scope: :curriculum_plan_id }

  # Default scope to order by position ascending
  default_scope { order(position: :asc) }
end
