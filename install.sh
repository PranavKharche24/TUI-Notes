#!/bin/bash

# Terminal Notes Installation Script
# This script installs the notes application system-wide

set -e

APP_NAME="notes"
BINARY_NAME="notes"
INSTALL_DIR="/usr/local/bin"
LIB_DIR="/usr/local/lib/notes"
CONFIG_DIR="/etc/notes"
SYSTEMD_DIR="/etc/systemd/system"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root (use sudo)"
        exit 1
    fi
}

# Check if Go is installed
check_go() {
    if ! command -v go &> /dev/null; then
        print_error "Go is not installed. Please install Go first."
        print_info "Visit: https://golang.org/doc/install"
        exit 1
    fi
    print_success "Go is installed: $(go version)"
}

# Build the application
build_app() {
    print_info "Building $APP_NAME..."
    
    if [[ ! -f "main.go" ]]; then
        print_error "main.go not found in current directory"
        exit 1
    fi
    
    # Build for current architecture
    go build -o $BINARY_NAME -ldflags="-s -w" main.go
    
    if [[ $? -eq 0 ]]; then
        print_success "Build completed successfully"
    else
        print_error "Build failed"
        exit 1
    fi
}

# Create necessary directories
create_directories() {
    print_info "Creating system directories..."
    
    mkdir -p $LIB_DIR
    mkdir -p $CONFIG_DIR
    
    print_success "Directories created"
}

# Install the binary
install_binary() {
    print_info "Installing $BINARY_NAME to $INSTALL_DIR..."
    
    # Copy binary
    cp $BINARY_NAME $INSTALL_DIR/$BINARY_NAME
    chmod +x $INSTALL_DIR/$BINARY_NAME
    
    # Create symbolic link if needed
    if [[ ! -L "/usr/bin/$BINARY_NAME" ]]; then
        ln -sf $INSTALL_DIR/$BINARY_NAME /usr/bin/$BINARY_NAME
    fi
    
    print_success "$BINARY_NAME installed successfully"
}

# Create configuration files
create_config() {
    print_info "Creating configuration files..."
    
    # Create default config
    cat > $CONFIG_DIR/config.json << EOF
{
  "default_notes_file": "~/.notes.json",
  "backup_enabled": true,
  "backup_dir": "~/.notes_backup",
  "max_backups": 5
}
EOF
    
    # Create man page
    mkdir -p /usr/local/share/man/man1
    cat > /usr/local/share/man/man1/notes.1 << 'EOF'
.TH NOTES 1 "$(date +%Y-%m-%d)" "1.0" "Terminal Notes Manual"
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
.SH REPORTING BUGS
Report bugs to: https://github.com/PranavKharche24/notes/issues
EOF

    print_success "Configuration files created"
}

# Create uninstall script
create_uninstall() {
    print_info "Creating uninstall script..."
    
    cat > /usr/local/bin/notes-uninstall << 'EOF'
#!/bin/bash

# Terminal Notes Uninstall Script

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

if [[ $EUID -ne 0 ]]; then
    print_error "This script must be run as root (use sudo)"
    exit 1
fi

print_info "Uninstalling Terminal Notes..."

# Remove binary
rm -f /usr/local/bin/notes
rm -f /usr/bin/notes

# Remove directories
rm -rf /usr/local/lib/notes
rm -rf /etc/notes

# Remove man page
rm -f /usr/local/share/man/man1/notes.1

# Remove uninstall script itself
rm -f /usr/local/bin/notes-uninstall

print_success "Terminal Notes uninstalled successfully"
print_info "Note: User data in ~/.notes.json was preserved"
EOF

    chmod +x /usr/local/bin/notes-uninstall
    print_success "Uninstall script created at /usr/local/bin/notes-uninstall"
}

# Update man database
update_man() {
    print_info "Updating man database..."
    if command -v mandb &> /dev/null; then
        mandb -q
        print_success "Man database updated"
    else
        print_warning "mandb not found, man page may not be immediately available"
    fi
}

# Main installation function
main() {
    print_info "Starting Terminal Notes installation..."
    
    check_root
    check_go
    build_app
    create_directories
    install_binary
    create_config
    create_uninstall
    update_man
    
    print_success "Installation completed successfully!"
    print_info "You can now use 'notes' command from anywhere"
    print_info "Run 'man notes' for detailed documentation"
    print_info "To uninstall, run: sudo notes-uninstall"
    
    # Clean up build artifact
    rm -f $BINARY_NAME
}

# Handle command line arguments
case "${1:-}" in
    --uninstall)
        if [[ -f "/usr/local/bin/notes-uninstall" ]]; then
            exec /usr/local/bin/notes-uninstall
        else
            print_error "Uninstall script not found. Notes may not be installed."
            exit 1
        fi
        ;;
    --help|-h)
        echo "Terminal Notes Installation Script"
        echo ""
        echo "Usage: sudo ./install.sh [OPTIONS]"
        echo ""
        echo "Options:"
        echo "  --uninstall    Uninstall Terminal Notes"
        echo "  --help, -h     Show this help message"
        echo ""
        echo "Default action (no options): Install Terminal Notes"
        exit 0
        ;;
    "")
        main
        ;;
    *)
        print_error "Unknown option: $1"
        print_info "Use --help for usage information"
        exit 1
        ;;
esac
