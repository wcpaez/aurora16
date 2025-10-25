class CurriculumPlan < ApplicationRecord
  # Associations
  belongs_to :academic_program
  has_many :modular_certifications, dependent: :restrict_with_error
  has_many :didactic_units, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :duration_years, presence: true, numericality: { greater_than: 0 }
  validates :total_credits, presence: true, numericality: { greater_than: 0 }
  validates :active_from, presence: true
  validates :active_until, presence: true
  validate :validate_date_coherence

  # Scopes
  scope :active, -> { where(active: true) }
  scope :historical, -> { where(active: false) }
  scope :for_program, ->(program_id) { where(academic_program_id: program_id) }

  private

  def validate_date_coherence
    if active_from.present? && active_until.present? && active_from >= active_until
      errors.add(:active_until, "debe ser posterior a active_from")
    end
  end
end
