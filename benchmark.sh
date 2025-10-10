#!/bin/bash

# Template Engine Benchmark Script
# Usage: ./benchmark.sh [setup|run|compare]

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Template Engine Benchmark Tool${NC}"
echo -e "${BLUE}======================================${NC}\n"

function setup() {
    echo -e "${YELLOW}Setting up the project...${NC}\n"
    
    echo "1. Installing gems..."
    bundle install
    
    echo -e "\n2. Creating database..."
    rails db:create
    
    echo -e "\n3. Running migrations..."
    rails db:migrate
    
    echo -e "\n4. Seeding data (100 products)..."
    rails db:seed
    
    echo -e "\n${GREEN}✓ Setup complete!${NC}"
    echo -e "Run ${BLUE}./benchmark.sh run${NC} to start benchmarking\n"
}

function check_server() {
    if ! curl -s http://localhost:3000 > /dev/null 2>&1; then
        echo -e "${RED}✗ Rails server is not running!${NC}"
        echo -e "Please start the server first: ${BLUE}rails server${NC}\n"
        exit 1
    fi
}

function warm_up() {
    local url=$1
    local name=$2
    
    echo -e "${YELLOW}Warming up $name...${NC}"
    for i in {1..3}; do
        curl -s "$url" > /dev/null
        echo -n "."
    done
    echo " done"
}

function benchmark_url() {
    local url=$1
    local name=$2
    
    echo -e "\n${BLUE}Benchmarking $name${NC}"
    echo "URL: $url"
    
    # Warm up
    warm_up "$url" "$name"
    
    # Benchmark
    echo -e "\nRunning benchmark (10 requests, 2 concurrent)..."
    
    # Simple timing test
    local start=$(date +%s%N)
    for i in {1..10}; do
        curl -s "$url" > /dev/null
    done
    local end=$(date +%s%N)
    
    local duration=$(( (end - start) / 1000000 ))
    local avg=$(( duration / 10 ))
    
    echo -e "${GREEN}Average time: ${avg}ms${NC}"
    
    return $avg
}

function run_benchmark() {
    echo -e "${YELLOW}Starting benchmark...${NC}\n"
    
    check_server
    
    # Benchmark each template
    benchmark_url "http://localhost:3000/erb" "ERB Template"
    erb_time=$?
    
    benchmark_url "http://localhost:3000/haml" "HAML Template"
    haml_time=$?
    
    benchmark_url "http://localhost:3000/slim" "SLIM Template"
    slim_time=$?
    
    # Summary
    echo -e "\n${BLUE}======================================${NC}"
    echo -e "${BLUE}Benchmark Results${NC}"
    echo -e "${BLUE}======================================${NC}"
    echo -e "ERB:  ${erb_time}ms"
    echo -e "HAML: ${haml_time}ms ($(( (haml_time - erb_time) * 100 / erb_time ))% vs ERB)"
    echo -e "SLIM: ${slim_time}ms ($(( (slim_time - erb_time) * 100 / erb_time ))% vs ERB)"
    echo -e "${BLUE}======================================${NC}\n"
}

function compare_templates() {
    echo -e "${YELLOW}Comparing template files...${NC}\n"
    
    local erb_file="app/views/products/index.html.erb"
    local haml_file="app/views/products/index_haml.html.haml"
    local slim_file="app/views/products/index_slim.html.slim"
    
    if [ ! -f "$erb_file" ] || [ ! -f "$haml_file" ] || [ ! -f "$slim_file" ]; then
        echo -e "${RED}✗ One or more template files not found!${NC}\n"
        exit 1
    fi
    
    erb_lines=$(wc -l < "$erb_file" | tr -d ' ')
    haml_lines=$(wc -l < "$haml_file" | tr -d ' ')
    slim_lines=$(wc -l < "$slim_file" | tr -d ' ')
    
    erb_chars=$(wc -c < "$erb_file" | tr -d ' ')
    haml_chars=$(wc -c < "$haml_file" | tr -d ' ')
    slim_chars=$(wc -c < "$slim_file" | tr -d ' ')
    
    echo -e "${BLUE}Lines of Code:${NC}"
    echo "ERB:  $erb_lines lines"
    echo "HAML: $haml_lines lines ($(( (erb_lines - haml_lines) * 100 / erb_lines ))% less)"
    echo "SLIM: $slim_lines lines ($(( (erb_lines - slim_lines) * 100 / erb_lines ))% less)"
    
    echo -e "\n${BLUE}File Size (characters):${NC}"
    echo "ERB:  $erb_chars chars"
    echo "HAML: $haml_chars chars ($(( (erb_chars - haml_chars) * 100 / erb_chars ))% less)"
    echo "SLIM: $slim_chars chars ($(( (erb_chars - slim_chars) * 100 / erb_chars ))% less)"
    
    echo -e "\n${GREEN}✓ Comparison complete!${NC}\n"
}


# Main
case "${1:-help}" in
    setup)
        setup
        ;;
    run)
        run_benchmark
        ;;
    compare)
        compare_templates
        ;;
    help)
        show_help
        ;;
    *)
        echo -e "${RED}Unknown command: $1${NC}\n"
        show_help
        exit 1
        ;;
esac

