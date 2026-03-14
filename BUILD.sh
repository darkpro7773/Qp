#!/bin/bash

# Q+ Build Script
# Complete build system for Q+ toolchain

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BUILD_DIR="build"
INSTALL_DIR="/usr/local"
PREFIX="${INSTALL_DIR}"
BUILD_TYPE="release"
PARALLEL_JOBS=$(nproc)

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --debug)
            BUILD_TYPE="debug"
            shift
            ;;
        --prefix=*)
            PREFIX="${1#*=}"
            shift
            ;;
        --jobs=*)
            PARALLEL_JOBS="${1#*=}"
            shift
            ;;
        --clean)
            echo -e "${BLUE}Cleaning build directory...${NC}"
            rm -rf $BUILD_DIR
            exit 0
            ;;
        --help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --debug      Build in debug mode"
            echo "  --prefix=DIR Install to DIR (default: /usr/local)"
            echo "  --jobs=N     Use N parallel jobs (default: nproc)"
            echo "  --clean      Clean build directory"
            echo "  --help       Show this help"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

echo -e "${BLUE}Building Q+ Toolchain${NC}"
echo "Build Type: $BUILD_TYPE"
echo "Install Prefix: $PREFIX"
echo "Parallel Jobs: $PARALLEL_JOBS"
echo ""

# Create build directory
mkdir -p $BUILD_DIR
cd $BUILD_DIR

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check dependencies
echo -e "${BLUE}Checking dependencies...${NC}"

# Check for Rust
if ! command_exists rustc; then
    echo -e "${RED}Error: Rust is not installed. Please install Rust first.${NC}"
    echo "Visit https://rustup.rs/ for installation instructions."
    exit 1
fi

# Check for LLVM
if ! command_exists clang; then
    echo -e "${RED}Error: LLVM/Clang is not installed.${NC}"
    echo "Please install LLVM development packages:"
    echo "  Ubuntu/Debian: sudo apt-get install llvm-14 clang-14 lld-14"
    echo "  Fedora: sudo dnf install llvm clang lld"
    echo "  macOS: brew install llvm"
    exit 1
fi

# Check for QEMU (for testing)
if ! command_exists qemu-system-x86_64; then
    echo -e "${YELLOW}Warning: QEMU is not installed. Cannot run kernel tests.${NC}"
fi

# Check for Git
if ! command_exists git; then
    echo -e "${RED}Error: Git is not installed.${NC}"
    exit 1
fi

echo -e "${GREEN}All dependencies found!${NC}"
echo ""

# Build compiler
echo -e "${BLUE}Building Q+ Compiler...${NC}"
cd ../compiler
if [ "$BUILD_TYPE" = "release" ]; then
    cargo build --release
else
    cargo build
fi

# Build AI engine
echo -e "${BLUE}Building Q+ AI Engine...${NC}"
cd ../ai
if [ "$BUILD_TYPE" = "release" ]; then
    cargo build --release
else
    cargo build
fi

# Build IDE
echo -e "${BLUE}Building Q+ IDE...${NC}"
cd ../ide
if [ "$BUILD_TYPE" = "release" ]; then
    cargo build --release
else
    cargo build
fi

cd ..

# Create installation directories
echo -e "${BLUE}Creating installation directories...${NC}"
sudo mkdir -p $PREFIX/bin
sudo mkdir -p $PREFIX/lib/qplus
sudo mkdir -p $PREFIX/include/qplus
sudo mkdir -p $PREFIX/share/qplus/examples
sudo mkdir -p $PREFIX/share/qplus/stdlib
sudo mkdir -p $PREFIX/share/qplus/templates
sudo mkdir -p $PREFIX/share/man/man1

# Install compiler
echo -e "${BLUE}Installing Q+ Compiler...${NC}"
if [ "$BUILD_TYPE" = "release" ]; then
    sudo cp compiler/target/release/qpc $PREFIX/bin/
    sudo cp compiler/target/release/libqpc_compiler.a $PREFIX/lib/qplus/
else
    sudo cp compiler/target/debug/qpc $PREFIX/bin/
    sudo cp compiler/target/debug/libqpc_compiler.a $PREFIX/lib/qplus/
fi

# Install AI engine
echo -e "${BLUE}Installing Q+ AI Engine...${NC}"
if [ "$BUILD_TYPE" = "release" ]; then
    sudo cp ai/target/release/libqplus_ai.a $PREFIX/lib/qplus/
else
    sudo cp ai/target/debug/libqplus_ai.a $PREFIX/lib/qplus/
fi

# Install IDE
echo -e "${BLUE}Installing Q+ IDE...${NC}"
if [ "$BUILD_TYPE" = "release" ]; then
    sudo cp ide/target/release/qide $PREFIX/bin/
else
    sudo cp ide/target/debug/qide $PREFIX/bin/
fi

# Install standard library
echo -e "${BLUE}Installing Standard Library...${NC}"
sudo cp -r stdlib/* $PREFIX/share/qplus/stdlib/

# Install examples
echo -e "${BLUE}Installing Examples...${NC}"
sudo cp -r examples/* $PREFIX/share/qplus/examples/

# Install templates
echo -e "${BLUE}Installing Project Templates...${NC}"
sudo cp -r templates/* $PREFIX/share/qplus/templates/ 2>/dev/null || true

# Install linker script
echo -e "${BLUE}Installing Linker Script...${NC}"
sudo cp linker.ld $PREFIX/share/qplus/

# Install man pages
echo -e "${BLUE}Installing Man Pages...${NC}"
sudo cp docs/*.1 $PREFIX/share/man/man1/ 2>/dev/null || true

# Update mandb
sudo mandb -q 2>/dev/null || true

# Create configuration file
echo -e "${BLUE}Creating configuration...${NC}"
sudo mkdir -p /etc/qplus
sudo tee /etc/qplus/config.toml > /dev/null <<EOF
[general]
default_target = "x86_64-unknown-none"
default_build_type = "release"
auto_save = true

[compiler]
optimization_level = 2
debug_info = true
warnings_as_errors = false

[ai]
enabled = true
model_path = "/usr/share/qplus/models"
cache_size = 1000

[ide]
theme = "dark"
font_size = 12
tab_size = 4
show_line_numbers = true
EOF

# Set up environment variables
echo -e "${BLUE}Setting up environment...${NC}"
if ! grep -q "QPLUS_HOME" /etc/environment; then
    echo "QPLUS_HOME=$PREFIX/share/qplus" | sudo tee -a /etc/environment
    echo "QPLUS_PATH=$PREFIX/bin:\$QPLUS_HOME/bin" | sudo tee -a /etc/environment
fi

# Create desktop entry for IDE
echo -e "${BLUE}Creating desktop entry...${NC}"
sudo tee /usr/share/applications/qide.desktop > /dev/null <<EOF
[Desktop Entry]
Name=Q+ IDE
Comment=Q+ Programming Language IDE
Exec=$PREFIX/bin/qide %F
Icon=$PREFIX/share/qplus/icons/qide.png
Terminal=false
Type=Application
Categories=Development;IDE;
MimeType=text/x-qplus;
StartupNotify=true
EOF

# Install icon (if available)
if [ -f "assets/qide.png" ]; then
    sudo mkdir -p $PREFIX/share/icons/hicolor/256x256/apps
    sudo cp assets/qide.png $PREFIX/share/icons/hicolor/256x256/apps/
fi

# Run tests
echo -e "${BLUE}Running tests...${NC}"
cd ../compiler
cargo test --release

cd ../ai
cargo test --release

cd ../ide
cargo test --release

# Build examples
echo -e "${BLUE}Building examples...${NC}"
cd ../examples
for example in *.q+; do
    echo "Building $example..."
    $PREFIX/bin/qpc build "$example"
done

# Create documentation
echo -e "${BLUE}Generating documentation...${NC}"
cd ..
if command_exists cargo-doc; then
    cd compiler
    cargo doc --release --no-deps
    sudo cp -r target/doc $PREFIX/share/qplus/compiler-doc
    
    cd ../ai
    cargo doc --release --no-deps
    sudo cp -r target/doc $PREFIX/share/qplus/ai-doc
    
    cd ../ide
    cargo doc --release --no-deps
    sudo cp -r target/doc $PREFIX/share/qplus/ide-doc
fi

# Print summary
echo ""
echo -e "${GREEN}Q+ Toolchain installation complete!${NC}"
echo ""
echo "Installed components:"
echo "  - Q+ Compiler: $PREFIX/bin/qpc"
echo "  - Q+ IDE: $PREFIX/bin/qide"
echo "  - Standard Library: $PREFIX/share/qplus/stdlib"
echo "  - Examples: $PREFIX/share/qplus/examples"
echo "  - Documentation: $PREFIX/share/qplus/*-doc"
echo ""
echo "Quick start:"
echo "  qide                    # Launch IDE"
echo "  qpc build hello.q+      # Compile Q+ code"
echo "  qpc run hello.q+        # Compile and run in QEMU"
echo ""
echo "Documentation:"
echo "  man qpc                 # Compiler manual"
echo "  man qide                # IDE manual"
echo "  https://docs.qplus-lang.org  # Online documentation"
echo ""
echo -e "${YELLOW}Note: You may need to restart your shell for environment changes to take effect.${NC}"

# Ask if user wants to test installation
echo ""
read -p "Would you like to test the installation? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}Testing installation...${NC}"
    
    # Test compiler
    if command_exists qpc; then
        echo -e "${GREEN}✓ Q+ Compiler is accessible${NC}"
    else
        echo -e "${RED}✗ Q+ Compiler not found in PATH${NC}"
    fi
    
    # Test IDE
    if command_exists qide; then
        echo -e "${GREEN}✓ Q+ IDE is accessible${NC}"
    else
        echo -e "${RED}✗ Q+ IDE not found in PATH${NC}"
    fi
    
    # Test compilation
    echo -e "${BLUE}Testing compilation...${NC}"
    echo 'fn main() -> i32 { println("Hello, Q+!"); return 0; }' > /tmp/test.q+
    if qpc build /tmp/test.q+ 2>/dev/null; then
        echo -e "${GREEN}✓ Basic compilation works${NC}"
        rm -f /tmp/test.o /tmp/test.elf
    else
        echo -e "${RED}✗ Basic compilation failed${NC}"
    fi
    
    rm -f /tmp/test.q+
fi

echo ""
echo -e "${GREEN}Installation and testing complete!${NC}"
echo -e "${BLUE}Happy coding with Q+!${NC}"
