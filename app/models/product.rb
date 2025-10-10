class Product < ApplicationRecord
  validates :name, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, numericality: { greater_than_or_equal_to: 0 }
  validates :rating, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 5 }, allow_nil: true

  scope :featured, -> { where(featured: true) }
  scope :in_stock, -> { where("stock > ?", 0) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_brand, ->(brand) { where(brand: brand) }

  def in_stock?
    stock > 0
  end

  def discounted_price
    return price unless featured
    price * 0.85 # 15% discount for featured products
  end

  def stock_status
    return "Out of Stock" if stock == 0
    return "Low Stock" if stock < 10
    "In Stock"
  end
end

