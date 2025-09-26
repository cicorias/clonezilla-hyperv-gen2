---
applyTo: '**'
---
# PXE Imaging System - Clonezilla Customization
This project is part of a larger PXE server and imaging system. It provides tools to customize Clonezilla Live for various hardware platforms and network environments.

## Purpose
This component handles the modification of Clonezilla Live ISO images to add support for:
- Hyper-V virtualization environments
- Additional network drivers (future expansion)
- UEFI PXE boot compatibility
- Custom hardware configurations

## Architecture
The system is designed to be modular and extensible:
- Base Clonezilla Live ISO processing
- Driver injection framework
- Network driver modules (starting with Hyper-V)
- Configuration management
- Integration with larger PXE infrastructure

## Steps for Clonezilla Modification
1. Download/locate Clonezilla Live ISO
2. Extract initrd.img from the ISO
3. Inject required drivers based on target environment
4. Modify initramfs scripts for proper driver loading
5. Repack initrd.img for PXE deployment
6. Generate output files for PXE server integration

## Supported Environments
- Hyper-V Generation 2 VMs (current)
- Physical hardware with standard network adapters
- Future: Additional virtualization platforms and network drivers

## Integration Points
This component integrates with:
- PXE server configuration
- Image building pipelines
- Hardware detection systems
- Network boot infrastructure