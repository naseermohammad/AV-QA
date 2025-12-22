#!/bin/bash

# Test: Create Assessments (kba, sba, wba)
# Business Flow Step: Assessment Creation
# Prerequisites: Project should exist

source ../scripts/common.sh

TEST_NAME="05-test-assessment-creation"

log_info "=== $TEST_NAME ==="

# Get project ID
PROJECT_ID=""
if [ -f "/tmp/test-project-id.txt" ]; then
    PROJECT_ID=$(cat /tmp/test-project-id.txt)
elif [ -f "$RESPONSES_DIR/project-list.json" ]; then
    if command -v jq &> /dev/null; then
        PROJECT_ID=$(jq -r '.projects[0].projectId // empty' "$RESPONSES_DIR/project-list.json" 2>/dev/null)
    fi
fi

if [ -z "$PROJECT_ID" ]; then
    log_info "Fetching project list..."
    HTTP_STATUS=$(api_call "GET" "/v1/projects" "$TOKEN_ADMIN" "" "project-list.json" "Get project list")
    if [ "$HTTP_STATUS" = "200" ] && command -v jq &> /dev/null; then
        PROJECT_ID=$(jq -r '.projects[0].projectId // empty' "$RESPONSES_DIR/project-list.json" 2>/dev/null)
    fi
fi

if [ -z "$PROJECT_ID" ]; then
    log_error "No project ID available. Please create a project first."
    exit 1
fi

log_info "Using Project ID: $PROJECT_ID"

# Generate signed URL for question paper file (mock)
# First, test file upload signed URL generation
log_info "Testing signed URL generation for file upload..."
cat > /tmp/generate-signed-url.json <<EOF
{
  "fileName": "test-question-paper.pdf",
  "contentType": "application/pdf"
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/files/upload-signed-url" "$TOKEN_ADMIN" "/tmp/generate-signed-url.json" "signed-url-response.json" "Generate Signed URL")

if [ "$HTTP_STATUS" = "200" ]; then
    if command -v jq &> /dev/null; then
        SIGNED_URL=$(jq -r '.signedUrl // empty' "$RESPONSES_DIR/signed-url-response.json" 2>/dev/null)
        FILE_URL=$(jq -r '.urlReference // empty' "$RESPONSES_DIR/signed-url-response.json" 2>/dev/null)
    fi
    log_success "✓ Signed URL generated"
else
    log_warning "⚠ Signed URL generation failed, using placeholder"
    FILE_URL="gs://bucket/test-question-paper.pdf"
fi

# Test creating kba assessment
log_info "Testing KBA assessment creation..."
cat > /tmp/create-kba-assessment.json <<EOF
{
  "name": "KBA Assessment - QA Test",
  "description": "Knowledge Based Assessment for QA testing",
  "assessmentType": "KNOWLEDGE_BASED",
  "questionPaper": {
    "fileName": "kba-questions.pdf",
    "contentType": "application/pdf",
    "urlReference": "${FILE_URL:-gs://bucket/kba-questions.pdf}"
  }
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/projects/${PROJECT_ID}/assessments" "$TOKEN_ADMIN" "/tmp/create-kba-assessment.json" "${TEST_NAME}-kba-response.json" "Create KBA Assessment")

if assert_status "$HTTP_STATUS" "200" "Create KBA Assessment"; then
    log_success "✓ Test passed: KBA assessment created"
    
    # Save assessment ID if available
    if command -v jq &> /dev/null && [ -f "$RESPONSES_DIR/${TEST_NAME}-kba-response.json" ]; then
        KBA_ASSESSMENT_ID=$(jq -r '.assessmentId // empty' "$RESPONSES_DIR/${TEST_NAME}-kba-response.json" 2>/dev/null)
        if [ -n "$KBA_ASSESSMENT_ID" ]; then
            echo "$KBA_ASSESSMENT_ID" > /tmp/test-kba-assessment-id.txt
            log_info "KBA Assessment ID: $KBA_ASSESSMENT_ID"
        fi
    fi
else
    log_error "✗ Test failed: Cannot create KBA assessment"
fi

# Test creating sba assessment
log_info "Testing SBA assessment creation..."
cat > /tmp/create-sba-assessment.json <<EOF
{
  "name": "SBA Assessment - QA Test",
  "description": "Simulation Based Assessment for QA testing",
  "assessmentType": "SIMULATION_BASED",
  "questionPaper": {
    "fileName": "sba-questions.pdf",
    "contentType": "application/pdf",
    "urlReference": "${FILE_URL:-gs://bucket/sba-questions.pdf}"
  }
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/projects/${PROJECT_ID}/assessments" "$TOKEN_ADMIN" "/tmp/create-sba-assessment.json" "${TEST_NAME}-sba-response.json" "Create SBA Assessment")

if assert_status "$HTTP_STATUS" "200" "Create SBA Assessment"; then
    log_success "✓ Test passed: SBA assessment created"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSES_DIR/${TEST_NAME}-sba-response.json" ]; then
        SBA_ASSESSMENT_ID=$(jq -r '.assessmentId // empty' "$RESPONSES_DIR/${TEST_NAME}-sba-response.json" 2>/dev/null)
        if [ -n "$SBA_ASSESSMENT_ID" ]; then
            echo "$SBA_ASSESSMENT_ID" > /tmp/test-sba-assessment-id.txt
            log_info "SBA Assessment ID: $SBA_ASSESSMENT_ID"
        fi
    fi
else
    log_error "✗ Test failed: Cannot create SBA assessment"
fi

# Test creating wba assessment
log_info "Testing WBA assessment creation..."
cat > /tmp/create-wba-assessment.json <<EOF
{
  "name": "WBA Assessment - QA Test",
  "description": "Workplace Based Assessment for QA testing",
  "assessmentType": "WORKPLACE_BASED",
  "questionPaper": {
    "fileName": "wba-questions.pdf",
    "contentType": "application/pdf",
    "urlReference": "${FILE_URL:-gs://bucket/wba-questions.pdf}"
  }
}
EOF

HTTP_STATUS=$(api_call "POST" "/v1/projects/${PROJECT_ID}/assessments" "$TOKEN_ADMIN" "/tmp/create-wba-assessment.json" "${TEST_NAME}-wba-response.json" "Create WBA Assessment")

if assert_status "$HTTP_STATUS" "200" "Create WBA Assessment"; then
    log_success "✓ Test passed: WBA assessment created"
    
    if command -v jq &> /dev/null && [ -f "$RESPONSES_DIR/${TEST_NAME}-wba-response.json" ]; then
        WBA_ASSESSMENT_ID=$(jq -r '.assessmentId // empty' "$RESPONSES_DIR/${TEST_NAME}-wba-response.json" 2>/dev/null)
        if [ -n "$WBA_ASSESSMENT_ID" ]; then
            echo "$WBA_ASSESSMENT_ID" > /tmp/test-wba-assessment-id.txt
            log_info "WBA Assessment ID: $WBA_ASSESSMENT_ID"
        fi
    fi
else
    log_error "✗ Test failed: Cannot create WBA assessment"
fi

# Cleanup
rm -f /tmp/create-*-assessment.json /tmp/generate-signed-url.json

log_success "=== Test completed for $TEST_NAME ==="

