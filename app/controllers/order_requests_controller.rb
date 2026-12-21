class OrderRequestsController < ApplicationController
  def show
    @order_request = OrderRequest
      .includes(:customer, :order_items)
      .find_by!(number: params[:number])

    @order_items = @order_request.order_items.order(:position_number)
  end
end
