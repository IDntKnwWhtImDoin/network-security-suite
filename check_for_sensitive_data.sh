#!/bin/bash

echo "Checking for sensitive data before GitHub push..."
echo ""

ISSUES=0

# Check for scan results
if find . -name "*.nmap" -o -name "*.gnmap" -o -name "*.xml" | grep -q .; then
    echo "⚠️  WARNING: Found scan result files (.nmap, .gnmap, .xml)"
    find . -name "*.nmap" -o -name "*.gnmap" -o -name "*.xml"
    ISSUES=$((ISSUES+1))
fi

# Check for network_scans directory
if [ -d "./network_scans" ]; then
    echo "⚠️  WARNING: Found network_scans directory"
    ISSUES=$((ISSUES+1))
fi

# Check for baseline data
if [ -d "./.network_baseline" ]; then
    echo "⚠️  WARNING: Found .network_baseline directory"
    ISSUES=$((ISSUES+1))
fi

# Check for IP addresses in files (excluding docs/examples)
echo "Checking for IP addresses in code..."
if grep -r "192\.168\." . --exclude-dir=.git --exclude-dir=docs --exclude="*.md" | grep -v "192.168.1.0/24" | grep -v "example" | grep -q .; then
    echo "⚠️  WARNING: Found hardcoded IP addresses:"
    grep -r "192\.168\." . --exclude-dir=.git --exclude-dir=docs --exclude="*.md" | grep -v "192.168.1.0/24" | grep -v "example"
    ISSUES=$((ISSUES+1))
fi

# Check for MAC addresses
if grep -r -E "([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})" . --exclude-dir=.git --exclude="*.md" | grep -v "example" | grep -q .; then
    echo "⚠️  WARNING: Found MAC addresses in code"
    ISSUES=$((ISSUES+1))
fi

# Check for potential credentials
if grep -ri "password\|api_key\|secret\|token" . --exclude-dir=.git --exclude="*.md" --exclude="check_for_sensitive_data.sh" \
    | grep -v "example" | grep -v "placeholder" | grep -v -E '^[[:space:]]*#' | grep -q .; then
    echo "⚠️  WARNING: Found potential credentials"
    ISSUES=$((ISSUES+1))
fi

echo ""
if [ $ISSUES -eq 0 ]; then
    echo "✓ No sensitive data found. Safe to push!"
    exit 0
else
    echo "⚠️  Found $ISSUES potential issue(s). Please review before pushing."
    exit 1
fi
