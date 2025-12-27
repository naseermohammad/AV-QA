#!/bin/bash

# QA Round One - Run All Tests
# This script runs all test scripts in order following the business flow

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Create responses directory
mkdir -p responses

# Source common utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$PROJECT_ROOT/scripts/common.sh"

# Ensure tokens are generated
if [ ! -f "$PROJECT_ROOT/scripts/tokens/tokens.env" ]; then
    log_error "JWT tokens not found. Please run: cd $PROJECT_ROOT/scripts && ./generate-jwt.sh"
    exit 1
fi

# Load tokens
source "$PROJECT_ROOT/scripts/tokens/tokens.env"

log_info "========================================="
log_info "Starting QA Round One - All Tests"
log_info "========================================="
log_info ""

# Test execution order following business flow
TESTS=(
    "01-test-uoc-list.sh"
    "02-test-project-creation.sh"
    "03-test-project-list.sh"
    "09-test-project-get.sh"
    "08-test-org-users.sh"
    "04-test-user-roles.sh"
    "05-test-assessment-creation.sh"
    "06-test-assessment-items.sh"
    "07-test-discussion-threads.sh"
)

FAILED_TESTS=()
PASSED_TESTS=()

for test_script in "${TESTS[@]}"; do
    if [ -f "$test_script" ]; then
        log_info ""
        log_info ">>> Running: $test_script"
        log_info "----------------------------------------"
        
        if bash "$test_script"; then
            PASSED_TESTS+=("$test_script")
            log_success "✓ $test_script - PASSED"
        else
            FAILED_TESTS+=("$test_script")
            log_error "✗ $test_script - FAILED"
        fi
        
        log_info "----------------------------------------"
        sleep 1  # Brief pause between tests
    else
        log_warning "Test script not found: $test_script"
    fi
done

# Summary
log_info ""
log_info "========================================="
log_info "QA Round One - Test Summary"
log_info "========================================="
log_info ""
log_info "Total Tests: ${#TESTS[@]}"
log_success "Passed: ${#PASSED_TESTS[@]}"
if [ ${#FAILED_TESTS[@]} -gt 0 ]; then
    log_error "Failed: ${#FAILED_TESTS[@]}"
    log_error ""
    log_error "Failed Tests:"
    for test in "${FAILED_TESTS[@]}"; do
        log_error "  - $test"
    done
    log_error ""
    log_error "Check test-results.log and responses/ directory for details"
    log_error "Create GitHub Issues for bugs using ISSUE_TEMPLATE.md"
    exit 1
else
    log_success ""
    log_success "All tests passed! ✓"
    exit 0
fi

