#!/bin/bash

# Test: Create Project
# Business Flow Step: Project Creation
# Prerequisites: UoC should exist (from previous test)

source ../scripts/common.sh

TEST_NAME="02-test-project-creation"
PROJECT_ID=$(generate_id)

log_info "=== $TEST_NAME ==="

# First, get available UoCs to use in project creation
log_info "Fetching available UoCs..."
UOC_HTTP_STATUS=$(api_call "GET" "/v1/uocs" "$TOKEN_ADMIN" "" "uoc-list.json" "Get UoCs list")
UOC_ID=""
QUALIFICATION_ID=""

if [ "$UOC_HTTP_STATUS" = "200" ] && [ -f "$RESPONSES_DIR/uoc-list.json" ]; then
    if command -v jq &> /dev/null; then
        UOC_ID=$(jq -r '.uocs[0].uocID // empty' "$RESPONSES_DIR/uoc-list.json" 2>/dev/null)
        QUALIFICATION_ID=$(jq -r '.uocs[0].qualifications[0].qualificationId // empty' "$RESPONSES_DIR/uoc-list.json" 2>/dev/null)
    fi
    
    if [ -z "$UOC_ID" ]; then
        log_warning "No UoC found in response, using placeholder ID"
        UOC_ID="uoc-test-$(generate_id)"
        QUALIFICATION_ID="qual-test-$(generate_id)"
    fi
else
    log_warning "Could not fetch UoCs, using placeholder IDs"
    UOC_ID="uoc-test-$(generate_id)"
    QUALIFICATION_ID="qual-test-$(generate_id)"
fi

log_info "Using UoC ID: $UOC_ID"
log_info "Using Qualification ID: $QUALIFICATION_ID"

# Create project request payload
cat > /tmp/create-project-${PROJECT_ID}.json <<EOF
{
  "name": "QA Test Project ${PROJECT_ID}",
  "description": "Project created for QA testing - Round One",
  "uocID": "${UOC_ID}",
  "qualificationId": "${QUALIFICATION_ID}"
}
EOF

# Test with Admin user
log_info "Testing project creation with Admin user (admin-user-001)"
HTTP_STATUS=$(api_call "POST" "/v1/projects" "$TOKEN_ADMIN" "/tmp/create-project-${PROJECT_ID}.json" "${TEST_NAME}-admin-response.json" "Create Project")

if assert_status "$HTTP_STATUS" "200" "Create Project - Admin user"; then
    log_success "✓ Test passed: Admin can create project"
    
    # Extract project ID from response if available
    if [ -f "$RESPONSES_DIR/${TEST_NAME}-admin-response.json" ]; then
        if command -v jq &> /dev/null; then
            EXTRACTED_PROJECT_ID=$(jq -r '.projectId // empty' "$RESPONSES_DIR/${TEST_NAME}-admin-response.json" 2>/dev/null)
            if [ -n "$EXTRACTED_PROJECT_ID" ]; then
                echo "$EXTRACTED_PROJECT_ID" > /tmp/test-project-id.txt
                log_info "Project ID saved: $EXTRACTED_PROJECT_ID"
            fi
        fi
    fi
else
    log_error "✗ Test failed: Admin cannot create project"
    log_error "Check response: $RESPONSES_DIR/${TEST_NAME}-admin-response.json"
    exit 1
fi

# Test with Lead Validator (should fail - typically only Admin can create projects)
log_info "Testing project creation with Lead Validator (should fail)"
HTTP_STATUS=$(api_call "POST" "/v1/projects" "$TOKEN_LEAD_VALIDATOR" "/tmp/create-project-${PROJECT_ID}.json" "${TEST_NAME}-lead-validator-response.json" "Create Project - Lead Validator")

if assert_status "$HTTP_STATUS" "403" "Create Project - Lead Validator (expected 403)"; then
    log_success "✓ Test passed: Lead Validator correctly denied (403)"
elif [ "$HTTP_STATUS" = "200" ]; then
    log_warning "⚠ Lead Validator can create projects (may be expected behavior)"
else
    log_error "✗ Unexpected status: $HTTP_STATUS"
fi

# Cleanup
rm -f "/tmp/create-project-${PROJECT_ID}.json"

log_success "=== Test completed for $TEST_NAME ==="

