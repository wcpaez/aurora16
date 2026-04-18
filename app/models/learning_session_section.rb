class LearningSessionSection < ApplicationRecord
  # Associations
  belongs_to :learning_session

  # Enums
  enum :section_type, {
    general_info: 0,                    # I. Información General
    didactic_sequence_inicio: 1,        # II. Secuencia Didáctica - Inicio
    didactic_sequence_proceso: 2,       # II. Secuencia Didáctica - Proceso
    didactic_sequence_cierre: 3,        # II. Secuencia Didáctica - Cierre
    evaluation_activity: 4,             # III. Actividad de Evaluación
    evaluation_instrument: 5            # III. Instrumento de Evaluación
  }

  enum :status, { pending: 0, generating: 1, completed: 2, error: 3 }

  # Validations
  validates :section_type, presence: true, uniqueness: { scope: :learning_session_id }
  validates :position, presence: true

  # Scopes
  scope :ordered, -> { order(:position) }
end
