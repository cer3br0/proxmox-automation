# /Infra/main.tf

# Appel du module VM pour chaque VM définie
module "vms" {
  source = "./modules/vm"

  # On passe chaque VM individuellement au module
  for_each = { for vm in var.vms : vm.name => vm }

  # Configuration Proxmox (héritée du root)
  # Pas besoin de passer les credentials car le provider est configuré au niveau root

  # Configuration de la VM
  vm_name     = each.value.name
  target_node = each.value.target_node
  vmid        = each.value.vmid
  template    = each.value.template
  description = each.value.description
  # Ressources
  cores    = each.value.cores
  sockets  = each.value.sockets
  cpu_type = each.value.cpu_type
  memory   = each.value.memory

  # Disque
  disk_size    = each.value.disk_size
  disk_type    = each.value.disk_type
  disk_storage = each.value.disk_storage

  # Réseau
  network_bridge = each.value.network_bridge
  network_model  = each.value.network_model
  network_tag    = each.value.network_tag

  # Cloud-init
  cloud_init = each.value.cloud_init

  # Options
  boot_order    = each.value.boot_order
  onboot        = each.value.onboot
  agent_enabled = each.value.agent_enabled

  # Tags
  tags = each.value.tags
}
locals {
  vm_roles = { for vm in var.vms : vm.name => vm.ansible_roles }
}


resource "null_resource" "update_inventory" {
  for_each = module.vms

  triggers = {
    name     = each.value.vm_name
    template = each.value.template
    ip       = each.value.ip_address
  }

  provisioner "local-exec" {
    when       = create
    command    = "bash ./scripts/add_to_inventory.sh '${self.triggers.name}' '${self.triggers.ip}' '${self.triggers.template}'"
    on_failure = fail
  }

  provisioner "local-exec" {
    when       = destroy
    command    = "bash ./scripts/remove_from_inventory.sh '${self.triggers.name}'"
    on_failure = continue # Allow destroy to continue even if script fails
  }

  depends_on = [module.vms]
}

resource "null_resource" "ansible_provision" {
  for_each = module.vms

  triggers = {
    name     = each.value.vm_name
    template = each.value.template
    ip       = each.value.ip_address
    roles    = join(",", local.vm_roles[each.value.vm_name])
  }

  provisioner "local-exec" {
    command = <<-EOT
      set -e
      MAX_RETRIES=3
      RETRY_COUNT=0
      RETRY_DELAY=10

      echo "[$(date +'%Y-%m-%d %H:%M:%S')] Starting Ansible provisioning for ${self.triggers.name}"

      until [ $RETRY_COUNT -ge $MAX_RETRIES ]; do
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] Attempt $((RETRY_COUNT + 1)) of $MAX_RETRIES"

        if bash ./scripts/run_ansible.sh '${self.triggers.name}' '${self.triggers.ip}' '${self.triggers.template}' ${join(" ", local.vm_roles[each.value.vm_name])}; then
          echo "[$(date +'%Y-%m-%d %H:%M:%S')] SUCCESS: Ansible provisioning completed for ${self.triggers.name}"
          exit 0
        else
          RETRY_COUNT=$((RETRY_COUNT + 1))
          if [ $RETRY_COUNT -lt $MAX_RETRIES ]; then
            echo "[$(date +'%Y-%m-%d %H:%M:%S')] WARNING: Ansible provisioning failed, retrying in ${RETRY_DELAY}s..."
            sleep $RETRY_DELAY
            RETRY_DELAY=$((RETRY_DELAY * 2))  # Exponential backoff
          fi
        fi
      done

      echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Ansible provisioning failed after $MAX_RETRIES attempts for ${self.triggers.name}"
      exit 1
    EOT

    on_failure = fail
  }

  depends_on = [null_resource.update_inventory]
}
