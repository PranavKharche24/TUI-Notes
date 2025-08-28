package notes_test

import (
	"fmt"
	"os"
	"path/filepath"
	"testing"

	"github.com/PranavKharche24/notes/pkg/notes"
)

func ExampleNotesManager_basic_usage() {
	// Create a temporary file for testing
	tmpDir, _ := os.MkdirTemp("", "notes_example")
	defer os.RemoveAll(tmpDir)

	notesFile := filepath.Join(tmpDir, "test_notes.json")

	// Create a new notes manager
	nm := notes.NewNotesManager(notesFile)

	// Add some notes
	nm.AddNote("Shopping: Buy milk and eggs")
	nm.AddNoteWithTitleAndContent("Meeting", "Team meeting at 2 PM")

	// List all notes
	notesList, _ := nm.ListNotes()
	fmt.Printf("Total notes: %d\n", len(notesList))

	// Get a specific note
	note, _ := nm.GetNote("Shopping")
	fmt.Printf("Note: %s - %s\n", note.Title, note.Content)

	// Search notes
	results, _ := nm.SearchNotes("meeting")
	fmt.Printf("Found %d notes matching 'meeting'\n", len(results))

	// Update a note
	nm.UpdateNote("Shopping", "Buy milk, eggs, and bread")

	// Count notes
	count, _ := nm.GetNotesCount()
	fmt.Printf("Total notes after update: %d\n", count)

	// Output:
	// Total notes: 2
	// Note: Shopping - Buy milk and eggs
	// Found 1 notes matching 'meeting'
	// Total notes after update: 2
}

func TestNotesManager_Integration(t *testing.T) {
	// Create a temporary file for testing
	tmpDir, err := os.MkdirTemp("", "notes_test")
	if err != nil {
		t.Fatal(err)
	}
	defer os.RemoveAll(tmpDir)

	notesFile := filepath.Join(tmpDir, "test_notes.json")
	nm := notes.NewNotesManager(notesFile)

	// Test adding notes
	err = nm.AddNote("Test: This is a test note")
	if err != nil {
		t.Errorf("Failed to add note: %v", err)
	}

	// Test listing notes
	notesList, err := nm.ListNotes()
	if err != nil {
		t.Errorf("Failed to list notes: %v", err)
	}

	if len(notesList) != 1 {
		t.Errorf("Expected 1 note, got %d", len(notesList))
	}

	// Test getting a specific note
	note, err := nm.GetNote("Test")
	if err != nil {
		t.Errorf("Failed to get note: %v", err)
	}

	if note.Content != "This is a test note" {
		t.Errorf("Expected content 'This is a test note', got '%s'", note.Content)
	}

	// Test updating a note
	err = nm.UpdateNote("Test", "Updated test note content")
	if err != nil {
		t.Errorf("Failed to update note: %v", err)
	}

	// Verify the update
	updatedNote, err := nm.GetNote("Test")
	if err != nil {
		t.Errorf("Failed to get updated note: %v", err)
	}

	if updatedNote.Content != "Updated test note content" {
		t.Errorf("Expected updated content, got '%s'", updatedNote.Content)
	}

	// Test deleting a note
	err = nm.DeleteNote("Test")
	if err != nil {
		t.Errorf("Failed to delete note: %v", err)
	}

	// Verify deletion
	notesList, err = nm.ListNotes()
	if err != nil {
		t.Errorf("Failed to list notes after deletion: %v", err)
	}

	if len(notesList) != 0 {
		t.Errorf("Expected 0 notes after deletion, got %d", len(notesList))
	}
}
