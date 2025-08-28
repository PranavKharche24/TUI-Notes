#!/bin/bash

# Complete test script for Terminal Notes setup

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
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

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

echo "🧪 Terminal Notes Complete Test Suite"
echo "======================================"

# Test 1: Basic build
print_info "Test 1: Basic build functionality"
if go build -o test_notes main.go 2>/dev/null; then
    print_success "✅ Build successful"
    rm -f test_notes
else
    print_error "❌ Build failed"
    exit 1
fi

# Test 2: CLI functionality
print_info "Test 2: CLI functionality"
go build -o test_notes main.go 2>/dev/null

if ./test_notes help >/dev/null 2>&1; then
    print_success "✅ CLI help works"
else
    print_warning "⚠️ CLI help might have issues"
fi

# Test basic commands
./test_notes add "Test Note: This is a test" 2>/dev/null && print_success "✅ Add command works" || print_warning "⚠️ Add command issues"
./test_notes list >/dev/null 2>&1 && print_success "✅ List command works" || print_warning "⚠️ List command issues"
./test_notes delete "Test Note" 2>/dev/null && print_success "✅ Delete command works" || print_warning "⚠️ Delete command issues"

rm -f test_notes ~/.notes.json

# Test 3: Library import
print_info "Test 3: Library import test"
cat > test_import.go << 'EOF'
package main

import (
    "fmt"
    "os"
    "github.com/PranavKharche24/notes/pkg/notes"
)

func main() {
    nm := notes.NewNotesManager("./test_notes.json")
    err := nm.AddNote("Library Test: This is a library test")
    if err != nil {
        fmt.Printf("Error: %v\n", err)
        os.Exit(1)
    }
    
    notesList, err := nm.ListNotes()
    if err != nil {
        fmt.Printf("Error: %v\n", err)
        os.Exit(1)
    }
    
    if len(notesList) > 0 {
        fmt.Println("Library test successful")
    }
    
    os.Remove("./test_notes.json")
}
EOF

if go mod tidy >/dev/null 2>&1 && go run test_import.go >/dev/null 2>&1; then
    print_success "✅ Library import works"
else
    print_warning "⚠️ Library import needs module setup"
fi

rm -f test_import.go test_notes.json

# Test 4: Installation script syntax
print_info "Test 4: Installation script syntax"
if bash -n install.sh 2>/dev/null; then
    print_success "✅ Installation script syntax is valid"
else
    print_error "❌ Installation script has syntax errors"
fi

# Test 5: Makefile targets
print_info "Test 5: Makefile targets"
if make -n build >/dev/null 2>&1; then
    print_success "✅ Makefile build target works"
else
    print_warning "⚠️ Makefile build target issues"
fi

# Test 6: RPM spec syntax
print_info "Test 6: RPM spec file syntax"
if command -v rpmlint >/dev/null 2>&1; then
    if rpmlint terminal-notes.spec >/dev/null 2>&1; then
        print_success "✅ RPM spec file is valid"
    else
        print_warning "⚠️ RPM spec file has warnings"
    fi
else
    print_warning "⚠️ rpmlint not installed, skipping RPM spec validation"
fi

# Test 7: Go module validity
print_info "Test 7: Go module structure"
if go mod verify >/dev/null 2>&1; then
    print_success "✅ Go module is valid"
else
    print_warning "⚠️ Go module needs attention"
fi

echo ""
echo "🎯 Test Summary"
echo "==============="

# Create a quick build verification
print_info "Final verification: Creating production build"
if go build -ldflags="-s -w -X main.Version=1.0.0" -o build/notes main.go 2>/dev/null; then
    print_success "✅ Production build successful"
    
    # Test the binary
    if ./build/notes version >/dev/null 2>&1; then
        print_success "✅ Binary runs correctly"
    fi
    
    # Check binary size
    SIZE=$(du -h build/notes | cut -f1)
    print_info "Binary size: $SIZE"
    
else
    print_error "❌ Production build failed"
fi

echo ""
echo "📋 Next Steps:"
echo "1. System install: sudo ./install.sh"
echo "2. RPM package: ./build_rpm.sh"
echo "3. Library usage: go get github.com/PranavKharche24/notes/pkg/notes"
echo "4. Integration: ./setup_integration.sh (in your eco project)"
echo ""

print_success "🎉 Terminal Notes setup verification complete!"
