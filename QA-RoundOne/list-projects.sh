#!/bin/bash

# Script: List All Projects
# Description: Retrieves all projects accessible to the authenticated user
# Usage: ./list-projects.sh

source ../scripts/common.sh

SCRIPT_NAME="list-projects"

log_info "=== Listing All Projects ==="

# Call the API to list all projects
HTTP_STATUS=$(api_call "GET" "/v1/projects" "$TOKEN_ADMIN" "" "${SCRIPT_NAME}-response.json" "List All Projects")

if assert_status "$HTTP_STATUS" "200" "List All Projects"; then
    log_success "✓ Successfully retrieved projects"
    
    RESPONSE_FILE="$RESPONSES_DIR/${SCRIPT_NAME}-response.json"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSE_FILE" ]; then
        # Count the results
        PROJECT_COUNT=$(jq '.projects | length' "$RESPONSE_FILE" 2>/dev/null || echo "0")
        
        log_info ""
        log_success "Total Projects: $PROJECT_COUNT"
        log_info ""
        
        if [ "$PROJECT_COUNT" -gt 0 ]; then
            log_info "Projects:"
            log_info "========="
            
            # Display each project with key information
            jq -r '.projects[] | "  Project ID: \(.projectId // "N/A")\n  Name: \(.name // "N/A")\n  Description: \(.description // "N/A")\n  Status: \(.projectStatus // "N/A")\n  UoC ID: \(.uocID // "N/A")\n  Qualification ID: \(.qualificationId // "N/A")\n  Created: \(.createdAt // "N/A")\n  ---"' "$RESPONSE_FILE"
        fi
        
        log_info ""
        log_info "Full response saved to: $RESPONSE_FILE"
    else
        log_info "Response saved to: $RESPONSE_FILE"
        if ! command -v jq &> /dev/null; then
            log_warning "Install jq for formatted output: brew install jq"
        fi
    fi
else
    log_error "✗ Failed to retrieve projects. HTTP Status: $HTTP_STATUS"
    exit 1
fi

log_success "=== Script completed: $SCRIPT_NAME ==="
