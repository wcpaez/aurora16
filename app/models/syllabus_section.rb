# frozen_string_literal: true

class SyllabusSection < ApplicationRecord
  # Associations
  belongs_to :syllabus

  # Enums
  enum :section_type, {
    general_info: 0,      # I. Información General
    summary: 1,           # II. Sumilla
    competency_unit: 2,   # III. Unidad de Competencia
    capabilities: 3,      # IV. Capacidades e Indicadores
    weekly_schedule: 4,   # V. Programación Semanal (metadata)
    methodology: 5,       # VI. Metodología
    resources: 6,         # VII. Ambientes y Recursos
    evaluation: 7         # VIII. Evaluación
  }

  enum :status, { pending: 0, generating: 1, completed: 2, error: 3 }

  # Validations
  validates :section_type, presence: true
  validates :position, presence: true
  validates :section_type, uniqueness: { scope: :syllabus_id }

  # Scopes
  scope :ordered, -> { order(:position) }
end
