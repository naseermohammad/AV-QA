#!/bin/bash

# Test: Add and Update User Roles to Project
# Business Flow Step: User Roles Management

source ../scripts/common.sh

TEST_NAME="04-test-user-roles"

log_info "=== $TEST_NAME ==="

# Get a project ID from previous test or list
PROJECT_ID=""
if [ -f "/tmp/test-project-id.txt" ]; then
    PROJECT_ID=$(cat /tmp/test-project-id.txt)
    log_info "Using existing project ID: $PROJECT_ID"
else
    log_info "Fetching project list to get a project ID..."
    HTTP_STATUS=$(api_call "GET" "/v1/projects" "$TOKEN_ADMIN" "" "project-list.json" "Get project list")
    
    if [ "$HTTP_STATUS" = "200" ] && [ -f "$RESPONSES_DIR/project-list.json" ]; then
        if command -v jq &> /dev/null; then
            PROJECT_ID=$(jq -r '.projects[0].projectId // empty' "$RESPONSES_DIR/project-list.json" 2>/dev/null)
        fi
    fi
    
    if [ -z "$PROJECT_ID" ]; then
        log_error "No project ID available. Please create a project first."
        exit 1
    fi
fi

log_info "Using Project ID: $PROJECT_ID"

# Get org user IDs (we'll need to create org users or use existing ones)
# For this test, we'll assume org_user_id format
ORG_USER_ID="org-user-$(generate_id)"

# Test: Add user roles to project
cat > /tmp/add-user-roles-${PROJECT_ID}.json <<EOF
{
  "orgUserId": "${ORG_USER_ID}",
  "roles": ["VALIDATOR"],
  "expertises": ["Testing", "QA"]
}
EOF

log_info "Testing add user roles with Admin user"
HTTP_STATUS=$(api_call "POST" "/v1/projects/${PROJECT_ID}/user-roles" "$TOKEN_ADMIN" "/tmp/add-user-roles-${PROJECT_ID}.json" "${TEST_NAME}-add-roles-response.json" "Add User Roles")

if assert_status "$HTTP_STATUS" "200" "Add User Roles - Admin user"; then
    log_success "✓ Test passed: Admin can add user roles"
else
    log_error "✗ Test failed: Admin cannot add user roles"
    log_error "Check response: $RESPONSES_DIR/${TEST_NAME}-add-roles-response.json"
    
    # If 404, project might not exist - that's a different issue
    if [ "$HTTP_STATUS" = "404" ]; then
        log_warning "Project not found (404). Make sure project exists."
    fi
fi

# Test: Update user roles
cat > /tmp/update-user-roles-${PROJECT_ID}.json <<EOF
{
  "roles": ["VALIDATOR", "LEAD_VALIDATOR"],
  "expertises": ["Testing", "QA", "Validation"]
}
EOF

log_info "Testing update user roles with Admin user"
HTTP_STATUS=$(api_call "PUT" "/v1/projects/${PROJECT_ID}/user-roles/${ORG_USER_ID}" "$TOKEN_ADMIN" "/tmp/update-user-roles-${PROJECT_ID}.json" "${TEST_NAME}-update-roles-response.json" "Update User Roles")

if assert_status "$HTTP_STATUS" "200" "Update User Roles - Admin user"; then
    log_success "✓ Test passed: Admin can update user roles"
else
    log_warning "⚠ Update user roles test failed (may be expected if org user doesn't exist)"
fi

# Cleanup
rm -f "/tmp/add-user-roles-${PROJECT_ID}.json" "/tmp/update-user-roles-${PROJECT_ID}.json"

log_success "=== Test completed for $TEST_NAME ==="

