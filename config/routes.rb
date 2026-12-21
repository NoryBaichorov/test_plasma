Rails.application.routes.draw do
  get "orders/:number", to: "order_requests#show", as: :order
end
