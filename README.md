# Network Security Suite

<div align="center">

![Security Suite Banner](https://img.shields.io/badge/Security-Network%20Scanner-blue?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)
![Linux](https://img.shields.io/badge/Platform-Linux-orange?style=for-the-badge)

**Comprehensive home network security scanning and vulnerability assessment**

[Features](#-what-it-does) • [Installation](#-quick-start) • [Full Guide](docs/GUIDE.md)

</div>

---

## 🎯 Overview

A comprehensive suite of network security tools designed to help you discover, analyze, and secure your home network. Built for security professionals, IT admins, and technical users.

- Complete vulnerability scanning with CVE detection
- Service version detection and analysis
- SSL/TLS security assessment
- Detailed technical reports
- Command-line interface
- Full nmap/nikto/testssl integration

---

## 🚀 Quick Start

### Install
```bash
git clone https://github.com/IDntKnwWhtImDoin/network-security-suite.git
cd network-security-suite/pro
chmod +x *.sh
./install_security_tools.sh
```

### Run Your First Scan
```bash
# Quick 5-minute security check
sudo ./quick_security_check.sh

# Comprehensive 30-60 minute scan
sudo ./network_security_scanner.sh

# Interactive menu
./security_suite.sh
```

---

## 📊 What It Does

### Network Discovery
- Finds all devices on your network
- Identifies manufacturers via MAC lookup
- Maps network topology

### Vulnerability Assessment
- Scans for known CVEs
- Checks for default credentials
- Detects unencrypted protocols
- Identifies SMB vulnerabilities
- Tests SSL/TLS configurations

### Security Monitoring
- Tracks new devices joining network
- Alerts on configuration changes
- Historical comparison
- Baseline establishment

### Reporting
- Detailed technical reports
- Prioritized vulnerability lists
- Remediation recommendations
- Export capabilities

---

## 🔍 Example Output
```
=== Quick Security Check ===

[1] Checking for default credentials... ✓
[2] Checking for unencrypted protocols... ✓
[3] Checking for SMB vulnerabilities... ✓
[4] Finding SSL/TLS services... 
    → Found HTTPS on 192.168.1.100 (Smart TV)
[5] Checking for UPnP exposure... ✓

Quick scan complete!
```

---

## 🛠️ Tools Included

### Core Scanners
- **quick_security_check.sh** - Fast 5-minute critical vulnerability scan
- **network_security_scanner.sh** - Comprehensive 30-60 minute deep scan
- **continuous_monitor.sh** - Network change detection and alerting
- **security_suite.sh** - Interactive menu-driven interface

### Under the Hood
- **nmap** - Port scanning and service detection
- **arp-scan** - Network device discovery
- **nikto** - Web vulnerability scanning
- **testssl.sh** - SSL/TLS security testing
- **masscan** - High-speed port scanning

---

## 🎯 Use Cases

### For Security Professionals
- Audit your home lab setup
- Test network segmentation
- Verify firewall rules
- Demonstrate security concepts to family

### For IT Admins
- Secure home office networks
- Audit remote worker setups
- Document network inventory
- Compliance checking

---

## 🔒 Privacy & Security

- **100% Local** - All scanning happens on your network
- **No Cloud** - No data leaves your machine
- **No Telemetry** - We don't track usage
- **Open Source** - Audit the code yourself
- **No Account Required** - Just download and run

---

## 🤝 Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

### Areas We Need Help
- Device fingerprint database
- Remediation guides for specific devices
- Translation to other languages
- Documentation improvements

---

## 📜 License

MIT License - see [LICENSE](LICENSE) for details

---

## 🙏 Acknowledgments

Built with these excellent open-source tools:
- [nmap](https://nmap.org/) - Network exploration and security auditing
- [nikto](https://cirt.net/Nikto2) - Web server scanner
- [testssl.sh](https://testssl.sh/) - SSL/TLS testing
- [arp-scan](https://github.com/royhills/arp-scan) - ARP scanning

---

## ⚠️ Legal Disclaimer

**Use this tool only on networks you own or have explicit permission to scan.**

Unauthorized network scanning may be illegal in your jurisdiction. The authors are not responsible for misuse of this tool.

---

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/IDntKnwWhtImDoin/network-security-suite/issues)
- **Discussions**: [GitHub Discussions](https://github.com/IDntKnwWhtImDoin/network-security-suite/discussions)

---

<div align="center">

**Made with ❤️ by security professionals who care about home network security**

⭐ Star this repo if you find it useful!

</div>
