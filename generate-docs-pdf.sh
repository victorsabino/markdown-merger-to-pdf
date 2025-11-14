#!/bin/bash

################################################################################
# Documentation PDF Generator
################################################################################
# Converts markdown documentation files to professionally formatted PDFs
# Supports multiple output modes via command-line flags
#
# DEPENDENCIES:
# This script requires 'pandoc' for PDF generation.
#
# Install on macOS:
#   brew install pandoc
#   brew install basictex  # For PDF generation (optional but recommended)
#
# Install on Linux (Ubuntu/Debian):
#   sudo apt-get install pandoc texlive-latex-base texlive-fonts-recommended
#
################################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Base directory
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCS_DIR="$BASE_DIR/docs"
DEV_DOCS_DIR="$DOCS_DIR/dev"

################################################################################
# Helper Functions
################################################################################

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

show_usage() {
    cat << EOF
${BLUE}Documentation PDF Generator${NC}

${GREEN}Usage:${NC}
  ./generate-docs-pdf.sh [OPTIONS]

${GREEN}Options:${NC}
  --user          Generate USER_GUIDE.pdf from docs/USER_GUIDE.md
  --dev           Generate DEVELOPER_GUIDE.pdf (API_V1 + CORS_SETUP combined)
  --all           Generate COMPLETE_DOCUMENTATION.pdf from all docs
  --separate      Generate individual PDFs for each markdown file
  --help, -h      Show this help message

${GREEN}Examples:${NC}
  ./generate-docs-pdf.sh --user          # Just user guide
  ./generate-docs-pdf.sh --dev           # Just developer docs
  ./generate-docs-pdf.sh --all           # Everything combined
  ./generate-docs-pdf.sh --user --dev    # Both user and dev guides
  ./generate-docs-pdf.sh --separate      # Individual PDFs for each .md

${GREEN}Output Locations:${NC}
  docs/USER_GUIDE.pdf
  docs/DEVELOPER_GUIDE.pdf
  docs/COMPLETE_DOCUMENTATION.pdf
  docs/dev/API_V1.pdf (with --separate)
  docs/dev/CORS_SETUP.pdf (with --separate)
  CLAUDE.pdf (with --separate)

EOF
}

check_pandoc() {
    if ! command -v pandoc &> /dev/null; then
        print_error "pandoc is not installed!"
        echo ""
        echo "Pandoc is the best tool for converting Markdown to PDF."
        echo ""
        echo "${GREEN}Installation Instructions:${NC}"
        echo ""
        echo "  ${YELLOW}macOS (Homebrew):${NC}"
        echo "    brew install pandoc"
        echo "    brew install basictex  # For PDF generation"
        echo ""
        echo "  ${YELLOW}macOS (Direct Download):${NC}"
        echo "    Download from: https://pandoc.org/installing.html"
        echo ""
        echo "  ${YELLOW}Linux (Debian/Ubuntu):${NC}"
        echo "    sudo apt-get install pandoc texlive-latex-base texlive-fonts-recommended"
        echo ""
        echo "  ${YELLOW}Linux (Fedora):${NC}"
        echo "    sudo dnf install pandoc texlive-scheme-basic"
        echo ""
        echo "${BLUE}After installing pandoc, run this script again.${NC}"
        echo ""
        exit 1
    fi
}

check_latex() {
    if ! command -v pdflatex &> /dev/null; then
        print_warning "pdflatex not found. PDFs will have basic formatting."
        print_info "For better formatting, install LaTeX:"
        echo "  macOS: brew install basictex"
        echo "  Linux: sudo apt-get install texlive-latex-base"
        echo ""
        return 1
    fi
    return 0
}

################################################################################
# PDF Generation Functions
################################################################################

generate_pdf() {
    # Get all arguments into array
    local all_args=("$@")
    local num_args=${#all_args[@]}

    # Last argument is output file
    local output_file="${all_args[$((num_args - 1))]}"

    # All other arguments are input files
    local input_files=("${all_args[@]:0:$((num_args - 1))}")

    local title=$(basename "$output_file" .pdf | tr '_' ' ')
    local date=$(date +"%B %d, %Y")

    print_info "Generating: $(basename $output_file)"

    # Check if we have LaTeX or WeasyPrint for better formatting
    local engine_option=""
    if check_latex; then
        engine_option="--pdf-engine=pdflatex"
    elif command -v weasyprint &> /dev/null; then
        engine_option="--pdf-engine=weasyprint"
    fi

    # Create temporary file for combined content if multiple inputs
    local temp_file=""
    local source_files=()

    if [ ${#input_files[@]} -gt 1 ]; then
        temp_file=$(mktemp)
        echo "# $title" > "$temp_file"
        echo "" >> "$temp_file"
        echo "*Generated: $date*" >> "$temp_file"
        echo "" >> "$temp_file"
        echo "---" >> "$temp_file"
        echo "" >> "$temp_file"

        for input_file in "${input_files[@]}"; do
            if [ -f "$input_file" ]; then
                local section_title=$(basename "$input_file" .md | tr '_' ' ')
                echo "" >> "$temp_file"
                echo "\\newpage" >> "$temp_file"
                echo "" >> "$temp_file"
                echo "# $section_title" >> "$temp_file"
                echo "" >> "$temp_file"
                cat "$input_file" >> "$temp_file"
                echo "" >> "$temp_file"
            else
                print_warning "File not found: $input_file"
            fi
        done
        source_files=("$temp_file")
    else
        source_files=("${input_files[@]}")
    fi

    # Pandoc options for professional output
    pandoc "${source_files[@]}" \
        -o "$output_file" \
        $engine_option \
        --metadata title="$title" \
        --metadata date="$date" \
        --toc \
        --toc-depth=3 \
        --number-sections \
        --highlight-style=tango \
        --variable geometry:margin=1in \
        --variable fontsize=11pt \
        --variable linestretch=1.2 \
        --variable colorlinks=true \
        --variable linkcolor=blue \
        --variable urlcolor=blue \
        --variable toccolor=black \
        2>/dev/null || {
            print_error "Failed to generate $(basename $output_file)"
            [ -n "$temp_file" ] && rm -f "$temp_file"
            return 1
        }

    # Clean up temp file
    [ -n "$temp_file" ] && rm -f "$temp_file"

    if [ -f "$output_file" ]; then
        local size=$(du -h "$output_file" | cut -f1)
        print_success "Created: $output_file ($size)"
        return 0
    else
        print_error "Failed to create: $output_file"
        return 1
    fi
}

generate_user_guide() {
    print_info "Generating User Guide PDF..."
    if [ -f "$DOCS_DIR/USER_GUIDE.md" ]; then
        generate_pdf "$DOCS_DIR/USER_GUIDE.md" "$DOCS_DIR/USER_GUIDE.pdf"
    else
        print_error "USER_GUIDE.md not found at $DOCS_DIR/USER_GUIDE.md"
        return 1
    fi
}

generate_developer_guide() {
    print_info "Generating Developer Guide PDF (combined)..."
    local api_file="$DEV_DOCS_DIR/API_V1.md"
    local cors_file="$DEV_DOCS_DIR/CORS_SETUP.md"

    if [ -f "$api_file" ] && [ -f "$cors_file" ]; then
        generate_pdf "$api_file" "$cors_file" "$DOCS_DIR/DEVELOPER_GUIDE.pdf"
    else
        print_error "Missing developer documentation files:"
        [ ! -f "$api_file" ] && print_error "  - $api_file"
        [ ! -f "$cors_file" ] && print_error "  - $cors_file"
        return 1
    fi
}

generate_all_docs() {
    print_info "Generating Complete Documentation PDF (all docs)..."

    local all_files=(
        "$BASE_DIR/CLAUDE.md"
        "$DOCS_DIR/USER_GUIDE.md"
        "$DEV_DOCS_DIR/API_V1.md"
        "$DEV_DOCS_DIR/CORS_SETUP.md"
    )

    # Add other docs files if they exist
    local other_docs=$(find "$DOCS_DIR" -maxdepth 1 -name "*.md" -type f | grep -v USER_GUIDE | sort)

    for doc in $other_docs; do
        all_files+=("$doc")
    done

    # Filter out non-existent files
    local existing_files=()
    for file in "${all_files[@]}"; do
        if [ -f "$file" ]; then
            existing_files+=("$file")
        fi
    done

    if [ ${#existing_files[@]} -eq 0 ]; then
        print_error "No documentation files found!"
        return 1
    fi

    generate_pdf "${existing_files[@]}" "$DOCS_DIR/COMPLETE_DOCUMENTATION.pdf"
}

generate_separate_pdfs() {
    print_info "Generating individual PDFs for each markdown file..."
    echo ""

    local count=0

    # CLAUDE.md at root
    if [ -f "$BASE_DIR/CLAUDE.md" ]; then
        print_info "Processing CLAUDE.md..."
        generate_pdf "$BASE_DIR/CLAUDE.md" "$BASE_DIR/CLAUDE.pdf"
        ((count++))
    fi

    # User guide
    if [ -f "$DOCS_DIR/USER_GUIDE.md" ]; then
        print_info "Processing USER_GUIDE.md..."
        generate_pdf "$DOCS_DIR/USER_GUIDE.md" "$DOCS_DIR/USER_GUIDE.pdf"
        ((count++))
    fi

    # Dev docs
    for doc in "$DEV_DOCS_DIR"/*.md; do
        if [ -f "$doc" ]; then
            local filename=$(basename "$doc" .md)
            print_info "Processing $filename.md..."
            generate_pdf "$doc" "$DEV_DOCS_DIR/${filename}.pdf"
            ((count++))
        fi
    done

    # Other docs in docs/
    for doc in "$DOCS_DIR"/*.md; do
        if [ -f "$doc" ] && [ "$(basename $doc)" != "USER_GUIDE.md" ]; then
            local filename=$(basename "$doc" .md)
            print_info "Processing $filename.md..."
            generate_pdf "$doc" "$DOCS_DIR/${filename}.pdf"
            ((count++))
        fi
    done

    echo ""
    print_success "Generated $count PDF files"
}

################################################################################
# Main Script
################################################################################

main() {
    # Check if no arguments provided
    if [ $# -eq 0 ]; then
        show_usage
        exit 0
    fi

    # Parse arguments
    local do_user=false
    local do_dev=false
    local do_all=false
    local do_separate=false

    while [[ $# -gt 0 ]]; do
        case $1 in
            --user)
                do_user=true
                shift
                ;;
            --dev)
                do_dev=true
                shift
                ;;
            --all)
                do_all=true
                shift
                ;;
            --separate)
                do_separate=true
                shift
                ;;
            --help|-h)
                show_usage
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                echo ""
                show_usage
                exit 1
                ;;
        esac
    done

    # Check for pandoc
    check_pandoc

    echo ""
    print_info "Starting PDF generation..."
    echo ""

    local success_count=0
    local total_count=0

    # Execute requested operations
    if [ "$do_user" = true ]; then
        ((total_count++))
        generate_user_guide && ((success_count++))
        echo ""
    fi

    if [ "$do_dev" = true ]; then
        ((total_count++))
        generate_developer_guide && ((success_count++))
        echo ""
    fi

    if [ "$do_all" = true ]; then
        ((total_count++))
        generate_all_docs && ((success_count++))
        echo ""
    fi

    if [ "$do_separate" = true ]; then
        generate_separate_pdfs
        ((total_count++))
        ((success_count++))
        echo ""
    fi

    # Summary
    if [ $total_count -gt 0 ]; then
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        if [ $success_count -eq $total_count ]; then
            print_success "All operations completed successfully! ($success_count/$total_count)"
        else
            print_warning "Completed with some errors ($success_count/$total_count successful)"
        fi
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    fi
}

# Run main function
main "$@"
