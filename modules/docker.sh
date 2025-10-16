#!/bin/bash
# Docker Module for Debbie

source "$(dirname "$0")/../lib/utils.sh"

install_docker() {
    log "Installing Docker and related tools..."
    
    if [[ "$INSTALL_DOCKER" != "true" ]]; then
        log "Docker installation skipped (disabled in config)"
        return 0
    fi
    
    # Remove old Docker packages
    sudo apt remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
    
    # Install dependencies
    install_packages \
        apt-transport-https \
        ca-certificates \
        curl \
        gnupg \
        lsb-release
    
    # Add Docker GPG key
    curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Add Docker repository
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Update package lists
    sudo apt update
    
    # Install Docker Engine
    install_packages docker-ce docker-ce-cli containerd.io
    
    # Install Docker Compose
    if [[ "$DOCKER_COMPOSE" == "true" ]]; then
        install_docker_compose
    fi
    
    # Configure Docker
    configure_docker
    
    # Add user to docker group
    if [[ "$ADD_USER_TO_DOCKER" == "true" ]]; then
        add_user_to_group docker
        log "User added to docker group. Please log out and back in for changes to take effect."
    fi
    
    # Enable and start Docker service
    enable_service docker
    start_service docker
    
    # Install additional Docker tools
    install_docker_tools
    
    success "Docker installation completed!"
}

install_docker_compose() {
    log "Installing Docker Compose..."
    
    # Get latest version
    local compose_version
    compose_version=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep -oP '"tag_name": "\K(.*)(?=")')
    
    # Download and install Docker Compose
    sudo curl -L "https://github.com/docker/compose/releases/download/${compose_version}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    
    # Create symlink for easier access
    sudo ln -sf /usr/local/bin/docker-compose /usr/bin/docker-compose
    
    success "Docker Compose installed: $compose_version"
}

configure_docker() {
    log "Configuring Docker daemon..."
    
    # Create Docker daemon configuration
    sudo mkdir -p /etc/docker
    
    cat << 'EOF' | sudo tee /etc/docker/daemon.json > /dev/null
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "10m",
        "max-file": "3"
    },
    "storage-driver": "overlay2",
    "default-ulimits": {
        "nofile": {
            "Name": "nofile",
            "Hard": 64000,
            "Soft": 64000
        }
    }
}
EOF
    
    # VM optimizations
    if is_vm; then
        log "Applying VM-specific Docker optimizations..."
        
        # Add VM-specific settings
        sudo tee -a /etc/docker/daemon.json > /dev/null << 'EOF'
{
    "storage-opts": [
        "overlay2.override_kernel_check=true"
    ]
}
EOF
    fi
    
    # Restart Docker to apply configuration
    sudo systemctl restart docker
}

install_docker_tools() {
    log "Installing additional Docker tools..."
    
    # Install lazydocker (terminal UI for Docker)
    if command_exists curl; then
        curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash
    fi
    
    # Install ctop (container monitoring)
    if command_exists wget; then
        sudo wget https://github.com/bcicen/ctop/releases/download/v0.7.7/ctop-0.7.7-linux-amd64 -O /usr/local/bin/ctop
        sudo chmod +x /usr/local/bin/ctop
    fi
    
    # Install dive (Docker image analyzer)
    local dive_version
    dive_version=$(curl -s https://api.github.com/repos/wagoodman/dive/releases/latest | grep -oP '"tag_name": "\K(.*)(?=")')
    wget "https://github.com/wagoodman/dive/releases/download/${dive_version}/dive_${dive_version#v}_linux_amd64.deb"
    sudo dpkg -i "dive_${dive_version#v}_linux_amd64.deb" || sudo apt install -f -y
    rm "dive_${dive_version#v}_linux_amd64.deb"
}

create_docker_aliases() {
    log "Creating useful Docker aliases..."
    
    # Docker aliases
    cat >> "$HOME/.bashrc" << 'EOF'

# Debbie Docker Aliases
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dlogs='docker logs'
alias dstop='docker stop $(docker ps -q)'
alias drm='docker rm $(docker ps -aq)'
alias drmi='docker rmi $(docker images -q)'
alias dprune='docker system prune -af'
alias dc='docker-compose'
alias dcup='docker-compose up -d'
alias dcdown='docker-compose down'
alias dclogs='docker-compose logs -f'
EOF
}

create_docker_scripts() {
    log "Creating useful Docker scripts..."
    
    ensure_dir "$HOME/.local/bin"
    
    # Docker cleanup script
    cat > "$HOME/.local/bin/docker-cleanup" << 'EOF'
#!/bin/bash
# Docker cleanup script

echo "Cleaning up Docker..."

# Stop all running containers
echo "Stopping all containers..."
docker stop $(docker ps -q) 2>/dev/null

# Remove all containers
echo "Removing all containers..."
docker rm $(docker ps -aq) 2>/dev/null

# Remove all images
echo "Removing all images..."
docker rmi $(docker images -q) 2>/dev/null

# Remove all volumes
echo "Removing all volumes..."
docker volume rm $(docker volume ls -q) 2>/dev/null

# Remove all networks
echo "Removing all networks..."
docker network rm $(docker network ls -q) 2>/dev/null

# System prune
echo "Running system prune..."
docker system prune -af

echo "Docker cleanup completed!"
EOF
    
    chmod +x "$HOME/.local/bin/docker-cleanup"
    
    # Docker development environment script
    cat > "$HOME/.local/bin/docker-dev" << 'EOF'
#!/bin/bash
# Quick Docker development environment

usage() {
    echo "Usage: docker-dev <language>"
    echo "Available environments: node, python, golang, rust, php"
    exit 1
}

if [[ $# -eq 0 ]]; then
    usage
fi

case "$1" in
    "node"|"nodejs")
        docker run -it --rm -v $(pwd):/app -w /app node:latest bash
        ;;
    "python")
        docker run -it --rm -v $(pwd):/app -w /app python:latest bash
        ;;
    "golang"|"go")
        docker run -it --rm -v $(pwd):/app -w /app golang:latest bash
        ;;
    "rust")
        docker run -it --rm -v $(pwd):/app -w /app rust:latest bash
        ;;
    "php")
        docker run -it --rm -v $(pwd):/app -w /app php:latest bash
        ;;
    *)
        echo "Unknown environment: $1"
        usage
        ;;
esac
EOF
    
    chmod +x "$HOME/.local/bin/docker-dev"
}

test_docker_installation() {
    log "Testing Docker installation..."
    
    # Test Docker
    if docker --version; then
        success "Docker is working!"
    else
        error "Docker installation failed!"
        return 1
    fi
    
    # Test Docker Compose
    if command_exists docker-compose; then
        if docker-compose --version; then
            success "Docker Compose is working!"
        else
            warn "Docker Compose installation may have issues"
        fi
    fi
    
    # Run hello-world container
    if docker run --rm hello-world > /dev/null 2>&1; then
        success "Docker can run containers successfully!"
    else
        warn "Docker container execution test failed. You may need to log out and back in."
    fi
}

# Main execution
install_docker
create_docker_aliases
create_docker_scripts
test_docker_installation