#!/bin/bash
# Base System Module for Debbie

source "$(dirname "$0")/../lib/utils.sh"

install_base() {
    log "Installing base system packages..."
    
    # Update package lists
    sudo apt update
    
    # Essential packages
    local base_packages=(
        curl
        wget
        git
        vim
        nano
        htop
        tree
        unzip
        zip
        software-properties-common
        apt-transport-https
        ca-certificates
        gnupg
        lsb-release
        dirmngr
        sudo
        systemd
        systemd-sysv
        dbus
        network-manager
        wireless-tools
        wpasupplicant
        openssh-client
        openssh-server
        ufw
        fail2ban
        rsync
        cron
        logrotate
        man-db
        manpages
        info
        less
        grep
        sed
        awk
        find
        locate
        which
        file
        psmisc
        procps
        util-linux
        coreutils
        moreutils
        bash-completion
        command-not-found
    )
    
    install_packages "${base_packages[@]}"
    
    # Configure SSH
    configure_ssh
    
    # Configure firewall
    configure_firewall
    
    # Set up user directories
    setup_user_dirs
    
    success "Base system installation completed!"
}

configure_ssh() {
    log "Configuring SSH..."
    
    # Backup original SSH config
    backup_config "/etc/ssh/sshd_config"
    
    # SSH hardening
    if [[ "$HARDEN_SSH" == "true" ]]; then
        local ssh_config="/etc/ssh/sshd_config"
        
        # Create secure SSH config
        sudo tee "$ssh_config" > /dev/null << 'EOF'
# Debbie SSH Configuration
Port 22
Protocol 2

# Authentication
PermitRootLogin no
PasswordAuthentication yes
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys

# Security
X11Forwarding no
AllowTcpForwarding no
GatewayPorts no
PermitTunnel no
Banner /etc/issue.net

# Limits
MaxAuthTries 3
MaxSessions 2
ClientAliveInterval 300
ClientAliveCountMax 2

# Logging
SyslogFacility AUTH
LogLevel INFO
EOF
        
        # Restart SSH service
        sudo systemctl restart sshd
        enable_service sshd
    fi
}

configure_firewall() {
    if [[ "$INSTALL_FIREWALL" == "true" ]]; then
        log "Configuring UFW firewall..."
        
        # Reset UFW to defaults
        sudo ufw --force reset
        
        # Default policies
        sudo ufw default deny incoming
        sudo ufw default allow outgoing
        
        # Allow SSH
        sudo ufw allow ssh
        
        # Enable firewall
        sudo ufw --force enable
        
        success "Firewall configured and enabled"
    fi
}

setup_user_dirs() {
    log "Setting up user directories..."
    
    if [[ "$CREATE_DEV_DIRS" == "true" ]]; then
        ensure_dir "$HOME/dev"
        ensure_dir "$HOME/scripts"
        ensure_dir "$HOME/bin"
    fi
    
    if [[ "$CREATE_PROJECTS_DIR" == "true" ]]; then
        ensure_dir "$HOME/projects"
        ensure_dir "$HOME/workspace"
    fi
    
    # Standard user directories
    ensure_dir "$HOME/Downloads"
    ensure_dir "$HOME/Documents"
    ensure_dir "$HOME/Pictures"
    ensure_dir "$HOME/Videos"
    ensure_dir "$HOME/Music"
    
    # Add local bin to PATH if not present
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        add_to_file 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc"
    fi
}

# Main execution
install_base