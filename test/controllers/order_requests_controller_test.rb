require "test_helper"

class OrderRequestsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get order_requests_show_url
    assert_response :success
  end
end
