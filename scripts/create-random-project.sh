#!/bin/bash

# Create Random Project with Assessment Initialization
# This script creates a new project with HLTSTE006 UoC and HLT37015 Qualification
# and initializes the assessment. Can be run multiple times.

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
log_info "Creating Random Project with Assessment"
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

# Generate unique identifier for this run
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
RANDOM_ID=$(generate_id)

log_info "--- STEP 1: Creating/Ensuring UoC (HLTSTE006) ---"
UOC_JSON='{
    "uocId": "HLTSTE006",
    "name": "Chemically disinfect reusable medical devices",
    "document_reference": {
        "fileName": "HLTSTE006_Complete_R1",
        "contentType": "application/pdf",
        "urlReference": "gs://av-rto/HLTSTE006_Complete_R1.pdf"
    }
}'

log_info "Creating UoC: HLTSTE006"
UOC_RESPONSE=$(curl -s -X POST "$API_BASE_URL/v1/uocs" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$UOC_JSON")
echo "$UOC_RESPONSE" | jq .

# Check if UoC creation was successful or already exists
if echo "$UOC_RESPONSE" | jq -e '.error' > /dev/null 2>&1; then
    log_warning "UoC might already exist (this is OK)"
else
    log_success "UoC created or already exists"
fi

log_info "--- STEP 2: Creating/Ensuring Qualification (HLT37015) ---"
QUAL_JSON='{
    "uocId": "HLTSTE006",
    "qualification": {
        "qualificationId": "HLT37015",
        "name": "Certificate III in Sterilisation Services",
        "document_reference": {
            "fileName": "HLT37015_R4",
            "contentType": "application/pdf",
            "urlReference": "gs://av-rto/HLT37015_R4.pdf"
        }
    }
}'

log_info "Creating Qualification: HLT37015"
QUAL_RESPONSE=$(curl -s -X POST "$API_BASE_URL/v1/qualifications" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$QUAL_JSON")
echo "$QUAL_RESPONSE" | jq .

# Check if Qualification creation was successful or already exists
if echo "$QUAL_RESPONSE" | jq -e '.error' > /dev/null 2>&1; then
    log_warning "Qualification might already exist (this is OK)"
else
    log_success "Qualification created or already exists"
fi

log_info "--- STEP 3: Creating Random Project ---"
PROJECT_JSON=$(cat <<EOF
{
    "project": {
        "name": "Test Project ${TIMESTAMP} (${RANDOM_ID})",
        "description": "Automated test project created at ${TIMESTAMP}",
        "projectStatus": "PROJECT_IN_PROGRESS",
        "uocId": "HLTSTE006",
        "qualificationId": "HLT37015"
    }
}
EOF
)

log_info "Creating project with name: Test Project ${TIMESTAMP}"
PROJ_RESPONSE=$(curl -s -X POST "$API_BASE_URL/v1/projects" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$PROJECT_JSON")
echo "$PROJ_RESPONSE" | jq .

# Extract Project ID (try both camelCase and snake_case)
ACTUAL_PROJ_ID=$(echo "$PROJ_RESPONSE" | jq -r '.project.projectId // .project.project_id // empty')

if [ -z "$ACTUAL_PROJ_ID" ] || [ "$ACTUAL_PROJ_ID" == "null" ]; then
    log_error "Failed to create project or extract Project ID."
    echo "Response was:"
    echo "$PROJ_RESPONSE"
    exit 1
fi

log_success "Project created with ID: $ACTUAL_PROJ_ID"

log_info "--- STEP 4: Fetching Project Details ---"
GET_PROJ_RESPONSE=$(curl -s -X GET "$API_BASE_URL/v1/projects/$ACTUAL_PROJ_ID" \
    -H "$AUTH_HEADER")
echo "$GET_PROJ_RESPONSE" | jq .

# Extract KBA Assessment ID (try both camelCase and snake_case)
KBA_ID=$(echo "$GET_PROJ_RESPONSE" | jq -r '.project.kbaAssessments.assessmentId // .project.kba_assessments.assessment_id // empty')

if [ -z "$KBA_ID" ] || [ "$KBA_ID" == "null" ]; then
    log_error "Failed to extract KBA Assessment ID from project response."
    echo "Response was:"
    echo "$GET_PROJ_RESPONSE"
    exit 1
fi

log_success "KBA Assessment ID: $KBA_ID"

log_info "--- STEP 5: Initializing Assessment (KBA) ---"
INIT_KBA=$(cat <<EOF
{
    "project_id": "$ACTUAL_PROJ_ID",
    "assessment_id": "$KBA_ID",
    "questionPaper": {
        "fileName": "SBA_HLTSTE006-V2.docx.pdf",
        "contentType": "application/pdf",
        "urlReference": "gs://av-rto/SBA_HLTSTE006-V2.docx.pdf"
    },
    "questionsMapping": {
        "fileName": "HLTSTE006.docx.pdf",
        "contentType": "application/pdf",
        "urlReference": "gs://av-rto/Mapping Document-HLTSTE006.docx.pdf"
    }
}
EOF
)

log_info "Initializing assessment..."
INIT_RESPONSE=$(curl -s -X PUT "$API_BASE_URL/v1/projects/$ACTUAL_PROJ_ID/assessments/$KBA_ID/initialize" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$INIT_KBA")
echo "$INIT_RESPONSE" | jq .

log_success "Assessment initialized"

log_info "--- STEP 6: Adding Assessment Items ---"
ITEMS_JSON=$(cat <<EOF
{
    "project_id": "$ACTUAL_PROJ_ID",
    "assessment_id": "$KBA_ID",
    "assessmentItems": [
        {
            "assessmentItemType": "MULTIPLE_CHOICE",
            "questionText": "What is the primary purpose of chemical disinfection in sterilisation services?",
            "questionDescription": "Knowledge-based assessment question for HLTSTE006",
            "status": "NEW"
        },
        {
            "assessmentItemType": "SHORT_ANSWER",
            "questionText": "Describe the steps involved in chemically disinfecting reusable medical devices.",
            "questionDescription": "Detailed process question for HLTSTE006",
            "status": "NEW"
        },
        {
            "assessmentItemType": "MULTIPLE_CHOICE",
            "questionText": "Which of the following is a critical safety consideration when handling chemical disinfectants?",
            "questionDescription": "Safety and compliance question",
            "status": "NEW"
        }
    ]
}
EOF
)

log_info "Adding assessment items..."
ITEMS_RESPONSE=$(curl -s -X POST "$API_BASE_URL/v1/projects/$ACTUAL_PROJ_ID/assessments/$KBA_ID/items" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$ITEMS_JSON")
echo "$ITEMS_RESPONSE" | jq .

log_success "Assessment items added"

log_info "--- STEP 7: Listing Assessment Items ---"
ALL_ITEMS_RESPONSE=$(curl -s -X GET "$API_BASE_URL/v1/assessment-items" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json")

# Filter items for this specific assessment
FILTERED_ITEMS=$(echo "$ALL_ITEMS_RESPONSE" | jq --arg aid "$KBA_ID" '(.assessmentItems // .assessment_items) | map(select((.assessmentId // .assessment_id) == $aid))')
echo "$FILTERED_ITEMS" | jq .

ITEM_COUNT=$(echo "$FILTERED_ITEMS" | jq 'length')
log_success "Total Assessment Items for Assessment $KBA_ID: $ITEM_COUNT"

log_info "========================================="
log_success "Project Creation Complete!"
log_info "========================================="
log_info "Project ID: $ACTUAL_PROJ_ID"
log_info "Assessment ID: $KBA_ID"
log_info "UoC: HLTSTE006"
log_info "Qualification: HLT37015"
log_info "========================================="
