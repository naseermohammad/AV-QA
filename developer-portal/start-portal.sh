#!/bin/bash

# Start script for Developer Portal

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PORT=8080

echo "========================================="
echo "Ace Validator Developer Portal"
echo "========================================="
echo ""
echo "Starting web server on port $PORT..."
echo ""
echo "Portal will be available at:"
echo "  http://localhost:$PORT/index.html"
echo ""
echo "Press Ctrl+C to stop the server"
echo "========================================="
echo ""

# Try different server options
if command -v python3 &> /dev/null; then
    python3 -m http.server $PORT
elif command -v python &> /dev/null; then
    python -m SimpleHTTPServer $PORT
elif command -v php &> /dev/null; then
    php -S localhost:$PORT
elif command -v ruby &> /dev/null; then
    ruby -run -e httpd . -p $PORT
else
    echo "Error: No web server found!"
    echo ""
    echo "Please install one of the following:"
    echo "  - Python 3: python3 -m http.server $PORT"
    echo "  - Python 2: python -m SimpleHTTPServer $PORT"
    echo "  - PHP: php -S localhost:$PORT"
    echo "  - Node.js: npx http-server -p $PORT"
    echo ""
    echo "Or open index.html directly in your browser"
    exit 1
fi

