---
applyTo: '**'
---
# Adding Hyper-V Support to Clonezilla Live for UEFI PXE Boot
This guide explains how to add Hyper-V support to Clonezilla Live for UEFI PXE booting. The steps involve modifying the initrd image to include necessary Hyper-V drivers.
## Steps
1. Download Clonezilla Live
Get the latest Clonezilla Live ISO from the official website.
Mount the ISO and extract the vmlinuz and initrd.img files.
2. Extract initrd.img
Create a working directory and extract the contents of initrd.img:
3. Add the hv_netvsc, hv_utils, and hv_storvsc kernel modules.

4. Edit the initramfs scripts to modprobe hv_netvsc before ipconfig.
5. Repack initrd.img and serve it via PXE.

## Result
UEFI PXE boot works in both Hyper-V and on real hardware.