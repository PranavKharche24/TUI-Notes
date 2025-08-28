#!/bin/bash

# Simple RPM build script for Terminal Notes
# This script creates an RPM package without debug symbols to avoid build issues

set -e

APP_NAME="terminal-notes"
VERSION="1.0.0"
RELEASE="1"
BUILD_DIR="./build"
DIST_DIR="./dist"
TEMP_DIR="/tmp/rpm-build-$$"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_info "Building RPM package for $APP_NAME v$VERSION"

# Check prerequisites
if ! command -v rpmbuild &> /dev/null; then
    print_error "rpmbuild not found. Install with: sudo dnf install rpm-build"
    exit 1
fi

if ! command -v go &> /dev/null; then
    print_error "Go not found. Please install Go first."
    exit 1
fi

# Create directories
mkdir -p $BUILD_DIR $DIST_DIR
mkdir -p $TEMP_DIR/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}

print_info "Building application..."

# Build the application
go build -ldflags="-s -w -X main.Version=$VERSION" -o $BUILD_DIR/notes main.go

if [[ $? -ne 0 ]]; then
    print_error "Build failed"
    exit 1
fi

print_success "Application built successfully"

# Create a simple spec file that works
print_info "Creating RPM spec file..."

cat > $TEMP_DIR/SPECS/terminal-notes.spec << EOF
Name:           terminal-notes
Version:        $VERSION
Release:        $RELEASE%{?dist}
Summary:        A simple command-line note-taking application
License:        MIT
URL:            https://github.com/PranavKharche24/notes
BuildArch:      x86_64

# Disable debug package
%global debug_package %{nil}

%description
Terminal Notes is a simple, fast command-line application for managing text notes.
It allows you to add, list, view, and delete notes directly from your terminal.

%prep
# No prep needed for pre-built binary

%build
# No build needed for pre-built binary

%install
# Create directories
install -d %{buildroot}%{_bindir}
install -d %{buildroot}%{_sysconfdir}/notes
install -d %{buildroot}%{_mandir}/man1
install -d %{buildroot}%{_datadir}/doc/%{name}

# Install binary
install -m 0755 %{_builddir}/../../../build/notes %{buildroot}%{_bindir}/notes

# Install configuration
cat > %{buildroot}%{_sysconfdir}/notes/config.json << 'CONFIGEOF'
{
  "default_notes_file": "~/.notes.json",
  "backup_enabled": true,
  "backup_dir": "~/.notes_backup",
  "max_backups": 5
}
CONFIGEOF

# Install man page
cat > %{buildroot}%{_mandir}/man1/notes.1 << 'MANEOF'
.TH NOTES 1 "2025-08-28" "$VERSION" "Terminal Notes Manual"
.SH NAME
notes \- A simple command-line note-taking application
.SH SYNOPSIS
.B notes
[\fBcommand\fR] [\fBarguments\fR]
.SH DESCRIPTION
Terminal Notes is a simple command-line application for managing text notes.
.SH COMMANDS
.TP
.B add <title>:<content>
Add a new note with the specified title and content
.TP
.B list
List all existing notes
.TP
.B view <title>
View a specific note by title
.TP
.B delete <title>
Delete a note by title
.TP
.B help
Show help information
.SH FILES
.TP
.I ~/.notes.json
Default location for storing notes
.TP
.I /etc/notes/config.json
System configuration file
.SH AUTHOR
Written by Pranav Kharche
MANEOF

# Install documentation
cat > %{buildroot}%{_datadir}/doc/%{name}/README << 'READMEEOF'
Terminal Notes - Command Line Note Taking Application

INSTALLATION:
This package has been installed system-wide. You can now use the 'notes' command
from anywhere in your terminal.

USAGE:
  notes add "My Title: My note content"
  notes list
  notes view "My Title" 
  notes delete "My Title"
  notes help

CONFIGURATION:
System configuration is located at: /etc/notes/config.json
User notes are stored at: ~/.notes.json

For more information, see: man notes
READMEEOF

%files
%{_bindir}/notes
%config(noreplace) %{_sysconfdir}/notes/config.json
%{_mandir}/man1/notes.1*
%{_datadir}/doc/%{name}/README
%dir %{_sysconfdir}/notes

%post
if command -v mandb >/dev/null 2>&1; then
    mandb -q >/dev/null 2>&1 || true
fi
echo "Terminal Notes installed successfully!"
echo "Use 'notes help' to get started."

%postun
if command -v mandb >/dev/null 2>&1; then
    mandb -q >/dev/null 2>&1 || true
fi

%changelog
* Thu Aug 28 2025 Pranav Kharche <pranavkharche24@example.com> - $VERSION-$RELEASE
- Initial RPM package release
- Basic note-taking functionality: add, list, view, delete
- Command-line interface with help system
- JSON-based note storage
- Man page documentation
EOF

print_info "Building RPM package..."

# Build the RPM
rpmbuild --define "_topdir $TEMP_DIR" \
    --define "_builddir $PWD" \
    --define "_rpmdir $TEMP_DIR/RPMS" \
    --define "_sourcedir $TEMP_DIR/SOURCES" \
    --define "_specdir $TEMP_DIR/SPECS" \
    --define "_srcrpmdir $TEMP_DIR/SRPMS" \
    -bb $TEMP_DIR/SPECS/terminal-notes.spec

if [[ $? -eq 0 ]]; then
    # Copy RPM to dist directory
    cp $TEMP_DIR/RPMS/x86_64/*.rpm $DIST_DIR/
    print_success "RPM package created successfully!"
    
    RPM_FILE=$(ls $DIST_DIR/*.rpm 2>/dev/null | head -1)
    if [[ -n "$RPM_FILE" ]]; then
        print_info "Package: $(basename $RPM_FILE)"
        print_info "Size: $(du -h $RPM_FILE | cut -f1)"
        print_info "Install with: sudo rpm -i $RPM_FILE"
    fi
else
    print_error "RPM build failed"
    exit 1
fi

# Cleanup
rm -rf $TEMP_DIR

print_success "RPM build completed successfully!"
echo ""
echo "📦 Package location: $DIST_DIR/"
echo "🚀 To install: sudo rpm -i $DIST_DIR/terminal-notes-*.rpm"
echo "🗑️  To uninstall: sudo rpm -e terminal-notes"
