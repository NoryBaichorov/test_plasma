Rails.application.routes.draw do
  root "order_requests#index"
  
  get "orders/:number", to: "order_requests#show", as: :order

  get "orders/:number/invoice", to: "order_requests#invoice", as: :order_invoice
end
