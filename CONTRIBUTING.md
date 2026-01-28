# Contributing to Network Security Suite

First off, thanks for taking the time to contribute! 🎉

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check existing issues. When creating a bug report, include:

- **Clear title and description**
- **Steps to reproduce**
- **Expected vs actual behavior**
- **Your environment** (OS, version, network setup)
- **Scan output/logs** (sanitize sensitive info)

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. Include:

- **Clear use case** - What problem does this solve?
- **Proposed solution** - How should it work?
- **Alternatives considered** - What else did you think about?

### Pull Requests

1. Fork the repo
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Code Style

- Use shellcheck for bash scripts
- Comment complex logic
- Follow existing code style
- Add error handling
- Test on multiple platforms if possible

### Adding Device Fingerprints

Help us identify more devices! Add to the device database:
```bash
{
  "mac_prefix": "AA:BB:CC",
  "manufacturer": "Company Name",
  "device_type": "router|camera|iot|etc",
  "common_names": ["Product Name", "Model Number"]
}
```

### Documentation

Documentation improvements are always welcome:

- Fix typos
- Clarify confusing sections
- Add examples
- Translate to other languages

## Community

- Be respectful and welcoming
- Help others in issues/discussions
- Share your scan results (sanitized!)
- Report false positives

## Questions?

Open a discussion or issue. We're happy to help!
