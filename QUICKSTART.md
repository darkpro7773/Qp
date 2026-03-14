# Q+ Quick Start Guide

Welcome to Q+ - the professional programming language for operating systems development!

## Installation

### Prerequisites

Before installing Q+, make sure you have:

- **Rust 1.70+** (for building the toolchain)
- **LLVM/Clang 14+** (for code generation)
- **QEMU** (for testing kernels)
- **Git** (for version control)

### Quick Install (Linux/macOS)

```bash
# Clone the repository
git clone https://github.com/qplus-lang/qplus.git
cd qplus

# Run the build script
./BUILD.sh

# Or install manually
cargo install --path compiler
cargo install --path ide
```

### Windows Install

```powershell
# Clone the repository
git clone https://github.com/qplus-lang/qplus.git
cd qplus

# Build and install
cargo install --path compiler
cargo install --path ide
```

## Your First Q+ Program

### Hello World

Create a file called `hello.q+`:

```q+
module hello.main;

import std.io;

fn main() -> i32 {
    io::println("Hello, World!");
    return 0;
}
```

Compile and run:

```bash
qpc build hello.q+
qpc run hello.q+
```

### Kernel Development

Create a simple kernel:

```q+
module kernel.main;

import std.memory;
import std.cpu;
import std.interrupts;

#[no_mangle]
#[naked]
pub fn kernel_main() -> void {
    unsafe {
        asm volatile (
            "mov $0x100000, %rsp\n"
            "call kernel_init\n"
        );
    }
}

fn kernel_init() -> void {
    // Initialize memory
    memory::init();
    
    // Initialize interrupts
    interrupts::init();
    
    // Enable interrupts
    cpu::enable_interrupts();
    
    // Main kernel loop
    loop {
        cpu::halt();
    }
}
```

Build and run in QEMU:

```bash
qpc build kernel.q+
qpc run kernel.q+
```

## Q+ Language Features

### Memory Safety

Q+ provides memory safety by default with controlled unsafe blocks:

```q+
fn safe_function(data: []u8) -> usize {
    // Safe: bounds checking is automatic
    for i in 0..data.len {
        process_byte(data[i]);
    }
    return data.len;
}

fn unsafe_operation(ptr: unsafe *u8) -> u8 {
    unsafe {
        // Explicit unsafe block
        let value = *ptr;
        return value;
    }
}
```

### Type System

Strong static typing with generics:

```q+
// Generic function
fn max<T: Comparable>(a: T, b: T) -> T {
    return if a > b { a } else { b };
}

// Custom types
struct Point<T> {
    x: T,
    y: T,
}

enum Result<T, E> {
    Ok(T),
    Err(E),
}
```

### Error Handling

Explicit error handling without exceptions:

```q+
fn read_file(path: []const char) -> Result<[]u8, Error> {
    let handle = open_file(path)?;  // Propagate errors
    let size = get_file_size(handle)?;
    let buffer = allocate(size)?;
    read_data(handle, buffer)?;
    return Ok(buffer);
}
```

### Low-Level Access

Direct hardware access when needed:

```q+
// MMIO access
struct VGA_Buffer {
    data: [*]volatile u16,
}

fn write_vga_char(x: u32, y: u32, char: u8, color: u8) -> void {
    let vga = 0xB8000 as *mut VGA_Buffer;
    let index = y * 80 + x;
    vga.data[index] = (color as u16) << 8 | (char as u16);
}

// Inline assembly
fn outb(port: u16, value: u8) -> void {
    unsafe {
        asm volatile ("outb %0, %1" 
                      : 
                      : "a"(value), "Nd"(port) 
                      : "memory");
    }
}
```

## Using the IDE

Launch the Q+ IDE:

```bash
qide
```

### Features

- **Syntax Highlighting**: Full Q+ syntax support
- **AI Assistant**: Intelligent autocomplete and code generation
- **Debugger**: Kernel debugging with GDB integration
- **Project Management**: Multi-file project support
- **Terminal**: Integrated terminal for building and testing
- **Diagnostics**: Real-time error checking and security analysis

### Keyboard Shortcuts

- `Ctrl+S`: Save current file
- `Ctrl+O`: Open file
- `Ctrl+B`: Build project
- `Ctrl+R`: Run project
- `Ctrl+F`: Find
- `Ctrl+Shift+F`: Find in project
- `F12`: Go to definition
- `Ctrl+Space`: Autocomplete

## Building a Complete OS

### Project Structure

```
myos/
├── kernel/
│   ├── main.q+
│   ├── memory.q+
│   ├── cpu.q+
│   └── drivers/
│       ├── keyboard.q+
│       └── timer.q+
├── stdlib/
├── linker.ld
└── Makefile
```

### Kernel Entry Point

```q+
// kernel/main.q+
module kernel.main;

import std.memory;
import std.cpu;
import std.interrupts;
import kernel.drivers.keyboard;
import kernel.drivers.timer;

#[no_mangle]
#[naked]
pub fn kernel_main() -> void {
    unsafe {
        asm volatile (
            "mov $0x100000, %rsp\n"
            "call kernel_init\n"
        );
    }
}

fn kernel_init() -> void {
    // Initialize subsystems
    memory::init();
    interrupts::init();
    keyboard::init();
    timer::init();
    
    // Enable interrupts
    cpu::enable_interrupts();
    
    // Start scheduler
    scheduler::start();
    
    // Should never reach here
    loop {
        cpu::halt();
    }
}
```

### Memory Management

```q+
// kernel/memory.q+
module kernel.memory;

import std.memory;

pub struct PageFrame {
    address: u64,
    allocated: bool,
}

pub fn init() -> void {
    // Initialize physical memory manager
    std::memory::init();
    
    // Set up page tables
    setup_page_tables();
    
    // Enable paging
    enable_paging();
}

fn setup_page_tables() -> void {
    // Create kernel page directory
    let page_dir = create_page_directory();
    
    // Map kernel space
    map_kernel_space(page_dir);
    
    // Set CR3
    cpu::set_cr3(page_dir as u64);
}

fn enable_paging() -> void {
    let mut cr0 = cpu::get_cr0();
    cr0 |= 0x80000000; // PG bit
    cpu::set_cr0(cr0);
}
```

## Security Features

Q+ includes built-in security analysis:

```bash
# Check for security issues
qpc check kernel.q+

# Output example:
[CRITICAL] Memory Safety: Buffer overflow detected in kernel/drivers/keyboard.q+:45
[HIGH] Data Race: Concurrent access to shared variable 'keyboard_buffer' without synchronization
[MEDIUM] Unsafe Code: Raw pointer dereference without null check
```

## AI Assistant

The Q+ IDE includes an AI assistant for:

- **Code Completion**: Intelligent autocomplete based on context
- **Code Generation**: Generate code from natural language descriptions
- **Refactoring**: Suggest code improvements and optimizations
- **Vulnerability Detection**: Identify potential security issues
- **Documentation**: Generate documentation automatically

### Example AI Usage

```q+
// Type: "create a keyboard interrupt handler"
// AI generates:
interrupt fn keyboard_handler() -> void {
    let scancode = cpu::inb(0x60);
    keyboard::handle_scancode(scancode);
    cpu::outb(0x20, 0x20); // EOI
}
```

## Testing

### Unit Tests

```q+
#[test]
fn test_factorial() -> void {
    assert(factorial(0) == 1);
    assert(factorial(1) == 1);
    assert(factorial(5) == 120);
}

#[test]
fn test_memory_allocation() -> void {
    let ptr = allocate(1024);
    assert(ptr != null);
    deallocate(ptr);
}
```

### Integration Tests

```bash
# Run all tests
qpc test

# Run specific test
qpc test test_factorial

# Test with QEMU
qpc test --qemu
```

## Performance

Q+ is designed for performance:

- **Zero-cost abstractions**: No runtime overhead for abstractions
- **Compile-time evaluation**: Compute values at compile time
- **Efficient memory management**: Minimal allocation overhead
- **Optimized code generation**: LLVM backend for optimal performance

### Benchmark Example

```q+
// Fibonacci with memoization
const FIB_CACHE: [u64] = [0; 100];

comptime fn precompute_fibonacci() -> void {
    FIB_CACHE[0] = 0;
    FIB_CACHE[1] = 1;
    for i in 2..100 {
        FIB_CACHE[i] = FIB_CACHE[i-1] + FIB_CACHE[i-2];
    }
}

fn fibonacci(n: u32) -> u64 {
    if n < 100 {
        return FIB_CACHE[n];
    }
    return fibonacci(n-1) + fibonacci(n-2);
}
```

## Community and Resources

- **Documentation**: https://docs.qplus-lang.org
- **Examples**: https://github.com/qplus-lang/examples
- **Community Forum**: https://forum.qplus-lang.org
- **Discord**: https://discord.gg/qplus
- **Bug Reports**: https://github.com/qplus-lang/qplus/issues

## Contributing

We welcome contributions! See CONTRIBUTING.md for guidelines.

### Development Setup

```bash
# Clone repository
git clone https://github.com/qplus-lang/qplus.git
cd qplus

# Install development dependencies
cargo install cargo-watch cargo-tarpaulin

# Run tests in watch mode
cargo watch -x test

# Generate coverage report
cargo tarpaulin --out Html
```

## Troubleshooting

### Common Issues

**Build fails with LLVM error:**
```bash
# Install LLVM development packages
sudo apt-get install llvm-14 clang-14 lld-14  # Ubuntu/Debian
sudo dnf install llvm clang lld                 # Fedora
brew install llvm                               # macOS
```

**QEMU not found:**
```bash
# Install QEMU
sudo apt-get install qemu-system-x86  # Ubuntu/Debian
sudo dnf install qemu-kvm             # Fedora
brew install qemu                      # macOS
```

**Permission denied on installation:**
```bash
# Use user install
cargo install --path compiler --root ~/.local
export PATH="$HOME/.local/bin:$PATH"
```

### Getting Help

- Check the [FAQ](https://docs.qplus-lang.org/faq)
- Search [GitHub Issues](https://github.com/qplus-lang/qplus/issues)
- Ask on the [Community Forum](https://forum.qplus-lang.org)
- Join our [Discord Server](https://discord.gg/qplus)

---

Happy coding with Q+! 🚀
