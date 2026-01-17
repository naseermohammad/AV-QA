#!/bin/bash

# Test: Create and List Assessment Items
# Business Flow Step: AssessmentItem Management
# Prerequisites: Assessment should exist

source ../scripts/common.sh

TEST_NAME="06-test-assessment-items"

log_info "=== $TEST_NAME ==="

# Get assessment ID (prefer KBA from previous test)
ASSESSMENT_ID="df4036a5-ab7d-4fac-822a-b3dfd42e1746-knowledge_based"
if [ -f "/tmp/test-kba-assessment-id.txt" ]; then
    ASSESSMENT_ID=$(cat /tmp/test-kba-assessment-id.txt)
    log_info "Using existing KBA Assessment ID: $ASSESSMENT_ID"
else
    log_error "No assessment ID available. Please create an assessment first."
    exit 1
fi

log_info "Using Assessment ID: $ASSESSMENT_ID"

# Test: List assessment items
log_info "Testing list assessment items..."
HTTP_STATUS=$(api_call "GET" "/v1/assessment-items" "$TOKEN_ADMIN" "" "${TEST_NAME}-list-response.json" "List Assessment Items")

if assert_status "$HTTP_STATUS" "200" "List Assessment Items"; then
    log_success "✓ Test passed: Can list assessment items"
else
    log_error "✗ Test failed: Cannot list assessment items"
    exit 1
fi

# Test: Create assessment item - Multiple Choice
log_info "Testing create Multiple Choice assessment item..."
cat > /tmp/create-assessment-item-mc.json <<EOF
{
  "assessmentId": "${ASSESSMENT_ID}",
  "assessmentItemType": "MULTIPLE_CHOICE",
  "questionText": "What is the purpose of QA testing?",
  "questionDescription": "Basic QA knowledge question",
  "orderNumber": 1
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/assessment-items" "$TOKEN_ADMIN" "/tmp/create-assessment-item-mc.json" "${TEST_NAME}-create-mc-response.json" "Create Multiple Choice Assessment Item")

if assert_status "$HTTP_STATUS" "200" "Create Multiple Choice Assessment Item"; then
    log_success "✓ Test passed: Multiple Choice assessment item created"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSES_DIR/${TEST_NAME}-create-mc-response.json" ]; then
        ASSESSMENT_ITEM_ID=$(jq -r '.assessmentItemId // empty' "$RESPONSES_DIR/${TEST_NAME}-create-mc-response.json" 2>/dev/null)
        if [ -n "$ASSESSMENT_ITEM_ID" ]; then
            echo "$ASSESSMENT_ITEM_ID" > /tmp/test-assessment-item-id.txt
            log_info "Assessment Item ID: $ASSESSMENT_ITEM_ID"
        fi
    fi
else
    log_error "✗ Test failed: Cannot create Multiple Choice assessment item"
fi

# Test: Create assessment item - True/False
log_info "Testing create True/False assessment item..."
cat > /tmp/create-assessment-item-tf.json <<EOF
{
  "assessmentId": "${ASSESSMENT_ID}",
  "assessmentItemType": "TRUE_FALSE",
  "questionText": "QA testing is important for software quality.",
  "questionDescription": "True/False question about QA",
  "orderNumber": 2
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/assessment-items" "$TOKEN_ADMIN" "/tmp/create-assessment-item-tf.json" "${TEST_NAME}-create-tf-response.json" "Create True/False Assessment Item")

if assert_status "$HTTP_STATUS" "200" "Create True/False Assessment Item"; then
    log_success "✓ Test passed: True/False assessment item created"
else
    log_error "✗ Test failed: Cannot create True/False assessment item"
fi

# Test: Create assessment item - Short Answer
log_info "Testing create Short Answer assessment item..."
cat > /tmp/create-assessment-item-sa.json <<EOF
{
  "assessmentId": "${ASSESSMENT_ID}",
  "assessmentItemType": "SHORT_ANSWER",
  "questionText": "What does QA stand for?",
  "questionDescription": "Short answer question",
  "orderNumber": 3
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/assessment-items" "$TOKEN_ADMIN" "/tmp/create-assessment-item-sa.json" "${TEST_NAME}-create-sa-response.json" "Create Short Answer Assessment Item")

if assert_status "$HTTP_STATUS" "200" "Create Short Answer Assessment Item"; then
    log_success "✓ Test passed: Short Answer assessment item created"
else
    log_error "✗ Test failed: Cannot create Short Answer assessment item"
fi

# Cleanup
rm -f /tmp/create-assessment-item-*.json

log_success "=== Test completed for $TEST_NAME ==="

