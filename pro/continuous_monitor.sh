#!/bin/bash

# Continuous Network Monitor
# Alerts on new devices and port changes

BASELINE_DIR="$HOME/.network_baseline"
mkdir -p "$BASELINE_DIR"

CURRENT_SCAN="$BASELINE_DIR/current_scan.txt"
BASELINE_FILE="$BASELINE_DIR/baseline.txt"

echo "=== Continuous Network Monitor ==="
echo "Monitoring for changes..."

# Get current network state
sudo arp-scan --localnet > "$CURRENT_SCAN" 2>/dev/null

# Create baseline if it doesn't exist
if [ ! -f "$BASELINE_FILE" ]; then
    cp "$CURRENT_SCAN" "$BASELINE_FILE"
    echo "Baseline created. Run again to detect changes."
    exit 0
fi

# Compare with baseline
echo ""
echo "=== NEW DEVICES DETECTED ==="
diff "$BASELINE_FILE" "$CURRENT_SCAN" | grep "^>" | sed 's/^> //'

echo ""
echo "=== DEVICES NO LONGER PRESENT ==="
diff "$BASELINE_FILE" "$CURRENT_SCAN" | grep "^<" | sed 's/^< //'

# Update baseline
read -p "Update baseline with current scan? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cp "$CURRENT_SCAN" "$BASELINE_FILE"
    echo "Baseline updated."
fi
