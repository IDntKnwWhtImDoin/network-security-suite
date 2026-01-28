#!/bin/bash

# Home Network Security Scanner
# Comprehensive vulnerability and security gap assessment

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

SCAN_DIR="$HOME/network_scans/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$SCAN_DIR"

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo -e "${RED}Error: Required command '$1' not found in PATH${NC}"
        exit 1
    fi
}

require_cmd ip
require_cmd nmap
require_cmd arp-scan

GATEWAY_IP=$(ip route | awk '/default/ {print $3; exit}')
if [ -z "$GATEWAY_IP" ]; then
    echo -e "${RED}Error: Unable to determine default gateway${NC}"
    exit 1
fi
NETWORK=$(echo "$GATEWAY_IP" | awk -F. '{print $1"."$2"."$3".0/24"}')

echo -e "${BLUE}=== Home Network Security Scanner ===${NC}"
echo "Scan results will be saved to: $SCAN_DIR"
echo ""
echo "Scanning network: $NETWORK"
echo ""

# Network discovery
discover_network() {
    echo -e "${BLUE}[1/7] Network Discovery${NC}"
    echo "Finding all devices on your network..."
    
    if ! sudo arp-scan --localnet > "$SCAN_DIR/01_network_devices.txt"; then
        echo -e "${YELLOW}Warning: arp-scan failed. Results may be incomplete.${NC}"
    fi
    
    DEVICE_COUNT=$(grep -c ":" "$SCAN_DIR/01_network_devices.txt" || echo "0")
    echo -e "${GREEN}Found $DEVICE_COUNT devices${NC}"
    echo ""
}

# Port scanning
port_scan() {
    echo -e "${BLUE}[2/7] Comprehensive Port Scanning${NC}"
    echo "Scanning all discovered hosts for open ports..."
    
    # Fast SYN scan of common ports
    if ! sudo nmap -sS -T4 -p- --open "$NETWORK" -oA "$SCAN_DIR/02_port_scan" > /dev/null; then
        echo -e "${YELLOW}Warning: Port scan failed.${NC}"
    fi
    
    # Service version detection on open ports
    if ! sudo nmap -sV -sC --open "$NETWORK" -oA "$SCAN_DIR/03_service_detection" > /dev/null; then
        echo -e "${YELLOW}Warning: Service detection scan failed.${NC}"
    fi
    
    echo -e "${GREEN}Port scanning complete${NC}"
    echo ""
}

# Vulnerability scanning
vuln_scan() {
    echo -e "${BLUE}[3/7] Vulnerability Scanning${NC}"
    echo "Running Nmap NSE vulnerability scripts..."
    
    if ! sudo nmap --script vuln "$NETWORK" -oA "$SCAN_DIR/04_vulnerabilities" > /dev/null; then
        echo -e "${YELLOW}Warning: Vulnerability scan failed.${NC}"
    fi
    
    echo -e "${GREEN}Vulnerability scan complete${NC}"
    echo ""
}

# SSL/TLS testing
ssl_scan() {
    echo -e "${BLUE}[4/7] SSL/TLS Security Testing${NC}"
    echo "Testing SSL/TLS configurations..."
    
    mkdir -p "$SCAN_DIR/ssl_tests"
    if ! command -v testssl.sh >/dev/null 2>&1; then
        echo -e "${YELLOW}testssl.sh not installed. Skipping SSL/TLS testing.${NC}"
        echo ""
        return
    fi
    
    # Find hosts with HTTPS services
    HTTPS_HOSTS=$(awk '
        /^Nmap scan report for / {host=$NF; gsub(/[()]/,"",host)}
        /^[0-9]+\/tcp/ && $2=="open" && ($1 ~ /^443\/tcp$/ || $1 ~ /^8443\/tcp$/) {print host}
    ' "$SCAN_DIR/02_port_scan.nmap" | sort -u)
    
    if [ -n "$HTTPS_HOSTS" ]; then
        for host in $HTTPS_HOSTS; do
            echo "Testing $host..."
            # Test both standard and alternate HTTPS ports
            testssl.sh --quiet "$host:443" > "$SCAN_DIR/ssl_tests/${host}_443_ssl.txt" 2>&1 || true
            testssl.sh --quiet "$host:8443" > "$SCAN_DIR/ssl_tests/${host}_8443_ssl.txt" 2>&1 || true
        done
        echo -e "${GREEN}SSL/TLS testing complete${NC}"
    else
        echo -e "${YELLOW}No HTTPS services found${NC}"
    fi
    echo ""
}

# Web vulnerability scanning
web_scan() {
    echo -e "${BLUE}[5/7] Web Application Scanning${NC}"
    echo "Scanning web services for vulnerabilities..."
    
    mkdir -p "$SCAN_DIR/web_scans"
    if ! command -v nikto >/dev/null 2>&1; then
        echo -e "${YELLOW}nikto not installed. Skipping web scanning.${NC}"
        echo ""
        return
    fi
    
    # Find web services
    WEB_HOSTS=$(awk '
        /^Nmap scan report for / {host=$NF; gsub(/[()]/,"",host)}
        /^[0-9]+\/tcp/ && $2=="open" && ($1 ~ /^(80|443|8080|8443)\/tcp$/) {print host}
    ' "$SCAN_DIR/02_port_scan.nmap" | sort -u)
    
    if [ -n "$WEB_HOSTS" ]; then
        for host in $WEB_HOSTS; do
            echo "Scanning web services on $host..."
            nikto -h "$host" -output "$SCAN_DIR/web_scans/${host}_nikto.txt" -Format txt > /dev/null 2>&1 || true
        done
        echo -e "${GREEN}Web scanning complete${NC}"
    else
        echo -e "${YELLOW}No web services found${NC}"
    fi
    echo ""
}

# Network security assessment
network_security() {
    echo -e "${BLUE}[6/7] Network Security Assessment${NC}"
    
    # Check for common security issues
    if ! sudo nmap --script broadcast-dhcp-discover,broadcast-dns-service-discovery \
              --script-args newtargets -oA "$SCAN_DIR/06_network_security" > /dev/null; then
        echo -e "${YELLOW}Warning: Network security scan failed.${NC}"
    fi
    
    # Check for SMB vulnerabilities
    if ! sudo nmap --script smb-vuln* -p445 "$NETWORK" -oA "$SCAN_DIR/07_smb_vulns" > /dev/null; then
        echo -e "${YELLOW}Warning: SMB vulnerability scan failed.${NC}"
    fi
    
    echo -e "${GREEN}Network security assessment complete${NC}"
    echo ""
}

# Generate report
generate_report() {
    echo -e "${BLUE}[7/7] Generating Security Report${NC}"
    
    REPORT="$SCAN_DIR/SECURITY_REPORT.txt"
    
    cat > "$REPORT" << 'REPORTEOF'
===========================================
HOME NETWORK SECURITY ASSESSMENT REPORT
===========================================

REPORTEOF
    
    echo "Scan Date: $(date)" >> "$REPORT"
    echo "" >> "$REPORT"
    
    # Devices found
    echo "=== DISCOVERED DEVICES ===" >> "$REPORT"
    grep -E "([0-9]{1,3}\.){3}[0-9]{1,3}" "$SCAN_DIR/01_network_devices.txt" >> "$REPORT" 2>/dev/null || echo "No devices found" >> "$REPORT"
    echo "" >> "$REPORT"
    
    # Critical findings
    echo "=== CRITICAL VULNERABILITIES ===" >> "$REPORT"
    grep -i "VULNERABLE\|CVE-\|CRITICAL" "$SCAN_DIR/04_vulnerabilities.nmap" >> "$REPORT" 2>/dev/null || echo "No critical vulnerabilities detected" >> "$REPORT"
    echo "" >> "$REPORT"
    
    # Open ports summary
    echo "=== OPEN PORTS SUMMARY ===" >> "$REPORT"
    grep -E "open" "$SCAN_DIR/02_port_scan.nmap" | head -20 >> "$REPORT" 2>/dev/null || echo "No data" >> "$REPORT"
    echo "" >> "$REPORT"
    
    # SSL/TLS issues
    echo "=== SSL/TLS SECURITY ISSUES ===" >> "$REPORT"
    grep -E "HIGH\|CRITICAL\|VULNERABLE" "$SCAN_DIR"/ssl_tests/*.txt >> "$REPORT" 2>/dev/null || echo "No SSL/TLS issues found" >> "$REPORT"
    echo "" >> "$REPORT"
    
    # Recommendations
    cat >> "$REPORT" << 'RECEOF'

=== IMMEDIATE ACTIONS RECOMMENDED ===
1. Review all devices with open ports
2. Update firmware on all network devices
3. Disable unused services
4. Enable firewall on all devices
5. Change default credentials
6. Enable WPA3 on WiFi if available
7. Segment network (IoT, guest, main)
8. Review SSL/TLS configurations

=== FILES GENERATED ===
- 01_network_devices.txt: All discovered devices
- 02_port_scan.*: Open ports on all hosts
- 03_service_detection.*: Service versions
- 04_vulnerabilities.*: Vulnerability scan results
- 06_network_security.*: Network-level security checks
- 07_smb_vulns.*: SMB vulnerability assessment
- ssl_tests/: SSL/TLS security analysis
- web_scans/: Web application vulnerabilities

Review .nmap files for detailed technical information.
RECEOF
    
    echo -e "${GREEN}Report generated: $REPORT${NC}"
    echo ""
}

# Main execution
main() {
    discover_network
    port_scan
    vuln_scan
    ssl_scan
    web_scan
    network_security
    generate_report
    
    echo -e "${GREEN}=== SCAN COMPLETE ===${NC}"
    echo -e "Results location: ${BLUE}$SCAN_DIR${NC}"
    echo -e "Main report: ${BLUE}$SCAN_DIR/SECURITY_REPORT.txt${NC}"
    echo ""
    echo -e "${YELLOW}Next steps:${NC}"
    echo "1. Review the SECURITY_REPORT.txt file"
    echo "2. Check individual scan files for details"
    echo "3. Address critical vulnerabilities first"
    echo "4. Re-run this scan after making changes"
}

main
