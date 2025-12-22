#!/bin/bash

# Setup script for QA project

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================="
echo "QA Project Setup"
echo "========================================="
echo ""

# Check prerequisites
echo "Checking prerequisites..."

MISSING_DEPS=()

if ! command -v curl &> /dev/null; then
    MISSING_DEPS+=("curl")
fi

if ! command -v openssl &> /dev/null; then
    MISSING_DEPS+=("openssl")
fi

if ! command -v jq &> /dev/null; then
    echo "  ⚠ jq not found (optional but recommended for JSON parsing)"
fi

if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
    echo "  ✗ Missing required dependencies: ${MISSING_DEPS[*]}"
    echo "  Please install missing dependencies and run setup again."
    exit 1
fi

echo "  ✓ All required dependencies found"
echo ""

# Check JWT_SECRET
if [ -z "$JWT_SECRET" ]; then
    echo "⚠ JWT_SECRET not set"
    echo "  Setting default value: 'your-jwt-secret-key'"
    export JWT_SECRET="your-jwt-secret-key"
    echo "  To use a custom secret, run:"
    echo "    export JWT_SECRET='your-secret'"
    echo ""
else
    echo "✓ JWT_SECRET is set"
    echo ""
fi

# Generate JWT tokens
echo "Generating JWT tokens..."
cd scripts
if ./generate-jwt.sh; then
    echo ""
    echo "✓ JWT tokens generated successfully"
    cd ..
else
    echo ""
    echo "✗ Failed to generate JWT tokens"
    cd ..
    exit 1
fi

# Create necessary directories
echo ""
echo "Creating directories..."
mkdir -p QA-RoundOne/responses
mkdir -p QA-RoundTwo/responses
mkdir -p QA-RoundThree/responses
echo "  ✓ Directories created"

# Set API base URL if not set
if [ -z "$API_BASE_URL" ]; then
    echo ""
    echo "API_BASE_URL not set, using default production URL"
    echo "  Default: https://ace-validator-from-proto-production.up.railway.app"
    echo "  To use a different URL, run:"
    echo "    export API_BASE_URL='https://your-api-url.com'"
fi

echo ""
echo "========================================="
echo "Setup Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Review and set JWT_SECRET if needed:"
echo "   export JWT_SECRET='your-jwt-secret-key'"
echo ""
echo "2. Set API base URL if needed:"
echo "   export API_BASE_URL='https://ace-validator-from-proto-production.up.railway.app'"
echo ""
echo "3. Run QA Round One tests:"
echo "   cd QA-RoundOne"
echo "   ./run-all-tests.sh"
echo ""
echo "Tokens are stored in: tokens/tokens.env"
echo "To load tokens in your shell:"
echo "   source tokens/tokens.env"
echo ""

