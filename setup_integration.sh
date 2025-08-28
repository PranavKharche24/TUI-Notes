#!/bin/bash

# Script to set up notes library for use in other Go projects (like eco)

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[NOTE]${NC} $1"
}

echo "🔧 Setting up Terminal Notes Library for Integration"
echo ""

# Check if we're in a Go module
if [[ ! -f "go.mod" ]]; then
    print_warning "No go.mod found. This should be run from your Go project root."
    echo ""
    echo "To use the notes library in your eco project:"
    echo "1. Navigate to your eco project directory"
    echo "2. Run: go mod init eco (if not already done)"
    echo "3. Run: go get github.com/PranavKharche24/notes/pkg/notes"
    echo ""
    exit 0
fi

PROJECT_NAME=$(grep "^module " go.mod | cut -d' ' -f2)
print_info "Found Go module: $PROJECT_NAME"

# Create example integration file
EXAMPLE_FILE="notes_integration_example.go"
print_info "Creating integration example: $EXAMPLE_FILE"

cat > "$EXAMPLE_FILE" << 'EOF'
package main

import (
	"fmt"
	"log"

	"github.com/PranavKharche24/notes/pkg/notes"
)

// Example of integrating Terminal Notes into your existing project
func main() {
	fmt.Println("=== Notes Integration Example ===")
	
	// Create a notes manager with a project-specific file
	notesFile := "./project_notes.json"  // You can customize this path
	nm := notes.NewNotesManager(notesFile)
	
	// Example: Add project-related notes
	examples := []string{
		"Feature Request: Add user authentication system",
		"Bug Report: Memory leak in data processing module",
		"TODO: Implement database migration scripts",
		"Meeting Notes: Discussed API design with team",
		"Research: Investigate GraphQL for better API performance",
	}
	
	fmt.Println("\n1. Adding example notes...")
	for _, example := range examples {
		if err := nm.AddNote(example); err != nil {
			// Note might already exist, which is fine
			if !contains(err.Error(), "already exists") {
				log.Printf("Error adding note: %v", err)
			}
		} else {
			fmt.Printf("✅ Added note\n")
		}
	}
	
	// List all notes
	fmt.Println("\n2. Current project notes:")
	notesList, err := nm.ListNotes()
	if err != nil {
		log.Fatalf("Error listing notes: %v", err)
	}
	
	for i, note := range notesList {
		fmt.Printf("%d. %s: %s\n", i+1, note.Title, note.Content)
	}
	
	// Search functionality
	fmt.Println("\n3. Searching for 'API' related notes:")
	results, err := nm.SearchNotes("API")
	if err != nil {
		log.Printf("Error searching: %v", err)
	} else {
		for _, note := range results {
			fmt.Printf("🔍 Found: %s - %s\n", note.Title, note.Content)
		}
	}
	
	// Demonstrate integration with CLI commands or web handlers
	fmt.Println("\n4. Integration points:")
	fmt.Println("   - CLI commands: Add notes subcommands to your existing CLI")
	fmt.Println("   - Web API: Create REST endpoints for note management")
	fmt.Println("   - Background tasks: Log important events as notes")
	fmt.Println("   - Development: Quick notes during coding sessions")
	
	fmt.Printf("\n📁 Notes stored at: %s\n", notesFile)
	fmt.Println("🎉 Integration example completed!")
}

func contains(s, substr string) bool {
	return len(s) >= len(substr) && s[len(s)-len(substr):] == substr || 
		   len(s) > len(substr) && s[:len(substr)] == substr ||
		   len(s) > len(substr) && s[len(s)/2-len(substr)/2:len(s)/2+len(substr)/2+len(substr)%2] == substr
}

// ExampleWebIntegration shows how to integrate with a web server
func ExampleWebIntegration() {
	// This would be in your web server
	nm := notes.NewNotesManager("./web_notes.json")
	
	// Example handler function (pseudo-code)
	handleAddNote := func(title, content string) error {
		return nm.AddNoteWithTitleAndContent(title, content)
	}
	
	handleListNotes := func() ([]notes.Note, error) {
		return nm.ListNotes()
	}
	
	// Use these in your HTTP handlers
	_ = handleAddNote
	_ = handleListNotes
}

// ExampleCLIIntegration shows how to add notes commands to existing CLI
func ExampleCLIIntegration() {
	// This would be added to your existing CLI structure
	nm := notes.NewNotesManager("./cli_notes.json")
	
	// Add to your CLI switch statement or command structure
	handleNotesCommand := func(action, arg string) {
		switch action {
		case "add":
			nm.AddNote(arg)
		case "list":
			notes, _ := nm.ListNotes()
			for _, note := range notes {
				fmt.Printf("%s: %s\n", note.Title, note.Content)
			}
		case "search":
			results, _ := nm.SearchNotes(arg)
			fmt.Printf("Found %d notes\n", len(results))
		}
	}
	
	_ = handleNotesCommand
}
EOF

print_success "Created $EXAMPLE_FILE"

# Create a simple Makefile addition
MAKEFILE_ADDITION="Makefile.notes"
print_info "Creating Makefile addition: $MAKEFILE_ADDITION"

cat > "$MAKEFILE_ADDITION" << 'EOF'
# Add these targets to your existing Makefile to integrate notes functionality

## Install notes library dependency
notes-dep:
	@echo "📦 Installing notes library..."
	go get github.com/PranavKharche24/notes/pkg/notes
	go mod tidy

## Run notes integration example
notes-example: notes-dep
	@echo "🚀 Running notes integration example..."
	go run notes_integration_example.go

## Clean notes example files
notes-clean:
	@echo "🧹 Cleaning notes example files..."
	rm -f notes_integration_example.go
	rm -f project_notes.json
	rm -f Makefile.notes

# Add to your existing help target:
# notes-dep           Install notes library dependency
# notes-example       Run notes integration example  
# notes-clean         Clean notes example files
EOF

print_success "Created $MAKEFILE_ADDITION"

echo ""
echo "🎯 Next Steps:"
echo ""
echo "1. Install the notes library dependency:"
echo "   go get github.com/PranavKharche24/notes/pkg/notes"
echo ""
echo "2. Run the integration example:"
echo "   go run $EXAMPLE_FILE"
echo ""
echo "3. Add notes functionality to your project by:"
echo "   - Importing: import \"github.com/PranavKharche24/notes/pkg/notes\""
echo "   - Creating: nm := notes.NewNotesManager(\"./your_notes.json\")"
echo "   - Using: nm.AddNote(\"Title: Content\")"
echo ""
echo "4. Optional: Add the Makefile targets to your existing Makefile:"
echo "   cat $MAKEFILE_ADDITION >> Makefile"
echo ""
print_success "Setup complete! Check the example files for integration patterns."
