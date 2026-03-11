class OrderSerializer
  include JSONAPI::Serializer
  attributes :id, :status, :total, :created_at

  belongs_to :user
  has_many :order_items
end
