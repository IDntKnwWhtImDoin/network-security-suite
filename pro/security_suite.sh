#!/bin/bash

# Home Network Security Suite
# Master control script for all security tools

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCANNER_SCRIPT="$SCRIPT_DIR/network_security_scanner.sh"

show_banner() {
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════╗"
    echo "║   HOME NETWORK SECURITY SUITE                  ║"
    echo "║   Automated Vulnerability Detection            ║"
    echo "╚════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

show_menu() {
    echo -e "${BLUE}Available Tools:${NC}"
    echo ""
    echo -e "${GREEN}1)${NC} Quick Security Check (5 minutes)"
    echo "   - Fast scan for critical vulnerabilities"
    echo "   - Default credentials, unencrypted protocols"
    echo "   - SMB vulnerabilities, UPnP exposure"
    echo ""
    echo -e "${GREEN}2)${NC} Comprehensive Security Scan (30-60 minutes)"
    echo "   - Full network discovery and port scanning"
    echo "   - Vulnerability assessment with CVE detection"
    echo "   - SSL/TLS security testing"
    echo "   - Web application scanning"
    echo "   - Detailed security report generation"
    echo ""
    echo -e "${GREEN}3)${NC} Network Monitor"
    echo "   - Detect new/removed devices"
    echo "   - Track network changes over time"
    echo "   - Baseline comparison"
    echo ""
    echo -e "${GREEN}4)${NC} View Last Scan Results"
    echo "   - Open most recent comprehensive scan report"
    echo ""
    echo -e "${GREEN}5)${NC} Schedule Automatic Scans"
    echo "   - Set up weekly/monthly automated scanning"
    echo ""
    echo -e "${GREEN}6)${NC} Check Specific Device"
    echo "   - Deep scan of a single IP address"
    echo ""
    echo -e "${YELLOW}7)${NC} Help & Documentation"
    echo ""
    echo -e "${RED}8)${NC} Exit"
    echo ""
}

quick_scan() {
    echo -e "${BLUE}Starting Quick Security Check...${NC}"
    echo ""
    if [ -f "$SCRIPT_DIR/quick_security_check.sh" ]; then
        sudo "$SCRIPT_DIR/quick_security_check.sh"
    else
        echo -e "${RED}Error: quick_security_check.sh not found${NC}"
    fi
    echo ""
    read -p "Press Enter to continue..."
}

comprehensive_scan() {
    echo -e "${BLUE}Starting Comprehensive Security Scan...${NC}"
    echo -e "${YELLOW}This will take 30-60 minutes. Continue? (y/n)${NC}"
    read -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        if [ -f "$SCANNER_SCRIPT" ]; then
            sudo "$SCANNER_SCRIPT"
        else
            echo -e "${RED}Error: network_security_scanner.sh not found${NC}"
        fi
    fi
    echo ""
    read -p "Press Enter to continue..."
}

network_monitor() {
    echo -e "${BLUE}Starting Network Monitor...${NC}"
    echo ""
    if [ -f "$SCRIPT_DIR/continuous_monitor.sh" ]; then
        sudo "$SCRIPT_DIR/continuous_monitor.sh"
    else
        echo -e "${RED}Error: continuous_monitor.sh not found${NC}"
    fi
    echo ""
    read -p "Press Enter to continue..."
}

view_results() {
    LATEST_SCAN=$(ls -td ~/network_scans/*/ 2>/dev/null | head -1)
    if [ -n "$LATEST_SCAN" ]; then
        echo -e "${BLUE}Opening latest scan report...${NC}"
        echo "Location: $LATEST_SCAN"
        echo ""
        if [ -f "${LATEST_SCAN}SECURITY_REPORT.txt" ]; then
            cat "${LATEST_SCAN}SECURITY_REPORT.txt"
        else
            echo -e "${YELLOW}Report not found in latest scan directory${NC}"
        fi
    else
        echo -e "${YELLOW}No scan results found. Run a comprehensive scan first.${NC}"
    fi
    echo ""
    read -p "Press Enter to continue..."
}

schedule_scans() {
    echo -e "${BLUE}Schedule Automatic Scans${NC}"
    echo ""
    echo "Choose scan frequency:"
    echo "1) Weekly (Sundays at 2 AM)"
    echo "2) Monthly (1st of month at 2 AM)"
    echo "3) Remove scheduled scans"
    echo "4) Back to main menu"
    echo ""
    read -p "Select option: " schedule_choice
    
    case $schedule_choice in
        1)
            (crontab -l 2>/dev/null; echo "0 2 * * 0 /bin/bash $SCANNER_SCRIPT") | crontab -
            echo -e "${GREEN}Weekly scan scheduled for Sundays at 2 AM${NC}"
            ;;
        2)
            (crontab -l 2>/dev/null; echo "0 2 1 * * /bin/bash $SCANNER_SCRIPT") | crontab -
            echo -e "${GREEN}Monthly scan scheduled for 1st of month at 2 AM${NC}"
            ;;
        3)
            crontab -l | grep -v "network_security_scanner.sh" | crontab -
            echo -e "${GREEN}Scheduled scans removed${NC}"
            ;;
        4)
            return
            ;;
        *)
            echo -e "${RED}Invalid option${NC}"
            ;;
    esac
    echo ""
    read -p "Press Enter to continue..."
}

scan_device() {
    echo -e "${BLUE}Scan Specific Device${NC}"
    echo ""
    read -p "Enter IP address to scan: " target_ip
    
    if ! validate_ip "$target_ip"; then
        echo -e "${RED}Invalid IP address format${NC}"
        read -p "Press Enter to continue..."
        return
    fi
    
    echo ""
    echo -e "${BLUE}Scanning $target_ip...${NC}"
    echo ""
    
    # Port scan
    echo -e "${YELLOW}[1/3] Port Scanning...${NC}"
    sudo nmap -sV -sC -p- "$target_ip"
    
    # Vulnerability scan
    echo ""
    echo -e "${YELLOW}[2/3] Vulnerability Assessment...${NC}"
    sudo nmap --script vuln "$target_ip"
    
    # SSL/TLS if HTTPS detected
    echo ""
    echo -e "${YELLOW}[3/3] Checking for SSL/TLS...${NC}"
    if sudo nmap -p443,8443 "$target_ip" | grep -q "open"; then
        testssl.sh "$target_ip:443" 2>/dev/null || true
    else
        echo "No HTTPS services detected"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

show_help() {
    cat << 'HELPEOF'
╔════════════════════════════════════════════════╗
║          SECURITY SUITE DOCUMENTATION          ║
╚════════════════════════════════════════════════╝

QUICK SECURITY CHECK
--------------------
Fast 5-minute scan that checks for:
- Default credentials (common attack vector)
- Unencrypted protocols (FTP, Telnet, HTTP)
- Critical SMB vulnerabilities (EternalBlue, etc.)
- UPnP exposure (can leak internal network info)
- SSL/TLS services for further testing

Best for: Daily/weekly checks

COMPREHENSIVE SCAN
------------------
Deep 30-60 minute analysis that provides:
- Complete network device discovery
- All open ports on every device
- Service version detection
- Known vulnerability (CVE) detection
- SSL/TLS security assessment
- Web application vulnerability scanning
- Detailed security report with prioritized findings

Best for: Monthly audits, after network changes

NETWORK MONITOR
---------------
Tracks changes to your network:
- Creates baseline of normal network state
- Detects new devices joining network
- Alerts when devices disappear
- Helps identify unauthorized access

Best for: Daily monitoring, intrusion detection

INTERPRETING RESULTS
--------------------
🔴 CRITICAL: Fix immediately
   - Default credentials
   - Unpatched critical vulnerabilities (CVEs)
   - Unencrypted admin panels

🟡 HIGH: Fix this week
   - Weak SSL/TLS configurations
   - Outdated software versions
   - Unnecessary open ports

🟢 MEDIUM: Review and plan fixes
   - HTTP instead of HTTPS
   - Verbose service banners
   - Network topology issues

COMMON FINDINGS
---------------
Port 22 (SSH): ✅ OK if you use it, ⚠️ ensure no default passwords
Port 23 (Telnet): 🔴 Always bad - unencrypted
Port 445 (SMB): ⚠️ Ensure patched against known exploits
Port 3306 (MySQL): 🔴 Should not be exposed to network
Default credentials: 🔴 Change immediately

RECOMMENDED SCHEDULE
--------------------
Daily: Network Monitor
Weekly: Quick Security Check
Monthly: Comprehensive Scan
After any network change: Comprehensive Scan

SECURITY BEST PRACTICES
------------------------
1. Change ALL default passwords
2. Update firmware regularly
3. Disable unused services
4. Segment network (main/guest/IoT)
5. Enable WPA3 on WiFi
6. Use strong unique passwords
7. Enable 2FA where available
8. Keep software updated

HELPEOF
    echo ""
    read -p "Press Enter to continue..."
}

# Main loop
main() {
    while true; do
        clear
        show_banner
        show_menu
        read -p "Select option (1-8): " choice
        echo ""
        
        case $choice in
            1) quick_scan ;;
            2) comprehensive_scan ;;
            3) network_monitor ;;
            4) view_results ;;
            5) schedule_scans ;;
            6) scan_device ;;
            7) show_help ;;
            8) 
                echo -e "${GREEN}Exiting Security Suite. Stay safe!${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option. Please select 1-8.${NC}"
                sleep 2
                ;;
        esac
    done
}

# Validate IPv4 dotted-quad with 0-255 octets.
validate_ip() {
    local ip=$1
    local o1 o2 o3 o4
    if [[ ! $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
        return 1
    fi
    IFS='.' read -r o1 o2 o3 o4 <<< "$ip"
    for octet in "$o1" "$o2" "$o3" "$o4"; do
        if ((octet < 0 || octet > 255)); then
            return 1
        fi
    done
    return 0
}

# Check if scripts exist
check_scripts() {
    missing=0
    for script in quick_security_check.sh network_security_scanner.sh continuous_monitor.sh; do
        if [ ! -f "$SCRIPT_DIR/$script" ]; then
            echo -e "${RED}Missing: $script${NC}"
            missing=1
        fi
    done
    
    if [ $missing -eq 1 ]; then
        echo -e "${YELLOW}Some scripts are missing. Please ensure all scripts are in ${SCRIPT_DIR}.${NC}"
        exit 1
    fi
}

check_scripts
main
