// Package notes provides a simple note-taking library
package notes

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"
)

// Note represents a single note with title and content
type Note struct {
	Title     string    `json:"title"`
	Content   string    `json:"content"`
	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

// NotesManager handles note operations
type NotesManager struct {
	filePath string
}

// NewNotesManager creates a new notes manager with the specified file path
func NewNotesManager(filePath string) *NotesManager {
	if filePath == "" {
		home, _ := os.UserHomeDir()
		filePath = filepath.Join(home, ".notes.json")
	}
	return &NotesManager{filePath: filePath}
}

// NewDefaultNotesManager creates a new notes manager with default file path
func NewDefaultNotesManager() *NotesManager {
	return NewNotesManager("")
}

// LoadNotes loads all notes from the file
func (nm *NotesManager) LoadNotes() ([]Note, error) {
	data, err := os.ReadFile(nm.filePath)
	if err != nil {
		if os.IsNotExist(err) {
			return []Note{}, nil
		}
		return nil, fmt.Errorf("failed to read notes file: %w", err)
	}

	var notes []Note
	if err := json.Unmarshal(data, &notes); err != nil {
		return nil, fmt.Errorf("failed to parse notes file: %w", err)
	}

	return notes, nil
}

// SaveNotes saves all notes to the file
func (nm *NotesManager) SaveNotes(notes []Note) error {
	// Create directory if it doesn't exist
	dir := filepath.Dir(nm.filePath)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return fmt.Errorf("failed to create directory: %w", err)
	}

	data, err := json.MarshalIndent(notes, "", "  ")
	if err != nil {
		return fmt.Errorf("failed to marshal notes: %w", err)
	}

	if err := os.WriteFile(nm.filePath, data, 0644); err != nil {
		return fmt.Errorf("failed to write notes file: %w", err)
	}

	return nil
}

// AddNote adds a new note with the given text (format: "title: content")
func (nm *NotesManager) AddNote(text string) error {
	parts := strings.SplitN(text, ":", 2)
	title := strings.TrimSpace(parts[0])
	content := ""
	if len(parts) > 1 {
		content = strings.TrimSpace(parts[1])
	}

	if title == "" {
		return fmt.Errorf("note title cannot be empty")
	}

	notes, err := nm.LoadNotes()
	if err != nil {
		return err
	}

	// Check if title already exists
	for _, n := range notes {
		if n.Title == title {
			return fmt.Errorf("note with title '%s' already exists", title)
		}
	}

	now := time.Now()
	newNote := Note{
		Title:     title,
		Content:   content,
		CreatedAt: now,
		UpdatedAt: now,
	}

	notes = append(notes, newNote)
	return nm.SaveNotes(notes)
}

// AddNoteWithTitleAndContent adds a new note with separate title and content
func (nm *NotesManager) AddNoteWithTitleAndContent(title, content string) error {
	if title == "" {
		return fmt.Errorf("note title cannot be empty")
	}

	notes, err := nm.LoadNotes()
	if err != nil {
		return err
	}

	// Check if title already exists
	for _, n := range notes {
		if n.Title == title {
			return fmt.Errorf("note with title '%s' already exists", title)
		}
	}

	now := time.Now()
	newNote := Note{
		Title:     title,
		Content:   content,
		CreatedAt: now,
		UpdatedAt: now,
	}

	notes = append(notes, newNote)
	return nm.SaveNotes(notes)
}

// UpdateNote updates an existing note's content
func (nm *NotesManager) UpdateNote(title, newContent string) error {
	notes, err := nm.LoadNotes()
	if err != nil {
		return err
	}

	for i, n := range notes {
		if n.Title == title {
			notes[i].Content = newContent
			notes[i].UpdatedAt = time.Now()
			return nm.SaveNotes(notes)
		}
	}

	return fmt.Errorf("note with title '%s' not found", title)
}

// GetNote retrieves a specific note by title
func (nm *NotesManager) GetNote(title string) (*Note, error) {
	notes, err := nm.LoadNotes()
	if err != nil {
		return nil, err
	}

	for _, n := range notes {
		if n.Title == title {
			return &n, nil
		}
	}

	return nil, fmt.Errorf("note with title '%s' not found", title)
}

// DeleteNote deletes a note by title
func (nm *NotesManager) DeleteNote(title string) error {
	notes, err := nm.LoadNotes()
	if err != nil {
		return err
	}

	newNotes := []Note{}
	found := false

	for _, n := range notes {
		if n.Title != title {
			newNotes = append(newNotes, n)
		} else {
			found = true
		}
	}

	if !found {
		return fmt.Errorf("note with title '%s' not found", title)
	}

	return nm.SaveNotes(newNotes)
}

// ListNotes returns all notes
func (nm *NotesManager) ListNotes() ([]Note, error) {
	return nm.LoadNotes()
}

// SearchNotes searches for notes containing the given query in title or content
func (nm *NotesManager) SearchNotes(query string) ([]Note, error) {
	notes, err := nm.LoadNotes()
	if err != nil {
		return nil, err
	}

	var results []Note
	queryLower := strings.ToLower(query)

	for _, note := range notes {
		if strings.Contains(strings.ToLower(note.Title), queryLower) ||
			strings.Contains(strings.ToLower(note.Content), queryLower) {
			results = append(results, note)
		}
	}

	return results, nil
}

// GetNotesCount returns the total number of notes
func (nm *NotesManager) GetNotesCount() (int, error) {
	notes, err := nm.LoadNotes()
	if err != nil {
		return 0, err
	}
	return len(notes), nil
}

// BackupNotes creates a backup of the notes file
func (nm *NotesManager) BackupNotes(backupPath string) error {
	if backupPath == "" {
		home, _ := os.UserHomeDir()
		timestamp := time.Now().Format("20060102_150405")
		backupPath = filepath.Join(home, fmt.Sprintf(".notes_backup_%s.json", timestamp))
	}

	data, err := os.ReadFile(nm.filePath)
	if err != nil {
		return fmt.Errorf("failed to read notes file for backup: %w", err)
	}

	// Create backup directory if it doesn't exist
	dir := filepath.Dir(backupPath)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return fmt.Errorf("failed to create backup directory: %w", err)
	}

	if err := os.WriteFile(backupPath, data, 0644); err != nil {
		return fmt.Errorf("failed to write backup file: %w", err)
	}

	return nil
}

// ImportNotes imports notes from another file
func (nm *NotesManager) ImportNotes(importPath string, merge bool) error {
	importData, err := os.ReadFile(importPath)
	if err != nil {
		return fmt.Errorf("failed to read import file: %w", err)
	}

	var importedNotes []Note
	if err := json.Unmarshal(importData, &importedNotes); err != nil {
		return fmt.Errorf("failed to parse import file: %w", err)
	}

	if !merge {
		// Replace all notes
		return nm.SaveNotes(importedNotes)
	}

	// Merge with existing notes
	existingNotes, err := nm.LoadNotes()
	if err != nil {
		return err
	}

	// Create a map for quick lookup of existing titles
	existingTitles := make(map[string]bool)
	for _, note := range existingNotes {
		existingTitles[note.Title] = true
	}

	// Add imported notes that don't conflict
	for _, note := range importedNotes {
		if !existingTitles[note.Title] {
			existingNotes = append(existingNotes, note)
		}
	}

	return nm.SaveNotes(existingNotes)
}
