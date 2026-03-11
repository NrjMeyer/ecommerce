class OrderItemSerializer
  include JSONAPI::Serializer
  attributes :id, :quantity, :unit_price

  belongs_to :product
end
