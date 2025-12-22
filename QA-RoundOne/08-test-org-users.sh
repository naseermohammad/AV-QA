#!/bin/bash

# Test: Create and List Organization Users
# Business Flow Step: IAM - User Management

source ../scripts/common.sh

TEST_NAME="08-test-org-users"

log_info "=== $TEST_NAME ==="

# Test: Create organization user
log_info "Testing create organization user..."
ORG_USER_EMAIL="test-org-user-$(generate_id)@test.com"
cat > /tmp/create-org-user.json <<EOF
{
  "orgId": "test-org-$(generate_id)",
  "member": {
    "email": "${ORG_USER_EMAIL}",
    "displayName": "Test Org User",
    "fName": "Test",
    "lName": "User",
    "status": "ACTIVE"
  }
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/org-users" "$TOKEN_ADMIN" "/tmp/create-org-user.json" "${TEST_NAME}-create-response.json" "Create Organization User")

if assert_status "$HTTP_STATUS" "200" "Create Organization User"; then
    log_success "✓ Test passed: Organization user created"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSES_DIR/${TEST_NAME}-create-response.json" ]; then
        ORG_USER_ID=$(jq -r '.orgUserId // empty' "$RESPONSES_DIR/${TEST_NAME}-create-response.json" 2>/dev/null)
        ORG_ID=$(jq -r '.orgId // empty' "$RESPONSES_DIR/${TEST_NAME}-create-response.json" 2>/dev/null)
        if [ -n "$ORG_ID" ]; then
            echo "$ORG_ID" > /tmp/test-org-id.txt
            log_info "Organization ID: $ORG_ID"
        fi
        if [ -n "$ORG_USER_ID" ]; then
            echo "$ORG_USER_ID" > /tmp/test-org-user-id.txt
            log_info "Org User ID: $ORG_USER_ID"
        fi
    fi
else
    log_error "✗ Test failed: Cannot create organization user"
    log_error "Check response: $RESPONSES_DIR/${TEST_NAME}-create-response.json"
fi

# Test: List organization users (if we have an org ID)
if [ -f "/tmp/test-org-id.txt" ]; then
    ORG_ID=$(cat /tmp/test-org-id.txt)
    log_info "Testing list organization users for org: $ORG_ID"
    
    HTTP_STATUS=$(api_call "GET" "/v1/orgs/${ORG_ID}/users" "$TOKEN_ADMIN" "" "${TEST_NAME}-list-response.json" "List Organization Users")
    
    if assert_status "$HTTP_STATUS" "200" "List Organization Users"; then
        log_success "✓ Test passed: Can list organization users"
    else
        log_error "✗ Test failed: Cannot list organization users"
    fi
else
    log_warning "⚠ Skipping list org users test - no org ID available"
fi

# Cleanup
rm -f /tmp/create-org-user.json

log_success "=== Test completed for $TEST_NAME ==="

