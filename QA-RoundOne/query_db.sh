#!/bin/bash

# Script: Query Database Table v2_assessment_items
# Description: Connects to the Railway PostgreSQL database and queries the table
# Usage: ./query_db.sh [LIMIT]

LIMIT=${1:-10}

echo "Connecting to database and querying v2_assessment_items (Limit: $LIMIT)..."

export PGPASSWORD='uRSFqynAqgcAJvPlpJOdMeKLtMFKMrkR'

if command -v psql &> /dev/null; then
    #psql -h yamanote.proxy.rlwy.net -U postgres -p 52427 -d railway -c "SELECT assessment_item_id,assessment_id,assessment_item_type FROM v02_assessment_items LIMIT $LIMIT;"
    #psql -h yamanote.proxy.rlwy.net -U postgres -p 52427 -d railway -c "SELECT assessment_id, name from v02_assessments where assessment_id='eb645231-da5f-4bf8-8ba3-b69d48cde5f1-knowledge_based';"
    #psql -h yamanote.proxy.rlwy.net -U postgres -p 52427 -d railway -c  "SELECT ai.assessment_item_id,ai.assessment_id,ai.assessment_item_type FROM v02_assessment_items ai INNER JOIN v02_assessments a ON ai.assessment_id = a.assessment_id WHERE a.project_id = '7ebf4ca6-b649-4f44-940f-645738964bb4';"
else
    echo "Error: psql command not found. Please install PostgreSQL client tools."
    echo "You can try installing with: brew install libpq"
    echo "Then add to PATH: export PATH=\"/opt/homebrew/opt/libpq/bin:\$PATH\""
    exit 1
fi
