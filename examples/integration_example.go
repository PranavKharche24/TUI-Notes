package main

import (
	"fmt"
	"log"
	"os"

	"github.com/PranavKharche24/notes/pkg/notes"
)

// Example: Using the notes library in your eco project or any other Go project

func main() {
	// You can specify a custom notes file path
	customNotesPath := "./eco_notes.json"
	nm := notes.NewNotesManager(customNotesPath)

	// Or use the default location (~/.notes.json)
	// nm := notes.NewDefaultNotesManager()

	fmt.Println("=== Notes Library Example ===")

	// Add some notes
	fmt.Println("\n1. Adding notes...")
	if err := nm.AddNote("Project Ideas: Create a web scraper for eco-friendly products"); err != nil {
		log.Printf("Error adding note: %v", err)
	} else {
		fmt.Println("✅ Added: Project Ideas")
	}

	if err := nm.AddNoteWithTitleAndContent("TODO", "Implement user authentication, Add database migration, Write unit tests"); err != nil {
		log.Printf("Error adding note: %v", err)
	} else {
		fmt.Println("✅ Added: TODO")
	}

	if err := nm.AddNote("Bug Fix: Memory leak in data processing module"); err != nil {
		log.Printf("Error adding note: %v", err)
	} else {
		fmt.Println("✅ Added: Bug Fix")
	}

	// List all notes
	fmt.Println("\n2. Listing all notes...")
	notesList, err := nm.ListNotes()
	if err != nil {
		log.Printf("Error listing notes: %v", err)
		return
	}

	for i, note := range notesList {
		fmt.Printf("%d. %s: %s\n", i+1, note.Title, note.Content)
		fmt.Printf("   Created: %s\n", note.CreatedAt.Format("2006-01-02 15:04:05"))
	}

	// Search for specific notes
	fmt.Println("\n3. Searching for notes containing 'project'...")
	searchResults, err := nm.SearchNotes("project")
	if err != nil {
		log.Printf("Error searching notes: %v", err)
	} else {
		fmt.Printf("Found %d note(s):\n", len(searchResults))
		for _, note := range searchResults {
			fmt.Printf("- %s: %s\n", note.Title, note.Content)
		}
	}

	// Get a specific note
	fmt.Println("\n4. Getting specific note...")
	todoNote, err := nm.GetNote("TODO")
	if err != nil {
		log.Printf("Error getting note: %v", err)
	} else {
		fmt.Printf("TODO Note: %s\n", todoNote.Content)
	}

	// Update a note
	fmt.Println("\n5. Updating a note...")
	newContent := "Implement user authentication ✓, Add database migration, Write unit tests, Deploy to production"
	if err := nm.UpdateNote("TODO", newContent); err != nil {
		log.Printf("Error updating note: %v", err)
	} else {
		fmt.Println("✅ Updated TODO note")
	}

	// Create backup
	fmt.Println("\n6. Creating backup...")
	backupPath := "./notes_backup.json"
	if err := nm.BackupNotes(backupPath); err != nil {
		log.Printf("Error creating backup: %v", err)
	} else {
		fmt.Printf("✅ Backup created at: %s\n", backupPath)
	}

	// Get notes count
	count, err := nm.GetNotesCount()
	if err != nil {
		log.Printf("Error getting count: %v", err)
	} else {
		fmt.Printf("\n📊 Total notes: %d\n", count)
	}

	fmt.Println("\n=== Integration Example Complete ===")
	fmt.Printf("Notes are stored at: %s\n", customNotesPath)
	fmt.Printf("Backup is stored at: %s\n", backupPath)

	// Clean up example files (optional)
	fmt.Print("\nClean up example files? (y/N): ")
	var response string
	fmt.Scanln(&response)
	if response == "y" || response == "Y" {
		os.Remove(customNotesPath)
		os.Remove(backupPath)
		fmt.Println("🧹 Cleaned up example files")
	}
}

// ExampleIntegrateWithEco demonstrates how to integrate notes functionality
// into an existing eco-like application
func ExampleIntegrateWithEco() {
	// This would be in your eco project

	// 1. Add to your go.mod:
	// require github.com/Pranavkharche24/notes v1.0.0

	// 2. Import in your eco application:
	// import "github.com/PranavKharche24/notes/pkg/notes"

	// 3. Initialize notes manager in your eco app:
	ecoNotesPath := "./eco_project_notes.json"
	nm := notes.NewNotesManager(ecoNotesPath)

	// 4. Add eco-specific functionality
	if err := nm.AddNote("Eco Feature: Add carbon footprint calculator"); err != nil {
		fmt.Printf("Error: %v\n", err)
	}

	// 5. Use in your eco CLI commands or web handlers
	// This could be integrated into your eco project's command structure

	fmt.Println("Notes integration ready for eco project!")
}
