#!/bin/bash

# List Projects Script
# This script lists all projects accessible to the authenticated user
# Based on OpenAPI spec: GET /v1/projects

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Source common utilities
if [ -f "./common.sh" ]; then
    source ./common.sh
else
    echo "Error: common.sh not found in $SCRIPT_DIR"
    exit 1
fi

log_info "========================================="
log_info "Listing All Projects"
log_info "========================================="

# Ensure JWT tokens are generated
log_info "Checking for JWT tokens..."
if [ ! -f "./tokens/tokens.env" ]; then
    log_info "Tokens not found, generating tokens..."
    if [ -f "./generate-jwt.sh" ]; then
        bash ./generate-jwt.sh
    else
        log_error "generate-jwt.sh not found"
        exit 1
    fi
fi

# Load tokens
if [ -f "./tokens/tokens.env" ]; then
    source ./tokens/tokens.env
    log_success "JWT tokens loaded successfully"
else
    log_error "Failed to load tokens from ./tokens/tokens.env"
    exit 1
fi

AUTH_HEADER="Authorization: Bearer $TOKEN_ADMIN"

# Get all projects
log_info "--- Fetching Projects ---"
RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" -X GET "$API_BASE_URL/v1/projects" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json")

HTTP_BODY=$(echo "$RESPONSE" | sed '$d')
HTTP_STATUS=$(echo "$RESPONSE" | grep -o 'HTTP_STATUS:[0-9]*' | cut -d: -f2)

if [ "$HTTP_STATUS" != "200" ]; then
    log_error "Failed to retrieve projects. HTTP Status: $HTTP_STATUS"
    echo "$HTTP_BODY" | jq . 2>/dev/null || echo "$HTTP_BODY"
    exit 1
fi

log_success "Projects retrieved successfully"
echo ""

# Display full JSON response
echo "$HTTP_BODY" | jq .

# Extract and display project summary
echo ""
log_info "========================================="
log_info "Project Summary"
log_info "========================================="

PROJECT_COUNT=$(echo "$HTTP_BODY" | jq '.projects | length')
log_info "Total Projects: $PROJECT_COUNT"

if [ "$PROJECT_COUNT" -gt 0 ]; then
    echo ""
    echo "$HTTP_BODY" | jq -r '.projects[] | "ID: \(.projectId // .project_id)\nName: \(.name)\nStatus: \(.projectStatus // .project_status)\nUoC: \(.uocID // .uoc_id // "N/A")\nQualification: \(.qualificationId // .qualification_id // "N/A")\n---"'
else
    log_warning "No projects found"
    log_info "Create a new project with: ./create-random-project.sh"
fi

log_info "========================================="
