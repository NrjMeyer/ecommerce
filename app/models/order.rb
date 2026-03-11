class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  enum :status, { pending: 0, paid: 1, shipped: 2, cancelled: 3 }

  validates :status, presence: true
  validates :total, numericality: { greater_than_or_equal_to: 0 }

  def calculate_total
    self.total = order_items.sum { |item| item.quantity.to_i * item.unit_price.to_f }
  end
end
