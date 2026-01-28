# Network Security Suite - Complete Guide

## Table of Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Tools Overview](#tools-overview)
  - [Interactive Menu](#interactive-menu)
  - [Quick Security Check](#quick-security-check)
  - [Comprehensive Scan](#comprehensive-scan)
  - [Network Monitor](#network-monitor)
  - [Single Device Scan](#single-device-scan)
- [Scheduling Automatic Scans](#scheduling-automatic-scans)
- [Understanding Scan Results](#understanding-scan-results)
  - [Output Files](#output-files)
  - [Severity Levels](#severity-levels)
  - [Common Findings](#common-findings)
- [Remediation Guide](#remediation-guide)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [Security & Privacy](#security--privacy)

---

## Requirements

### System
- Linux (Debian/Ubuntu-based distributions)
- Root/sudo privileges (required for network scanning)
- Active network connection

### Dependencies

These are installed automatically by `install_security_tools.sh`:

| Tool | Purpose |
|------|---------|
| [nmap](https://nmap.org/) | Port scanning, service detection, vulnerability scripts |
| [arp-scan](https://github.com/royhills/arp-scan) | Network device discovery via ARP |
| [nikto](https://cirt.net/Nikto2) | Web server vulnerability scanning |
| [masscan](https://github.com/robertdavidgraham/masscan) | High-speed port scanning |
| [testssl.sh](https://testssl.sh/) | SSL/TLS configuration testing |

---

## Installation

### Clone and Install

```bash
git clone https://github.com/IDntKnwWhtImDoin/network-security-suite.git
cd network-security-suite/pro
chmod +x *.sh
./install_security_tools.sh
```

The installer will:
1. Update your package list
2. Install nmap, arp-scan, nikto, and masscan via apt
3. Clone and symlink testssl.sh
4. Verify all tools are available in your PATH

If any tool fails to install, the installer will report which ones are missing.

### Verify Installation

```bash
# Check that all tools are available
command -v nmap && command -v arp-scan && command -v nikto && command -v masscan && command -v testssl.sh
```

---

## Quick Start

The fastest way to check your network security:

```bash
cd network-security-suite/pro

# Run a quick 5-minute scan
sudo ./quick_security_check.sh
```

For a more guided experience, use the interactive menu:

```bash
./security_suite.sh
```

---

## Tools Overview

### Interactive Menu

```bash
./security_suite.sh
```

The main interface that provides access to all tools via a numbered menu:

1. **Quick Security Check** - Fast critical vulnerability scan
2. **Comprehensive Security Scan** - Full deep scan with reporting
3. **Network Monitor** - Detect device changes
4. **View Last Scan Results** - Display the most recent report
5. **Schedule Automatic Scans** - Set up cron-based automation
6. **Check Specific Device** - Deep scan a single IP
7. **Help & Documentation** - Built-in reference
8. **Exit**

No sudo is required to launch the menu itself, but individual scans will prompt for sudo.

---

### Quick Security Check

```bash
sudo ./quick_security_check.sh
```

A fast scan that checks for the most common and critical security issues:

| Check | What It Looks For |
|-------|-------------------|
| Default credentials | HTTP and FTP services using factory login credentials |
| Unencrypted protocols | FTP (21), Telnet (23), HTTP (80), POP3 (110), IMAP (143), MySQL (3306), PostgreSQL (5432), Redis (6379), MongoDB (27017) |
| SMB vulnerabilities | MS17-010 (EternalBlue) and related exploits |
| SSL/TLS services | HTTPS endpoints that may need further testing |
| UPnP exposure | Universal Plug and Play services that may leak network info |

**When to use:** Daily or weekly as a routine check.

---

### Comprehensive Scan

```bash
sudo ./network_security_scanner.sh
```

A thorough 7-stage scan that produces a full security report:

**Stage 1 - Network Discovery**
Uses arp-scan to find all devices on your local network and identify manufacturers via MAC address lookup.

**Stage 2 - Port Scanning**
Runs a full TCP SYN scan across all 65,535 ports on every discovered host, then performs service version detection on open ports.

**Stage 3 - Vulnerability Scanning**
Executes nmap's NSE vulnerability scripts against all hosts to detect known CVEs and security weaknesses.

**Stage 4 - SSL/TLS Testing**
Uses testssl.sh to evaluate the SSL/TLS configuration of any HTTPS services found in Stage 2. Tests cipher suites, protocol versions, certificate validity, and known vulnerabilities (BEAST, POODLE, Heartbleed, etc.).

**Stage 5 - Web Application Scanning**
Runs nikto against any web servers found on ports 80, 443, 8080, and 8443. Checks for misconfigurations, dangerous files, and known web vulnerabilities.

**Stage 6 - Network Security Assessment**
Performs broadcast-level checks including DHCP discovery, DNS service discovery, and SMB vulnerability scanning across the network.

**Stage 7 - Report Generation**
Compiles all findings into a single `SECURITY_REPORT.txt` with sections for discovered devices, critical vulnerabilities, open ports, and SSL/TLS issues.

**When to use:** Monthly, or after any network changes (new router, new devices, firmware updates).

---

### Network Monitor

```bash
sudo ./continuous_monitor.sh
```

Tracks changes to your network over time by comparing the current state against a saved baseline.

**First run:** Creates a baseline of all currently connected devices and saves it to `~/.network_baseline/baseline.txt`.

**Subsequent runs:** Scans the network and compares against the baseline, showing:
- **New devices** - Devices that weren't in the baseline
- **Missing devices** - Devices that were in the baseline but are no longer present

After displaying results, you'll be asked whether to update the baseline with the current scan.

**When to use:** Daily, or whenever you suspect unauthorized devices on your network.

---

### Single Device Scan

Available through the interactive menu (option 6), this performs a deep scan of a single IP address:

1. Full port scan with service version detection (`nmap -sV -sC -p-`)
2. Vulnerability assessment (`nmap --script vuln`)
3. SSL/TLS testing on port 443 if HTTPS is detected

**When to use:** When you want to investigate a specific device in detail.

---

## Scheduling Automatic Scans

You can schedule scans via the interactive menu (option 5), or manually with cron:

### Weekly Scan (Sundays at 2 AM)
```bash
(crontab -l 2>/dev/null; echo "0 2 * * 0 /bin/bash $HOME/network-security-suite/pro/network_security_scanner.sh") | crontab -
```

### Monthly Scan (1st of month at 2 AM)
```bash
(crontab -l 2>/dev/null; echo "0 2 1 * * /bin/bash $HOME/network-security-suite/pro/network_security_scanner.sh") | crontab -
```

### Remove Scheduled Scans
```bash
crontab -l | grep -v "network_security_scanner.sh" | crontab -
```

### Recommended Schedule

| Frequency | Tool |
|-----------|------|
| Daily | Network Monitor |
| Weekly | Quick Security Check |
| Monthly | Comprehensive Scan |
| After network changes | Comprehensive Scan |

---

## Understanding Scan Results

### Output Files

Comprehensive scans save results to `~/network_scans/YYYYMMDD_HHMMSS/`:

| File | Contents |
|------|----------|
| `SECURITY_REPORT.txt` | Summary report with all findings |
| `01_network_devices.txt` | All discovered devices (IP, MAC, manufacturer) |
| `02_port_scan.nmap` | Open ports across all hosts |
| `02_port_scan.gnmap` | Grepable port scan output |
| `02_port_scan.xml` | XML port scan output |
| `03_service_detection.*` | Service names and version numbers |
| `04_vulnerabilities.*` | CVE and vulnerability scan results |
| `06_network_security.*` | DHCP, DNS, and broadcast-level findings |
| `07_smb_vulns.*` | SMB-specific vulnerability results |
| `ssl_tests/` | Per-host SSL/TLS analysis |
| `web_scans/` | Per-host nikto web vulnerability results |

The `.nmap` files contain human-readable output. The `.gnmap` files are useful for scripting/parsing. The `.xml` files can be imported into tools like Zenmap.

### Severity Levels

**CRITICAL - Fix immediately**
- Default credentials on any device
- Known CVEs with active exploits (e.g., EternalBlue)
- Unencrypted admin panels exposed to the network
- Databases (MySQL, PostgreSQL, MongoDB, Redis) exposed to the network

**HIGH - Fix as soon as possible**
- Weak SSL/TLS configurations (SSLv3, weak ciphers)
- Outdated software versions with known vulnerabilities
- Unnecessary open ports
- Telnet enabled on any device

**MEDIUM - Review and plan**
- HTTP instead of HTTPS on internal services
- Verbose service banners revealing version info
- UPnP enabled unnecessarily

### Common Findings

| Port | Service | Assessment | Recommended Action |
|------|---------|------------|-------------------|
| 22 | SSH | OK if intentional | Use key-based auth, disable password login |
| 23 | Telnet | Always a risk | Disable and replace with SSH |
| 80 | HTTP | OK for local services | Upgrade to HTTPS where possible |
| 443 | HTTPS | Good | Verify certificate and cipher configuration |
| 445 | SMB | Potential risk | Ensure fully patched, disable if unused |
| 1900 | UPnP | Potential risk | Disable on router if not needed |
| 3306 | MySQL | Should not be network-exposed | Bind to localhost only |
| 5432 | PostgreSQL | Should not be network-exposed | Bind to localhost only |
| 6379 | Redis | Should not be network-exposed | Bind to localhost, enable AUTH |
| 8080 | HTTP-Alt | Review | Often an admin panel; secure or disable |
| 8443 | HTTPS-Alt | Review | Often an admin panel; verify access controls |
| 27017 | MongoDB | Should not be network-exposed | Bind to localhost, enable authentication |

---

## Remediation Guide

### 1. Change Default Credentials
Every network device (routers, cameras, NAS, printers) ships with factory credentials. Check each device's admin panel and set a strong, unique password.

### 2. Disable Telnet
Telnet transmits everything in plaintext, including passwords. If any device has port 23 open:
- Access the device's admin panel
- Look for remote management settings
- Disable Telnet and enable SSH instead

### 3. Update Firmware
Outdated firmware is the most common source of known CVEs on home networks:
- Check each device manufacturer's website for updates
- Enable automatic updates where available
- Prioritize devices with detected vulnerabilities

### 4. Secure SMB
If port 445 (SMB) is open:
- Ensure all systems are patched against MS17-010 and related vulnerabilities
- Disable SMBv1 entirely
- If SMB isn't needed, disable the service

### 5. Harden SSL/TLS
If testssl.sh reports issues:
- Disable SSLv3 and TLS 1.0/1.1
- Remove weak cipher suites (RC4, DES, 3DES)
- Ensure certificates are valid and not expired
- Enable HSTS where applicable

### 6. Disable UPnP
UPnP can allow devices to open ports on your router without your knowledge:
- Log into your router's admin panel
- Find the UPnP setting (usually under NAT or Advanced)
- Disable it unless specific devices require it

### 7. Segment Your Network
Separate devices into different network segments:
- **Main network** - Computers, phones, tablets
- **Guest network** - Visitors
- **IoT network** - Smart home devices, cameras, appliances

Most modern routers support guest networks. For full segmentation, consider VLANs.

### 8. Secure WiFi
- Use WPA3 if supported, otherwise WPA2-AES (never WPA or WEP)
- Use a strong passphrase (12+ characters)
- Disable WPS (WiFi Protected Setup)
- Hide SSID only if you understand it provides no real security benefit

---

## Troubleshooting

### "Permission denied"
All scanning tools require root privileges. Run with sudo:
```bash
sudo ./quick_security_check.sh
```

### "Command not found: nmap" (or any tool)
Run the installer to install all dependencies:
```bash
./install_security_tools.sh
```

### Scan takes too long
The comprehensive scan examines all 65,535 TCP ports on every host. On large networks this can be slow. Options:
- Use `quick_security_check.sh` for faster results
- Scan a single device via the menu (option 6) instead of the whole network

### "Unable to determine default gateway"
This means the scanner couldn't detect your network configuration. Check that:
- You have an active network connection
- `ip route` shows a default route
- You're not on a VPN that hides the local network

### No devices found
If arp-scan returns zero devices:
- Verify you're connected to the network you want to scan
- Some networks block ARP requests between clients (AP isolation)
- Try running `sudo arp-scan --localnet` manually to debug

### testssl.sh or nikto not found
These tools are optional. The scanner will skip SSL/TLS and web scanning if they're not installed, and continue with the remaining checks. Re-run `./install_security_tools.sh` to install them.

---

## FAQ

**Q: Is this legal to use?**
A: Only scan networks you own or have explicit written permission to scan. Unauthorized network scanning may be illegal in your jurisdiction.

**Q: Will this disrupt my network?**
A: The scans generate network traffic that could briefly affect performance on very low-powered devices. The quick scan has minimal impact. The comprehensive scan is more intensive but should not cause outages on modern hardware.

**Q: Does this tool send data anywhere?**
A: No. Everything runs locally. There are no cloud services, no telemetry, no external API calls. All scan results stay on your machine.

**Q: What operating systems are supported?**
A: Linux only. The tool relies on apt for dependency installation and Linux-specific networking commands.

**Q: Can I scan devices on a different subnet?**
A: The automatic network detection assumes a /24 subnet based on your default gateway. To scan a different range, you can run the underlying tools directly, e.g., `sudo nmap -sV 10.0.0.0/24`.

**Q: How do I read the .nmap files?**
A: They are plain text. Open them with any text editor, `cat`, or `less`:
```bash
less ~/network_scans/20260128_120000/02_port_scan.nmap
```

**Q: How often should I scan?**
A: Run the network monitor daily, a quick scan weekly, and a comprehensive scan monthly or after any network changes.

**Q: What if I get false positives?**
A: Vulnerability scanners can report false positives. Always verify findings manually before making changes. Check the specific CVE or vulnerability description in the detailed `.nmap` files.

---

## Security & Privacy

- **100% local** - All scanning happens on your network
- **No cloud dependencies** - Nothing leaves your machine
- **No telemetry** - No usage tracking of any kind
- **No account required** - Just install and run
- **Open source** - Audit every line of code yourself
- **Scan results are gitignored** - Results are never committed to the repository
