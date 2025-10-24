# Packages Role

This Ansible role manages package installation, updates, and removal on Linux systems.

## Description

The `packages` role provides a flexible way to install and manage packages across different Linux distributions (Debian/Ubuntu and RedHat/Rocky). It supports common packages, distribution-specific packages, custom packages, and package removal.

## Requirements

- Ansible 2.9 or higher
- Target systems: Debian/Ubuntu or RedHat/Rocky Linux

## Role Variables

### Available variables (in `defaults/main.yml`):

```yaml
# Common packages to install on all systems
packages_common:
  - vim
  - curl
  - wget
  - git
  - htop
  - tree
  - net-tools
  - unzip
  - tar
  - rsync

# Debian/Ubuntu specific packages
packages_debian:
  - apt-transport-https
  - ca-certificates
  - software-properties-common
  - gnupg
  - lsb-release

# RedHat/Rocky specific packages
packages_redhat:
  - epel-release
  - yum-utils
  - bind-utils

# Custom packages (can be overridden per host/group)
packages_custom: []

# Packages to remove (optional)
packages_remove: []

# Update cache before installing
packages_update_cache: true

# Upgrade all packages
packages_upgrade_all: false
```

## Dependencies

None

## Example Playbook

### Basic usage with defaults:

```yaml
- hosts: servers
  roles:
    - packages
```

### With custom packages:

```yaml
- hosts: servers
  roles:
    - role: packages
      vars:
        packages_custom:
          - nginx
          - postgresql
          - redis
```

### Upgrade all packages:

```yaml
- hosts: servers
  roles:
    - role: packages
      vars:
        packages_upgrade_all: true
```

### Remove unwanted packages:

```yaml
- hosts: servers
  roles:
    - role: packages
      vars:
        packages_remove:
          - apache2
          - sendmail
```

## Tags

- `packages` - All package tasks
- `apt` - Debian/Ubuntu specific tasks
- `yum` - RedHat/Rocky specific tasks
- `upgrade` - Package upgrade tasks
- `custom` - Custom package installation
- `remove` - Package removal tasks

### Usage with tags:

```bash
# Only install packages, skip upgrades
ansible-playbook playbook.yml --tags packages --skip-tags upgrade

# Only install custom packages
ansible-playbook playbook.yml --tags custom
```

## License

BSD

## Author Information

Cer3br0
