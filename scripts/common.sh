#!/bin/bash

# Common utilities for QA test scripts

# Default configuration
API_BASE_URL="${API_BASE_URL:-https://ace-validator-from-proto-production.up.railway.app}"
#API_BASE_URL="${API_BASE_URL:-http://localhost:8080}"
RESPONSES_DIR="responses"
TEST_RESULTS_LOG="test-results.log"

# Load tokens if available (check relative paths)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -f "$PROJECT_ROOT/scripts/tokens/tokens.env" ]; then
    source "$PROJECT_ROOT/scripts/tokens/tokens.env"
elif [ -f "tokens/tokens.env" ]; then
    source tokens/tokens.env
fi

# Ensure directories exist
mkdir -p "$RESPONSES_DIR"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1" | tee -a "$TEST_RESULTS_LOG" >&2
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" | tee -a "$TEST_RESULTS_LOG" >&2
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$TEST_RESULTS_LOG" >&2
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$TEST_RESULTS_LOG" >&2
}

# Make API call and save response
api_call() {
    local method=$1
    local endpoint=$2
    local token=$3
    local data_file=$4
    local response_file=$5
    local description=$6
    
    local url="$API_BASE_URL$endpoint"
    local curl_cmd="curl -s -w '\nHTTP_STATUS:%{http_code}' -X $method"
    
    curl_cmd="$curl_cmd -H 'Content-Type: application/json'"
    curl_cmd="$curl_cmd -H 'Authorization: Bearer $token'"
    
    log_info "  Using token: ${token:0:10}..."
    
    if [ -n "$data_file" ] && [ -f "$data_file" ]; then
        curl_cmd="$curl_cmd -d @$data_file"
    fi
    
    curl_cmd="$curl_cmd '$url'"
    
    log_info "Testing: $description"
    log_info "  $method $endpoint"
    
    local response=$(eval $curl_cmd)
    local http_body=$(echo "$response" | sed '$d')
    local http_status=$(echo "$response" | grep -o 'HTTP_STATUS:[0-9]*' | cut -d: -f2)
    
    # Save response to file
    if [ -n "$response_file" ]; then
        echo "$http_body" > "$RESPONSES_DIR/$response_file"
    fi
    
    # Return status code for evaluation
    echo "$http_status"
}

# Extract value from JSON response
extract_json_value() {
    local json_file=$1
    local key=$2
    
    if command -v jq &> /dev/null; then
        jq -r ".$key" "$json_file" 2>/dev/null || echo ""
    else
        grep -o "\"$key\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$json_file" | cut -d'"' -f4
    fi
}

# Assert HTTP status code
assert_status() {
    local actual=$1
    local expected=$2
    local message=$3
    
    if [ "$actual" = "$expected" ]; then
        log_success "$message (Status: $actual)"
        return 0
    else
        log_error "$message - Expected: $expected, Got: $actual"
        return 1
    fi
}

# Generate unique ID for testing
generate_id() {
    if command -v sha256sum &> /dev/null; then
        date +%s | sha256sum | head -c 16
    elif command -v shasum &> /dev/null; then
        date +%s | shasum -a 256 | head -c 16
    else
        # Fallback: use date and random
        echo "$(date +%s)$$" | openssl dgst -sha256 | head -c 16
    fi
}

# Wait for async operations
wait_for_completion() {
    local max_wait=${1:-30}
    local check_function=$2
    local interval=${3:-2}
    
    local elapsed=0
    while [ $elapsed -lt $max_wait ]; do
        if eval "$check_function"; then
            return 0
        fi
        sleep $interval
        elapsed=$((elapsed + interval))
    done
    return 1
}

