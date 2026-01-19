# frozen_string_literal: true

class CourseOffering < ApplicationRecord
  # Associations
  belongs_to :academic_period
  belongs_to :didactic_unit
  has_many :teaching_assignments, dependent: :destroy

  # Delegations
  delegate :organization, to: :academic_period
  delegate :curriculum_plan, :modular_certification, to: :didactic_unit

  # Validations
  validates :section_code, presence: true
  validates :section_code, uniqueness: {
    scope: [ :academic_period_id, :didactic_unit_id ],
    message: "ya existe para esta unidad didáctica en este periodo"
  }
  validates :capacity, numericality: { greater_than: 0 }, allow_nil: true

  # Enums
  enum :modality, { in_person: 0, virtual: 1, hybrid: 2 }, default: :in_person

  # Scopes
  scope :for_period, ->(period_id) { where(academic_period_id: period_id) }

  # Helper methods
  def full_code
    "#{didactic_unit.code}-#{section_code}"
  end

  def teachers_count
    teaching_assignments.count
  end

  def teachers
    teaching_assignments.includes(:user).map(&:user)
  end
end
