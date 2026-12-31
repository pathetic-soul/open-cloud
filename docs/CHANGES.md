# Changes to the host

Every change to the laptop gets a row **before** it is made, with the command that undoes it. Machine-specific values (drive IDs, addresses, names) stay in `private/` and are referred to here by their variable name.

| Date | Change | Undo |
|---|---|---|
| 2026-12-29 | Starting state recorded: firewall off, no `/etc/docker/daemon.json`, default lid settings, no Tailscale | Nothing to undo |
| 2026-12-31 | Installed `smartmontools`; this also enabled and started the `smartd` health service (row added after the change) | `sudo systemctl disable --now smartmontools && sudo apt remove smartmontools` |
| 2026-12-31 | UAS turned off for the external drive's bridge (`152d:0583:u` in `usb_storage` quirks), until the next reboot, so SMART can be read | Reboot, or `echo '' \| sudo tee /sys/module/usb_storage/parameters/quirks` and re-plug the drive |
