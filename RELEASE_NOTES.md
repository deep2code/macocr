# Release Notes

## What's Changed

### New Features
- High-accuracy OCR using Apple Vision Framework
- Support for Simplified Chinese and English text recognition
- JSON output format for programmatic processing
- Text position information (normalized and pixel coordinates)
- Confidence scores for each recognized text region
- MCP (Model Context Protocol) server integration
- Command-line interface with flexible output formats

### Improvements
- Optimized for macOS Sonoma 14.0+
- Support for both ARM64 and x86_64 architectures
- Automated CI/CD pipeline with GitHub Actions
- Comprehensive documentation and examples

### Bug Fixes
- Initial release

## Installation

### From Source
```bash
git clone https://github.com/deep2code/my-ocr.git
cd my-ocr
swift build -c release
```

### From Release Package
Download the appropriate package for your architecture:
- `my-ocr-{version}-macos-arm64.tar.gz` for Apple Silicon
- `my-ocr-{version}-macos-x86_64.tar.gz` for Intel Macs

Extract and run:
```bash
tar -xzf my-ocr-{version}-macos-arm64.tar.gz
sudo ./my-ocr-{version}-macos-arm64/install.sh
```

## Usage

```bash
# Basic usage
my-ocr image.png

# JSON output (recommended for developers)
my-ocr --format json image.png

# Help
my-ocr --help
```

## Full Changelog

For detailed changes, see: [GitHub Commits](https://github.com/deep2code/my-ocr/commits/v{version})
