# frozen_string_literal: true

namespace :benchmark do
  desc "Benchmark pure template rendering (isolated from controller/routing)"
  task templates: :environment do
    require 'benchmark/ips'
    
    puts "\n" + "="*80
    puts "Template Rendering Benchmark - Pure View Performance"
    puts "="*80
    
    # Preload all data into memory
    puts "\nPreloading data..."
    products = Product.all.to_a
    categories = Product.distinct.pluck(:category).compact.sort
    brands = Product.distinct.pluck(:brand).compact.sort
    featured_products = Product.featured.limit(5).to_a
    
    total_products = products.count
    in_stock_count = products.count { |p| p.stock > 0 }
    avg_rating = products.map(&:rating).compact.sum / products.size rescue 0
    
    puts "✓ Loaded #{products.size} products"
    puts "✓ #{categories.size} categories, #{brands.size} brands"
    puts "✓ #{featured_products.size} featured products"
    
    # Eager load Rails application
    puts "\nEager loading Rails application..."
    Rails.application.eager_load!
    puts "✓ Application eager loaded"
    
    # Setup view context with all instance variables
    puts "\nSetting up view context..."
    
    # Create a fake controller with fake request
    controller = ProductsController.new
    controller.request = ActionDispatch::TestRequest.create
    controller.response = ActionDispatch::TestResponse.new
    
    controller.instance_variable_set(:@products, products)
    controller.instance_variable_set(:@categories, categories)
    controller.instance_variable_set(:@brands, brands)
    controller.instance_variable_set(:@featured_products, featured_products)
    controller.instance_variable_set(:@total_products, total_products)
    controller.instance_variable_set(:@in_stock_count, in_stock_count)
    controller.instance_variable_set(:@avg_rating, avg_rating)
    
    # Get view context from controller
    view = controller.view_context
    
    puts "✓ View context ready"
    
    # Force GC before benchmarking
    GC.start
    puts "\n✓ GC completed"
    
    puts "\n" + "="*80
    puts "Running benchmarks (5s each + 2s warmup)..."
    puts "="*80 + "\n"
    
    Benchmark.ips do |x|
      x.config(time: 5, warmup: 2)
      
      x.report("ERB") do
        view.render(template: "products/index", formats: [:html])
      end
      
      x.report("HAML") do
        view.render(template: "products/index_haml", formats: [:html])
      end
      
      x.report("SLIM") do
        view.render(template: "products/index_slim", formats: [:html])
      end
      
      x.compare!
    end
    
    puts "\n" + "="*80
    puts "Benchmark completed!"
    puts "="*80 + "\n"
  end
end

