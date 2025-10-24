#!/bin/bash

# Strict error handling
set -euo pipefail

# Logging function
log() {
  echo "[$(date +'%Y-%m-%d %H:%M:%S')] [run_ansible] $*" >&2
}

error() {
  log "ERROR: $*"
  exit 1
}

# Validate minimum arguments
if [ $# -lt 3 ]; then
  error "Usage: $0 <VM_NAME> <VM_IP> <TEMPLATE_NAME> [roles...]"
fi

VM_NAME="$1"
VM_IP="$2"
TEMPLATE_NAME="$3"
shift 3
roles=("$@")
INVENTORY_FILE="../02-Config/inventory.ini"
PLAYBOOK_NAME="../02-Config/main.yaml"

log "Starting Ansible provisioning for VM: ${VM_NAME}"
log "VM IP: ${VM_IP}"
log "Template: ${TEMPLATE_NAME}"
log "Roles: ${roles[*]}"

# Validate files exist
if [ ! -f "$INVENTORY_FILE" ]; then
  error "Inventory file not found: ${INVENTORY_FILE}"
fi

if [ ! -f "$PLAYBOOK_NAME" ]; then
  error "Playbook not found: ${PLAYBOOK_NAME}"
fi

# Conversion des rôles en format JSON pour Ansible (plus sûr que YAML)
if [ ${#roles[@]} -eq 0 ]; then
  log "WARNING: No roles specified, Ansible may not perform any actions"
  roles_list="[]"
else
  roles_json=$(printf '"%s",' "${roles[@]}" | sed 's/,$//')
  roles_list="[$roles_json]"
fi

# Determine group based on template name
if [[ "$TEMPLATE_NAME" == *deb* ]]; then
  GROUP="Deb-SRV"
elif [[ "$TEMPLATE_NAME" == *rocky* ]]; then
  GROUP="Rocky-SRV"
else
  GROUP="Lab"
fi

log "Assigned to group: ${GROUP}"
log "Roles JSON: ${roles_list}"
log "=========================================="

# Lancer ansible-playbook avec tags ou rôles dynamiques
log "Executing: ansible-playbook ${PLAYBOOK_NAME} -i ${INVENTORY_FILE} --extra-vars '{\"target\":\"${GROUP}\", \"roles\":${roles_list}}' -u ansible"

if ansible-playbook "$PLAYBOOK_NAME" \
  -i "$INVENTORY_FILE" \
  --extra-vars "{\"target\":\"$GROUP\", \"roles\":$roles_list}" \
  -u ansible; then
  log "SUCCESS: Ansible provisioning completed for ${VM_NAME}"
else
  error "Ansible provisioning failed for ${VM_NAME}"
fi
