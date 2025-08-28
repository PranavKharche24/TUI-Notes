# Makefile for Terminal Notes
.PHONY: build install uninstall clean test rpm deb package help run

# Variables
APP_NAME := notes
BINARY_NAME := notes
VERSION := 1.0.0
RELEASE := 1

# Build flags
BUILD_FLAGS := -ldflags="-s -w -X main.Version=$(VERSION)"
BUILD_DIR := ./build
DIST_DIR := ./dist

# RPM specific variables
RPM_BUILD_DIR := $(HOME)/rpmbuild
SPEC_FILE := terminal-notes.spec

# Default target
.DEFAULT_GOAL := help

## Build the application
build:
	@echo "🔨 Building $(APP_NAME)..."
	@mkdir -p $(BUILD_DIR)
	go build $(BUILD_FLAGS) -o $(BUILD_DIR)/$(BINARY_NAME) main.go
	@echo "✅ Build complete: $(BUILD_DIR)/$(BINARY_NAME)"

## Build for multiple architectures
build-all:
	@echo "🔨 Building for multiple architectures..."
	@mkdir -p $(BUILD_DIR)
	
	# Linux AMD64
	GOOS=linux GOARCH=amd64 go build $(BUILD_FLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-linux-amd64 main.go
	
	# Linux ARM64
	GOOS=linux GOARCH=arm64 go build $(BUILD_FLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-linux-arm64 main.go
	
	# macOS AMD64
	GOOS=darwin GOARCH=amd64 go build $(BUILD_FLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-darwin-amd64 main.go
	
	# macOS ARM64 (Apple Silicon)
	GOOS=darwin GOARCH=arm64 go build $(BUILD_FLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-darwin-arm64 main.go
	
	# Windows AMD64
	GOOS=windows GOARCH=amd64 go build $(BUILD_FLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-windows-amd64.exe main.go
	
	@echo "✅ Multi-architecture build complete"
	@ls -la $(BUILD_DIR)/

## Install the application system-wide (requires sudo)
install: build
	@echo "📦 Installing $(APP_NAME) system-wide..."
	sudo ./install.sh

## Uninstall the application (requires sudo)
uninstall:
	@echo "🗑️ Uninstalling $(APP_NAME)..."
	sudo ./install.sh --uninstall

## Run tests
test:
	@echo "🧪 Running tests..."
	go test -v ./pkg/notes/

## Run tests with coverage
test-coverage:
	@echo "🧪 Running tests with coverage..."
	go test -v -cover -coverprofile=coverage.out ./pkg/notes/
	go tool cover -html=coverage.out -o coverage.html
	@echo "Coverage report generated: coverage.html"

## Benchmark tests
benchmark:
	@echo "⚡ Running benchmarks..."
	go test -bench=. ./pkg/notes/

## Create RPM package
rpm: build
	@echo "📦 Creating RPM package..."
	@mkdir -p $(RPM_BUILD_DIR)/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
	@mkdir -p $(DIST_DIR)
	
	# Clean any existing source directory
	@rm -rf $(RPM_BUILD_DIR)/BUILD/terminal-notes-$(VERSION)
	
	# Create source directory and copy files
	@mkdir -p /tmp/terminal-notes-$(VERSION)
	@cp -r * /tmp/terminal-notes-$(VERSION)/ 2>/dev/null || true
	@rm -rf /tmp/terminal-notes-$(VERSION)/.git /tmp/terminal-notes-$(VERSION)/build /tmp/terminal-notes-$(VERSION)/dist 2>/dev/null || true
	
	# Create source tarball
	@cd /tmp && tar -czf $(RPM_BUILD_DIR)/SOURCES/terminal-notes-$(VERSION).tar.gz terminal-notes-$(VERSION)/
	@rm -rf /tmp/terminal-notes-$(VERSION)
	
	# Copy spec file
	@cp $(SPEC_FILE) $(RPM_BUILD_DIR)/SPECS/
	
	# Build RPM with specific macros
	@rpmbuild --define "_topdir $(RPM_BUILD_DIR)" \
		--define "_builddir %{_topdir}/BUILD" \
		--define "_rpmdir %{_topdir}/RPMS" \
		--define "_sourcedir %{_topdir}/SOURCES" \
		--define "_specdir %{_topdir}/SPECS" \
		--define "_srcrpmdir %{_topdir}/SRPMS" \
		--define "debug_package %{nil}" \
		-ba $(RPM_BUILD_DIR)/SPECS/$(SPEC_FILE)
	
	# Copy RPM to dist directory
	@cp $(RPM_BUILD_DIR)/RPMS/x86_64/terminal-notes-$(VERSION)-$(RELEASE).*.x86_64.rpm $(DIST_DIR)/ 2>/dev/null || \
	 cp $(RPM_BUILD_DIR)/RPMS/x86_64/terminal-notes-$(VERSION)-$(RELEASE).x86_64.rpm $(DIST_DIR)/ 2>/dev/null || true
	@echo "✅ RPM package created in $(DIST_DIR)/"

## Create DEB package (requires fpm)
deb: build
	@echo "📦 Creating DEB package..."
	@mkdir -p $(DIST_DIR)
	
	@if ! command -v fpm > /dev/null; then \
		echo "❌ fpm is required to create DEB packages"; \
		echo "Install with: gem install fpm"; \
		exit 1; \
	fi
	
	fpm -s dir -t deb \
		--name terminal-notes \
		--version $(VERSION) \
		--iteration $(RELEASE) \
		--description "A simple command-line note-taking application" \
		--url "https://github.com/PranavKharche24/notes" \
		--maintainer "Pranav Kharche <pranavkharche24@example.com>" \
		--license "MIT" \
		--architecture x86_64 \
		--depends "libc6" \
		--after-install postinst.sh \
		--after-remove postrm.sh \
		--package $(DIST_DIR) \
		$(BUILD_DIR)/$(BINARY_NAME)=/usr/local/bin/$(BINARY_NAME)
	
	@echo "✅ DEB package created in $(DIST_DIR)/"

## Create all packages
package: clean build-all rpm
	@echo "📦 Creating all packages..."
	@if command -v fpm > /dev/null; then \
		$(MAKE) deb; \
	else \
		echo "⚠️  Skipping DEB package (fpm not installed)"; \
	fi
	@echo "✅ All packages created in $(DIST_DIR)/"

## Create release tarball
tarball: build-all
	@echo "📦 Creating release tarball..."
	@mkdir -p $(DIST_DIR)
	@tar -czf $(DIST_DIR)/$(APP_NAME)-$(VERSION).tar.gz \
		-C $(BUILD_DIR) \
		$(BINARY_NAME)-linux-amd64 \
		$(BINARY_NAME)-linux-arm64 \
		$(BINARY_NAME)-darwin-amd64 \
		$(BINARY_NAME)-darwin-arm64 \
		$(BINARY_NAME)-windows-amd64.exe
	@echo "✅ Release tarball created: $(DIST_DIR)/$(APP_NAME)-$(VERSION).tar.gz"

## Run the application
run: build
	@echo "🚀 Running $(APP_NAME)..."
	@$(BUILD_DIR)/$(BINARY_NAME) help

## Run the application with arguments
run-with-args: build
	@echo "🚀 Running $(APP_NAME) with arguments: $(ARGS)"
	@$(BUILD_DIR)/$(BINARY_NAME) $(ARGS)

## Format code
fmt:
	@echo "🎨 Formatting code..."
	go fmt ./...

## Lint code
lint:
	@echo "🔍 Linting code..."
	@if command -v golangci-lint > /dev/null; then \
		golangci-lint run; \
	else \
		echo "⚠️  golangci-lint not found, using go vet instead"; \
		go vet ./...; \
	fi

## Tidy dependencies
tidy:
	@echo "🧹 Tidying dependencies..."
	go mod tidy

## Update dependencies
update:
	@echo "⬆️  Updating dependencies..."
	go get -u ./...
	go mod tidy

## Generate documentation
docs:
	@echo "📚 Generating documentation..."
	@if command -v godoc > /dev/null; then \
		echo "Documentation server available at: http://localhost:6060/pkg/github.com/PranavKharche24/notes/"; \
		godoc -http=:6060; \
	else \
		echo "⚠️  godoc not installed. Install with: go install golang.org/x/tools/cmd/godoc@latest"; \
	fi

## Clean build artifacts
clean:
	@echo "🧹 Cleaning build artifacts..."
	rm -rf $(BUILD_DIR)
	rm -rf $(DIST_DIR)
	rm -f coverage.out coverage.html
	rm -rf $(RPM_BUILD_DIR)
	@echo "✅ Clean complete"

## Setup development environment
dev-setup:
	@echo "🛠️  Setting up development environment..."
	go mod tidy
	@if ! command -v golangci-lint > /dev/null; then \
		echo "Installing golangci-lint..."; \
		go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest; \
	fi
	@if ! command -v godoc > /dev/null; then \
		echo "Installing godoc..."; \
		go install golang.org/x/tools/cmd/godoc@latest; \
	fi
	@echo "✅ Development environment ready"

## Show version information
version:
	@echo "$(APP_NAME) version $(VERSION)-$(RELEASE)"

## Quick start guide
quickstart:
	@echo "🚀 Terminal Notes Quick Start"
	@echo ""
	@echo "1. Build: make build"
	@echo "2. Install: make install"
	@echo "3. Use: notes add 'My First Note: This is my first note'"
	@echo "4. List: notes list"
	@echo "5. View: notes view 'My First Note'"
	@echo ""
	@echo "For library usage in Go projects:"
	@echo "import \"github.com/PranavKharche24/notes/pkg/notes\""
	@echo ""
	@echo "See examples/ directory for integration examples"

## Show help
help:
	@echo "🗒️  Terminal Notes - Build System"
	@echo ""
	@echo "Available targets:"
	@awk '/^[a-zA-Z\-\_0-9]+:/ { \
		helpMessage = match(lastLine, /^## (.*)/); \
		if (helpMessage) { \
			helpCommand = substr($$1, 0, index($$1, ":")-1); \
			helpMessage = substr(lastLine, RSTART + 3, RLENGTH); \
			printf "  %-20s %s\n", helpCommand, helpMessage; \
		} \
	} \
	{ lastLine = $$0 }' $(MAKEFILE_LIST)
	@echo ""
	@echo "Usage examples:"
	@echo "  make build              # Build the application"
	@echo "  make install            # Install system-wide (requires sudo)"
	@echo "  make test               # Run tests"
	@echo "  make rpm                # Create RPM package"
	@echo "  make run ARGS='list'    # Run with arguments"
	@echo ""
