#!/bin/bash
# Debbie Main Installer
# Modular installation script for Debbie flavor

set -euo pipefail

# Source utility functions
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Configuration
CONFIG_FILE="$SCRIPT_DIR/config/debbie.conf"
MODULES_DIR="$SCRIPT_DIR/modules"

# Load configuration
load_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        source "$CONFIG_FILE"
    else
        warn "Configuration file not found. Using defaults."
    fi
}

# Display installation menu
show_menu() {
    echo
    echo "╔════════════════════════════════════════════╗"
    echo "║              DEBBIE INSTALLER              ║"
    echo "║        Omarchy-inspired Debian flavor      ║"
    echo "╚════════════════════════════════════════════╝"
    echo
    echo "Available installation modules:"
    echo
    echo "1) Full Installation (recommended)"
    echo "2) Window Manager Only"
    echo "3) Docker Setup Only"
    echo "4) Development Tools"
    echo "5) Custom Selection"
    echo "6) Exit"
    echo
}

# Install selected modules
install_module() {
    local module="$1"
    local module_script="$MODULES_DIR/$module.sh"
    
    if [[ -f "$module_script" ]]; then
        log "Installing module: $module"
        chmod +x "$module_script"
        "$module_script"
    else
        error "Module script not found: $module_script"
        return 1
    fi
}

# Full installation
full_install() {
    log "Starting full Debbie installation..."
    
    install_module "base"
    install_module "window-manager"
    install_module "docker"
    install_module "development"
    install_module "customization"
    install_module "vm-tools"
    
    log "Full installation completed!"
}

# Custom module selection
custom_install() {
    echo "Available modules:"
    local modules=($(ls "$MODULES_DIR"/*.sh | xargs -n1 basename | sed 's/.sh$//' | sort))
    
    for i in "${!modules[@]}"; do
        echo "$((i+1))) ${modules[i]}"
    done
    
    echo
    read -p "Enter module numbers (space-separated): " -a selections
    
    for selection in "${selections[@]}"; do
        if [[ "$selection" =~ ^[0-9]+$ ]] && [[ "$selection" -ge 1 ]] && [[ "$selection" -le "${#modules[@]}" ]]; then
            install_module "${modules[$((selection-1))]}"
        else
            warn "Invalid selection: $selection"
        fi
    done
}

# Main menu loop
main_menu() {
    while true; do
        show_menu
        read -p "Select an option (1-6): " choice
        
        case $choice in
            1)
                full_install
                break
                ;;
            2)
                install_module "window-manager"
                ;;
            3)
                install_module "docker"
                ;;
            4)
                install_module "development"
                ;;
            5)
                custom_install
                ;;
            6)
                log "Exiting installer..."
                exit 0
                ;;
            *)
                error "Invalid option. Please select 1-6."
                ;;
        esac
        
        echo
        read -p "Press Enter to continue..."
    done
}

# Main execution
main() {
    log "Debbie Installer v1.0"
    
    # Check permissions
    check_sudo_access
    
    # Load configuration
    load_config
    
    # Create necessary directories
    create_directories
    
    # Show menu
    main_menu
    
    log "Installation process completed!"
    log "Please reboot your system to apply all changes."
}

# Run main function
main "$@"