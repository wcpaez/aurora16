# frozen_string_literal: true

class LearningSessionSection < ApplicationRecord
  # Associations
  belongs_to :learning_session

  # Enums
  enum :section_type, {
    general_info: 0,
    didactic_sequence: 1,
    evaluation_activities: 2,
    checklist: 3
  }

  enum :status, { pending: 0, generating: 1, completed: 2, error: 3 }

  # Validations
  validates :section_type, uniqueness: { scope: :learning_session_id }
  validates :position, presence: true

  # Scopes
  scope :ordered, -> { order(:position) }

  # Mark section as generating
  def mark_as_generating!
    update!(status: :generating, error_message: nil)
  end

  # Mark section as completed with content
  def mark_as_completed!(content_text)
    update!(
      status: :completed,
      content: content_text,
      generated_at: Time.current,
      error_message: nil
    )
  end

  # Mark section as error with message
  def mark_as_error!(error_msg)
    update!(
      status: :error,
      error_message: error_msg
    )
  end
end
