#!/bin/bash

# Script: Get all Assessment Items by Assessment ID
# Description: Retrieves all assessment items for a given assessment ID
# Usage: ./get-assessment-items-by-id.sh <ASSESSMENT_ID>

source ../scripts/common.sh
AUTH_HEADER="Authorization: Bearer $TOKEN_ADMIN"
SCRIPT_NAME="get-assessment-items-by-id"

# Check if assessment ID is provided
if [ -z "$1" ]; then
    log_error "Usage: $0 <ASSESSMENT_ID>"
    log_info "Example: $0 df4036a5-ab7d-4fac-822a-b3dfd42e1746-knowledge_based"
    log_info ""
    log_info "You can also use the assessment ID from a previous test:"
    if [ -f "/tmp/test-kba-assessment-id.txt" ]; then
        SAVED_ID=$(cat /tmp/test-kba-assessment-id.txt)
        log_info "  Found saved KBA Assessment ID: $SAVED_ID"
        log_info "  Run: $0 $SAVED_ID"
    fi
    exit 1
fi

ASSESSMENT_ID="$1"

log_info "=== Retrieving Assessment Items for Assessment ID: $ASSESSMENT_ID ==="

# Call the API to list all assessment items
# Note: The /v1/assessment-items endpoint returns ALL items accessible to the user
# We'll filter by assessment ID from the response
log_info "Fetching all assessment items..."
HTTP_STATUS=$(api_call "GET" "/v1/assessment-items" "$AUTH_HEADER" "" "${SCRIPT_NAME}-all-items.json" "List All Assessment Items")

if ! assert_status "$HTTP_STATUS" "200" "Fetch Assessment Items"; then
    log_error "Failed to fetch assessment items. HTTP Status: $HTTP_STATUS"
    exit 1
fi

# Filter the results by assessment ID using jq if available
RESPONSE_FILE="$RESPONSES_DIR/${SCRIPT_NAME}-all-items.json"
FILTERED_FILE="$RESPONSES_DIR/${SCRIPT_NAME}-filtered-items.json"

if command -v jq &> /dev/null; then
    log_info "Filtering assessment items by Assessment ID: $ASSESSMENT_ID"
    
    # Filter the assessmentItems array by assessmentId
    jq --arg aid "$ASSESSMENT_ID" '.assessmentItems | map(select(.assessmentId == $aid))' "$RESPONSE_FILE" > "$FILTERED_FILE"
    
    # Count the results
    ITEM_COUNT=$(jq 'length' "$FILTERED_FILE")
    
    if [ "$ITEM_COUNT" -eq 0 ]; then
        log_warning "No assessment items found for Assessment ID: $ASSESSMENT_ID"
    else
        log_success "Found $ITEM_COUNT assessment item(s) for Assessment ID: $ASSESSMENT_ID"
        log_info ""
        log_info "Results saved to: $FILTERED_FILE"
        log_info ""
        log_info "Assessment Items:"
        log_info "================="
        
        # Display each item with key information
        jq -r '.[] | "  ID: \(.assessmentItemId // "N/A")\n  Type: \(.assessmentItemType // "N/A")\n  Question: \(.questionText // "N/A")\n  Order: \(.orderNumber // "N/A")\n  Status: \(.status // "N/A")\n  ---"' "$FILTERED_FILE"
        
        # Save the filtered results to a cleaner format
        jq '.' "$FILTERED_FILE" > "${RESPONSES_DIR}/${SCRIPT_NAME}-result.json"
        log_info ""
        log_success "Formatted results saved to: ${RESPONSES_DIR}/${SCRIPT_NAME}-result.json"
    fi
else
    log_warning "jq is not installed. Cannot filter results by Assessment ID."
    log_info "Showing all assessment items (unfiltered):"
    log_info ""
    cat "$RESPONSE_FILE"
    log_info ""
    log_info "To filter results, please install jq: brew install jq"
fi

log_success "=== Script completed: $SCRIPT_NAME ==="
