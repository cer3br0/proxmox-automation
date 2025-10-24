#!/bin/bash

# Strict error handling
set -euo pipefail

# Logging function
log() {
  echo "[$(date +'%Y-%m-%d %H:%M:%S')] [remove_from_inventory] $*" >&2
}

error() {
  log "ERROR: $*"
  exit 1
}

# Validate arguments
if [ $# -ne 1 ]; then
  error "Usage: $0 <VM_NAME>"
fi

VM_NAME="$1"
INVENTORY_FILE="../02-Config/inventory.ini"

log "Removing VM from inventory: ${VM_NAME}"

# Validate VM_NAME (alphanumeric, dash, underscore only)
if ! [[ "$VM_NAME" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  error "Invalid VM_NAME: ${VM_NAME} (must be alphanumeric with dashes/underscores)"
fi

# Vérifie si le fichier existe
if [ ! -f "$INVENTORY_FILE" ]; then
  error "Inventory file not found: ${INVENTORY_FILE}"
fi

# Check if VM exists in inventory
if ! grep -q "^$VM_NAME " "$INVENTORY_FILE"; then
  log "WARNING: VM ${VM_NAME} not found in inventory, nothing to remove"
  exit 0
fi

# Backup inventory file with timestamp
BACKUP_FILE="${INVENTORY_FILE}.backup.$(date +'%Y%m%d_%H%M%S')"
cp "$INVENTORY_FILE" "$BACKUP_FILE"
log "Backup created: ${BACKUP_FILE}"

# Supprime la ligne correspondant à la VM (sans casser le fichier)
grep -v "^$VM_NAME " "$BACKUP_FILE" > "$INVENTORY_FILE" || error "Failed to update inventory file"

log "SUCCESS: Removed ${VM_NAME} from inventory"
