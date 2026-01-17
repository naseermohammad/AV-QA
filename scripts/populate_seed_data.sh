#!/bin/bash

# Populate Seed Data for QA Environment
# This script ensures JWT tokens are generated and sources common utilities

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
log_info "Populating Seed Data"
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

# Add seed data population logic below
# Example:
# log_info "Creating initial organization..."
# HTTP_STATUS=$(api_call "POST" "/v1/organizations" "$TOKEN_ADMIN" "seed-data/org.json" "org-response.json" "Create Organization")

log_info "Seed data population logic goes here."
log_success "Seed data population script setup complete."



AUTH_HEADER="Authorization: Bearer $TOKEN_ADMIN"

echo "--- STEP 2: Populating UoCs via API ---"
UOCS=(
    '{"uocId": "HLTSTE006", "name": "Chemically disinfect reusable medical devices", "document_reference": { "fileName": "HLTSTE006_Complete_R1","contentType": "application/pdf","urlReference": "gs://av-rto/HLTSTE006_Complete_R1.pdf"}}'
    '{"uocId": "CHCCOM005", "name": "Communicate and work in health or community services", "description": "Describes the skills and knowledge required to communicate effectively with clients, colleagues, management and other industry providers."}'
    '{"uocId": "CHCDIV001", "name": "Work with diverse people", "description": "Describes the skills and knowledge required to work respectfully with people from diverse social and cultural groups and situations."}'
    '{"uocId": "HLTINF006", "name": "Apply basic principles and practices of infection prevention and control", "description": "Describes the performance outcomes, skills and knowledge required to apply basic infection prevention and control principles in work settings."}'
    '{"uocId": "HLTWHS001", "name": "Participate in workplace health and safety", "description": "Describes the skills and knowledge required for workers to participate in safe work practices to ensure their own health and safety."}'
    '{"uocId": "HLTWHS002", "name": "Follow safe work practices for direct client care", "description": "Describes the skills and knowledge required for workers to participate in safe work practices specifically in direct client care environments."}'
    '{"uocId": "BSBMED301", "name": "Interpret and apply medical terminology appropriately", "description": "Describes the skills and knowledge required to understand and apply medical terminology appropriately in a healthcare context."}'
    '{"uocId": "CHCCCS031", "name": "Provide individualised support", "description": "Describes the performance outcomes, skills and knowledge required to organise, provide and monitor personal support services."}'
    '{"uocId": "CHCCCS038", "name": "Facilitate the empowerment of people receiving support", "description": "Describes the skills and knowledge required to facilitate the empowerment of people receiving support, ensuring their rights and interests are upheld."}'
    '{"uocId": "CHCCCS040", "name": "Support independence and wellbeing", "description": "Describes the skills and knowledge required to support the independence and wellbeing of people receiving support by fostering their strengths."}'
    '{"uocId": "CHCCCS041", "name": "Recognise healthy body systems", "description": "Describes the skills and knowledge required to recognise the healthy functioning of body systems and to confirm the physical health status."}'
    '{"uocId": "CHCCCS044", "name": "Provide support to people with dementia", "description": "Describes the skills and knowledge required to provide support to people with dementia."}'
    '{"uocId": "CHCLEG001", "name": "Work legally and ethically", "description": "Describes the skills and knowledge required to identify and work within the legal and ethical frameworks that apply to an individual job role."}'
    '{"uocId": "CHCDIV002", "name": "Promote Aboriginal and/or Torres Strait Islander cultural safety", "description": "Describes the skills and knowledge required to promote Aboriginal and/or Torres Strait Islander cultural safety in the workplace."}'
    '{"uocId": "CHCPRP003", "name": "Reflect on and improve own professional practice", "description": "Describes the skills and knowledge required to evaluate and enhance own professional practice through reflection and professional development."}'
    '{"uocId": "HLTAAP001", "name": "Recognise healthy body systems", "description": "Describes the skills and knowledge required to recognise the healthy functioning of body systems."}'
    '{"uocId": "HLTAAP002", "name": "Confirm physical health status", "description": "Describes the skills and knowledge required to obtain and interpret information about a client''s physical health status to support nursing practice."}'
    '{"uocId": "HLTAAP003", "name": "Analyse and respond to client health information", "description": "Describes the skills and knowledge required to analyse client health information and respond appropriately within the scope of enrolled nursing practice."}'
    '{"uocId": "HLTENN035", "name": "Practise nursing within the Australian health care system", "description": "Describes the performance outcomes, skills and knowledge required to practise as a nursing professional within the Australian health care system."}'
    '{"uocId": "HLTENN036", "name": "Apply communication skills in nursing practice", "description": "Describes the skills and knowledge required to apply effective communication skills in complex nursing practice situations."}'
    '{"uocId": "HLTENN037", "name": "Perform clinical assessment and contribute to planning nursing care", "description": "Describes the skills and knowledge required to perform clinical assessments and contribute to the planning of nursing care."}'
    '{"uocId": "HLTENN038", "name": "Implement, monitor and evaluate nursing care", "description": "Describes the performance outcomes, skills and knowledge required to implement nursing care as outlined in a person''s care plan."}'
    '{"uocId": "HLTENN039", "name": "Apply principles of wound management", "description": "Describes the skills and knowledge required to apply principles of wound management, including assessment, treatment, and monitoring."}'
    '{"uocId": "HLTENN040", "name": "Administer and monitor medicines and intravenous therapy", "description": "Describes the skills and knowledge required to administer and monitor medications and intravenous therapy safely and effectively."}'
    '{"uocId": "HLTENN041", "name": "Apply legal and ethical parameters to nursing practice", "description": "Describes the skills and knowledge required to apply legal and ethical parameters to enrolled nursing practice."}'
    '{"uocId": "HLTENN042", "name": "Implement and monitor care for a person with mental health conditions", "description": "Describes the skills and knowledge required to implement and monitor nursing care for a person with mental health conditions."}'
    '{"uocId": "HLTENN043", "name": "Implement and monitor care for a person with acute health conditions", "description": "Describes the skills and knowledge required to implement and monitor nursing care for a person with acute health conditions."}'
    '{"uocId": "HLTENN044", "name": "Implement and monitor care for a person with chronic health conditions", "description": "Describes the skills and knowledge required to implement and monitor nursing care for a person with chronic health conditions."}'
    '{"uocId": "HLTENN045", "name": "Implement and monitor care of the older person", "description": "Describes the skills and knowledge required to implement and monitor nursing care specifically for the older person."}'
    '{"uocId": "HLTENN047", "name": "Apply nursing practice in the primary health care setting", "description": "Describes the skills and knowledge required to apply nursing practice within a primary health care setting."}'
    '{"uocId": "HLTENN068", "name": "Provide end of life care and a palliative approach in nursing practice", "description": "Describes the skills and knowledge required to provide end-of-life care and apply a palliative approach in nursing practice."}'
    '{"uocId": "CHCPRT001", "name": "Identify and respond to children and young people at risk", "description": "Describes the skills and knowledge required to identify and respond to children and young people who may be at risk of harm."}'
    '{"uocId": "HLTPAT001", "name": "Identify and respond to children and young people at risk", "description": "Describes the skills and knowledge required to identify and respond to children and young people who may be at risk of harm."}'
)

for uoc_json in "${UOCS[@]}"; do
    echo "Creating $(echo $uoc_json | jq -r .)"
    echo "Creating UoC: $(echo $uoc_json | jq -r .uocId)"
    curl -s -X POST "$API_BASE_URL/v1/uocs" \
        -H "$AUTH_HEADER" \
        -H "Content-Type: application/json" \
        -d "$uoc_json" | jq .
done

echo "--- STEP 3: Populating Qualifications via API ---"
QUALS=(
    '{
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
    '{
        "uocId": "CHCCCS031", 
        "qualification": {
            "qualificationId": "CHC33021", 
            "name": "Certificate III in Individual Support"
        }
    }'
    '{
        "uocId": "HLTENN035", 
        "qualification": {
            "qualificationId": "HLT54121", 
            "name": "Diploma of Nursing"
        }
    }'
    '{"uocId": "HLTWHS001", "qualification": {"qualificationId": "HLT37015", "name": "Certificate III in Sterilisation Services", "description": "This qualification reflects the role of individuals working in instrument sterilising roles in a sterilising service or reprocessing area."}}'
    '{"uocId": "HLTAAP001", "qualification": {"qualificationId": "HLT33115", "name": "Certificate III in Health Services Assistance", "description": "This qualification reflects the role of workers who use a range of factual, technical and procedural knowledge to provide assistance to health professional staff."}}'
    '{"uocId": "HLTPAT001", "qualification": {"qualificationId": "HLT37215", "name": "Certificate III in Pathology Collection", "description": "This qualification reflects the role of pathology collectors who follow known routines and procedures, taking responsibility for their own work under general supervision."}}'
)

for qual_json in "${QUALS[@]}"; do
    echo "Creating Qualification: $(echo $qual_json | jq -r .qualification.qualificationId)"
    curl -s -X POST "$API_BASE_URL/v1/qualifications" \
        -H "$AUTH_HEADER" \
        -H "Content-Type: application/json" \
        -d "$qual_json" | jq .
done

echo "--- STEP 4: Creating Users ---"
USERS=(
    '{"user": {"email": "admin1@example.com", "displayName": "Admin User One", "status": "ACTIVE"}, "orgId": "ROOT"}'
    '{"user": {"email": "leadvalidator1@example.com", "displayName": "Lead Validator One", "status": "ACTIVE"}, "orgId": "ROOT"}'
    '{"user": {"email": "validator1@example.com", "displayName": "Validator One", "status": "ACTIVE"}, "orgId": "ROOT"}'
)

for user_json in "${USERS[@]}"; do
    echo "Creating user: $(echo $user_json | jq -r .user.displayName)"
    curl -s -X POST "$API_BASE_URL/v1/org-users" \
        -H "$AUTH_HEADER" \
        -H "Content-Type: application/json" \
        -d "$user_json" | jq .
done

echo "--- STEP 5: Creating a Project ---"
PROJECT_JSON='{
    "project": {
        "name": "API Created Project",
        "description": "This project was created via the REST API",
        "projectStatus": "PROJECT_IN_PROGRESS",
        "uocId": "HLTSTE006",
        "qualificationId": "HLT37015"
    }
}'

PROJ_RESPONSE=$(curl -s -X POST "$API_BASE_URL/v1/projects" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$PROJECT_JSON")
echo "$PROJ_RESPONSE" | jq .

# Try both camelCase and snake_case field names
ACTUAL_PROJ_ID=$(echo "$PROJ_RESPONSE" | jq -r '.project.projectId // .project.project_id // empty')

if [ -z "$ACTUAL_PROJ_ID" ] || [ "$ACTUAL_PROJ_ID" == "null" ]; then
    echo "Error: Failed to create project or extract Project ID."
    echo "Response was:"
    echo "$PROJ_RESPONSE"
    exit 1
fi

echo "--- Fetching Project Details for $ACTUAL_PROJ_ID ---"
GET_PROJ_RESPONSE=$(curl -s -X GET "$API_BASE_URL/v1/projects/$ACTUAL_PROJ_ID" \
    -H "$AUTH_HEADER")
echo "$GET_PROJ_RESPONSE" | jq .

# Try both camelCase and snake_case field names for KBA extraction
KBA_ID=$(echo "$GET_PROJ_RESPONSE" | jq -r '.project.kbaAssessments.assessmentId // .project.kba_assessments.assessment_id // empty')

if [ -z "$KBA_ID" ] || [ "$KBA_ID" == "null" ]; then
    echo "Error: Failed to extract KBA Assessment ID from project response."
    echo "Response was:"
    echo "$GET_PROJ_RESPONSE"
    exit 1
fi

echo "--- STEP 6: Initializing Assessments (KBA) ---"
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

curl -s -X PUT "$API_BASE_URL/v1/projects/$ACTUAL_PROJ_ID/assessments/$KBA_ID/initialize" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$INIT_KBA" | jq .

echo "--- STEP 7: Adding Assessment Items ---"
ITEMS_JSON=$(cat <<EOF
{
    "project_id": "$ACTUAL_PROJ_ID",
    "assessment_id": "$KBA_ID",
    "assessmentItems": [
        {
            "assessmentItemType": "MULTIPLE_CHOICE",
            "questionText": "What is the primary role of an admin?",
            "questionDescription": "General knowledge question",
            "status": "NEW"
        },
        {
            "assessmentItemType": "SHORT_ANSWER",
            "questionText": "Describe the validation process.",
            "questionDescription": "Detail question",
            "status": "NEW"
        }
    ]
}
EOF
)

curl -s -X POST "$API_BASE_URL/v1/projects/$ACTUAL_PROJ_ID/assessments/$KBA_ID/items" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$ITEMS_JSON" | jq .

echo "--- STEP 8: Listing All Assessment Items for Assessment ID: $KBA_ID ---"
ALL_ITEMS_RESPONSE=$(curl -s -X GET "$API_BASE_URL/v1/assessment-items" \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json")

echo "$ALL_ITEMS_RESPONSE" | jq .

# Filter and display items for this specific assessment
# Filter and display items for this specific assessment (handling both camelCase and snake_case)
echo "--- Filtering Assessment Items for Assessment ID: $KBA_ID ---"
FILTERED_ITEMS=$(echo "$ALL_ITEMS_RESPONSE" | jq --arg aid "$KBA_ID" '(.assessmentItems // .assessment_items) | map(select((.assessmentId // .assessment_id) == $aid))')
echo "$FILTERED_ITEMS" | jq .

ITEM_COUNT=$(echo "$FILTERED_ITEMS" | jq 'length')
echo "Total Assessment Items for Assessment $KBA_ID: $ITEM_COUNT"

echo "--- Population Complete! ---"
