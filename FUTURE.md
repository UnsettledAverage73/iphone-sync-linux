# Future Roadmap: iPhone Sync Tool for Linux

This document outlines potential future enhancements for the iPhone Sync Tool.

## 🟢 Phase 1: UX Improvements (Short-term)
- [ ] **Config File Support:** Allow setting `MOUNT_POINT` and `BACKUP_DIR` in a `~/.config/iphone-sync/config` file instead of just env vars.
- [ ] **Notification Support:** Send desktop notifications (using `notify-send`) when a sync starts, finishes, or fails.
- [ ] **Interactive Dependency Fixer:** Offer to run the `pacman` command automatically if `deps` fails.

## 🟡 Phase 2: Advanced Integration (Medium-term)
- [ ] **Systemd Unit Generator:** A command to automatically generate and enable a systemd user service and timer for background syncing without keeping a terminal open.
- [ ] **iCloudpd Wrapper:** Integrate `icloudpd` directly into the script (e.g., `./iphone-sync.sh cloud-pull`) to automate the "leftover" download process.
- [ ] **HEIC to JPEG Conversion:** Optional post-sync hook to convert HEIC files to JPEG for better compatibility with other Linux apps.

## 🔴 Phase 3: GUI & Distribution (Long-term)
- [ ] **Zenity/Gnome GUI:** A simple GTK-based wrapper for users who prefer clicking buttons over CLI commands.
- [ ] **AUR Package:** Create a `PKGBUILD` to make it easily installable via `yay` or `paru` on Arch Linux.
- [ ] **Auto-Mounting:** Use `udev` rules to automatically trigger the `mount` and `sync` commands as soon as the iPhone is plugged in.
