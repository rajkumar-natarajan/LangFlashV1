#!/bin/bash

# LangFlash Build and Deployment Script
# This script automates the build process for LangFlash iOS app

set -e  # Exit on any error

# Configuration
APP_NAME="LangFlash"
SCHEME_NAME="LangFlash"
BUNDLE_ID="com.yourcompany.langflash"
PROJECT_DIR="$(pwd)"
BUILD_DIR="$PROJECT_DIR/build"
ARCHIVE_PATH="$BUILD_DIR/$APP_NAME.xcarchive"
IPA_PATH="$BUILD_DIR/$APP_NAME.ipa"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️ $1${NC}"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check Xcode
    if ! command -v xcodebuild &> /dev/null; then
        print_error "Xcode command line tools not found. Please install Xcode."
        exit 1
    fi
    print_success "Xcode found: $(xcodebuild -version | head -1)"
    
    # Check project file
    if [ ! -f "$APP_NAME.xcodeproj/project.pbxproj" ]; then
        print_error "Xcode project not found. Please run this script from the project root."
        exit 1
    fi
    print_success "Project file found"
    
    # Check iOS Simulator
    if ! xcrun simctl list devices | grep -q "iPhone"; then
        print_warning "No iOS simulators found. Install iOS Simulator for testing."
    else
        print_success "iOS Simulator available"
    fi
}

# Clean build directory
clean_build() {
    print_header "Cleaning Build Directory"
    
    if [ -d "$BUILD_DIR" ]; then
        rm -rf "$BUILD_DIR"
        print_success "Removed old build directory"
    fi
    
    mkdir -p "$BUILD_DIR"
    print_success "Created clean build directory: $BUILD_DIR"
}

# Run tests
run_tests() {
    print_header "Running Unit Tests"
    
    print_info "Running tests for iOS Simulator..."
    
    if xcodebuild test \
        -project "$APP_NAME.xcodeproj" \
        -scheme "$SCHEME_NAME" \
        -destination "platform=iOS Simulator,name=iPhone 15,OS=latest" \
        -quiet; then
        print_success "All tests passed"
    else
        print_error "Tests failed. Please fix issues before building."
        exit 1
    fi
}

# Build for simulator
build_simulator() {
    print_header "Building for iOS Simulator"
    
    print_info "Building for iPhone simulator..."
    
    if xcodebuild build \
        -project "$APP_NAME.xcodeproj" \
        -scheme "$SCHEME_NAME" \
        -destination "platform=iOS Simulator,name=iPhone 15,OS=latest" \
        -configuration Debug \
        -quiet; then
        print_success "Simulator build completed"
    else
        print_error "Simulator build failed"
        exit 1
    fi
}

# Archive for device
archive_app() {
    print_header "Creating Archive"
    
    print_info "Archiving for iOS device..."
    
    if xcodebuild archive \
        -project "$APP_NAME.xcodeproj" \
        -scheme "$SCHEME_NAME" \
        -destination "generic/platform=iOS" \
        -archivePath "$ARCHIVE_PATH" \
        -configuration Release \
        -quiet; then
        print_success "Archive created: $ARCHIVE_PATH"
    else
        print_error "Archive failed"
        exit 1
    fi
}

# Export IPA
export_ipa() {
    print_header "Exporting IPA"
    
    # Create export options plist
    cat > "$BUILD_DIR/export_options.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>teamID</key>
    <string>YOUR_TEAM_ID</string>
    <key>provisioningProfiles</key>
    <dict>
        <key>$BUNDLE_ID</key>
        <string>YOUR_PROVISIONING_PROFILE</string>
    </dict>
</dict>
</plist>
EOF
    
    print_info "Exporting IPA for development distribution..."
    
    if xcodebuild -exportArchive \
        -archivePath "$ARCHIVE_PATH" \
        -exportPath "$BUILD_DIR" \
        -exportOptionsPlist "$BUILD_DIR/export_options.plist" \
        -quiet; then
        print_success "IPA exported successfully"
        
        # Find the generated IPA
        IPA_FILE=$(find "$BUILD_DIR" -name "*.ipa" | head -1)
        if [ -n "$IPA_FILE" ]; then
            print_success "IPA location: $IPA_FILE"
        fi
    else
        print_warning "IPA export failed (this is expected without proper code signing setup)"
        print_info "Archive is still available for manual export: $ARCHIVE_PATH"
    fi
}

# Validate project structure
validate_project() {
    print_header "Validating Project Structure"
    
    # Check required files
    local required_files=(
        "LangFlash/LangFlashApp.swift"
        "LangFlash/ContentView.swift"
        "LangFlash/Models/FlashcardModels.swift"
        "LangFlash/Models/VocabularyData.swift"
        "LangFlash/ViewModels/AppModel.swift"
        "LangFlash/Views/HomeView.swift"
        "LangFlash/Views/FlashcardView.swift"
        "LangFlash/Info.plist"
    )
    
    for file in "${required_files[@]}"; do
        if [ -f "$file" ]; then
            print_success "Found: $file"
        else
            print_error "Missing: $file"
            exit 1
        fi
    done
    
    # Check vocabulary data
    local card_count=$(grep -c "Flashcard(" LangFlash/Models/VocabularyData.swift)
    if [ "$card_count" -ge 500 ]; then
        print_success "Vocabulary data: $card_count flashcards found"
    else
        print_error "Insufficient vocabulary data: only $card_count flashcards found (expected 500+)"
        exit 1
    fi
    
    # Check asset catalog
    if [ -d "LangFlash/Assets.xcassets" ]; then
        print_success "Asset catalog found"
    else
        print_error "Asset catalog missing"
        exit 1
    fi
}

# Generate project report
generate_report() {
    print_header "Generating Project Report"
    
    local report_file="$BUILD_DIR/build_report.txt"
    
    cat > "$report_file" << EOF
LangFlash Build Report
Generated: $(date)
=====================================

Project Structure:
- Source files: $(find LangFlash -name "*.swift" | wc -l) Swift files
- Models: $(find LangFlash/Models -name "*.swift" | wc -l) files
- Views: $(find LangFlash/Views -name "*.swift" | wc -l) files
- ViewModels: $(find LangFlash/ViewModels -name "*.swift" | wc -l) files

Vocabulary Data:
- Total flashcards: $(grep -c "Flashcard(" LangFlash/Models/VocabularyData.swift)
- Languages: $(grep -c "static let.*Deck" LangFlash/Models/VocabularyData.swift)

Build Configuration:
- Xcode Version: $(xcodebuild -version | head -1)
- iOS Deployment Target: 17.0
- Swift Version: 5.9
- Bundle Identifier: $BUNDLE_ID

Files Generated:
- Archive: $ARCHIVE_PATH
- Build Directory: $BUILD_DIR

Next Steps:
1. Open archive in Xcode Organizer for App Store submission
2. Update provisioning profiles and certificates for distribution
3. Configure App Store Connect metadata
4. Submit for App Store review

For detailed deployment instructions, see DEPLOYMENT.md
EOF
    
    print_success "Build report generated: $report_file"
    
    # Display summary
    print_info "Build Summary:"
    echo "  • Source files: $(find LangFlash -name "*.swift" | wc -l) Swift files"
    echo "  • Vocabulary: $(grep -c "Flashcard(" LangFlash/Models/VocabularyData.swift) flashcards"
    echo "  • Archive: $(basename "$ARCHIVE_PATH")"
}

# Help function
show_help() {
    echo "LangFlash Build Script"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help          Show this help message"
    echo "  -t, --test-only     Run tests only (skip build)"
    echo "  -s, --simulator     Build for simulator only"
    echo "  -a, --archive       Create archive for App Store"
    echo "  -f, --full          Full build (test + simulator + archive)"
    echo "  -v, --validate      Validate project structure only"
    echo ""
    echo "Examples:"
    echo "  $0 --test-only      # Run tests"
    echo "  $0 --simulator      # Build for simulator"
    echo "  $0 --full           # Complete build process"
    echo ""
}

# Main execution
main() {
    local action="full"
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -t|--test-only)
                action="test"
                shift
                ;;
            -s|--simulator)
                action="simulator"
                shift
                ;;
            -a|--archive)
                action="archive"
                shift
                ;;
            -f|--full)
                action="full"
                shift
                ;;
            -v|--validate)
                action="validate"
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    print_header "LangFlash Build Script"
    print_info "Action: $action"
    echo ""
    
    # Always check prerequisites and validate
    check_prerequisites
    validate_project
    
    case $action in
        test)
            run_tests
            ;;
        simulator)
            clean_build
            build_simulator
            ;;
        archive)
            clean_build
            archive_app
            export_ipa
            generate_report
            ;;
        full)
            clean_build
            run_tests
            build_simulator
            archive_app
            export_ipa
            generate_report
            ;;
        validate)
            print_success "Project validation completed"
            ;;
    esac
    
    print_header "Build Complete!"
    print_success "LangFlash build process finished successfully"
    
    if [ "$action" = "full" ] || [ "$action" = "archive" ]; then
        print_info "Next steps:"
        echo "  1. Open Xcode and go to Window > Organizer"
        echo "  2. Select your archive and click 'Distribute App'"
        echo "  3. Choose distribution method (App Store Connect)"
        echo "  4. Follow the deployment guide in DEPLOYMENT.md"
    fi
}

# Run main function with all arguments
main "$@"
