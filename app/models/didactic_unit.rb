class DidacticUnit < ApplicationRecord
  # Associations
  belongs_to :modular_certification
  belongs_to :curriculum_plan
  has_many :course_offerings, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :curriculum_plan_id }

  # Ensure indicators is always an array
  def indicators
    super || []
  end

  # Helper to build indicators from form params
  def indicators_attributes=(attributes)
    self.indicators = attributes.values.reject { |i| i["description"].blank? && i["contents"].blank? }
  end
end
