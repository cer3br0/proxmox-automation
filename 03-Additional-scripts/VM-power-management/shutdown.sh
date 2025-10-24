#!/bin/bash

# Strict error handling
set -euo pipefail

# Logging function
log() {
  echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*" >&2
}

error() {
  log "ERROR: $*"
  exit 1
}

# Configuration from environment variables or defaults
PROX_HOST="${PROXMOX_HOST:?Error: PROXMOX_HOST environment variable not set. Example: export PROXMOX_HOST=192.168.1.100}"
PROX_USER="${PROXMOX_USER:-root}"

log "Proxmox VM Shutdown Tool"
log "Target host: ${PROX_HOST}"

# Read VM IDs from user
read -p "Which VMs to shutdown (use space as separator) : " -a VM_IDS

# Validate input
if [ ${#VM_IDS[@]} -eq 0 ]; then
  error "No VM IDs provided"
fi

# Shutdown VMs
FAILED_VMS=()
for id in "${VM_IDS[@]}"; do
  # Validate VM ID is numeric
  if ! [[ "$id" =~ ^[0-9]+$ ]]; then
    log "WARNING: Skipping invalid VM ID: $id (not numeric)"
    FAILED_VMS+=("$id")
    continue
  fi

  log "Shutting down VM: $id..."
  if ssh "${PROX_USER}@${PROX_HOST}" "sudo /usr/sbin/qm stop $id" 2>/dev/null; then
    log "SUCCESS: VM $id is now off"
  else
    log "ERROR: Failed to shutdown VM $id"
    FAILED_VMS+=("$id")
  fi
done

# Summary
log "=========================================="
log "Shutdown operation completed"
log "Total VMs processed: ${#VM_IDS[@]}"
log "Failed: ${#FAILED_VMS[@]}"
if [ ${#FAILED_VMS[@]} -gt 0 ]; then
  log "Failed VM IDs: ${FAILED_VMS[*]}"
  exit 1
fi
log "All VMs successfully shut down"
