# Terminal Notes - Complete Setup Guide

This guide shows you how to use your Terminal Notes application as both a standalone tool and a library in other projects like your eco project.

## 🚀 Quick Setup

### 1. Build and Install System-wide

```bash
# Build the application
make build

# Install system-wide (creates /usr/local/bin/notes)
sudo make install

# Test the installation
notes help
```

### 2. Create RPM Package

```bash
# Create RPM package for distribution
make rpm

# Install the RPM package
sudo rpm -i dist/terminal-notes-1.0.0-1.*.x86_64.rpm

# Or install on another system
scp dist/terminal-notes-1.0.0-1.*.x86_64.rpm user@other-system:/tmp/
ssh user@other-system "sudo rpm -i /tmp/terminal-notes-1.0.0-1.*.x86_64.rpm"
```

## 📚 Using as a Library in Your Eco Project

### Method 1: Direct Import

1. **Navigate to your eco project directory**
   ```bash
   cd /path/to/your/eco/project
   ```

2. **Add the dependency**
   ```bash
   go get github.com/PranavKharche24/notes/pkg/notes
   ```

3. **Use in your eco code**
   ```go
   package main
   
   import (
       "github.com/PranavKharche24/notes/pkg/notes"
       "fmt"
   )
   
   func main() {
       // Create notes manager for eco project
       ecoNotes := notes.NewNotesManager("./eco_notes.json")
       
       // Add eco-specific notes
       ecoNotes.AddNote("Carbon Tracker: Implement CO2 calculation module")
       ecoNotes.AddNote("Green Energy: Research solar panel efficiency APIs")
       
       // List eco project notes
       notesList, _ := ecoNotes.ListNotes()
       for _, note := range notesList {
           fmt.Printf("🌱 %s: %s\n", note.Title, note.Content)
       }
   }
   ```

### Method 2: Use the Integration Setup Script

```bash
# In your eco project directory
/path/to/terminal-notes/setup_integration.sh

# This will create example files and Makefile additions
```

## 🛠 Integration Examples

### CLI Integration (Add to your existing eco CLI)

```go
// Add to your eco project's CLI commands
package main

import (
    "os"
    "github.com/PranavKharche24/notes/pkg/notes"
)

func handleEcoNotesCommand() {
    if len(os.Args) < 3 {
        return
    }
    
    nm := notes.NewNotesManager("./eco_project_notes.json")
    
    switch os.Args[2] {
    case "add":
        if len(os.Args) > 3 {
            nm.AddNote(strings.Join(os.Args[3:], " "))
        }
    case "list":
        notesList, _ := nm.ListNotes()
        for _, note := range notesList {
            fmt.Printf("🌱 %s: %s\n", note.Title, note.Content)
        }
    }
}

// In your main eco CLI switch:
// case "notes":
//     handleEcoNotesCommand()
```

### Web API Integration

```go
// Add REST endpoints to your eco web service
package main

import (
    "encoding/json"
    "net/http"
    "github.com/PranavKharche24/notes/pkg/notes"
)

func setupNotesAPI() {
    nm := notes.NewNotesManager("./eco_web_notes.json")
    
    http.HandleFunc("/api/notes", func(w http.ResponseWriter, r *http.Request) {
        switch r.Method {
        case "GET":
            notesList, _ := nm.ListNotes()
            json.NewEncoder(w).Encode(notesList)
        case "POST":
            var req struct {
                Title   string `json:"title"`
                Content string `json:"content"`
            }
            json.NewDecoder(r.Body).Decode(&req)
            nm.AddNoteWithTitleAndContent(req.Title, req.Content)
        }
    })
}
```

## 📦 Distribution

### For Internal Use

```bash
# Create installation package
make package

# Distribute the install script
scp install.sh user@server:/tmp/
ssh user@server "cd /tmp && sudo ./install.sh"
```

### For Public Distribution

```bash
# Create all packages
make build-all  # Multi-platform builds
make rpm        # RPM package
make tarball    # Source distribution

# Upload to package repositories or GitHub releases
```

## 🔧 Development Workflow

### Testing the Library

```bash
# Run library tests
make test

# Test coverage
make test-coverage

# Run integration example
cd examples
go run integration_example.go
```

### Updating the Library

```bash
# When you make changes to pkg/notes/
make test           # Test changes
make build          # Build CLI
make install        # Install updated version

# Update version in dependent projects
cd /path/to/eco/project
go get -u github.com/PranavKharche24/notes/pkg/notes
```

## 🎯 Common Use Cases in Eco Project

### 1. Development Notes
```go
devNotes := notes.NewNotesManager("./dev_notes.json")
devNotes.AddNote("Bug: Memory leak in carbon calculation module")
devNotes.AddNote("Feature: Add renewable energy tracking")
```

### 2. User Feedback Storage
```go
feedbackNotes := notes.NewNotesManager("./user_feedback.json")
feedbackNotes.AddNoteWithTitleAndContent("User123", "App crashes when calculating large datasets")
```

### 3. Configuration and Deployment Notes
```go
deployNotes := notes.NewNotesManager("./deployment_notes.json")
deployNotes.AddNote("Prod Deploy: Updated API endpoints on 2025-08-28")
deployNotes.AddNote("Config: SSL cert expires 2025-12-31")
```

### 4. Research and Ideas
```go
researchNotes := notes.NewNotesManager("./research_notes.json")
researchNotes.AddNote("Research: Machine learning for carbon footprint prediction")
researchNotes.AddNote("Idea: Gamification for eco-friendly habits")
```

## 🔄 Maintenance

### Updating the System Installation

```bash
# Pull latest changes
git pull origin main

# Rebuild and reinstall
make clean
make build
sudo make install
```

### Uninstalling

```bash
# Remove system installation
sudo make uninstall

# Or use the dedicated script
sudo notes-uninstall
```

## 📋 Checklist for Integration

- [ ] Install Terminal Notes system-wide
- [ ] Add library dependency to eco project
- [ ] Create eco-specific notes storage location
- [ ] Integrate with existing CLI commands
- [ ] Add web API endpoints if needed
- [ ] Set up automated testing
- [ ] Document the integration for team members
- [ ] Create backup/restore procedures

## 🎉 You're All Set!

Your Terminal Notes application is now:

1. ✅ **Installable system-wide** with proper package management
2. ✅ **Available as RPM package** for easy distribution
3. ✅ **Usable as a Go library** in your eco project and others
4. ✅ **Well-documented** with examples and integration guides
5. ✅ **Production-ready** with proper error handling and testing

Use `notes help` for CLI usage or check the `pkg/notes/` package documentation for library usage!
