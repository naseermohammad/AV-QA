#!/bin/bash

# Test: List all Units of Competency (UoCs)
# Business Flow Step: UoC Setup

source ../scripts/common.sh

TEST_NAME="01-test-uoc-list"
RESPONSE_FILE="${TEST_NAME}-response.json"

log_info "=== $TEST_NAME ==="

# Test with Admin user
log_info "Testing with Admin user (admin-user-001)"
HTTP_STATUS=$(api_call "GET" "/v1/uocs" "$TOKEN_ADMIN" "" "$RESPONSE_FILE" "List all UoCs")

if assert_status "$HTTP_STATUS" "200" "List UoCs - Admin user"; then
    log_success "✓ Test passed: Admin can list UoCs"
    
    # Check if response has expected structure
    if [ -f "$RESPONSES_DIR/$RESPONSE_FILE" ]; then
        log_info "Response saved to: $RESPONSES_DIR/$RESPONSE_FILE"
    fi
else
    log_error "✗ Test failed: Admin cannot list UoCs"
    exit 1
fi

# Test with Lead Validator
log_info "Testing with Lead Validator user (admin-user-002)"
HTTP_STATUS=$(api_call "GET" "/v1/uocs" "$TOKEN_LEAD_VALIDATOR" "" "${TEST_NAME}-lead-validator-response.json" "List all UoCs")

if assert_status "$HTTP_STATUS" "200" "List UoCs - Lead Validator user"; then
    log_success "✓ Test passed: Lead Validator can list UoCs"
else
    log_error "✗ Test failed: Lead Validator cannot list UoCs"
    exit 1
fi

# Test with Validator
log_info "Testing with Validator user (admin-user-003)"
HTTP_STATUS=$(api_call "GET" "/v1/uocs" "$TOKEN_VALIDATOR" "" "${TEST_NAME}-validator-response.json" "List all UoCs")

if assert_status "$HTTP_STATUS" "200" "List UoCs - Validator user"; then
    log_success "✓ Test passed: Validator can list UoCs"
else
    log_error "✗ Test failed: Validator cannot list UoCs"
    exit 1
fi

log_success "=== All tests passed for $TEST_NAME ==="

