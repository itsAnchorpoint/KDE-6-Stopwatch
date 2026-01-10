#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_NAME="stopwatch"
OUTPUT_FILE="${PACKAGE_NAME}.plasmoid"

cd "$SCRIPT_DIR"

echo "Building widget ${PACKAGE_NAME}..."

DOMAIN="stopwatch"

if [ -d "po" ] && [ -n "$(ls -A po/*.po 2>/dev/null)" ]; then
    echo "Compiling translations..."
    
    for po_file in po/*.po; do
        lang=$(basename "$po_file" .po)
        locale_dir="contents/locale/$lang/LC_MESSAGES"
        mkdir -p "$locale_dir"
        
        if command -v msgfmt &> /dev/null; then
            msgfmt -o "$locale_dir/$DOMAIN.mo" "$po_file"
            echo "  Compiled $lang translation"
        else
            echo "  Warning: msgfmt not found, skipping translation for $lang"
        fi
    done
fi

echo "Creating package archive..."

TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

cp -r metadata.json "$TEMP_DIR/" 2>/dev/null || true

if [ -d "contents" ]; then
    cp -r contents "$TEMP_DIR/" 2>/dev/null || true
fi

cd "$TEMP_DIR"

zip -r "$SCRIPT_DIR/$OUTPUT_FILE" . -q

echo "Package created: $OUTPUT_FILE"

if [ -d "contents/locale" ]; then
    echo "Translation files in package:"
    find contents/locale -name "*.mo" 2>/dev/null || echo "  No .mo files found"
fi

if [ -d "contents/locale" ]; then
    rm -rf contents/locale
fi

echo ""
echo -e "\033[0;32mDone! File $OUTPUT_FILE is ready for publication in Plasma Store.\033[0m"
