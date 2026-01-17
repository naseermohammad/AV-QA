#!/bin/bash

# Script: Get all Assessment Items by Project ID
# Description: Retrieves all assessment items for a given project ID
# Usage: ./get-project-assessment-items.sh <PROJECT_ID>

source ../scripts/common.sh

SCRIPT_NAME="get-project-assessment-items"

# Check if project ID is provided
if [ -z "$1" ]; then
    log_error "Usage: $0 <PROJECT_ID>"
    log_info "Example: $0 7ebf4ca6-b649-4f44-940f-645738964bb4"
    exit 1
fi

PROJECT_ID="$1"

log_info " $TOKEN_ADMIN === Retrieving Assessment Items for Project ID: $PROJECT_ID ==="

# Call the API to get assessment items for the project
HTTP_STATUS=$(api_call "GET" "/v1/projects/${PROJECT_ID}/assessment-items" "$TOKEN_ADMIN" "" "${SCRIPT_NAME}-response.json" "Get Project Assessment Items")

if assert_status "$HTTP_STATUS" "200" "Get Project Assessment Items"; then
    log_success "✓ Successfully retrieved assessment items for project: $PROJECT_ID"
    
    RESPONSE_FILE="$RESPONSES_DIR/${SCRIPT_NAME}-response.json"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSE_FILE" ]; then
        # Count the results
        ITEM_COUNT=$(jq '.assessmentItems | length' "$RESPONSE_FILE" 2>/dev/null || echo "0")
        
        log_info ""
        log_success "Total Assessment Items: $ITEM_COUNT"
        log_info ""
        
        if [ "$ITEM_COUNT" -gt 0 ]; then
            log_info "Assessment Items:"
            log_info "================="
            
            # Display each item with key information
            jq -r '.assessmentItems[] | "  ID: \(.assessmentItemId // "N/A")\n  Assessment ID: \(.assessmentId // "N/A")\n  Type: \(.assessmentItemType // "N/A")\n  Question: \(.questionText // "N/A")\n  Order: \(.orderNumber // "N/A")\n  Status: \(.status // "N/A")\n  ---"' "$RESPONSE_FILE"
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
    log_error "✗ Failed to retrieve assessment items. HTTP Status: $HTTP_STATUS"
    exit 1
fi

log_success "=== Script completed: $SCRIPT_NAME ==="
