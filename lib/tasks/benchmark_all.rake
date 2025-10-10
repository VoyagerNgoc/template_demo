# frozen_string_literal: true

namespace :benchmark do
  desc "Run all benchmarks (templates + controller + memory)"
  task all: :environment do
    puts "\n" + "🚀 "*40
    puts "Running Complete Benchmark Suite"
    puts "🚀 "*40 + "\n"
    
    puts "Environment: #{Rails.env}"
    puts "Ruby: #{RUBY_VERSION}"
    puts "Rails: #{Rails.version}"
    puts "Products: #{Product.count}"
    
    # 1. Pure template rendering
    puts "\n\n" + "📝 "*40
    puts "STEP 1: Pure Template Rendering (ActionView isolated)"
    puts "📝 "*40
    Rake::Task['benchmark:templates'].invoke
    
    # 2. Controller benchmark
    puts "\n\n" + "🎮 "*40
    puts "STEP 2: Controller Benchmark (Full request cycle)"
    puts "🎮 "*40
    Rake::Task['benchmark:controller'].invoke
    
    # 3. Memory profiling
    puts "\n\n" + "💾 "*40
    puts "STEP 3: Memory Profiling"
    puts "💾 "*40
    Rake::Task['benchmark:memory'].invoke
    
    puts "\n\n" + "✅ "*40
    puts "All benchmarks completed successfully!"
    puts "✅ "*40
    puts "\nCheck tmp/ directory for detailed reports."
    puts "\n"
  end
end

