# Network Security Suite

**For security professionals, IT admins, and technical users**

## Installation
```bash
./install_security_tools.sh
```

## Quick Start

### 1. Quick Security Check (5 minutes)
```bash
sudo ./quick_security_check.sh
```

### 2. Comprehensive Scan (30-60 minutes)
```bash
sudo ./network_security_scanner.sh
```

### 3. Network Monitoring
```bash
sudo ./continuous_monitor.sh
```

### 4. Interactive Menu
```bash
./security_suite.sh
```

## Scan Output Locations

All scans are saved to `~/network_scans/[timestamp]/`

Files generated:
- `SECURITY_REPORT.txt` - Main report with findings
- `01_network_devices.txt` - All discovered devices
- `02_port_scan.*` - Open ports on all hosts
- `03_service_detection.*` - Service versions
- `04_vulnerabilities.*` - Vulnerability scan results
- `ssl_tests/` - SSL/TLS analysis
- `web_scans/` - Web application vulnerabilities

## Interpreting Results

### Critical (🔴) - Fix Immediately
- Default credentials exposed
- Known CVEs with active exploits
- Unencrypted admin panels

### High (🟡) - Fix This Week
- Outdated firmware
- Weak SSL/TLS configurations
- Unnecessary open ports

### Medium (🟢) - Review and Plan
- HTTP instead of HTTPS
- Verbose service banners
- Network topology issues

## Common Findings

| Port | Service | Status | Action |
|------|---------|--------|--------|
| 22 | SSH | ✅ OK if used | Ensure strong passwords |
| 23 | Telnet | 🔴 Bad | Replace with SSH |
| 445 | SMB | ⚠️ Warning | Patch vulnerabilities |
| 3306 | MySQL | 🔴 Critical | Should not be exposed |
| 8443 | HTTPS-Alt | ⚠️ Warning | Likely admin panel |

## Scheduling Automatic Scans

### Weekly Scan (Sundays at 2 AM)
```bash
(crontab -l 2>/dev/null; echo "0 2 * * 0 /bin/bash $HOME/network-security-suite/pro/network_security_scanner.sh") | crontab -
```

### Monthly Scan (1st of month)
```bash
(crontab -l 2>/dev/null; echo "0 2 1 * * /bin/bash $HOME/network-security-suite/pro/network_security_scanner.sh") | crontab -
```

## Advanced Usage

### Scan Specific Device
```bash
sudo nmap -sV -sC -p- --script vuln [IP_ADDRESS]
```

### Test SSL/TLS
```bash
testssl.sh [HOSTNAME]:443
```

### Find Devices by Manufacturer
```bash
sudo arp-scan --localnet | grep -i "tp-link\|netgear\|ring"
```

## Security Best Practices

1. **Change all default passwords**
2. **Update firmware regularly**
3. **Disable unused services**
4. **Segment your network** (main/guest/IoT)
5. **Enable WPA3 on WiFi** (or WPA2-AES minimum)
6. **Use strong unique passwords**
7. **Enable 2FA where available**

## Troubleshooting

### "Permission denied"
Run with sudo:
```bash
sudo ./network_security_scanner.sh
```

### "Command not found"
Install dependencies:
```bash
./install_security_tools.sh
```

### Scan takes too long
Use quick scan instead:
```bash
sudo ./quick_security_check.sh
```

## Support

Report issues: [GitHub Issues](https://github.com/IDntKnwWhtImDoin/network-security-suite/issues)
