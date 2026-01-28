#!/bin/bash

# Quick Security Gap Finder
# Fast scan for immediate security concerns

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}=== Quick Security Gap Finder ===${NC}\n"

# Check for devices with default credentials
echo -e "${YELLOW}[1] Checking for default credentials...${NC}"
NETWORK=$(ip route | grep default | awk '{print $3}' | cut -d'.' -f1-3).0/24
sudo nmap --script http-default-accounts,ftp-default-accounts -p21,22,80,443,8080 "$NETWORK" 2>/dev/null | grep -E "VULNERABLE|default"

# Check for unencrypted protocols
echo -e "\n${YELLOW}[2] Checking for unencrypted protocols...${NC}"
sudo nmap -p21,23,80,110,143,3306,5432,6379,27017 "$NETWORK" --open 2>/dev/null | grep -E "open"

# Check for SMB vulnerabilities
echo -e "\n${YELLOW}[3] Checking for SMB vulnerabilities...${NC}"
sudo nmap --script smb-vuln-ms17-010 -p445 "$NETWORK" 2>/dev/null | grep -A5 "VULNERABLE"

# Check for weak SSL/TLS
echo -e "\n${YELLOW}[4] Finding SSL/TLS services...${NC}"
sudo nmap -p443,8443 "$NETWORK" --open 2>/dev/null | grep -B4 "open"

# Check for UPnP exposure
echo -e "\n${YELLOW}[5] Checking for UPnP exposure...${NC}"
sudo nmap --script upnp-info -p1900 "$NETWORK" 2>/dev/null | grep -E "upnp|UPnP"

echo -e "\n${GREEN}Quick scan complete!${NC}"
