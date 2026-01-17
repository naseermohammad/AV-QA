#!/bin/bash

# Delete Project Script
# This script deletes a project by its ID using the API
# Based on OpenAPI spec: DELETE /v1/projects/{project_id}
#
# Projects can only be deleted if their status is:
# - PROJECT_DRAFT
# - PROJECT_IN_PROGRESS  
# - PROJECT_READY_FOR_REVIEW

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

# Check if project ID is provided
if [ -z "$1" ]; then
    log_error "Usage: $0 <project_id> [--force]"
    log_info "Example: $0 proj_123456789"
    log_info "         $0 proj_123456789 --force  (skip confirmation)"
    exit 1
fi

PROJECT_ID="$1"
FORCE_DELETE=false

# Check for --force flag
if [ "$2" = "--force" ] || [ "$2" = "-f" ]; then
    FORCE_DELETE=true
fi

log_info "========================================="
log_info "Deleting Project: $PROJECT_ID"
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

# First, get project details to confirm it exists
log_info "--- STEP 1: Verifying Project Exists ---"
GET_RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" -X GET "$API_BASE_URL/v1/projects/$PROJECT_ID" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json")

HTTP_BODY=$(echo "$GET_RESPONSE" | sed '$d')
HTTP_STATUS=$(echo "$GET_RESPONSE" | grep -o 'HTTP_STATUS:[0-9]*' | cut -d: -f2)

if [ "$HTTP_STATUS" != "200" ]; then
    log_error "Failed to retrieve project. HTTP Status: $HTTP_STATUS"
    echo "$HTTP_BODY" | jq . 2>/dev/null || echo "$HTTP_BODY"
    exit 1
fi

log_success "Project found"
echo "$HTTP_BODY" | jq .

# Extract project details for confirmation
PROJECT_NAME=$(echo "$HTTP_BODY" | jq -r '.project.name // "Unknown"')
PROJECT_STATUS=$(echo "$HTTP_BODY" | jq -r '.project.projectStatus // .project.project_status // "Unknown"')
UOC_ID=$(echo "$HTTP_BODY" | jq -r '.project.uocID // .project.uoc_id // "N/A"')
QUAL_ID=$(echo "$HTTP_BODY" | jq -r '.project.qualificationId // .project.qualification_id // "N/A"')

log_info ""
log_info "Project Details:"
log_info "  Name: $PROJECT_NAME"
log_info "  Status: $PROJECT_STATUS"
log_info "  UoC ID: $UOC_ID"
log_info "  Qualification ID: $QUAL_ID"

# Check if project status allows deletion
ALLOWED_STATUSES=("PROJECT_DRAFT" "PROJECT_IN_PROGRESS" "PROJECT_READY_FOR_REVIEW")
STATUS_ALLOWED=false

for status in "${ALLOWED_STATUSES[@]}"; do
    if [ "$PROJECT_STATUS" = "$status" ]; then
        STATUS_ALLOWED=true
        break
    fi
done

if [ "$STATUS_ALLOWED" = false ]; then
    log_error "Cannot delete project with status: $PROJECT_STATUS"
    log_error "Projects can only be deleted if status is one of:"
    log_error "  - PROJECT_DRAFT"
    log_error "  - PROJECT_IN_PROGRESS"
    log_error "  - PROJECT_READY_FOR_REVIEW"
    exit 1
fi

# Confirm deletion unless --force flag is used
if [ "$FORCE_DELETE" = false ]; then
    log_warning ""
    log_warning "========================================="
    log_warning "WARNING: You are about to delete project:"
    log_warning "  ID: $PROJECT_ID"
    log_warning "  Name: $PROJECT_NAME"
    log_warning "  Status: $PROJECT_STATUS"
    log_warning ""
    log_warning "This will also delete:"
    log_warning "  - All assessments (KBA, SBA, WBA)"
    log_warning "  - All assessment items"
    log_warning "  - All discussion threads"
    log_warning "  - All project admins and user roles"
    log_warning "========================================="
    read -p "Are you sure you want to delete this project? (yes/no): " CONFIRM

    if [ "$CONFIRM" != "yes" ]; then
        log_info "Deletion cancelled by user"
        exit 0
    fi
else
    log_warning "Force delete mode enabled - skipping confirmation"
fi

# Delete the project
log_info ""
log_info "--- STEP 2: Deleting Project ---"
DELETE_RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" -X DELETE "$API_BASE_URL/v1/projects/$PROJECT_ID" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json")

DELETE_BODY=$(echo "$DELETE_RESPONSE" | sed '$d')
DELETE_STATUS=$(echo "$DELETE_RESPONSE" | grep -o 'HTTP_STATUS:[0-9]*' | cut -d: -f2)

if [ "$DELETE_STATUS" = "200" ] || [ "$DELETE_STATUS" = "204" ]; then
    log_success "Project deleted successfully!"
    if [ -n "$DELETE_BODY" ]; then
        echo "$DELETE_BODY" | jq . 2>/dev/null || echo "$DELETE_BODY"
        
        # Extract message from response
        DELETE_MESSAGE=$(echo "$DELETE_BODY" | jq -r '.message // empty')
        if [ -n "$DELETE_MESSAGE" ]; then
            log_success "$DELETE_MESSAGE"
        fi
    fi
else
    log_error "Failed to delete project. HTTP Status: $DELETE_STATUS"
    echo "$DELETE_BODY" | jq . 2>/dev/null || echo "$DELETE_BODY"
    
    # Provide helpful error messages
    if [ "$DELETE_STATUS" = "400" ]; then
        log_error "Bad request - Check project status. Only certain statuses can be deleted."
    elif [ "$DELETE_STATUS" = "404" ]; then
        log_error "Project not found"
    elif [ "$DELETE_STATUS" = "401" ]; then
        log_error "Unauthorized - Check your JWT token"
    fi
    exit 1
fi

# Verify deletion
log_info ""
log_info "--- STEP 3: Verifying Deletion ---"
VERIFY_RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" -X GET "$API_BASE_URL/v1/projects/$PROJECT_ID" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json")

VERIFY_STATUS=$(echo "$VERIFY_RESPONSE" | grep -o 'HTTP_STATUS:[0-9]*' | cut -d: -f2)

if [ "$VERIFY_STATUS" = "404" ]; then
    log_success "Deletion verified - Project no longer exists"
else
    log_warning "Project still exists (Status: $VERIFY_STATUS)"
    log_warning "This may indicate the deletion was not successful"
fi

log_info ""
log_info "========================================="
log_success "Delete Project Script Complete"
log_info "========================================="
