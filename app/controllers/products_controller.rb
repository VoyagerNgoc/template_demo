class ProductsController < ApplicationController
  before_action :load_products

  def erb_view
    render :index
  end

  def haml_view
    render :index_haml
  end

  def slim_view
    render :index_slim
  end

  private

  def load_products
    @products = Product.all.order(:name)
    @categories = Product.distinct.pluck(:category).compact.sort
    @brands = Product.distinct.pluck(:brand).compact.sort
    @featured_products = Product.featured.limit(5)
    @total_products = Product.count
    @in_stock_count = Product.in_stock.count
    @avg_rating = Product.average(:rating).to_f.round(2)
  end
end

