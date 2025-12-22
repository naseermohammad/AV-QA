#!/bin/bash

# Test: List Projects
# Business Flow Step: Project Management

source ../scripts/common.sh

TEST_NAME="03-test-project-list"

log_info "=== $TEST_NAME ==="

# Test with Admin user
log_info "Testing project list with Admin user (admin-user-001)"
HTTP_STATUS=$(api_call "GET" "/v1/projects" "$TOKEN_ADMIN" "" "${TEST_NAME}-admin-response.json" "List Projects - Admin")

if assert_status "$HTTP_STATUS" "200" "List Projects - Admin user"; then
    log_success "✓ Test passed: Admin can list projects"
else
    log_error "✗ Test failed: Admin cannot list projects"
    exit 1
fi

# Test with Lead Validator
log_info "Testing project list with Lead Validator user (admin-user-002)"
HTTP_STATUS=$(api_call "GET" "/v1/projects" "$TOKEN_LEAD_VALIDATOR" "" "${TEST_NAME}-lead-validator-response.json" "List Projects - Lead Validator")

if assert_status "$HTTP_STATUS" "200" "List Projects - Lead Validator user"; then
    log_success "✓ Test passed: Lead Validator can list projects"
else
    log_error "✗ Test failed: Lead Validator cannot list projects"
    exit 1
fi

# Test with Validator
log_info "Testing project list with Validator user (admin-user-003)"
HTTP_STATUS=$(api_call "GET" "/v1/projects" "$TOKEN_VALIDATOR" "" "${TEST_NAME}-validator-response.json" "List Projects - Validator")

if assert_status "$HTTP_STATUS" "200" "List Projects - Validator user"; then
    log_success "✓ Test passed: Validator can list projects"
else
    log_error "✗ Test failed: Validator cannot list projects"
    exit 1
fi

log_success "=== All tests passed for $TEST_NAME ==="

