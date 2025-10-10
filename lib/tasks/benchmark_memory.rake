# frozen_string_literal: true

namespace :benchmark do
  desc "Memory profiling for each template engine"
  task memory: :environment do
    require 'memory_profiler'
    
    puts "\n" + "="*80
    puts "Memory Profiling - Object Allocation & Retention"
    puts "="*80
    
    # Preload data
    puts "\nPreloading data..."
    products = Product.all.to_a
    categories = Product.distinct.pluck(:category).compact.sort
    brands = Product.distinct.pluck(:brand).compact.sort
    featured_products = Product.featured.limit(5).to_a
    
    total_products = products.count
    in_stock_count = products.count { |p| p.stock > 0 }
    avg_rating = products.map(&:rating).compact.sum / products.size rescue 0
    
    puts "✓ Loaded #{products.size} products\n"
    
    # Setup view context via controller with fake request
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
    
    view = controller.view_context
    
    templates = {
      'ERB'  => 'products/index',
      'HAML' => 'products/index_haml',
      'SLIM' => 'products/index_slim'
    }
    
    all_results = {}
    
    templates.each do |engine, template|
      puts "\n" + "-"*80
      puts "Profiling #{engine}..."
      puts "-"*80
      
      # Warm-up
      2.times { view.render(template: template, formats: [:html]) }
      
      # Force GC before profiling
      GC.start
      
      # Profile memory
      report = MemoryProfiler.report do
        view.render(template: template, formats: [:html])
      end
      
      # Store results
      all_results[engine] = {
        total_allocated_mb: report.total_allocated_memsize / 1024.0 / 1024.0,
        total_retained_mb: report.total_retained_memsize / 1024.0 / 1024.0,
        total_allocated: report.total_allocated,
        total_retained: report.total_retained
      }
      
      puts "\n📊 Summary:"
      puts "  Total allocated:  #{all_results[engine][:total_allocated_mb].round(2)} MB"
      puts "  Total retained:   #{all_results[engine][:total_retained_mb].round(2)} MB"
      puts "  Objects allocated: #{all_results[engine][:total_allocated].to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
      puts "  Objects retained:  #{all_results[engine][:total_retained].to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
      
      puts "\n📦 Top 5 allocations by class:"
      report.allocated_memory_by_class.first(5).each_with_index do |stat, idx|
        count = stat[:count].to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
        size = stat[:size] || 0
        size_kb = (size / 1024.0).round(1)
        puts "  #{idx + 1}. #{stat[:data]}: #{count} objects, #{size_kb} KB"
      end
      
      # Save detailed report
      report_file = "tmp/memory_report_#{engine.downcase}.txt"
      File.write(report_file, report.pretty_print)
      puts "\n💾 Detailed report saved to: #{report_file}"
    end
    
    # Comparison
    puts "\n" + "="*80
    puts "Memory Comparison:"
    puts "="*80
    
    erb_allocated = all_results['ERB'][:total_allocated_mb]
    erb_objects = all_results['ERB'][:total_allocated]
    
    puts "\nMemory Allocated:"
    all_results.each do |engine, stats|
      diff = ((stats[:total_allocated_mb] / erb_allocated - 1) * 100).round(1)
      puts "  #{engine.ljust(4)}: #{stats[:total_allocated_mb].round(2)} MB  #{diff != 0 ? "(#{diff > 0 ? '+' : ''}#{diff}% vs ERB)" : '(baseline)'}"
    end
    
    puts "\nObjects Created:"
    all_results.each do |engine, stats|
      diff = ((stats[:total_allocated].to_f / erb_objects - 1) * 100).round(1)
      count = stats[:total_allocated].to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
      puts "  #{engine.ljust(4)}: #{count}  #{diff != 0 ? "(#{diff > 0 ? '+' : ''}#{diff}% vs ERB)" : '(baseline)'}"
    end
    
    puts "\n" + "="*80
    puts "Memory profiling completed!"
    puts "="*80 + "\n"
  end
end

