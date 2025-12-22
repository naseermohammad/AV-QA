#!/bin/bash

# Stop Docker container for Developer Portal

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Check if docker-compose is available
if command -v docker-compose &> /dev/null; then
    COMPOSE_CMD="docker-compose"
elif docker compose version &> /dev/null; then
    COMPOSE_CMD="docker compose"
else
    echo "❌ Error: docker-compose is not available"
    exit 1
fi

echo "Stopping Developer Portal..."
$COMPOSE_CMD down

echo ""
echo "✅ Developer Portal stopped"

