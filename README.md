# Markdown Merger to PDF

A flexible and professional command-line tool to convert markdown documentation into beautifully formatted PDFs. Perfect for combining multiple markdown files into comprehensive documentation packages.

## Features

- 🎯 **Flexible Generation** - Generate individual PDFs, combined guides, or everything at once
- 📚 **Multiple Output Modes** - User guides, developer docs, complete documentation, or individual files
- 🎨 **Professional Styling** - Table of contents, syntax highlighting, numbered sections, and clean typography
- ✅ **Smart Dependency Detection** - Automatically detects and suggests installation of required tools
- 🔄 **Multi-file Merging** - Seamlessly combine multiple markdown files with section breaks
- 🎯 **Cross-platform** - Works on macOS and Linux
- 📊 **Progress Reporting** - Color-coded output with file size reporting

## Quick Start

```bash
# Make the script executable
chmod +x generate-docs-pdf.sh

# Generate a user guide
./generate-docs-pdf.sh --user

# Generate developer documentation (combines multiple files)
./generate-docs-pdf.sh --dev

# Generate everything into one PDF
./generate-docs-pdf.sh --all

# Generate individual PDFs for each markdown file
./generate-docs-pdf.sh --separate

# Show help
./generate-docs-pdf.sh --help
```

## Installation

### Prerequisites

The script requires **pandoc** for markdown to PDF conversion:

**macOS (Homebrew):**
```bash
brew install pandoc
brew install weasyprint  # For PDF generation
```

**Linux (Debian/Ubuntu):**
```bash
sudo apt-get install pandoc texlive-latex-base texlive-fonts-recommended
```

**Linux (Fedora):**
```bash
sudo dnf install pandoc texlive-scheme-basic
```

The script will detect missing dependencies and provide installation instructions if needed.

## Usage

### Command-Line Flags

| Flag | Description |
|------|-------------|
| `--user` | Generate USER_GUIDE.pdf from docs/USER_GUIDE.md |
| `--dev` | Generate DEVELOPER_GUIDE.pdf (combines API + setup docs) |
| `--all` | Generate COMPLETE_DOCUMENTATION.pdf from all docs |
| `--separate` | Generate individual PDFs for each markdown file |
| `--help` / `-h` | Show detailed usage information |

### Examples

**Generate multiple outputs at once:**
```bash
./generate-docs-pdf.sh --user --dev
```

**Generate everything:**
```bash
./generate-docs-pdf.sh --all --separate
```

### Output Locations

By default, PDFs are generated in the following locations:

- `docs/USER_GUIDE.pdf` - End-user documentation
- `docs/DEVELOPER_GUIDE.pdf` - Developer documentation (combined)
- `docs/COMPLETE_DOCUMENTATION.pdf` - All documentation combined
- Individual PDFs in their respective directories (with `--separate`)

## Configuration

The script looks for markdown files in these locations:

```
docs/
├── USER_GUIDE.md          # End-user guide
└── dev/
    ├── API_V1.md          # API reference
    └── CORS_SETUP.md      # Setup documentation
CLAUDE.md                  # Project instructions
```

You can customize these paths by editing the script variables:

```bash
USER_DOCS="docs/USER_GUIDE.md"
DEV_DOCS=("docs/dev/API_V1.md" "docs/dev/CORS_SETUP.md")
ALL_DOCS=("CLAUDE.md" "${USER_DOCS}" "${DEV_DOCS[@]}")
```

## PDF Styling

Generated PDFs include:

- ✅ **Table of Contents** (3 levels deep)
- ✅ **Numbered Sections**
- ✅ **Syntax Highlighting** (Tango theme for code blocks)
- ✅ **Professional Typography** (11pt font, 1.2 line spacing)
- ✅ **Proper Margins** (1 inch on all sides)
- ✅ **Metadata** (Title, generation date)
- ✅ **Section Breaks** (For multi-file PDFs)

## Features in Detail

### Smart Dependency Checking

The script automatically checks for required tools and provides platform-specific installation instructions if they're missing:

```bash
✗ pandoc is not installed!

Installation Instructions:

  macOS (Homebrew):
    brew install pandoc
    brew install basictex  # For PDF generation

  Linux (Debian/Ubuntu):
    sudo apt-get install pandoc texlive-latex-base
```

### Professional Output

```bash
ℹ Starting PDF generation...

ℹ Generating Developer Guide PDF (combined)...
ℹ Generating: DEVELOPER_GUIDE.pdf

✓ Created: docs/DEVELOPER_GUIDE.pdf (200K)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✓ All operations completed successfully! (1/1)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Error Handling

The script includes comprehensive error handling:

- ✅ Validates all source files exist before generation
- ✅ Reports missing files with specific paths
- ✅ Tracks success/failure for each operation
- ✅ Provides summary statistics

## Troubleshooting

### "pandoc not found"
Install pandoc using the instructions for your platform above.

### "pdflatex not found"
The script will fall back to WeasyPrint or other engines. For best results:
```bash
# macOS
brew install basictex

# Linux
sudo apt-get install texlive-latex-base
```

### PDF generation fails
Check that:
1. Source markdown files exist at expected paths
2. You have write permissions to output directories
3. Pandoc is properly installed: `pandoc --version`

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

MIT License - Feel free to use and modify as needed.

## Technical Details

- **Language:** Bash shell script
- **Dependencies:** pandoc, pdflatex/weasyprint (optional for better formatting)
- **Tested on:** macOS (Sequoia), Linux (Ubuntu, Fedora)
- **Script Size:** ~12KB, 400+ lines
- **Output Format:** PDF via pandoc

## Use Cases

Perfect for:

- 📚 Creating user documentation from markdown files
- 👨‍💻 Generating developer guides and API references
- 📦 Packaging documentation for distribution
- 🎓 Creating course materials and tutorials
- 📋 Generating technical reports
- 🏢 Internal documentation and knowledge bases

## Acknowledgments

Built using:
- [Pandoc](https://pandoc.org/) - Universal document converter
- [WeasyPrint](https://weasyprint.org/) - PDF generation engine
- [LaTeX](https://www.latex-project.org/) - Document preparation system

---

**Made with ❤️ for better documentation**
