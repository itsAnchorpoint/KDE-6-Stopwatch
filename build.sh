#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_NAME="stopwatch"
OUTPUT_FILE="${PACKAGE_NAME}.plasmoid"

cd "$SCRIPT_DIR"

echo "Building widget ${PACKAGE_NAME}..."

if command -v plasmapkg &> /dev/null; then
    echo "Using plasmapkg..."
    plasmapkg --type plasmoid --create "$OUTPUT_FILE" .
    echo "Package created: $OUTPUT_FILE"
else
    echo "plasmapkg not found, creating archive manually..."
    
    TEMP_DIR=$(mktemp -d)
    trap "rm -rf $TEMP_DIR" EXIT
    
    cp -r metadata.json contents po "$TEMP_DIR/" 2>/dev/null || true
    
    cd "$TEMP_DIR"
    zip -r "$SCRIPT_DIR/$OUTPUT_FILE" . -q
    
    echo "Package created: $OUTPUT_FILE"
fi

echo ""
echo -e "\033[0;32mDone! File $OUTPUT_FILE is ready for publication in Plasma Store.\033[0m"
