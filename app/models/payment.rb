class Payment < ApplicationRecord
  belongs_to :user

  # Validations
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :payment_method, presence: true
  validates :payment_date, presence: true

  # Scopes
  scope :recent, -> { order(payment_date: :desc) }
  scope :by_year, ->(year) { where("EXTRACT(YEAR FROM payment_date) = ?", year) }

  # Payment methods
  PAYMENT_METHODS = %w[yape efectivo transferencia otro].freeze

  validates :payment_method, inclusion: { in: PAYMENT_METHODS }

  # Helper method for formatted amount
  def formatted_amount
    "S/ #{format('%.2f', amount)}"
  end
end
