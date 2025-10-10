if defined?(Rack::MiniProfiler)
  # Enable the profiler in development
  Rack::MiniProfiler.config.tap do |c|
    # Enable it in development mode
    c.enabled = Rails.env.development?
    
    # Position of the badge on the page (left, right, top-left, top-right, bottom-left, bottom-right)
    c.position = 'left'
    
    # Start visible (set to true to start hidden, use ?pp=enable to show)
    c.start_hidden = false
    
    # Skip paths that we don't want to profile
    c.skip_paths = [
      '/assets/',
      '/packs/',
      '/favicon.ico'
    ]
    
    # Enable advanced debugging tools (flamegraph, memory profiling, etc.)
    c.enable_advanced_debugging_tools = true
    
    # Store results in memory (you can also use Redis or other stores)
    c.storage = Rack::MiniProfiler::MemoryStore
    
    # Maximum number of requests to store
    c.max_traces_to_show = 20
    
    # Backtrace filtering - remove Rails root from paths
    c.backtrace_remove = Rails.root.to_s + "/"
    c.backtrace_includes = [/^\/?(app|config|lib|test)/]
    
    # Show SQL queries (set to true to skip schema queries)
    c.skip_schema_queries = false
    
    # Authorization mode (:allow_all allows everyone in development)
    c.authorization_mode = :allow_all
  end
end

