class OrderItem < ApplicationRecord
  belongs_to :order_request

  enum :status, {
    matched: "matched",
    pending: "pending"
  }, validate: true

  validates :position_number, numericality: { only_integer: true, greater_than: 0 }
  validates :client_name, presence: true
  validates :quantity, numericality: { greater_than: 0 }
  validates :unit, presence: true
  validates :status, presence: true

  validates :unit_price_kopecks,
            numericality: { greater_than_or_equal_to: 0 },
            allow_nil: true

  # Считаем общую стоимость позиций
  def line_total_kopecks
    return nil if unit_price_kopecks.nil?

    (quantity * unit_price_kopecks / 100).round(2, BigDecimal::ROUND_HALF_UP)
  end
end
