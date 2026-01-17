#!/bin/bash

# Script: List All Units of Competency (UoCs)
# Description: Retrieves all UoCs available in the system
# Usage: ./list-uocs.sh

source ../scripts/common.sh

SCRIPT_NAME="list-uocs"

uoc_json='{"uocId": "HLTSTE006", "name": "Chemically disinfect reusable medical devices", "document_reference": { "fileName": "HLTSTE006_Complete_R1","contentType": "application/pdf","urlReference": "gs://av-rto/HLTSTE006_Complete_R1.pdf"}}'

echo "$TOKEN_ADMIN"
curl -s -X POST "$API_BASE_URL/v1/uocs" \
        -H "Authorization: Bearer $TOKEN_ADMIN" \
        -H "Content-Type: application/json" \
        -d "$uoc_json" | jq .

log_info "=== Listing All Units of Competency (UoCs) ==="

# Call the API to list all UoCs
HTTP_STATUS=$(api_call "GET" "/v1/uocs" "$TOKEN_ADMIN" "" "${SCRIPT_NAME}-response.json" "List All UoCs")

if assert_status "$HTTP_STATUS" "200" "List All UoCs"; then
    log_success "✓ Successfully retrieved UoCs"
    
    RESPONSE_FILE="$RESPONSES_DIR/${SCRIPT_NAME}-response.json"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSE_FILE" ]; then
        # Count the results
        # Use proper list key based on API structure (likely 'uocs' based on openapi.yaml Step 109)
        UOC_COUNT=$(jq '.uocs | length' "$RESPONSE_FILE" 2>/dev/null || echo "0")
        
        log_info ""
        log_success "Total UoCs: $UOC_COUNT"
        log_info ""
        
        if [ "$UOC_COUNT" -gt 0 ]; then
            log_info "Units of Competency:"
            log_info "===================="
            
            # Display each UoC with key information
            jq -r '.uocs[] | "  UoC ID: \(.uocID // "N/A")\n  Name: \(.name // "N/A")\n  Description: \(.description // "N/A")\n  ---"' "$RESPONSE_FILE"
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
    log_error "✗ Failed to retrieve UoCs. HTTP Status: $HTTP_STATUS"
    exit 1
fi

log_success "=== Script completed: $SCRIPT_NAME ==="
