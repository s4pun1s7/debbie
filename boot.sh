#!/bin/bash
# Debbie Bootstrap Script
# curl -fsSL https://raw.githubusercontent.com/s4pun1s7/debbie/main/boot.sh | bash

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }
debug() { echo -e "${BLUE}[DEBUG]${NC} $1"; }

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        error "This script should not be run as root. Run as regular user with sudo access."
        exit 1
    fi
}

# Check if running on Debian
check_debian() {
    if ! command -v apt &> /dev/null; then
        error "This script is designed for Debian-based systems only."
        exit 1
    fi
    
    if ! grep -q "debian\|ubuntu" /etc/os-release; then
        warn "This might not be a Debian-based system. Proceeding anyway..."
    fi
}

# Update system packages
update_system() {
    log "Updating system packages..."
    sudo apt update && sudo apt upgrade -y
}

# Install essential packages
install_essentials() {
    log "Installing essential packages..."
    sudo apt install -y \
        curl \
        wget \
        git \
        build-essential \
        apt-transport-https \
        ca-certificates \
        gnupg \
        lsb-release \
        software-properties-common
}

# Clone Debbie repository
clone_debbie() {
    local repo_dir="$HOME/.debbie"
    
    if [[ -d "$repo_dir" ]]; then
        log "Debbie already exists at $repo_dir. Updating..."
        cd "$repo_dir" && git pull
    else
        log "Cloning Debbie repository..."
        git clone https://github.com/s4pun1s7/debbie.git "$repo_dir"
    fi
    
    cd "$repo_dir"
}

# Run the main installer
run_installer() {
    log "Running Debbie installer..."
    if [[ -f "install.sh" ]]; then
        chmod +x install.sh
        ./install.sh
    else
        error "install.sh not found in repository"
        exit 1
    fi
}

# Main execution
main() {
    log "Starting Debbie installation..."
    
    check_root
    check_debian
    update_system
    install_essentials
    clone_debbie
    run_installer
    
    log "Debbie installation completed!"
    log "Restart your system to enjoy your new anarchy-inspired Debian flavor."
}

# Run main function
main "$@"