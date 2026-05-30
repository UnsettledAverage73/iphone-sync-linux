#!/bin/bash

# ==============================================================================
# iPhone Sync Tool for Linux
# ==============================================================================
# A robust wrapper for mounting and backing up iPhone photos on Linux.
# Based on: "How I Backed Up My iPhone Photos on Linux" workflow.
# ==============================================================================

# --- Configuration & Defaults ---
MOUNT_POINT="${MOUNT_POINT:-$HOME/iPhone}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/Pictures/iPhoneBackup}"
SYNC_INTERVAL="${SYNC_INTERVAL:-120}" # Seconds for watch mode
LOG_FILE="$HOME/iphone-sync.log"

# --- Colors for Output ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# --- Help Text ---
show_help() {
    echo -e "${GREEN}iPhone Sync Tool for Linux${NC}"
    echo
    echo "Usage: $0 [command]"
    echo
    echo "Commands:"
    echo "  deps     Check and install required dependencies (Arch Linux)."
    echo "  mount    Safely mount the iPhone to $MOUNT_POINT."
    echo "  unmount  Safely unmount the iPhone from $MOUNT_POINT."
    echo "  sync     Perform an incremental rsync backup to $BACKUP_DIR."
    echo "  status   Compare file counts between iPhone and Backup."
    echo "  watch    Run sync automatically every $SYNC_INTERVAL seconds."
    echo "  help     Show this help message."
    echo
    echo "Environment Variables (Overrides):"
    echo "  MOUNT_POINT   Current: $MOUNT_POINT"
    echo "  BACKUP_DIR    Current: $BACKUP_DIR"
    echo "  SYNC_INTERVAL Current: $SYNC_INTERVAL"
}

# --- Dependency Check ---
check_deps() {
    echo -e "${YELLOW}Checking dependencies...${NC}"
    local missing=()
    for dep in ifuse rsync fusermount usbmuxd find wc; do
        if ! command -v "$dep" &> /dev/null; then
            missing+=("$dep")
        fi
    done

    if [ ${#missing[@]} -ne 0 ]; then
        echo -e "${RED}Missing dependencies: ${missing[*]}${NC}"
        echo "To install on Arch Linux run:"
        echo "sudo pacman -S ifuse libimobiledevice usbmuxd rsync"
        echo "Then enable the service:"
        echo "sudo systemctl enable --now usbmuxd"
        exit 1
    else
        echo -e "${GREEN}All dependencies met.${NC}"
    fi
}

# --- Mount Logic ---
mount_iphone() {
    echo -e "${YELLOW}Preparing to mount iPhone...${NC}"
    
    # Create mount point if it doesn't exist
    mkdir -p "$MOUNT_POINT"

    # Attempt to unmount first to clear stale mounts
    fusermount -u "$MOUNT_POINT" 2>/dev/null

    echo -e "Mounting to ${GREEN}$MOUNT_POINT${NC}..."
    if ifuse "$MOUNT_POINT"; then
        echo -e "${GREEN}iPhone successfully mounted.${NC}"
    else
        echo -e "${RED}Error: Failed to mount iPhone.${NC}"
        echo "1. Ensure the iPhone is connected via USB."
        echo "2. Ensure the iPhone is unlocked and you have 'Trusted' this computer."
        echo "3. Try running: fusermount -u $MOUNT_POINT"
        exit 1
    fi
}

# --- Unmount Logic ---
unmount_iphone() {
    echo -e "${YELLOW}Unmounting iPhone from $MOUNT_POINT...${NC}"
    if fusermount -u "$MOUNT_POINT" 2>/dev/null; then
        echo -e "${GREEN}Successfully unmounted.${NC}"
    else
        echo -e "${YELLOW}Note: Mount point was not active or already unmounted.${NC}"
    fi
}

# --- Sync Logic ---
sync_photos() {
    if [ ! -d "$MOUNT_POINT/DCIM" ]; then
        echo -e "${RED}Error: iPhone DCIM folder not found at $MOUNT_POINT/DCIM${NC}"
        echo "Please run '$0 mount' first."
        return 1
    fi

    echo -e "${YELLOW}Starting rsync backup...${NC}"
    mkdir -p "$BACKUP_DIR"

    # rsync -avh --ignore-existing --progress ~/iPhone/DCIM/ ~/Pictures/iPhoneBackup/
    rsync -avh --ignore-existing --progress "$MOUNT_POINT/DCIM/" "$BACKUP_DIR/" 2>&1 | tee -a "$LOG_FILE"
    
    local exit_code=${PIPESTATUS[0]}
    
    if [ $exit_code -eq 0 ]; then
        echo -e "${GREEN}Sync completed successfully.${NC}"
    elif [ $exit_code -eq 5 ]; then
        echo -e "${RED}Error: Input/output error (5).${NC}"
        echo "The iPhone connection might have timed out. Try: $0 mount"
    else
        echo -e "${YELLOW}Sync finished with some issues (Exit Code: $exit_code).${NC}"
        echo -e "Hint: If you see 'No data available', open the photos on your iPhone to download them from iCloud, then sync again."
    fi
    
    return $exit_code
}

# --- Status Logic ---
show_status() {
    echo -e "${YELLOW}Checking sync status...${NC}"
    
    local iphone_count=0
    local backup_count=0

    if [ -d "$MOUNT_POINT/DCIM" ]; then
        iphone_count=$(find "$MOUNT_POINT/DCIM" -type f | wc -l)
    else
        echo -e "${RED}iPhone not mounted.${NC}"
    fi

    if [ -d "$BACKUP_DIR" ]; then
        backup_count=$(find "$BACKUP_DIR" -type f | wc -l)
    fi

    echo -e "Photos on iPhone (DCIM): ${GREEN}$iphone_count${NC}"
    echo -e "Photos in Backup:        ${GREEN}$backup_count${NC}"

    if [ "$iphone_count" -gt 0 ]; then
        local diff=$((iphone_count - backup_count))
        if [ "$diff" -gt 0 ]; then
            echo -e "Pending:                 ${YELLOW}$diff files${NC}"
            echo -e "Note: If pending files won't sync, they might be cloud-only. Open them on iPhone to trigger download."
        else
            echo -e "${GREEN}Backup is up to date with the files currently on the device.${NC}"
        fi
    fi
}

# --- Watch Logic ---
watch_sync() {
    echo -e "${GREEN}Starting continuous sync every $SYNC_INTERVAL seconds...${NC}"
    echo "Press Ctrl+C to stop."
    while true; do
        sync_photos
        echo -e "${YELLOW}Waiting for $SYNC_INTERVAL seconds...${NC}"
        sleep "$SYNC_INTERVAL"
    done
}

# --- Main Logic ---
case "$1" in
    deps)
        check_deps
        ;;
    mount)
        mount_iphone
        ;;
    unmount)
        unmount_iphone
        ;;
    sync)
        sync_photos
        ;;
    status)
        show_status
        ;;
    watch)
        watch_sync
        ;;
    help|--help|-h|"")
        show_help
        ;;
    *)
        echo -e "${RED}Unknown command: $1${NC}"
        show_help
        exit 1
        ;;
esac
