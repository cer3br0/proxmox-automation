# Docker Update Role

This Ansible role updates Docker and its components on Linux systems.

## Description

The `docker-update` role provides a safe and controlled way to update Docker Engine, Docker CLI, containerd, and Docker plugins (Buildx, Compose) across Debian/Ubuntu and RedHat/Rocky Linux systems. It includes options to stop containers before updates, restart the Docker service, and prune unused resources.

## Requirements

- Ansible 2.9 or higher
- Docker must already be installed (use the `docker` role first)
- Target systems: Debian/Ubuntu or RedHat/Rocky Linux
- Root or sudo privileges

## Role Variables

### Available variables (in `defaults/main.yml`):

```yaml
# Update Docker packages
docker_update_packages: true

# Update Docker Compose plugin
docker_update_compose: true

# Restart Docker service after update
docker_restart_after_update: false

# Stop all containers before update (recommended for major updates)
docker_stop_containers_before_update: false

# Prune unused Docker resources after update
docker_prune_after_update: false

# Docker packages to update (Debian/Ubuntu)
docker_packages_debian:
  - docker-ce
  - docker-ce-cli
  - containerd.io
  - docker-buildx-plugin
  - docker-compose-plugin

# Docker packages to update (RedHat/Rocky)
docker_packages_redhat:
  - docker-ce
  - docker-ce-cli
  - containerd.io
  - docker-buildx-plugin
  - docker-compose-plugin
```

## Dependencies

- Docker must be installed (this role will fail if Docker is not present)

## Example Playbook

### Basic update (safe):

```yaml
- hosts: docker_servers
  roles:
    - docker-update
```

### Update with service restart:

```yaml
- hosts: docker_servers
  roles:
    - role: docker-update
      vars:
        docker_restart_after_update: true
```

### Safe major update (stop containers first):

```yaml
- hosts: docker_servers
  roles:
    - role: docker-update
      vars:
        docker_stop_containers_before_update: true
        docker_restart_after_update: true
```

### Update and cleanup:

```yaml
- hosts: docker_servers
  roles:
    - role: docker-update
      vars:
        docker_prune_after_update: true
        docker_restart_after_update: true
```

## Tags

- `docker` - All Docker tasks
- `docker-update` - All update tasks
- `prune` - Docker resource cleanup tasks

### Usage with tags:

```bash
# Only update Docker packages, skip pruning
ansible-playbook playbook.yml --tags docker-update --skip-tags prune

# Only prune Docker resources
ansible-playbook playbook.yml --tags prune
```

## Important Notes

### Safety Considerations:

1. **Stopping Containers**: Set `docker_stop_containers_before_update: true` for major version updates to avoid issues
2. **Service Restart**: Docker service restart may cause brief downtime for running containers
3. **Pruning**: Only use `docker_prune_after_update: true` if you're sure you don't need old images/volumes

### Best Practices:

1. Test updates in a non-production environment first
2. Backup important data before major updates
3. Review release notes for breaking changes
4. Consider using `docker_stop_containers_before_update` for production systems

## Handlers

- `restart docker` - Restarts the Docker service (triggered by package updates)

## License

BSD

## Author Information

Cer3br0
