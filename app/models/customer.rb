class Customer < ApplicationRecord
    has_many :order_requests, dependent: :restrict_with_error

    validates :name, presence: true
    validates :inn, presence: true
    validates :address, presence: true
end
