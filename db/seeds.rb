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


# Создание дополнительных демонстрационных заявок
def create_demo_order(source, number, processing_status, matched_positions)
  order = OrderRequest.find_or_initialize_by(number: number)

  order.assign_attributes(
    customer: source.customer,
    processing_status: processing_status,
    payment_status: "unpaid",
    currency: source.currency,
    payer: source.payer.deep_dup,
    invoice_number: "DEMO-#{number}",
    invoice_is_training: true,
    invoice_note: "Демонстрационный учебный счёт."
  )

  order.save!

  source.order_items.order(:position_number).each do |source_item|
    matched = matched_positions.include?(source_item.position_number)

    item = order.order_items.find_or_initialize_by(
      position_number: source_item.position_number
    )

    item.assign_attributes(
      client_name: source_item.client_name,
      supplier_name: matched ? source_item.supplier_name : nil,
      supplier_sku: matched ? source_item.supplier_sku : nil,
      quantity: source_item.quantity,
      unit: source_item.unit,
      unit_price_kopecks: matched ? source_item.unit_price_kopecks : nil,
      shipping_eta: matched ? source_item.shipping_eta : nil,
      status: matched ? "matched" : "pending"
    )

    item.save!
  end

  puts "Создана демонстрационная заявка #{number}"
end

# Заявка 853934: только что получена
create_demo_order(
  order_request,
  "853934",
  "received",
  []
)

# Заявка 853935: подобрана половина товаров
create_demo_order(
  order_request,
  "853935",
  "processing",
  [1, 2, 3, 4, 5]
)

# Заявка 853936: полностью готовая заявка (10/10)
new_number = "853936"

raise "Заявка #{new_number} уже существует!" if OrderRequest.exists?(number: new_number)

OrderRequest.transaction do
  new_order = OrderRequest.create!(
    customer: customer,
    number: new_number,
    processing_status: "offer_prepared",
    payment_status: "unpaid",
    currency: data.fetch("currency"),
    payer: payer.deep_dup,
    invoice_number: "DEMO-#{new_number}",
    invoice_is_training: true,
    invoice_note: "Демонстрационный учебный счёт."
  )

  data.fetch("items").each do |item|
    attributes = {
      position_number: item.fetch("id"),
      client_name: item.fetch("clientName"),
      supplier_name: item["supplierName"],
      supplier_sku: item["supplierSku"],
      quantity: item.fetch("quantity"),
      unit: item.fetch("unit"),
      unit_price_kopecks: item["unitPriceKopecks"],
      shipping_eta: item["shippingEta"],
      status: "matched"
    }

    if item.fetch("status") == "pending"
      attributes.merge!(
        supplier_name: "ООО Учебный поставщик",
        supplier_sku: "TR-DN160-110-45",
        unit_price_kopecks: 125000,
        shipping_eta: "3–5 рабочих дней"
      )
    end

    new_order.order_items.create!(attributes)
  end

  puts "Демонстрационная заявка #{new_number} успешно создана."
end

puts "Демонстрационная заявка успешно загружена."
