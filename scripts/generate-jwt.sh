#!/bin/bash

# JWT Token Generator for Test Users
# Uses HS256 algorithm to generate JWT tokens

JWT_SECRET="${JWT_SECRET:-your-jwt-secret-key}"
OUTPUT_DIR="tokens"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Function to base64url encode
base64url() {
    openssl base64 -e | tr -d '\n' | sed 's/+/-/g' | sed 's/\//_/g' | sed 's/=//g'
}

# Function to generate JWT
generate_jwt() {
    local email=$1
    local role=$2
    local exp=$(date -d "+24 hours" +%s 2>/dev/null || date -v+24H +%s 2>/dev/null || echo $(($(date +%s) + 86400)))
    
    # Create header
    local header='{"alg":"HS256","typ":"JWT"}'
    
    # Create payload with role and email
    local payload=$(cat <<EOF
{
  "iss": "test-issuer",
  "sub": "$email",
  "email": "$email",
  "roles": ["$role"],
  "exp": $exp,
  "iat": $(date +%s)
}
EOF
)
    
    # Encode header and payload
    local encoded_header=$(echo -n "$header" | base64url)
    local encoded_payload=$(echo -n "$payload" | base64url)
    
    # Create signature
    local signature=$(echo -n "$encoded_header.$encoded_payload" | openssl dgst -sha256 -hmac "$JWT_SECRET" -binary | base64url)
    
    # Combine to form JWT
    echo "$encoded_header.$encoded_payload.$signature"
}

echo "Generating JWT tokens..."
echo "JWT_SECRET: $JWT_SECRET"
echo ""

# Generate tokens for test users
TOKEN_ADMIN=$(generate_jwt "admin-user-001@test.com" "ADMIN")
TOKEN_LEAD_VALIDATOR=$(generate_jwt "admin-user-002@test.com" "LEAD_VALIDATOR")
TOKEN_VALIDATOR=$(generate_jwt "admin-user-003@test.com" "VALIDATOR")

# Save tokens to files
echo "$TOKEN_ADMIN" > "$OUTPUT_DIR/admin-user-001.token"
echo "$TOKEN_LEAD_VALIDATOR" > "$OUTPUT_DIR/admin-user-002.token"
echo "$TOKEN_VALIDATOR" > "$OUTPUT_DIR/admin-user-003.token"

# Save as environment file
cat > "$OUTPUT_DIR/tokens.env" <<EOF
# JWT Tokens for Test Users
# Generated at: $(date)

export TOKEN_ADMIN="$TOKEN_ADMIN"
export TOKEN_LEAD_VALIDATOR="$TOKEN_LEAD_VALIDATOR"
export TOKEN_VALIDATOR="$TOKEN_VALIDATOR"

# Usage:
# source tokens/tokens.env
# curl -H "Authorization: Bearer \$TOKEN_ADMIN" ...
EOF

echo "✓ Generated token for admin-user-001 (ADMIN)"
echo "✓ Generated token for admin-user-002 (LEAD_VALIDATOR)"
echo "✓ Generated token for admin-user-003 (VALIDATOR)"
echo ""
echo "Tokens saved to: $OUTPUT_DIR/"
echo "Environment file: $OUTPUT_DIR/tokens.env"
echo ""
echo "To use tokens in tests:"
echo "  source $OUTPUT_DIR/tokens.env"

