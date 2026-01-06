class DidacticUnit < ApplicationRecord
  # Associations
  belongs_to :modular_certification
  belongs_to :curriculum_plan
  has_many :course_offerings, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :curriculum_plan_id }
end
