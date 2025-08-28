# Terminal Notes 📝

A simple, fast, and efficient command-line note-taking application written in Go. Perfect for developers who want to quickly jot down notes without leaving their terminal.

## Features ✨

- **Fast & Lightweight**: Built in Go for maximum performance
- **Simple CLI**: Intuitive commands for managing notes
- **JSON Storage**: Notes stored in human-readable JSON format
- **Library Support**: Can be imported as a Go library in other projects
- **System Integration**: Install system-wide with proper package management
- **Cross-Platform**: Works on Linux, macOS, and Windows
- **Backup & Import**: Built-in backup and import functionality

## Quick Start 🚀

### Installation

#### Option 1: System Installation (Recommended)
```bash
# Clone the repository
git clone https://github.com/PranavKharche24/notes.git
cd terminal-notes

# Install system-wide (requires sudo)
make install
```

#### Option 2: Build from Source
```bash
# Build the application
make build

# Use the binary directly
./build/notes help
```

#### Option 3: RPM Package (Linux)
```bash
# Create RPM package
make rpm

# Install the RPM
sudo rpm -i dist/terminal-notes-1.0.0-1.*.x86_64.rpm
```

### Basic Usage

```bash
# Add a note
notes add "Meeting: Team standup at 10 AM tomorrow"

# List all notes
notes list

# View a specific note
notes view "Meeting"

# Delete a note
notes delete "Meeting"

# Show help
notes help
```

## Advanced Usage 💪

### Command Reference

| Command | Description | Example |
|---------|-------------|---------|
| `add <title>:<content>` | Add a new note | `notes add "Todo: Buy groceries"` |
| `list` | List all notes | `notes list` |
| `view <title>` | View a specific note | `notes view "Todo"` |
| `delete <title>` | Delete a note | `notes delete "Todo"` |
| `help` | Show help information | `notes help` |

### Storage Location

- **Default**: `~/.notes.json`
- **Configuration**: `/etc/notes/config.json` (system-wide installation)

## Library Usage 📚

Terminal Notes can be used as a Go library in your projects:

### Installation as Library

```bash
go get github.com/PranavKharche24/notes/pkg/notes
```

### Example Usage

```go
package main

import (
    "fmt"
    "log"
    
    "github.com/PranavKharche24/notes/pkg/notes"
)

func main() {
    // Create notes manager with custom file path
    nm := notes.NewNotesManager("./my_notes.json")
    
    // Or use default location (~/.notes.json)
    // nm := notes.NewDefaultNotesManager()
    
    // Add a note
    err := nm.AddNote("Project Idea: Create a web scraper")
    if err != nil {
        log.Fatal(err)
    }
    
    // List all notes
    notesList, err := nm.ListNotes()
    if err != nil {
        log.Fatal(err)
    }
    
    for _, note := range notesList {
        fmt.Printf("%s: %s\n", note.Title, note.Content)
    }
    
    // Search notes
    results, err := nm.SearchNotes("project")
    if err != nil {
        log.Fatal(err)
    }
    
    fmt.Printf("Found %d notes\n", len(results))
}
```

### Integration with Your Eco Project

```go
package main

import (
    "github.com/PranavKharche24/notes/pkg/notes"
)

func integrateWithEco() {
    // Create eco-specific notes
    ecoNotes := notes.NewNotesManager("./eco_notes.json")
    
    // Add eco-related notes
    ecoNotes.AddNote("Carbon Calculator: Implement CO2 tracking feature")
    ecoNotes.AddNote("Sustainability: Research green hosting providers")
    
    // Use in your eco application's CLI or web interface
    // This integrates seamlessly with your existing eco project
}
```

## Development 🛠️

### Prerequisites

- Go 1.18 or later
- Make (for build automation)
- RPM tools (for RPM packaging)

### Building

```bash
# Build for current platform
make build

# Build for all platforms
make build-all

# Run tests
make test

# Run with coverage
make test-coverage

# Format and lint code
make fmt
make lint
```

### Project Structure

```
terminal-notes/
├── main.go                 # CLI application entry point
├── pkg/notes/              # Library package
│   ├── notes.go           # Core notes functionality
│   └── examples_test.go   # Examples and tests
├── examples/              # Integration examples
│   └── integration_example.go
├── install.sh             # System installation script
├── terminal-notes.spec    # RPM spec file
├── Makefile              # Build automation
└── README.md             # This file
```

### Available Make Targets

| Target | Description |
|--------|-------------|
| `make build` | Build the application |
| `make install` | Install system-wide (requires sudo) |
| `make test` | Run tests |
| `make rpm` | Create RPM package |
| `make clean` | Clean build artifacts |
| `make help` | Show all available targets |

## Packaging 📦

### RPM Package

```bash
# Create RPM package
make rpm

# Install RPM
sudo rpm -i dist/terminal-notes-1.0.0-1.*.x86_64.rpm

# Uninstall RPM
sudo rpm -e terminal-notes
```

### DEB Package (requires fpm)

```bash
# Install fpm first
gem install fpm

# Create DEB package
make deb

# Install DEB
sudo dpkg -i dist/terminal-notes_1.0.0-1_amd64.deb
```

## Configuration ⚙️

### System Configuration

When installed system-wide, configuration is stored at `/etc/notes/config.json`:

```json
{
  "default_notes_file": "~/.notes.json",
  "backup_enabled": true,
  "backup_dir": "~/.notes_backup",
  "max_backups": 5
}
```

### Library Configuration

```go
// Custom notes file location
nm := notes.NewNotesManager("/path/to/my/notes.json")

// Default location (~/.notes.json)
nm := notes.NewDefaultNotesManager()
```

## API Documentation 📖

### Core Methods

```go
// NotesManager methods
nm.AddNote(text string) error
nm.AddNoteWithTitleAndContent(title, content string) error
nm.UpdateNote(title, newContent string) error
nm.GetNote(title string) (*Note, error)
nm.DeleteNote(title string) error
nm.ListNotes() ([]Note, error)
nm.SearchNotes(query string) ([]Note, error)
nm.GetNotesCount() (int, error)
nm.BackupNotes(backupPath string) error
nm.ImportNotes(importPath string, merge bool) error
```

### Note Structure

```go
type Note struct {
    Title     string    `json:"title"`
    Content   string    `json:"content"`
    CreatedAt time.Time `json:"created_at"`
    UpdatedAt time.Time `json:"updated_at"`
}
```

## Contributing 🤝

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for your changes
5. Ensure all tests pass (`make test`)
6. Commit your changes (`git commit -m 'Add amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

### Code Style

- Follow Go conventions
- Run `make fmt` and `make lint` before committing
- Add tests for new functionality
- Update documentation as needed

## Troubleshooting 🔧

### Common Issues

**Permission denied during installation**
```bash
# Make sure to use sudo
sudo make install
```

**Go not found**
```bash
# Install Go first
# Visit: https://golang.org/doc/install
```

**RPM build fails**
```bash
# Install RPM development tools
sudo dnf install rpm-build rpm-devel libedit-devel
# or on Ubuntu/Debian:
sudo apt-get install rpm
```

### Getting Help

- Check the man page: `man notes`
- Run: `notes help`
- Check issues: https://github.com/PranavKharche24/notes/issues

## License 📄

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Changelog 📅

### v1.0.0 (2025-08-28)
- Initial release
- Basic CLI functionality (add, list, view, delete)
- Library package for Go projects
- System installation script
- RPM packaging support
- Man page documentation
- Integration examples

## Roadmap 🗺️

- [ ] Encryption support for sensitive notes
- [ ] Sync with cloud storage (Google Drive, Dropbox)
- [ ] Tags and categories
- [ ] Full-text search with indexing
- [ ] Export to various formats (Markdown, PDF)
- [ ] Web interface
- [ ] Mobile companion app

## Support 💬

- 📧 Email: pranavkharche24@example.com
- 🐛 Issues: https://github.com/PranavKharche24/notes/issues
- 💡 Feature Requests: https://github.com/PranavKharche24/notes/discussions

---

Made with ❤️ by [Pranav Kharche](https://github.com/PranavKharche24)
