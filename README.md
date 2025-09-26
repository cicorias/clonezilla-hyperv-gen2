# Clonezilla Network Driver Customization

This project is a component of a larger PXE server and imaging ecosystem. It provides tools to customize Clonezilla Live ISO images by injecting network drivers and configurations for various hardware platforms and virtualization environments.

## Overview

The Clonezilla Live distribution includes a comprehensive set of drivers, but certain virtualization platforms and specialized hardware may require additional network drivers to be injected into the initramfs. This component handles the extraction, modification, and repacking of Clonezilla Live images to add these drivers.

## Project Purpose

This component serves as part of a larger infrastructure that includes:

- **PXE Server Configuration** - Network boot server setup and management
- **Image Building Pipeline** - Automated ISO modification and deployment
- **Hardware Detection** - Dynamic driver selection based on target systems
- **Imaging Workflow** - Integration with Clonezilla's disk imaging operations

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    PXE/Imaging Ecosystem                       │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐  ┌──────────────────┐  ┌─────────────────┐ │
│  │   PXE Server    │  │  Image Builder   │  │ Hardware Detect │ │
│  │   Component     │  │    Pipeline      │  │   Component     │ │
│  └─────────────────┘  └──────────────────┘  └─────────────────┘ │
│           │                      │                      │        │
│           └──────────────────────┼──────────────────────┘        │
│                                  │                               │
│            ┌─────────────────────▼─────────────────────┐         │
│            │     Clonezilla Driver Customization      │         │
│            │            (This Project)               │         │
│            └─────────────────────────────────────────┘         │
└─────────────────────────────────────────────────────────────────┘
```

## Components

### Core Scripts

- **`bin/clonezilla-hyperv`** - Main driver injection script
- **`lib/logging.sh`** - Shared logging utilities
- **`lib/cli.sh`** - Command-line interface helpers

### Configuration

- **`etc/clonezilla-hyperv.conf`** - Default configuration settings
- **`env/`** - Local environment overrides (gitignored)

### Documentation

- **`docs/`** - Detailed component documentation
- **`test/`** - Automated test suite

## Supported Driver Types

### Current Support

- **`hyperv`** - Microsoft Hyper-V Generation 2 VMs
  - `hv_vmbus` - Hyper-V VMBus driver
  - `hv_netvsc` - Hyper-V network adapter
  - `hv_utils` - Hyper-V integration services
  - `hv_storvsc` - Hyper-V storage adapter

- **`generic`** - Common physical hardware
  - `e1000e` - Intel Gigabit Ethernet
  - `r8169` - Realtek 8169 Gigabit Ethernet
  - `igb` - Intel 82575/82576 Gigabit Ethernet

### Future Expansion

The modular architecture supports easy addition of:

- VMware ESXi drivers (`vmware`)
- Citrix XenServer drivers (`xenserver`)  
- KVM/QEMU drivers (`kvm`)
- Custom hardware-specific drivers

## Quick Start

### Basic Usage

```bash
# Modify Clonezilla for Hyper-V environments
./bin/clonezilla-hyperv -i clonezilla-live-3.2.2-15-amd64.iso -d hyperv

# Generic hardware support
./bin/clonezilla-hyperv -i clonezilla-live-3.2.2-15-amd64.iso -d generic

# Custom output directory
./bin/clonezilla-hyperv -i clonezilla.iso -o /tftpboot/clonezilla-custom -d hyperv
```

### Development

```bash
# Set up development environment
make dev-setup

# Run quality checks
make check

# Run tests
make test
```

## Integration Points

This component integrates with the larger ecosystem through:

### Input Sources
- Clonezilla Live ISO files (local or remote)
- Hardware detection data (future)
- Environment-specific configurations

### Output Artifacts
- Modified `vmlinuz` kernel
- Enhanced `initrd.img` with drivers
- `filesystem.squashfs` root filesystem
- PXE boot configuration snippets

### Configuration Sources
- Project-level configuration management
- Environment-specific overrides
- Runtime command-line parameters

## Output Structure

```
output/
├── vmlinuz                 # Linux kernel
├── initrd.img             # Modified initramfs with drivers
├── filesystem.squashfs    # Root filesystem
└── pxelinux.cfg          # PXE boot configuration
```

## Requirements

### System Dependencies
- `curl` - HTTP/HTTPS downloads
- `mount`/`umount` - ISO image mounting
- `cpio` - Archive manipulation
- `gzip` - Compression/decompression
- `find` - File system traversal
- `modinfo` - Kernel module information

### Development Dependencies
- `shellcheck` - Shell script linting
- `shfmt` - Shell script formatting  
- `bats` - Bash testing framework (optional for testing)

#### Installation Commands

**Ubuntu/Debian:**
```bash
# Install shellcheck and shfmt
sudo apt update
sudo apt install shellcheck shfmt

# Install bats (optional)
sudo apt install bats
```

**RHEL/CentOS/Fedora:**
```bash
# Install shellcheck
sudo dnf install shellcheck

# Install shfmt (may need EPEL or manual installation)
sudo dnf install golang
go install mvdan.cc/sh/v3/cmd/shfmt@latest

# Install bats (optional)
sudo dnf install bats
```

**macOS:**
```bash
# Using Homebrew
brew install shellcheck shfmt bats-core
```

**Check Dependencies:**
```bash
# Run the dependency check
make deps
```

## Contributing

This project follows the established patterns of the larger PXE/imaging ecosystem:

1. **Modular Design** - Components are loosely coupled
2. **Configuration Externalization** - All settings configurable
3. **Comprehensive Testing** - Automated quality assurance
4. **Documentation** - Self-documenting code and processes

## License

This project is part of the larger PXE/imaging infrastructure and follows the same licensing terms as the parent project.

## See Also

- [`docs/README.md`](docs/README.md) - Detailed component documentation
- [`.github/instructions/`](.github/instructions/) - Development guidelines
- [`test/`](test/) - Test suite and examples