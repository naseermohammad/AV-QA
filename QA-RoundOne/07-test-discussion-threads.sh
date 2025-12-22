#!/bin/bash

# Test: Create and List Discussion Thread Items
# Business Flow Step: DiscussionThread Management
# Prerequisites: AssessmentItem should exist (with discussionThreadId)

source ../scripts/common.sh

TEST_NAME="07-test-discussion-threads"

log_info "=== $TEST_NAME ==="

# Get assessment item ID
ASSESSMENT_ITEM_ID=""
if [ -f "/tmp/test-assessment-item-id.txt" ]; then
    ASSESSMENT_ITEM_ID=$(cat /tmp/test-assessment-item-id.txt)
elif [ -f "$RESPONSES_DIR/06-test-assessment-items-list-response.json" ]; then
    if command -v jq &> /dev/null; then
        ASSESSMENT_ITEM_ID=$(jq -r '.assessmentItems[0].assessmentItemId // empty' "$RESPONSES_DIR/06-test-assessment-items-list-response.json" 2>/dev/null)
    fi
fi

if [ -z "$ASSESSMENT_ITEM_ID" ]; then
    log_info "Fetching assessment items list..."
    HTTP_STATUS=$(api_call "GET" "/v1/assessment-items" "$TOKEN_ADMIN" "" "assessment-items-list.json" "Get assessment items list")
    if [ "$HTTP_STATUS" = "200" ] && command -v jq &> /dev/null; then
        ASSESSMENT_ITEM_ID=$(jq -r '.assessmentItems[0].assessmentItemId // empty' "$RESPONSES_DIR/assessment-items-list.json" 2>/dev/null)
        DISCUSSION_THREAD_ID=$(jq -r '.assessmentItems[0].discussionThreadId // empty' "$RESPONSES_DIR/assessment-items-list.json" 2>/dev/null)
    fi
fi

if [ -z "$ASSESSMENT_ITEM_ID" ]; then
    log_error "No assessment item ID available. Please create an assessment item first."
    exit 1
fi

# Get discussion thread ID from assessment item
if [ -z "$DISCUSSION_THREAD_ID" ]; then
    log_info "Fetching assessment item details to get discussion thread ID..."
    # Note: This assumes we can get the thread ID from the assessment item response
    # If not available, we'll need to create one or use a test thread ID
    DISCUSSION_THREAD_ID="thread-$(generate_id)"
    log_warning "Discussion thread ID not found, using generated ID: $DISCUSSION_THREAD_ID"
fi

log_info "Using Assessment Item ID: $ASSESSMENT_ITEM_ID"
log_info "Using Discussion Thread ID: $DISCUSSION_THREAD_ID"

# Test: List discussion thread items
log_info "Testing list discussion thread items..."
HTTP_STATUS=$(api_call "GET" "/v1/discussion-threads/${DISCUSSION_THREAD_ID}/items" "$TOKEN_ADMIN" "" "${TEST_NAME}-list-response.json" "List Discussion Thread Items")

if [ "$HTTP_STATUS" = "200" ]; then
    log_success "✓ Test passed: Can list discussion thread items"
elif [ "$HTTP_STATUS" = "404" ]; then
    log_warning "⚠ Discussion thread not found (404) - may need to create thread first"
else
    log_error "✗ Test failed: Cannot list discussion thread items (Status: $HTTP_STATUS)"
fi

# Test: Create discussion thread item
log_info "Testing create discussion thread item..."
cat > /tmp/create-discussion-item.json <<EOF
{
  "message": "This is a test message from QA Round One testing."
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/discussion-threads/${DISCUSSION_THREAD_ID}/items" "$TOKEN_ADMIN" "/tmp/create-discussion-item.json" "${TEST_NAME}-create-response.json" "Create Discussion Thread Item")

if assert_status "$HTTP_STATUS" "200" "Create Discussion Thread Item"; then
    log_success "✓ Test passed: Discussion thread item created"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSES_DIR/${TEST_NAME}-create-response.json" ]; then
        MESSAGE_ID=$(jq -r '.messageId // empty' "$RESPONSES_DIR/${TEST_NAME}-create-response.json" 2>/dev/null)
        if [ -n "$MESSAGE_ID" ]; then
            log_info "Message ID: $MESSAGE_ID"
        fi
    fi
else
    log_error "✗ Test failed: Cannot create discussion thread item"
    if [ "$HTTP_STATUS" = "404" ]; then
        log_warning "Discussion thread not found. Thread may need to be created with assessment item."
    fi
fi

# Test with different user roles
log_info "Testing discussion thread access with Lead Validator..."
HTTP_STATUS=$(api_call "GET" "/v1/discussion-threads/${DISCUSSION_THREAD_ID}/items" "$TOKEN_LEAD_VALIDATOR" "" "${TEST_NAME}-lead-validator-response.json" "List Discussion Thread Items - Lead Validator")

if assert_status "$HTTP_STATUS" "200" "List Discussion Thread Items - Lead Validator"; then
    log_success "✓ Test passed: Lead Validator can access discussion threads"
else
    log_warning "⚠ Lead Validator access test returned status: $HTTP_STATUS"
fi

# Cleanup
rm -f /tmp/create-discussion-item.json

log_success "=== Test completed for $TEST_NAME ==="

