class OrderRequest < ApplicationRecord
  belongs_to :customer
  has_many :order_items, dependent: :destroy

  has_one_attached :invoice_pdf

  enum :processing_status, {
    received: "received",
    processing: "processing",
    offer_prepared: "offer_prepared",
    completed: "completed"
  }, validate: true

  enum :payment_status, {
    unpaid: "unpaid",
    paid: "paid"
  }, validate: true

  validates :number, presence: true, uniqueness: true
  validates :processing_status, presence: true
  validates :payment_status, presence: true
  validates :currency, presence: true
  validates :payer, presence: true

  # считаем кол-во найденных позиций
  def matched_items_count
    order_items.matched.count
  end
  
  # считаем кол-во позиций находящихся в обработке
  def pending_items_count
    order_items.pending.count
  end

  # считаем кол-во всех позиций
  def total_items_count
    order_items.count
  end

  # считаем общую стоимость заказа
  def total_kopecks
    order_items.matched.to_a.sum(BigDecimal("0.00")) do |item|
      item.line_total_kopecks || BigDecimal("0.00")
    end
  end
end
