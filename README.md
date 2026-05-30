# iPhone Sync Tool for Linux

A lightweight, robust Bash script to automate iPhone photo backups on Linux (optimized for Arch Linux), based on the workflow documented in ["How I Backed Up My iPhone Photos on Linux"](https://medium.com/@unsettledaverage73/how-i-backed-up-my-iphone-photos-on-linux-including-icloud-photos-without-macos-91d8e1e7f9e8).

## Features

- **One-click Mount/Unmount:** Safely handles `ifuse` connections and stale mounts.
- **Incremental Backup:** Uses `rsync` with optimized flags to avoid redundant copies.
- **Smart Status:** Compares device counts vs. backup counts to track progress.
- **Watch Mode:** Continuously syncs in the foreground (ideal for bulk transfers).
- **Error Guidance:** Provides helpful tips for common I/O errors and iCloud issues.

## Installation & Dependencies

This tool is designed for **Arch Linux**.

1. **Clone or Download** this repository.
2. **Install dependencies:**
   ```bash
   ./iphone-sync.sh deps
   ```
   *Manual command:* `sudo pacman -S ifuse libimobiledevice usbmuxd rsync`
3. **Ensure usbmuxd is running:**
   ```bash
   sudo systemctl enable --now usbmuxd
   ```

## Usage

Connect your iPhone via USB, unlock it, and "Trust" the computer.

### 1. Mount the iPhone
```bash
./iphone-sync.sh mount
```

### 2. Start a Sync
```bash
./iphone-sync.sh sync
```

### 3. Check Progress
```bash
./iphone-sync.sh status
```

### 4. Continuous Syncing
If you have many photos downloading from iCloud, use watch mode to automatically retry:
```bash
./iphone-sync.sh watch
```

## Configuration

You can override the default paths using environment variables:

| Variable | Default | Description |
| --- | --- | --- |
| `MOUNT_POINT` | `~/iPhone` | Where the iPhone filesystem is mounted. |
| `BACKUP_DIR` | `~/Pictures/iPhoneBackup` | Where your photos will be stored. |
| `SYNC_INTERVAL` | `120` | Seconds between syncs in `watch` mode. |

**Example:**
```bash
BACKUP_DIR="/mnt/external_drive/Photos" ./iphone-sync.sh sync
```

## Handling iCloud Photos

If you see "No data available" or file count discrepancies:

1. **iCloud Optimization:** If "Optimize iPhone Storage" is on, many photos exist only in the cloud.
2. **The "Open to Download" Trick:** Open the photo/video on your iPhone. Once the loading spinner completes, the file is physically in `DCIM` and can be synced by this tool.
3. **Direct iCloud Download:** For files that refuse to appear, use `icloudpd`:
   ```bash
   # Install
   python -m pip install --user icloudpd
   # Download
   icloudpd --directory ~/iCloudPhotos --username YOUR_APPLE_ID
   ```

## Troubleshooting

- **Input/Output Error:** Usually means the iPhone disconnected. Run `./iphone-sync.sh mount` again.
- **Lockdown Error:** Ensure the iPhone is unlocked and you've tapped "Trust".
