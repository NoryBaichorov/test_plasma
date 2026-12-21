require "json"

data = JSON.parse(
  File.read(Rails.root.join("db/data/order.json"))
)

# Покупатель
payer = data.fetch("payer")

customer = Customer.find_or_initialize_by(
  inn: payer.fetch("inn")
)

customer.assign_attributes(
  name: payer.fetch("name"),
  kpp: payer["kpp"],
  address: payer.fetch("address"),
  email: payer["email"]
)

customer.save!

# Заявка
order_request = OrderRequest.find_or_initialize_by(
  number: data.fetch("number")
)

order_request.assign_attributes(
  customer: customer,
  processing_status: "offer_prepared",
  payment_status: data.fetch("paymentStatus"),
  currency: data.fetch("currency"),
  payer: payer,
  invoice_number: data.dig("invoice", "number"),
  invoice_is_training: data.dig("invoice", "isTraining") || false,
  invoice_note: data.dig("invoice", "note")
)

order_request.save!

# Позиции заявки
data.fetch("items").each do |item|
  order_item = order_request.order_items.find_or_initialize_by(
    position_number: item.fetch("id")
  )

  order_item.assign_attributes(
    client_name: item.fetch("clientName"),
    supplier_name: item["supplierName"],
    supplier_sku: item["supplierSku"],
    quantity: item.fetch("quantity"),
    unit: item.fetch("unit"),
    unit_price_kopecks: item["unitPriceKopecks"],
    shipping_eta: item["shippingEta"],
    status: item.fetch("status")
  )

  order_item.save!
end

puts "Демонстрационная заявка успешно загружена."
