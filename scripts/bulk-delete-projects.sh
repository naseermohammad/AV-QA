#!/bin/bash

# Bulk Delete Projects Script
# This script deletes multiple projects by pattern or all deletable projects
# Based on OpenAPI spec: DELETE /v1/projects/{project_id}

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

# Parse command line arguments
DELETE_ALL=false
NAME_PATTERN=""
STATUS_FILTER=""
FORCE_DELETE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --all)
            DELETE_ALL=true
            shift
            ;;
        --name)
            NAME_PATTERN="$2"
            shift 2
            ;;
        --status)
            STATUS_FILTER="$2"
            shift 2
            ;;
        --force|-f)
            FORCE_DELETE=true
            shift
            ;;
        *)
            log_error "Unknown option: $1"
            echo "Usage: $0 [--all] [--name PATTERN] [--status STATUS] [--force]"
            echo ""
            echo "Options:"
            echo "  --all              Delete all deletable projects"
            echo "  --name PATTERN     Delete projects matching name pattern (case-insensitive)"
            echo "  --status STATUS    Filter by project status"
            echo "  --force, -f        Skip confirmation prompts"
            echo ""
            echo "Examples:"
            echo "  $0 --all                                    # Delete all deletable projects"
            echo "  $0 --name 'Demo Project'                    # Delete all projects with 'Demo Project' in name"
            echo "  $0 --name 'Test Project' --force            # Delete test projects without confirmation"
            echo "  $0 --status PROJECT_DRAFT --force           # Delete all draft projects"
            exit 1
            ;;
    esac
done

if [ "$DELETE_ALL" = false ] && [ -z "$NAME_PATTERN" ] && [ -z "$STATUS_FILTER" ]; then
    log_error "You must specify at least one filter: --all, --name, or --status"
    exit 1
fi

log_info "========================================="
log_info "Bulk Delete Projects"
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
RESPONSE=$(curl -s -X GET "$API_BASE_URL/v1/projects" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json")

PROJECT_COUNT=$(echo "$RESPONSE" | jq '.projects | length')
log_info "Total projects in system: $PROJECT_COUNT"

# Filter projects based on criteria
FILTERED_PROJECTS="$RESPONSE"

if [ -n "$NAME_PATTERN" ]; then
    log_info "Filtering by name pattern: $NAME_PATTERN"
    FILTERED_PROJECTS=$(echo "$FILTERED_PROJECTS" | jq --arg pattern "$NAME_PATTERN" \
        '{projects: [.projects[] | select(.name | ascii_downcase | contains($pattern | ascii_downcase))]}')
fi

if [ -n "$STATUS_FILTER" ]; then
    log_info "Filtering by status: $STATUS_FILTER"
    FILTERED_PROJECTS=$(echo "$FILTERED_PROJECTS" | jq --arg status "$STATUS_FILTER" \
        '{projects: [.projects[] | select((.projectStatus // .project_status) == $status)]}')
fi

# Only include deletable statuses
ALLOWED_STATUSES='["PROJECT_DRAFT", "PROJECT_IN_PROGRESS", "PROJECT_READY_FOR_REVIEW"]'
FILTERED_PROJECTS=$(echo "$FILTERED_PROJECTS" | jq --argjson allowed "$ALLOWED_STATUSES" \
    '{projects: [.projects[] | select((.projectStatus // .project_status) as $s | $allowed | index($s))]}')

FILTERED_COUNT=$(echo "$FILTERED_PROJECTS" | jq '.projects | length')

if [ "$FILTERED_COUNT" -eq 0 ]; then
    log_warning "No projects match the specified criteria"
    exit 0
fi

log_info ""
log_info "Found $FILTERED_COUNT projects to delete:"
echo "$FILTERED_PROJECTS" | jq -r '.projects[] | "  - \(.name) (\(.projectId // .project_id)) - Status: \(.projectStatus // .project_status)"'

# Confirm deletion
if [ "$FORCE_DELETE" = false ]; then
    log_warning ""
    log_warning "========================================="
    log_warning "WARNING: You are about to delete $FILTERED_COUNT projects!"
    log_warning "This will also delete all associated:"
    log_warning "  - Assessments (KBA, SBA, WBA)"
    log_warning "  - Assessment items"
    log_warning "  - Discussion threads"
    log_warning "  - Project admins and user roles"
    log_warning "========================================="
    read -p "Are you sure you want to delete these projects? (yes/no): " CONFIRM

    if [ "$CONFIRM" != "yes" ]; then
        log_info "Deletion cancelled by user"
        exit 0
    fi
else
    log_warning "Force delete mode enabled - skipping confirmation"
fi

# Delete projects one by one
log_info ""
log_info "--- Deleting Projects ---"

DELETED_COUNT=0
FAILED_COUNT=0
FAILED_IDS=()

echo "$FILTERED_PROJECTS" | jq -r '.projects[] | .projectId // .project_id' | while read -r PROJECT_ID; do
    PROJECT_NAME=$(echo "$FILTERED_PROJECTS" | jq -r --arg id "$PROJECT_ID" \
        '.projects[] | select((.projectId // .project_id) == $id) | .name')
    
    log_info "Deleting: $PROJECT_NAME ($PROJECT_ID)"
    
    DELETE_RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" \
        -X DELETE "$API_BASE_URL/v1/projects/$PROJECT_ID" \
        -H "$AUTH_HEADER" \
        -H "Content-Type: application/json")
    
    DELETE_STATUS=$(echo "$DELETE_RESPONSE" | grep -o 'HTTP_STATUS:[0-9]*' | cut -d: -f2)
    
    if [ "$DELETE_STATUS" = "200" ] || [ "$DELETE_STATUS" = "204" ]; then
        log_success "  ✓ Deleted successfully"
        DELETED_COUNT=$((DELETED_COUNT + 1))
    else
        log_error "  ✗ Failed (HTTP $DELETE_STATUS)"
        FAILED_COUNT=$((FAILED_COUNT + 1))
        FAILED_IDS+=("$PROJECT_ID")
    fi
    
    # Small delay to avoid overwhelming the API
    sleep 0.5
done

# Summary
log_info ""
log_info "========================================="
log_info "Bulk Delete Summary"
log_info "========================================="
log_success "Successfully deleted: $DELETED_COUNT projects"

if [ "$FAILED_COUNT" -gt 0 ]; then
    log_error "Failed to delete: $FAILED_COUNT projects"
    log_info "Failed project IDs:"
    for id in "${FAILED_IDS[@]}"; do
        log_error "  - $id"
    done
fi

log_info "========================================="
