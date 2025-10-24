# VM Power Management

Scripts to remotely control VM power state (start/stop) using Proxmox VM IDs.

## Description

These scripts allow you to manage VM power state via SSH to the Proxmox host. They provide a simple interactive interface to start or shutdown multiple VMs at once.

## Prerequisites

### 1. SSH Key-Based Authentication

Ensure you have passwordless SSH access to your Proxmox host:

```bash
# Generate SSH key if you don't have one
ssh-keygen -t rsa -b 4096

# Copy to Proxmox host
ssh-copy-id root@your-proxmox-host
```

### 2. Sudo Permissions

The remote user needs sudo permissions for `qm` commands. Add this to `/etc/sudoers` on the Proxmox host:

```bash
# Allow specific user to start/stop VMs without password
your-user ALL=(ALL) NOPASSWD: /usr/sbin/qm start *, /usr/sbin/qm stop *

# Or for root user
root ALL=(ALL) NOPASSWD: /usr/sbin/qm start *, /usr/sbin/qm stop *
```

## Configuration

### Environment Variables

The scripts use environment variables for configuration. You can set them in two ways:

#### Option 1: Export variables directly

```bash
export PROXMOX_HOST="192.168.1.100"
export PROXMOX_USER="root"
```

#### Option 2: Use the config.env file (recommended)

1. Copy the example configuration:
   ```bash
   cp ../../config.env.example ../../config.env
   ```

2. Edit `config.env` with your values:
   ```bash
   export PROXMOX_HOST="192.168.1.100"
   export PROXMOX_USER="root"
   ```

3. Source the configuration:
   ```bash
   source ../../config.env
   ```

### Required Variables

- `PROXMOX_HOST`: IP address or hostname of your Proxmox server
- `PROXMOX_USER`: SSH user with sudo permissions (default: root)

## Usage

### Shutdown VMs

```bash
# Set environment variables
export PROXMOX_HOST="192.168.1.100"
export PROXMOX_USER="root"

# Run the shutdown script
./shutdown.sh

# Enter VM IDs when prompted (space-separated)
Which VMs to shutdown (use space as separator) : 100 101 102
```

### Start VMs

```bash
# Set environment variables
export PROXMOX_HOST="192.168.1.100"
export PROXMOX_USER="root"

# Run the wake-up script
./wake-up.sh

# Enter VM IDs when prompted (space-separated)
Which VMs to switch on (use space as separator) : 100 101 102
```

## Features

- **Input Validation**: Ensures VM IDs are numeric
- **Error Handling**: Reports success/failure for each VM
- **Logging**: Timestamps all operations
- **Summary Report**: Shows total VMs processed and any failures
- **Safe Execution**: Uses `set -euo pipefail` for error detection

## Example Output

```
[2025-01-15 14:30:00] Proxmox VM Shutdown Tool
[2025-01-15 14:30:00] Target host: 192.168.1.100
Which VMs to shutdown (use space as separator) : 100 101
[2025-01-15 14:30:05] Shutting down VM: 100...
[2025-01-15 14:30:08] SUCCESS: VM 100 is now off
[2025-01-15 14:30:08] Shutting down VM: 101...
[2025-01-15 14:30:11] SUCCESS: VM 101 is now off
[2025-01-15 14:30:11] ==========================================
[2025-01-15 14:30:11] Shutdown operation completed
[2025-01-15 14:30:11] Total VMs processed: 2
[2025-01-15 14:30:11] Failed: 0
[2025-01-15 14:30:11] All VMs successfully shut down
```

## Troubleshooting

### Error: PROXMOX_HOST environment variable not set

```bash
# Solution: Export the required variable
export PROXMOX_HOST="192.168.1.100"
```

### Error: Permission denied

```bash
# Solution: Verify sudo permissions on Proxmox host
ssh root@proxmox-host
sudo visudo
# Add the line mentioned in Prerequisites
```

### Error: Connection refused

```bash
# Solution: Verify SSH access
ssh root@proxmox-host
# If this fails, check SSH keys and network connectivity
```

## Author

Cer3br0