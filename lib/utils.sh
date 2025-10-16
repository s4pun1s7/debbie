#!/bin/bash
# Debbie Utility Functions

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Logging functions
log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }
debug() { echo -e "${BLUE}[DEBUG]${NC} $1"; }
success() { echo -e "${CYAN}[SUCCESS]${NC} $1"; }

# Check if user has sudo access
check_sudo_access() {
    if ! sudo -n true 2>/dev/null; then
        warn "This script requires sudo access. Please enter your password when prompted."
        sudo -v
    fi
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Install package if not already installed
install_package() {
    local package="$1"
    if ! dpkg -l | grep -q "^ii  $package "; then
        log "Installing package: $package"
        sudo apt install -y "$package"
    else
        debug "Package already installed: $package"
    fi
}

# Install multiple packages
install_packages() {
    local packages=("$@")
    local to_install=()
    
    for package in "${packages[@]}"; do
        if ! dpkg -l | grep -q "^ii  $package "; then
            to_install+=("$package")
        fi
    done
    
    if [[ ${#to_install[@]} -gt 0 ]]; then
        log "Installing packages: ${to_install[*]}"
        sudo apt install -y "${to_install[@]}"
    else
        debug "All packages already installed"
    fi
}

# Create directory if it doesn't exist
ensure_dir() {
    local dir="$1"
    if [[ ! -d "$dir" ]]; then
        log "Creating directory: $dir"
        mkdir -p "$dir"
    fi
}

# Create necessary directories
create_directories() {
    ensure_dir "$HOME/.config"
    ensure_dir "$HOME/.local/bin"
    ensure_dir "$HOME/.local/share"
    ensure_dir "$HOME/.debbie"
}

# Backup existing configuration
backup_config() {
    local config_path="$1"
    local backup_dir="$HOME/.debbie/backups/$(date +%Y%m%d_%H%M%S)"
    
    if [[ -e "$config_path" ]]; then
        ensure_dir "$backup_dir"
        log "Backing up existing config: $config_path"
        cp -r "$config_path" "$backup_dir/"
    fi
}

# Download file with progress
download_file() {
    local url="$1"
    local output="$2"
    
    log "Downloading: $(basename "$output")"
    curl -fsSL "$url" -o "$output"
}

# Add line to file if not present
add_to_file() {
    local line="$1"
    local file="$2"
    
    if ! grep -Fxq "$line" "$file" 2>/dev/null; then
        echo "$line" >> "$file"
        debug "Added to $file: $line"
    fi
}

# Enable systemd service
enable_service() {
    local service="$1"
    if systemctl is-enabled "$service" >/dev/null 2>&1; then
        debug "Service already enabled: $service"
    else
        log "Enabling service: $service"
        sudo systemctl enable "$service"
    fi
}

# Start systemd service
start_service() {
    local service="$1"
    if systemctl is-active "$service" >/dev/null 2>&1; then
        debug "Service already running: $service"
    else
        log "Starting service: $service"
        sudo systemctl start "$service"
    fi
}

# Add user to group
add_user_to_group() {
    local group="$1"
    local user="${2:-$USER}"
    
    if groups "$user" | grep -q "\b$group\b"; then
        debug "User $user already in group: $group"
    else
        log "Adding user $user to group: $group"
        sudo usermod -aG "$group" "$user"
    fi
}

# Check if system is running in VM
is_vm() {
    if command_exists systemd-detect-virt; then
        systemd-detect-virt -q
    else
        # Fallback detection
        [[ -n "${VIRTUAL_ENV:-}" ]] || \
        grep -q "hypervisor" /proc/cpuinfo || \
        [[ "$(dmidecode -s system-product-name 2>/dev/null)" =~ (VirtualBox|VMware|QEMU) ]]
    fi
}

# Get system information
get_system_info() {
    echo "System Information:"
    echo "  OS: $(lsb_release -d | cut -f2-)"
    echo "  Kernel: $(uname -r)"
    echo "  Architecture: $(uname -m)"
    echo "  Memory: $(free -h | awk '/^Mem:/ {print $2}')"
    echo "  CPU: $(nproc) cores"
    
    if is_vm; then
        echo "  Environment: Virtual Machine"
    else
        echo "  Environment: Physical Machine"
    fi
}

# Progress bar function
progress_bar() {
    local duration=$1
    local progress=0
    local bar_length=50
    
    while [[ $progress -le $duration ]]; do
        local percentage=$((progress * 100 / duration))
        local filled_length=$((percentage * bar_length / 100))
        local bar=$(printf "%-${bar_length}s" "$(printf "#%.0s" $(seq 1 $filled_length))")
        
        printf "\r[%s] %d%%" "$bar" "$percentage"
        
        sleep 0.1
        ((progress++))
    done
    echo
}