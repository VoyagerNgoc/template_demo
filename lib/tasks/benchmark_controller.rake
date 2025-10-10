# frozen_string_literal: true

namespace :benchmark do
  desc "Benchmark via controller (with minimal middleware overhead)"
  task controller: :environment do
    require 'benchmark'
    
    puts "\n" + "="*80
    puts "Controller Benchmark - Full Request Cycle"
    puts "="*80
    
    # Setup integration session
    app = ActionDispatch::Integration::Session.new(Rails.application)
    
    # Warm-up
    puts "\nWarming up..."
    ['/erb', '/haml', '/slim'].each do |path|
      2.times do
        app.get path
        print "."
      end
    end
    puts " ✓\n"
    
    # Force GC
    GC.start
    
    # Number of runs
    n = 50
    puts "Running #{n} iterations for each template...\n"
    
    results = {}
    
    ['/erb', '/haml', '/slim'].each do |path|
      engine = path.delete('/').upcase
      puts "\nBenchmarking #{engine}..."
      
      times = []
      
      n.times do |i|
        GC.start if i % 10 == 0  # GC every 10 runs
        
        time = Benchmark.realtime { app.get path }
        times << time * 1000  # Convert to milliseconds
        
        print "." if i % 10 == 0
      end
      
      puts " ✓"
      
      # Calculate statistics
      sorted_times = times.sort
      avg = times.sum / times.size
      min = times.min
      max = times.max
      median = sorted_times[times.size / 2]
      p95 = sorted_times[(times.size * 0.95).to_i]
      p99 = sorted_times[(times.size * 0.99).to_i]
      stddev = Math.sqrt(times.map { |t| (t - avg)**2 }.sum / times.size)
      
      results[path] = {
        avg: avg,
        min: min,
        max: max,
        median: median,
        p95: p95,
        p99: p99,
        stddev: stddev
      }
    end
    
    # Display results
    puts "\n" + "="*80
    puts "Results (#{n} runs each):"
    puts "="*80 + "\n"
    
    results.each do |path, stats|
      engine = path.delete('/').upcase
      puts "#{engine}:"
      puts "  Average:  #{stats[:avg].round(2)}ms"
      puts "  Median:   #{stats[:median].round(2)}ms"
      puts "  Min:      #{stats[:min].round(2)}ms"
      puts "  Max:      #{stats[:max].round(2)}ms"
      puts "  95th:     #{stats[:p95].round(2)}ms"
      puts "  99th:     #{stats[:p99].round(2)}ms"
      puts "  Std Dev:  #{stats[:stddev].round(2)}ms"
      puts ""
    end
    
    # Compare relative performance
    erb_avg = results['/erb'][:avg]
    haml_avg = results['/haml'][:avg]
    slim_avg = results['/slim'][:avg]
    
    puts "="*80
    puts "Relative Performance (vs ERB):"
    puts "="*80
    puts "ERB:  baseline (#{erb_avg.round(2)}ms)"
    
    haml_diff = ((haml_avg / erb_avg - 1) * 100).round(1)
    puts "HAML: #{haml_diff > 0 ? '+' : ''}#{haml_diff}% (#{haml_avg.round(2)}ms) - #{haml_diff > 0 ? 'slower' : 'faster'}"
    
    slim_diff = ((slim_avg / erb_avg - 1) * 100).round(1)
    puts "SLIM: #{slim_diff > 0 ? '+' : ''}#{slim_diff}% (#{slim_avg.round(2)}ms) - #{slim_diff > 0 ? 'slower' : 'faster'}"
    
    puts "\n" + "="*80
    puts "Benchmark completed!"
    puts "="*80 + "\n"
  end
end

