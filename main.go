package main

import (
	"fmt"
	"os"
	"strings"

	"github.com/PranavKharche24/notes/pkg/notes"
)

// Version information (set during build)
var Version = "1.0.0"

// CLI wrapper around the notes library
func addNote(text string) {
	nm := notes.NewDefaultNotesManager()

	if err := nm.AddNote(text); err != nil {
		if strings.Contains(err.Error(), "already exists") {
			fmt.Println("⚠️ Note with this title already exists.")
		} else {
			fmt.Printf("❌ Error adding note: %v\n", err)
		}
		return
	}

	// Extract title from text for display
	parts := strings.SplitN(text, ":", 2)
	title := strings.TrimSpace(parts[0])
	fmt.Println("✅ Note added with title:", title)
}

func listNotes() {
	nm := notes.NewDefaultNotesManager()

	notesList, err := nm.ListNotes()
	if err != nil {
		fmt.Printf("❌ Error loading notes: %v\n", err)
		return
	}

	if len(notesList) == 0 {
		fmt.Println("No notes yet.")
		return
	}

	for _, n := range notesList {
		fmt.Printf("• %s : %s\n", n.Title, n.Content)
	}
}

func viewNote(title string) {
	nm := notes.NewDefaultNotesManager()

	note, err := nm.GetNote(title)
	if err != nil {
		fmt.Println("Note not found:", title)
		return
	}

	fmt.Printf("📌 %s\n%s\n", note.Title, note.Content)
}

func deleteNote(title string) {
	nm := notes.NewDefaultNotesManager()

	if err := nm.DeleteNote(title); err != nil {
		fmt.Println("Note not found:", title)
		return
	}

	fmt.Println("🗑️ Deleted note:", title)
}

func help() {
	fmt.Printf(`
Terminal Notes v%s - Command-line note taking application

Usage: notes [command] [arguments]

Commands:
  add <title>:<text>   Add a new note (title before ":" is required)
  list                 List all notes
  view <title>         View a note by title
  delete <title>       Delete a note by title
  help                 Show this help
  version              Show version information

Examples:
  notes add "Meeting: Team standup at 10 AM"
  notes list
  notes view "Meeting"
  notes delete "Meeting"

Notes are stored in: ~/.notes.json
For more information, see: man notes

`, Version)
}

func showVersion() {
	fmt.Printf("Terminal Notes v%s\n", Version)
}

func main() {
	if len(os.Args) < 2 {
		help()
		return
	}

	cmd := os.Args[1]
	switch cmd {
	case "add":
		if len(os.Args) < 3 {
			fmt.Println("Please provide note text with title.")
			fmt.Println("Example: notes add \"My Title: My note content\"")
			return
		}
		text := strings.Join(os.Args[2:], " ")
		addNote(text)

	case "list":
		listNotes()

	case "view":
		if len(os.Args) < 3 {
			fmt.Println("Please provide note title.")
			fmt.Println("Example: notes view \"My Title\"")
			return
		}
		viewNote(os.Args[2])

	case "delete":
		if len(os.Args) < 3 {
			fmt.Println("Please provide note title.")
			fmt.Println("Example: notes delete \"My Title\"")
			return
		}
		deleteNote(os.Args[2])

	case "help", "-h", "--help":
		help()

	case "version", "-v", "--version":
		showVersion()

	default:
		fmt.Println("Unknown command:", cmd)
		fmt.Println("Run 'notes help' for usage information.")
	}
}
