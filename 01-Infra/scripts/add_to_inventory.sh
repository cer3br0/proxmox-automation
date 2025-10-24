#!/bin/bash

# Strict error handling
set -euo pipefail

# Logging function
log() {
  echo "[$(date +'%Y-%m-%d %H:%M:%S')] [add_to_inventory] $*" >&2
}

error() {
  log "ERROR: $*"
  exit 1
}

# Validate arguments
if [ $# -ne 3 ]; then
  error "Usage: $0 <VM_NAME> <VM_IP> <TEMPLATE_NAME>"
fi

# Variables passées par Terraform
VM_NAME="$1"
VM_IP="$2"
TEMPLATE_NAME="$3"
INVENTORY_FILE="../02-Config/inventory.ini"

log "Adding VM to inventory: ${VM_NAME} (${VM_IP})"

# Validate VM_NAME (alphanumeric, dash, underscore only)
if ! [[ "$VM_NAME" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  error "Invalid VM_NAME: ${VM_NAME} (must be alphanumeric with dashes/underscores)"
fi

# Validate VM_IP format
if ! [[ "$VM_IP" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
  error "Invalid IP address format: ${VM_IP}"
fi

# Check if inventory file exists
if [ ! -f "$INVENTORY_FILE" ]; then
  log "Creating new inventory file: ${INVENTORY_FILE}"
  touch "$INVENTORY_FILE"
fi

# Backup inventory file with timestamp
BACKUP_FILE="${INVENTORY_FILE}.backup.$(date +'%Y%m%d_%H%M%S')"
cp "$INVENTORY_FILE" "$BACKUP_FILE"
log "Backup created: ${BACKUP_FILE}"

# Déterminer le groupe Ansible basé sur le nom du template
if [[ "$TEMPLATE_NAME" == *deb* ]]; then
  GROUP="Deb-SRV"
elif [[ "$TEMPLATE_NAME" == *rocky* ]]; then
  GROUP="Rocky-SRV"
else
  GROUP="Lab"
fi

log "Determined group: ${GROUP}"

# Ligne à ajouter
NEW_LINE="$VM_NAME ansible_host=$VM_IP"

# Créer le groupe s'il n'existe pas
if ! grep -q "^\[$GROUP\]" "$INVENTORY_FILE"; then
  log "Creating new group: [${GROUP}]"
  echo -e "\n[$GROUP]" >> "$INVENTORY_FILE"
fi

# Vérifie si la ligne existe déjà (évite les doublons)
if grep -qF "$NEW_LINE" "$INVENTORY_FILE"; then
  log "Entry already exists for ${VM_NAME} in ${GROUP}, nothing to do"
  exit 0
fi

# Trouver la ligne du groupe et insérer la VM juste en dessous
awk -v group="[$GROUP]" -v newline="$NEW_LINE" '
  BEGIN { added=0 }
  {
    print $0
    if ($0 == group && !added) {
      print newline
      added=1
    }
  }
' "$INVENTORY_FILE" > "$INVENTORY_FILE.tmp" || error "Failed to update inventory file"

mv "$INVENTORY_FILE.tmp" "$INVENTORY_FILE" || error "Failed to save inventory file"

log "SUCCESS: Added ${NEW_LINE} to group [${GROUP}]"
