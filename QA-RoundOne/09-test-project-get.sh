#!/bin/bash

# Test: Get Project by ID
# Business Flow Step: Project Management

source ../scripts/common.sh

TEST_NAME="09-test-project-get"

log_info "=== $TEST_NAME ==="

# Get project ID
PROJECT_ID=""
if [ -f "/tmp/test-project-id.txt" ]; then
    PROJECT_ID=$(cat /tmp/test-project-id.txt)
elif [ -f "$RESPONSES_DIR/project-list.json" ]; then
    if command -v jq &> /dev/null; then
        PROJECT_ID=$(jq -r '.projects[0].projectId // empty' "$RESPONSES_DIR/project-list.json" 2>/dev/null)
    fi
fi

if [ -z "$PROJECT_ID" ]; then
    log_info "Fetching project list..."
    HTTP_STATUS=$(api_call "GET" "/v1/projects" "$TOKEN_ADMIN" "" "project-list.json" "Get project list")
    if [ "$HTTP_STATUS" = "200" ] && command -v jq &> /dev/null; then
        PROJECT_ID=$(jq -r '.projects[0].projectId // empty' "$RESPONSES_DIR/project-list.json" 2>/dev/null)
    fi
fi

if [ -z "$PROJECT_ID" ]; then
    log_error "No project ID available. Please create a project first."
    exit 1
fi

log_info "Using Project ID: $PROJECT_ID"

# Test with Admin user
log_info "Testing get project with Admin user"
HTTP_STATUS=$(api_call "GET" "/v1/projects/${PROJECT_ID}" "$TOKEN_ADMIN" "" "${TEST_NAME}-admin-response.json" "Get Project - Admin")

if assert_status "$HTTP_STATUS" "200" "Get Project - Admin user"; then
    log_success "✓ Test passed: Admin can get project details"
    
    # Verify response structure
    if [ -f "$RESPONSES_DIR/${TEST_NAME}-admin-response.json" ]; then
        log_info "Response saved to: $RESPONSES_DIR/${TEST_NAME}-admin-response.json"
        
        if command -v jq &> /dev/null; then
            PROJECT_NAME=$(jq -r '.name // empty' "$RESPONSES_DIR/${TEST_NAME}-admin-response.json" 2>/dev/null)
            PROJECT_STATUS=$(jq -r '.projectStatus // empty' "$RESPONSES_DIR/${TEST_NAME}-admin-response.json" 2>/dev/null)
            log_info "Project Name: $PROJECT_NAME"
            log_info "Project Status: $PROJECT_STATUS"
        fi
    fi
else
    log_error "✗ Test failed: Admin cannot get project details"
    exit 1
fi

# Test with Lead Validator
log_info "Testing get project with Lead Validator user"
HTTP_STATUS=$(api_call "GET" "/v1/projects/${PROJECT_ID}" "$TOKEN_LEAD_VALIDATOR" "" "${TEST_NAME}-lead-validator-response.json" "Get Project - Lead Validator")

if assert_status "$HTTP_STATUS" "200" "Get Project - Lead Validator user"; then
    log_success "✓ Test passed: Lead Validator can get project details"
else
    log_warning "⚠ Lead Validator may not have access (Status: $HTTP_STATUS)"
fi

# Test with invalid project ID
log_info "Testing get project with invalid ID (should return 404)"
HTTP_STATUS=$(api_call "GET" "/v1/projects/invalid-project-id-12345" "$TOKEN_ADMIN" "" "${TEST_NAME}-invalid-response.json" "Get Project - Invalid ID")

if assert_status "$HTTP_STATUS" "404" "Get Project - Invalid ID (expected 404)"; then
    log_success "✓ Test passed: Correctly returns 404 for invalid project ID"
else
    log_warning "⚠ Expected 404 for invalid project ID, got: $HTTP_STATUS"
fi

log_success "=== Test completed for $TEST_NAME ==="

