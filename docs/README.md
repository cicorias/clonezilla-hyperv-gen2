# clonezilla-hyperv Script Documentation

The `clonezilla-hyperv` script is the core component for modifying Clonezilla Live ISO images to add network driver support for various virtualization platforms and hardware configurations.

## Table of Contents

- [Overview](#overview)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
- [Driver Types](#driver-types)
- [Architecture](#architecture)
- [Examples](#examples)
- [Troubleshooting](#troubleshooting)
- [Development](#development)

## Overview

The script performs the following operations:

1. **Download/Locate ISO** - Retrieves Clonezilla Live ISO from URL or local path
2. **Extract Contents** - Mounts and extracts ISO filesystem
3. **Modify initrd** - Injects network drivers into the initial ramdisk
4. **Update Boot Scripts** - Adds module loading scripts to initramfs
5. **Repack Image** - Creates modified initrd with new drivers
6. **Generate Output** - Produces PXE-ready files

## Installation

As part of the larger PXE/imaging ecosystem, this script doesn't require system installation. Simply ensure the repository is cloned and dependencies are met:

```bash
# Check dependencies
make deps

# Set up development environment
make dev-setup

# Verify script functionality
./bin/clonezilla-hyperv --help
```

## Usage

### Command Line Syntax

```bash
./bin/clonezilla-hyperv [OPTIONS]
```

### Required Parameters

- **`-i, --iso URL`** - Clonezilla Live ISO URL or file path

### Optional Parameters

- **`-o, --output DIR`** - Output directory (default: `./output`)
- **`-w, --work-dir DIR`** - Working directory (default: `./work`) 
- **`-d, --driver-type TYPE`** - Network driver type: `hyperv`, `generic` (default: `hyperv`)
- **`-q, --quiet`** - Suppress non-error output
- **`--dry-run`** - Show what would be done without making changes
- **`-h, --help`** - Show help message
- **`-v, --version`** - Show version information

### Exit Codes

| Code | Description |
|------|-------------|
| 0    | Success |
| 2    | Usage error (invalid arguments) |
| 3    | Configuration error (invalid settings) |
| 4    | Dependency error (missing commands) |
| 5    | Lock error (concurrent execution) |
| 11   | ISO processing error |
| 12   | Initrd modification error |

## Configuration

### Configuration Files

The script uses a layered configuration approach with the following precedence:

1. **Command-line flags** (highest priority)
2. **Environment variables**
3. **Local configuration** (`env/clonezilla-hyperv.local`)
4. **Default configuration** (`etc/clonezilla-hyperv.conf`)
5. **Hardcoded defaults** (lowest priority)

### Configuration Variables

| Variable | Default | Type | Description |
|----------|---------|------|-------------|
| `ISO_URL` | `""` | string | Clonezilla ISO URL or path |
| `OUTPUT_DIR` | `"./output"` | string | Output directory |
| `WORK_DIR` | `"./work"` | string | Temporary work directory |
| `DRIVER_TYPE` | `"hyperv"` | enum | Driver type (hyperv, generic) |
| `TIMEOUT` | `300` | int | HTTP download timeout (seconds) |
| `RETRIES` | `3` | int | Network operation retry count |
| `SLEEP` | `2` | int | Sleep between retries (seconds) |
| `QUIET` | `false` | bool | Suppress non-error output |
| `DRY_RUN` | `false` | bool | Show actions without execution |

### Local Configuration

Create `env/clonezilla-hyperv.local` for environment-specific settings:

```bash
# Local configuration overrides
ISO_URL="https://downloads.sourceforge.net/clonezilla/clonezilla-live-3.2.2-15-amd64.iso"
OUTPUT_DIR="/tftpboot/clonezilla-hyperv"
DRIVER_TYPE="hyperv"
QUIET=true
```

## Driver Types

### Hyper-V (`hyperv`)

Optimized for Microsoft Hyper-V Generation 2 virtual machines:

**Drivers Added:**
- `hv_vmbus` - Hyper-V VMBus communication
- `hv_netvsc` - Hyper-V network adapter
- `hv_utils` - Hyper-V integration services  
- `hv_storvsc` - Hyper-V storage adapter

**Init Script:** `/scripts/init-premount/hyperv`

**Use Cases:**
- Hyper-V Generation 2 VMs
- Windows Server Hyper-V environments
- Azure Stack HCI deployments

### Generic (`generic`)

Basic support for common physical hardware:

**Drivers Added:**
- `e1000e` - Intel Gigabit Ethernet
- `r8169` - Realtek 8169 Gigabit Ethernet
- `igb` - Intel 82575/82576 Gigabit Ethernet

**Init Script:** `/scripts/init-premount/generic-net`

**Use Cases:**
- Standard x86_64 hardware
- Dell, HP, Lenovo servers
- Intel/Realtek network adapters

### Future Driver Types

The modular architecture supports easy addition of:

- **`vmware`** - VMware ESXi environments
- **`xenserver`** - Citrix XenServer/XCP-ng
- **`kvm`** - KVM/QEMU virtualization
- **`custom`** - User-defined driver sets

## Architecture

### Script Structure

```bash
# Core functions
load_config()           # Configuration loading
validate_config()       # Input validation
get_iso()              # ISO download/copy
extract_iso()          # ISO content extraction
modify_initrd()        # Driver injection (main logic)
create_output()        # Output file generation

# Driver-specific functions
add_hyperv_drivers()   # Hyper-V driver injection
add_generic_drivers()  # Generic driver injection

# Utility functions
acquire_lock()         # Concurrent execution prevention
cleanup()              # Resource cleanup
on_error()             # Error handling
```

### Process Flow

```mermaid
graph TD
    A[Start] --> B[Load Configuration]
    B --> C[Parse Arguments]
    C --> D[Validate Configuration]
    D --> E[Acquire Lock]
    E --> F[Get ISO File]
    F --> G[Extract ISO Contents]
    G --> H[Modify initrd]
    H --> I{Driver Type}
    I -->|hyperv| J[Add Hyper-V Drivers]
    I -->|generic| K[Add Generic Drivers]
    J --> L[Update modules.dep]
    K --> L
    L --> M[Repack initrd]
    M --> N[Create Output Files]
    N --> O[Cleanup]
    O --> P[End]
```

### File Operations

All file operations are atomic to prevent corruption:

1. **Temporary files** - Operations use `.tmp` extensions
2. **Atomic moves** - `mv` used for final placement
3. **Cleanup traps** - EXIT trap ensures cleanup
4. **Lock files** - Prevent concurrent execution

## Examples

### Basic Hyper-V Support

```bash
# Download and modify for Hyper-V
./bin/clonezilla-hyperv -i clonezilla-live-3.2.2-15-amd64.iso
```

**Output:**
```
[2025-09-26T18:30:15.123Z] INFO: Starting Clonezilla Hyper-V modification
[2025-09-26T18:30:15.124Z] INFO: Downloading ISO from: clonezilla-live-3.2.2-15-amd64.iso
[2025-09-26T18:30:45.567Z] INFO: Extracting ISO contents
[2025-09-26T18:31:12.890Z] INFO: Modifying initrd to add hyperv support
[2025-09-26T18:31:45.234Z] INFO: Modified Clonezilla files created in: ./output
[2025-09-26T18:31:45.235Z] INFO: Clonezilla Hyper-V modification completed successfully
```

### Generic Hardware Support

```bash
# Local ISO with generic drivers
./bin/clonezilla-hyperv -i /path/to/clonezilla.iso -d generic -o /tftpboot/generic
```

### Dry Run Mode

```bash
# See what would be done without making changes
./bin/clonezilla-hyperv --dry-run -i clonezilla.iso -d hyperv
```

**Output:**
```
[2025-09-26T18:30:15.123Z] INFO: Starting Clonezilla Hyper-V modification
[2025-09-26T18:30:15.124Z] INFO: [DRY-RUN] Would copy: clonezilla.iso -> ./work/clonezilla.iso
[2025-09-26T18:30:15.125Z] INFO: [DRY-RUN] Would extract ISO: ./work/clonezilla.iso -> ./work/iso_extract
[2025-09-26T18:30:15.126Z] INFO: [DRY-RUN] Would modify initrd: ./work/iso_extract/live/initrd.img with driver type: hyperv
[2025-09-26T18:30:15.127Z] INFO: [DRY-RUN] Would create output in: ./output
[2025-09-26T18:30:15.128Z] INFO: Clonezilla Hyper-V modification completed successfully
```

### Custom Configuration

```bash
# With custom settings and quiet mode
TIMEOUT=600 RETRIES=5 ./bin/clonezilla-hyperv -q -i https://example.com/clonezilla.iso -o /custom/output -d hyperv
```

## Troubleshooting

### Common Issues

#### ISO Download Failures

**Problem:** Network timeouts or connection errors

**Solutions:**
```bash
# Increase timeout and retries
TIMEOUT=600 RETRIES=5 ./bin/clonezilla-hyperv -i https://...

# Use local ISO file instead
./bin/clonezilla-hyperv -i /path/to/local.iso
```

#### Missing Dependencies

**Problem:** `Required command not found: <command>`

**Solutions:**
```bash
# Check all dependencies
make deps

# Install missing packages (Ubuntu/Debian)
sudo apt-get install curl cpio gzip

# Install missing packages (RHEL/CentOS)
sudo yum install curl cpio gzip
```

#### Permission Errors

**Problem:** Permission denied accessing files

**Solutions:**
```bash
# Ensure script is executable
chmod +x bin/clonezilla-hyperv

# Check work directory permissions
mkdir -p work output
chmod 755 work output

# Use sudo for ISO mounting (if needed)
sudo ./bin/clonezilla-hyperv -i clonezilla.iso
```

#### Lock File Issues

**Problem:** `Another instance is already running`

**Solutions:**
```bash
# Check for running processes
ps aux | grep clonezilla-hyperv

# Remove stale lock file
rm -f /tmp/clonezilla-hyperv.lock

# Kill hanging processes
pkill -f clonezilla-hyperv
```

### Debugging

#### Enable Debug Logging

```bash
# Set log level to debug
LOG_LEVEL=0 ./bin/clonezilla-hyperv -i clonezilla.iso
```

#### Verbose Output

```bash
# Enable verbose mode
./bin/clonezilla-hyperv -v -i clonezilla.iso
```

#### Manual Inspection

```bash
# Keep work directory for inspection
WORK_DIR=/tmp/debug-work ./bin/clonezilla-hyperv -i clonezilla.iso

# Examine extracted files
ls -la /tmp/debug-work/
```

## Development

### Code Structure

The script follows bash best practices:

- **Strict mode:** `set -Eeuo pipefail`
- **Error handling:** Comprehensive trap handlers
- **Modular design:** Separate functions for each operation
- **Configuration externalization:** Layered config system
- **Logging:** Structured logging with timestamps
- **Testing:** Comprehensive bats test suite

### Adding New Driver Types

1. **Create driver function:**
```bash
add_newtype_drivers() {
  local initrd_work="${1}"
  local kernel_version="${2}"
  
  # Add driver logic here
}
```

2. **Update validation:**
```bash
case "${DRIVER_TYPE}" in
  hyperv|generic|newtype)
    debug "Using driver type: ${DRIVER_TYPE}"
    ;;
  *)
    die "Invalid driver type: ${DRIVER_TYPE}. Supported: hyperv, generic, newtype" 3
    ;;
esac
```

3. **Add to modify_initrd:**
```bash
case "${DRIVER_TYPE}" in
  hyperv)
    add_hyperv_drivers "${initrd_work}" "${kernel_version}"
    ;;
  generic)
    add_generic_drivers "${initrd_work}" "${kernel_version}"
    ;;
  newtype)
    add_newtype_drivers "${initrd_work}" "${kernel_version}"
    ;;
esac
```

### Testing

```bash
# Run full test suite
make test

# Run linting
make lint

# Check formatting
make check-fmt

# Run all checks
make check
```

### Contributing

1. Follow existing code style and patterns
2. Add comprehensive tests for new functionality
3. Update documentation for any changes
4. Ensure all checks pass before submitting

## See Also

- [Project README](../README.md) - Overall project overview
- [Configuration Reference](../etc/clonezilla-hyperv.conf) - Default settings
- [Test Suite](../test/clonezilla-hyperv.bats) - Automated tests
- [Development Guidelines](../.github/instructions/) - Coding standards