# Clear existing products
Product.destroy_all

categories = ["Electronics", "Clothing", "Books", "Home & Garden", "Sports", "Toys", "Food"]
brands = ["BrandA", "BrandB", "BrandC", "BrandD", "BrandE"]
colors = ["Red", "Blue", "Green", "Black", "White", "Yellow", "Purple", "Orange"]
sizes = ["XS", "S", "M", "L", "XL", "XXL"]

# Create 100 products for better performance testing
100.times do |i|
  Product.create!(
    name: "Product #{i + 1} - Premium Quality Item",
    description: "This is a detailed description of product #{i + 1}. " * 5 + 
                 "It contains multiple features and specifications that make it unique. " * 3 +
                 "High quality materials and excellent craftsmanship ensure durability.",
    price: rand(10.0..1000.0).round(2),
    category: categories.sample,
    brand: brands.sample,
    stock: rand(0..100),
    rating: rand(1.0..5.0).round(2),
    image_url: "https://via.placeholder.com/300x300?text=Product+#{i + 1}",
    featured: [true, false].sample,
    sku: "SKU-#{sprintf('%05d', i + 1)}",
    color: colors.sample,
    size: sizes.sample
  )
end

puts "Created #{Product.count} products!"
