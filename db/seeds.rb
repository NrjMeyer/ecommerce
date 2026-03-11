# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
puts "🧹 Nettoyage..."
OrderItem.destroy_all if defined?(OrderItem)
Order.destroy_all if defined?(Order)
Product.destroy_all
Category.destroy_all
User.destroy_all

puts "👤 Création des users..."
admin = User.create!(
  email: "admin@shop.com",
  password: "123456",
  password_confirmation: "123456",
  role: :admin
)

3.times do |i|
  User.create!(
    email: "customer#{i + 1}@shop.com",
    password: "123456",
    password_confirmation: "123456",
    role: :customer
  )
end

puts "📦 Création des catégories..."
categories = [
  "Électronique",
  "Vêtements",
  "Maison & Jardin",
  "Sport & Loisirs",
  "Livres"
].map { |name| Category.create!(name: name) }

puts "🛍️ Création des produits..."
products_data = {
  "Électronique" => [
    { name: "iPhone 15",         price: 999.99,  stock: 30 },
    { name: "Samsung Galaxy S24",price: 849.99,  stock: 25 },
    { name: "MacBook Pro 14\"",  price: 1999.99, stock: 10 },
    { name: "AirPods Pro",       price: 249.99,  stock: 50 },
    { name: "iPad Air",          price: 749.99,  stock: 20 },
  ],
  "Vêtements" => [
    { name: "T-shirt Nike",      price: 29.99,   stock: 100 },
    { name: "Jean Levi's 501",   price: 89.99,   stock: 60 },
    { name: "Veste North Face",  price: 199.99,  stock: 35 },
    { name: "Sneakers Adidas",   price: 119.99,  stock: 45 },
    { name: "Casquette New Era", price: 34.99,   stock: 80 },
  ],
  "Maison & Jardin" => [
    { name: "Cafetière Nespresso", price: 149.99, stock: 20 },
    { name: "Robot cuiseur",       price: 299.99, stock: 15 },
    { name: "Lampe de bureau LED", price: 49.99,  stock: 40 },
    { name: "Aspirateur Dyson",    price: 449.99, stock: 12 },
    { name: "Plante artificielle", price: 24.99,  stock: 70 },
  ],
  "Sport & Loisirs" => [
    { name: "Vélo de route",       price: 799.99, stock: 8  },
    { name: "Tapis de yoga",       price: 39.99,  stock: 55 },
    { name: "Haltères 10kg",       price: 59.99,  stock: 30 },
    { name: "Raquette de tennis",  price: 129.99, stock: 22 },
    { name: "Montre Garmin",       price: 349.99, stock: 18 },
  ],
  "Livres" => [
    { name: "Clean Code",          price: 34.99,  stock: 40 },
    { name: "The Pragmatic Programmer", price: 39.99, stock: 35 },
    { name: "Design Patterns",     price: 44.99,  stock: 25 },
    { name: "L'Alchimiste",        price: 12.99,  stock: 90 },
    { name: "Dune",                price: 14.99,  stock: 75 },
  ]
}

products_data.each do |category_name, products|
  category = categories.find { |c| c.name == category_name }
  products.each do |p|
    Product.create!(
      name: p[:name],
      description: "Description de #{p[:name]}. Produit de qualité supérieure.",
      price: p[:price],
      stock: p[:stock],
      category: category
    )
  end
end

puts ""
puts "✅ Seed terminé !"
puts "   👤 #{User.count} users (1 admin + #{User.customer.count} customers)"
puts "   📦 #{Category.count} catégories"
puts "   🛍️  #{Product.count} produits"
puts ""
puts "🔑 Connexions :"
puts "   Admin    → admin@shop.com / 123456"
puts "   Customer → customer1@shop.com / 123456"

puts "🛒 Création des commandes..."
customers = User.customer
products  = Product.all

3.times do |i|
  user  = customers.sample
  items = products.sample(rand(1..3))

  order = Order.create!(user: user, status: :pending, total: 0)

  items.each do |product|
    qty = rand(1..3)
    OrderItem.create!(
      order:      order,
      product:    product,
      quantity:   qty,
      unit_price: product.price
    )
    product.decrement!(:stock, qty)
  end

  order.reload.calculate_total rescue nil
  order.save!
end

puts "   🛒 #{Order.count} commandes créées"
