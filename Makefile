# Makefile for Git Overview Flutter project

# Default target
all: help

# Help target
test:
	@echo "Running tests..."
	@flutter test

# Clean build files
clean:
	@echo "Cleaning build files..."
	@flutter clean

# Get dependencies
get:
	@echo "Getting dependencies..."
	@flutter pub get

# Build macOS app (Debug mode)
build-macos:
	@echo "Building macOS app..."
	@flutter build macos

# Build macOS app (Release mode)
build-macos-release:
	@echo "Building macOS app (Release)..."
	@flutter build macos --release

# Build Windows app (Debug mode)
build-windows:
	@echo "Building Windows app..."
	@flutter build windows

# Build Windows app (Release mode)
build-windows-release:
	@echo "Building Windows app (Release)..."
	@flutter build windows --release

# Build all platforms
build-all: build-macos-release build-windows-release

# Create macOS .dmg installer (requires create-dmg: brew install create-dmg)
package-macos-dmg:
	@echo "Creating macOS .dmg installer..."
	@if ! command -v create-dmg &> /dev/null; then \
		echo "Error: create-dmg not found. Install it with: brew install create-dmg"; \
		exit 1; \
	fi
	@mkdir -p build/macos/Build/Products/Release/dmg
	@cp -r build/macos/Build/Products/Release/git_overview.app build/macos/Build/Products/Release/dmg/
	@create-dmg \
		--volname "Git Overview" \
		--window-pos 200 120 \
		--window-size 600 400 \
		--icon-size 100 \
		--app-drop-link 450 185 \
		"build/macos/Build/Products/Release/Git-Overview.dmg" \
		"build/macos/Build/Products/Release/dmg/git_overview.app"
	@rm -rf build/macos/Build/Products/Release/dmg
	@echo "Created: build/macos/Build/Products/Release/Git-Overview.dmg"

# Run the app on macOS
run-macos:
	@echo "Running app on macOS..."
	@flutter run -d macos

# Run the app on Windows
run-windows:
	@echo "Running app on Windows..."
	@flutter run -d windows

# Show build outputs location
show-build-outputs:
	@echo "Build outputs location:"
	@echo ""
	@echo "macOS (Debug):   build/macos/Build/Products/Debug/git_overview.app"
	@echo "macOS (Release): build/macos/Build/Products/Release/git_overview.app"
	@echo "Windows (Debug): build/windows/x64/runner/Debug/"
	@echo "Windows (Release): build/windows/x64/runner/Release/"
	@echo ""
	@echo "Note: macOS .app is the native app bundle format."
	@echo "      To create .dmg installer, run: make package-macos-dmg"

# Show help
help:
	@echo "Git Overview Flutter Project Makefile"
	@echo ""
	@echo "Available commands:"
	@echo "  make test                - Run tests"
	@echo "  make clean               - Clean build files"
	@echo "  make get                 - Get dependencies"
	@echo "  make build-macos         - Build macOS app (Debug)"
	@echo "  make build-macos-release - Build macOS app (Release)"
	@echo "  make build-windows       - Build Windows app (Debug)"
	@echo "  make build-windows-release - Build Windows app (Release)"
	@echo "  make build-all           - Build all platforms (Release)"
	@echo "  make package-macos-dmg   - Create macOS .dmg installer"
	@echo "  make run-macos           - Run app on macOS"
	@echo "  make run-windows         - Run app on Windows"
	@echo "  make show-build-outputs  - Show build outputs location"
	@echo "  make help                - Show this help message"
