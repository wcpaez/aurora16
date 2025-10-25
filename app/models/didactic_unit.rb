class DidacticUnit < ApplicationRecord
  # Associations
  belongs_to :modular_certification
  belongs_to :curriculum_plan

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :curriculum_plan_id }
end
