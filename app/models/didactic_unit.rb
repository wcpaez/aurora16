class DidacticUnit < ApplicationRecord
  # Associations
  belongs_to :modular_certification
  belongs_to :curriculum_plan
  has_many :course_offerings, dependent: :restrict_with_error

  # Enums
  enum :capacity_type, {
    technical: 0,      # Capacidades Técnicas o Específicas
    employability: 1   # Capacidades de Empleabilidad
  }, prefix: true

  # Callbacks
  before_save :calculate_totals

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: { scope: :curriculum_plan_id }
  validates :capacity_type, presence: true
  validates :theoretical_credits, :practical_credits, :theoretical_hours, :practical_hours,
            numericality: { greater_than_or_equal_to: 0, allow_nil: true }

  # Ensure indicators is always an array
  def indicators
    super || []
  end

  # Helper to build indicators from form params
  def indicators_attributes=(attributes)
    self.indicators = attributes.values.reject { |i| i["description"].blank? && i["contents"].blank? }
  end

  private

  def calculate_totals
    self.credits = (theoretical_credits || 0) + (practical_credits || 0)
    self.total_hours = (theoretical_hours || 0) + (practical_hours || 0)
  end
end
