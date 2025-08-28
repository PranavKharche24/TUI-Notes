Name:           terminal-notes
Version:        1.0.0
Release:        1%{?dist}
Summary:        A simple command-line note-taking application
License:        MIT
URL:            https://github.com/PranavKharche24/notes
Source0:        %{name}-%{version}.tar.gz
BuildArch:      x86_64

BuildRequires:  golang >= 1.18
Requires:       glibc

# Disable debug package generation for Go binaries
%global debug_package %{nil}
%global __strip /bin/true

%description
Terminal Notes is a simple, fast command-line application for managing text notes.
It allows you to add, list, view, and delete notes directly from your terminal.
Notes are stored in JSON format in the user's home directory.

%prep
%autosetup -n %{name}-%{version}

%build
# Build the Go application
export CGO_ENABLED=0
export GOOS=linux
export GOARCH=amd64
go build -a -installsuffix cgo -ldflags="-s -w -X main.Version=%{version}" -o notes main.go

%install
# Install directories
install -d %{buildroot}%{_bindir}
install -d %{buildroot}%{_sysconfdir}/notes
install -d %{buildroot}%{_mandir}/man1
install -d %{buildroot}%{_datadir}/doc/%{name}

# Install binary
install -m 0755 notes %{buildroot}%{_bindir}/notes

# Install configuration
cat > %{buildroot}%{_sysconfdir}/notes/config.json << EOF
{
  "default_notes_file": "~/.notes.json",
  "backup_enabled": true,
  "backup_dir": "~/.notes_backup",
  "max_backups": 5
}
EOF

# Install man page
cat > %{buildroot}%{_mandir}/man1/notes.1 << 'EOF'
.TH NOTES 1 "2025-08-28" "1.0.0" "Terminal Notes Manual"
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
.I %{_sysconfdir}/notes/config.json
System configuration file
.SH AUTHOR
Written by Pranav Kharche
.SH REPORTING BUGS
Report bugs to: https://github.com/PranavKharche24/notes/issues
EOF

# Install documentation
cat > %{buildroot}%{_datadir}/doc/%{name}/README << 'EOF'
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
System configuration is located at: %{_sysconfdir}/notes/config.json
User notes are stored at: ~/.notes.json

For more information, see: man notes
EOF

%files
%{_bindir}/notes
%config(noreplace) %{_sysconfdir}/notes/config.json
%{_mandir}/man1/notes.1*
%{_datadir}/doc/%{name}/README
%dir %{_sysconfdir}/notes

%post
# Update man database if available
if command -v mandb >/dev/null 2>&1; then
    mandb -q >/dev/null 2>&1 || true
fi

echo "Terminal Notes installed successfully!"
echo "Use 'notes help' to get started."

%preun
# Nothing special needed for uninstall

%postun
# Update man database if available
if command -v mandb >/dev/null 2>&1; then
    mandb -q >/dev/null 2>&1 || true
fi

%changelog
* Thu Aug 28 2025 Pranav Kharche <pranavkharche24@example.com> - 1.0.0-1
- Initial RPM package release
- Basic note-taking functionality: add, list, view, delete
- Command-line interface with help system
- JSON-based note storage
- Man page documentation
