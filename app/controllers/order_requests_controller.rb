class OrderRequestsController < ApplicationController
  
  def index
    @order_requests = OrderRequest.includes(:customer, :order_items).order(created_at: :desc)
  end

  def show
    @order_request = OrderRequest.includes(:customer, :order_items).find_by!(number: params[:number])

    @order_items = @order_request.order_items.order(:position_number)
  end

  def invoice
    order_request = OrderRequest.find_by!(number: params[:number])

    pdf = InvoicePdfGenerator.new(order_request).generate

    send_data pdf, filename: "#{order_request.invoice_number}.pdf", type: "application/pdf", disposition: "attachment"
  end
end
