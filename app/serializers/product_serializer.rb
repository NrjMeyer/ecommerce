class ProductSerializer
  include JSONAPI::Serializer
  attributes :id, :name, :description, :price, :stock
  belongs_to :category
end
