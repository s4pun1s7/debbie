#!/bin/bash
# VM Tools Module for Debbie
# Optimizations for QEMU, VirtualBox, and other virtualization platforms

source "$(dirname "$0")/../lib/utils.sh"

install_vm_tools() {
    log "Installing VM tools and optimizations..."
    
    # Detect virtualization platform
    detect_virtualization
    
    # Install guest additions based on detected platform
    install_guest_additions
    
    # Apply VM-specific optimizations
    apply_vm_optimizations
    
    # Install QEMU guest agent if applicable
    install_qemu_guest_agent
    
    success "VM tools installation completed!"
}

detect_virtualization() {
    log "Detecting virtualization platform..."
    
    if command_exists systemd-detect-virt; then
        VIRT_TYPE=$(systemd-detect-virt)
        log "Detected virtualization: $VIRT_TYPE"
    else
        # Fallback detection
        if grep -q "QEMU\|KVM" /proc/cpuinfo; then
            VIRT_TYPE="qemu"
        elif lspci | grep -q "VirtualBox"; then
            VIRT_TYPE="oracle"
        elif lspci | grep -q "VMware"; then
            VIRT_TYPE="vmware"
        else
            VIRT_TYPE="unknown"
        fi
        
        log "Detected virtualization (fallback): $VIRT_TYPE"
    fi
}

install_guest_additions() {
    case "$VIRT_TYPE" in
        "qemu"|"kvm")
            install_qemu_tools
            ;;
        "oracle"|"virtualbox")
            install_virtualbox_additions
            ;;
        "vmware")
            install_vmware_tools
            ;;
        "xen")
            install_xen_tools
            ;;
        *)
            log "Unknown or no virtualization detected, installing generic tools"
            install_generic_vm_tools
            ;;
    esac
}

install_qemu_tools() {
    log "Installing QEMU guest tools..."
    
    local qemu_packages=(
        qemu-guest-agent
        spice-vdagent
        xserver-xorg-video-qxl
    )
    
    install_packages "${qemu_packages[@]}"
    
    # Enable and start QEMU guest agent
    enable_service qemu-guest-agent
    start_service qemu-guest-agent
    
    # Configure SPICE agent for better display
    if [[ -n "$DISPLAY" ]]; then
        enable_service spice-vdagent
        start_service spice-vdagent
    fi
}

install_virtualbox_additions() {
    log "Installing VirtualBox Guest Additions..."
    
    # Install kernel headers and build tools
    install_packages \
        linux-headers-$(uname -r) \
        build-essential \
        module-assistant \
        dkms
    
    # Install VirtualBox guest additions
    install_packages virtualbox-guest-utils virtualbox-guest-x11
    
    # Add user to vboxsf group for shared folders
    add_user_to_group vboxsf
    
    # Enable guest services
    enable_service virtualbox-guest-utils
    start_service virtualbox-guest-utils
}

install_vmware_tools() {
    log "Installing VMware tools..."
    
    install_packages open-vm-tools open-vm-tools-desktop
    
    # Enable VMware services
    enable_service open-vm-tools
    start_service open-vm-tools
}

install_xen_tools() {
    log "Installing Xen tools..."
    
    install_packages xe-guest-utilities
    
    enable_service xe-linux-distribution
    start_service xe-linux-distribution
}

install_generic_vm_tools() {
    log "Installing generic VM optimization tools..."
    
    # Install tools that are useful in any VM
    install_packages \
        htop \
        iotop \
        nethogs \
        dstat \
        sysstat \
        lm-sensors
}

install_qemu_guest_agent() {
    if [[ "$VIRT_TYPE" == "qemu" || "$VIRT_TYPE" == "kvm" ]]; then
        log "Configuring QEMU guest agent..."
        
        # Ensure guest agent is installed and configured
        install_packages qemu-guest-agent
        
        # Create guest agent configuration
        sudo tee /etc/qemu/qemu-ga.conf > /dev/null << 'EOF'
[general]
daemon = true
method = virtio-serial
path = /dev/virtio-ports/org.qemu.guest_agent.0
logfile = /var/log/qemu-ga.log
pidfile = /var/run/qemu-ga.pid

[logging]
level = info
EOF
        
        # Enable and start the service
        enable_service qemu-guest-agent
        start_service qemu-guest-agent
    fi
}

apply_vm_optimizations() {
    log "Applying VM-specific optimizations..."
    
    # Disable unnecessary services in VM
    disable_unnecessary_services
    
    # Optimize kernel parameters for VM
    optimize_kernel_params
    
    # Configure swap for VM environment
    configure_vm_swap
    
    # Optimize disk I/O
    optimize_disk_io
    
    # Configure network optimizations
    optimize_network
}

disable_unnecessary_services() {
    log "Disabling unnecessary services for VM environment..."
    
    # Services typically not needed in VMs
    local services_to_disable=(
        bluetooth
        cups
        avahi-daemon
        ModemManager
        whoopsie
        apport
    )
    
    for service in "${services_to_disable[@]}"; do
        if systemctl is-enabled "$service" >/dev/null 2>&1; then
            log "Disabling service: $service"
            sudo systemctl disable "$service" 2>/dev/null || true
        fi
    done
}

optimize_kernel_params() {
    log "Optimizing kernel parameters for VM..."
    
    # Create VM-specific sysctl configuration
    sudo tee /etc/sysctl.d/99-vm-optimizations.conf > /dev/null << 'EOF'
# VM Optimizations for Debbie

# Reduce swappiness in VM environment
vm.swappiness = 10

# Improve responsiveness
vm.dirty_ratio = 15
vm.dirty_background_ratio = 5

# Network optimizations
net.core.rmem_default = 262144
net.core.rmem_max = 16777216
net.core.wmem_default = 262144
net.core.wmem_max = 16777216

# TCP optimizations
net.ipv4.tcp_congestion_control = bbr
net.ipv4.tcp_slow_start_after_idle = 0

# File system optimizations
fs.file-max = 2097152
EOF
    
    # Apply the settings
    sudo sysctl -p /etc/sysctl.d/99-vm-optimizations.conf
}

configure_vm_swap() {
    log "Configuring swap for VM environment..."
    
    # Check current swap
    local swap_size=$(free -m | awk '/^Swap:/ {print $2}')
    
    if [[ "$swap_size" -eq 0 ]]; then
        log "No swap detected, creating swap file..."
        
        # Create 2GB swap file
        sudo fallocate -l 2G /swapfile
        sudo chmod 600 /swapfile
        sudo mkswap /swapfile
        sudo swapon /swapfile
        
        # Add to fstab
        echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
        
        success "2GB swap file created and enabled"
    else
        log "Swap already configured (${swap_size}MB)"
    fi
}

optimize_disk_io() {
    log "Optimizing disk I/O for VM..."
    
    # Create udev rule for VM disk optimization
    sudo tee /etc/udev/rules.d/60-vm-disk-optimization.rules > /dev/null << 'EOF'
# VM Disk I/O Optimizations
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
EOF
    
    # Reload udev rules
    sudo udevadm control --reload-rules
    sudo udevadm trigger
}

optimize_network() {
    log "Optimizing network for VM environment..."
    
    # Network interface optimizations
    cat > /tmp/network-optimization.sh << 'EOF'
#!/bin/bash
# Apply network optimizations to all interfaces

for interface in $(ip link show | grep -E "^[0-9]+:" | awk -F: '{print $2}' | tr -d ' ' | grep -v lo); do
    # Enable TCP segmentation offload if supported
    ethtool -K "$interface" tso on 2>/dev/null || true
    ethtool -K "$interface" gso on 2>/dev/null || true
    ethtool -K "$interface" gro on 2>/dev/null || true
done
EOF
    
    sudo chmod +x /tmp/network-optimization.sh
    sudo /tmp/network-optimization.sh
    rm /tmp/network-optimization.sh
}

create_vm_tools() {
    log "Creating VM management tools..."
    
    ensure_dir "$HOME/.local/bin"
    
    # VM info script
    cat > "$HOME/.local/bin/vm-info" << 'EOF'
#!/bin/bash
# Display VM information

echo "=== VM Information ==="
echo

# Virtualization detection
if command -v systemd-detect-virt >/dev/null 2>&1; then
    echo "Virtualization: $(systemd-detect-virt)"
else
    echo "Virtualization: Unknown"
fi

# Memory info
echo "Memory: $(free -h | awk '/^Mem:/ {print $2 " total, " $3 " used, " $7 " available"}')"

# Disk info
echo "Disk Usage:"
df -h | grep -E "^/dev/" | awk '{print "  " $1 ": " $3 "/" $2 " (" $5 " used)"}'

# Network interfaces
echo "Network Interfaces:"
ip -br link show | grep -v lo | awk '{print "  " $1 ": " $3}'

# Guest agent status
if systemctl is-active qemu-guest-agent >/dev/null 2>&1; then
    echo "QEMU Guest Agent: Active"
elif systemctl is-active virtualbox-guest-utils >/dev/null 2>&1; then
    echo "VirtualBox Guest Utilities: Active"
elif systemctl is-active open-vm-tools >/dev/null 2>&1; then
    echo "VMware Tools: Active"
else
    echo "Guest Tools: Not detected"
fi

# VM-specific optimizations status
echo "VM Optimizations: $([ -f /etc/sysctl.d/99-vm-optimizations.conf ] && echo "Applied" || echo "Not applied")"
EOF
    
    chmod +x "$HOME/.local/bin/vm-info"
    
    # VM performance monitoring script
    cat > "$HOME/.local/bin/vm-monitor" << 'EOF'
#!/bin/bash
# Simple VM performance monitor

watch -n 2 '
echo "=== VM Performance Monitor ==="
echo
echo "CPU Usage:"
top -bn1 | grep "Cpu(s)" | awk "{print \"  \" \$2 \" user, \" \$4 \" system, \" \$8 \" idle\"}"
echo
echo "Memory Usage:"
free -h | awk "/^Mem:/ {print \"  \" \$3 \"/\" \$2 \" (\" int(\$3/\$2*100) \"%)\"}"
echo
echo "Disk I/O:"
iostat -d 1 1 | tail -n +4 | head -n -1 | awk "{if(\$1 != \"\") print \"  \" \$1 \": \" \$4 \" reads/s, \" \$5 \" writes/s\"}"
echo
echo "Network Traffic:"
cat /proc/net/dev | grep -E "(eth|ens|enp)" | awk -F: "{print \"  \" \$1 \": RX \" int(\$2/1024/1024) \"MB, TX \" int(\$10/1024/1024) \"MB\"}"
'
EOF
    
    chmod +x "$HOME/.local/bin/vm-monitor"
}

setup_vm_aliases() {
    log "Setting up VM-specific aliases..."
    
    # VM management aliases
    cat >> "$HOME/.bashrc" << 'EOF'

# Debbie VM Aliases
alias vm-info='~/.local/bin/vm-info'
alias vm-monitor='~/.local/bin/vm-monitor'
alias vm-optimize='sudo sysctl -p /etc/sysctl.d/99-vm-optimizations.conf'
alias vm-services='systemctl status qemu-guest-agent virtualbox-guest-utils open-vm-tools 2>/dev/null | grep -E "(Active|Loaded)"'
EOF
}

# Main execution
if [[ "$VM_GUEST_ADDITIONS" == "auto" ]]; then
    if is_vm; then
        install_vm_tools
        create_vm_tools
        setup_vm_aliases
    else
        log "Not running in VM, skipping VM tools installation"
    fi
elif [[ "$VM_GUEST_ADDITIONS" == "force" ]]; then
    install_vm_tools
    create_vm_tools
    setup_vm_aliases
else
    log "VM tools installation skipped (disabled in config)"
fi