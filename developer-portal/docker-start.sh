#!/bin/bash

# Docker deployment script for Developer Portal

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PORT=${PORT:-8080}

echo "========================================="
echo "Ace Validator Developer Portal"
echo "Docker Deployment"
echo "========================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Error: Docker is not installed"
    echo ""
    echo "Please install Docker:"
    echo "  - macOS: https://docs.docker.com/desktop/install/mac-install/"
    echo "  - Linux: https://docs.docker.com/engine/install/"
    echo "  - Windows: https://docs.docker.com/desktop/install/windows-install/"
    exit 1
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "❌ Error: Docker is not running"
    echo ""
    echo "Please start Docker Desktop or Docker daemon"
    exit 1
fi

echo "✓ Docker is installed and running"
echo ""

# Check if docker-compose is available
if command -v docker-compose &> /dev/null; then
    COMPOSE_CMD="docker-compose"
elif docker compose version &> /dev/null; then
    COMPOSE_CMD="docker compose"
else
    echo "❌ Error: docker-compose is not available"
    echo ""
    echo "Please install docker-compose or use Docker Desktop"
    exit 1
fi

echo "✓ Docker Compose is available"
echo ""

# Build and start the container
echo "Building Docker image..."
$COMPOSE_CMD build

echo ""
echo "Starting container..."
$COMPOSE_CMD up -d

echo ""
echo "========================================="
echo "✅ Developer Portal is running!"
echo "========================================="
echo ""
echo "Portal URL: http://localhost:${PORT}"
echo ""
echo "Useful commands:"
echo "  View logs:        $COMPOSE_CMD logs -f"
echo "  Stop portal:      $COMPOSE_CMD down"
echo "  Restart portal:   $COMPOSE_CMD restart"
echo "  View status:      $COMPOSE_CMD ps"
echo ""
echo "To stop the portal, run:"
echo "  $COMPOSE_CMD down"
echo ""

