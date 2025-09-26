---
applyTo: '**/*.sh'
---
# Must Follow
- do not use iPXE
- Only UEFI PXE boot (no legacy BIOS)
- Use GRUB 2 as the bootloader (not iPXE or Syslinux)
- Do Not use static IP addresses for PXE clients (use DHCP)