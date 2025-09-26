# Some cleanup tasks

- fix it so PXE does not use client specific grub.cfg files
- fix to just uses TFTP and no HTTP
- fix DHCP static IP on client
- update to grub-mkconfig and other tools are used
- add to readme the proper deployment wiht grub-mkconfig
- for each file in `./artifacts` provide explicit "where" or "how" it get's deployed
- for Grub 2 use `/etc/grub.d/` path for configuration
