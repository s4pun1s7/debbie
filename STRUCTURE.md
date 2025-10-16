# Debbie Project Structure

This document outlines the structure and components of the Debbie project.

## Overview

Debbie is an anarchy-inspired Debian-based Linux flavor featuring:
- Custom window managers (i3, dwm, bspwm, awesome)
- Docker-centric development workflow
- VM-friendly optimizations for QEMU/VirtualBox
- Modular installation system
- Modern development tools and environments

## Directory Structure

```
debbie/
├── README.md                 # Main project documentation
├── boot.sh                   # Bootstrap installer (curl-able)
├── install.sh                # Main installation script
├── config/
│   └── debbie.conf          # Main configuration file
├── lib/
│   └── utils.sh             # Utility functions library
├── modules/                 # Installation modules
│   ├── base.sh              # Base system packages
│   ├── window-manager.sh    # X11 and window manager setup
│   ├── docker.sh            # Docker and containerization
│   ├── development.sh       # Development tools and languages
│   ├── vm-tools.sh          # VM guest additions and optimizations
│   └── customization.sh     # Themes, fonts, and visual customization
├── dotfiles/                # User configuration files (future)
├── wallpapers/              # Custom wallpapers (future)
└── docs/                    # Additional documentation (future)
```

## Installation Flow

1. **Bootstrap (`boot.sh`)**
   - Downloads and runs the main installer
   - Performs initial system updates
   - Clones the repository to `~/.debbie`

2. **Main Installer (`install.sh`)**
   - Presents installation menu
   - Loads configuration from `config/debbie.conf`
   - Executes selected modules

3. **Modules**
   - Self-contained installation scripts
   - Can be run independently or as part of full installation
   - Each module handles specific functionality

## Configuration

The main configuration file `config/debbie.conf` allows customization of:
- Window manager selection
- Development environment preferences
- Security settings
- VM optimizations
- Package selections

## Key Features

### Window Manager Support
- **i3**: Tiling window manager with custom configuration
- **dwm**: Minimalist window manager (requires compilation)
- **bspwm**: Binary space partitioning window manager
- **awesome**: Dynamic window manager

### Development Environment
- **Languages**: Node.js, Python, Rust, Go support
- **Editors**: Neovim, VS Code, Emacs options
- **Tools**: Git, Docker, modern CLI utilities
- **Containers**: Docker with useful aliases and scripts

### VM Optimizations
- **Auto-detection**: Identifies virtualization platform
- **Guest Additions**: Installs appropriate tools for QEMU, VirtualBox, VMware
- **Performance**: Kernel parameter optimizations for VMs
- **Monitoring**: Custom scripts for VM performance monitoring

### Customization
- **Themes**: Arc, Dracula, Nordic GTK themes
- **Fonts**: Nerd Fonts, programming fonts
- **Icons**: Papirus, Numix icon themes
- **Terminal**: Starship prompt, custom color schemes

## Usage

### Quick Installation
```bash
curl -fsSL https://raw.githubusercontent.com/s4pun1s7/debbie/main/boot.sh | bash
```

### Manual Installation
```bash
git clone https://github.com/s4pun1s7/debbie.git ~/.debbie
cd ~/.debbie
./install.sh
```

### Module Installation
```bash
# Install specific modules
./modules/docker.sh
./modules/development.sh
```

## Customization

Edit `config/debbie.conf` to customize the installation:

```bash
# Example customizations
DEFAULT_WM="i3"                    # Set window manager
INSTALL_DOCKER="true"              # Enable Docker installation
INSTALL_NODEJS="true"              # Enable Node.js
TERMINAL_EMULATOR="alacritty"      # Set terminal emulator
```

## Scripts and Tools

After installation, several useful scripts are available:

### System Information
- `vm-info` - Display VM information and status
- `vm-monitor` - Real-time VM performance monitoring

### Development
- `docker-dev <language>` - Quick development environment
- `docker-cleanup` - Clean up Docker resources
- `init-project <type> <name>` - Initialize new projects

### Customization
- `theme-switch <theme>` - Switch GTK themes
- `wallpaper-rotate` - Set random wallpaper

## Dependencies

### Base Requirements
- Debian-based Linux distribution
- sudo access
- Internet connection
- curl/wget

### Optional Requirements
- Git (for development features)
- Docker (for containerization)
- X11 (for window manager)

## Philosophy

Debbie follows the anarchy-inspired philosophy of:
- **User Freedom**: Choose your own components
- **Minimalism**: Install only what you need
- **Power**: Full control over your system
- **Simplicity**: Clean, understandable configurations
- **Modularity**: Mix and match features

## Contributing

This is a personal flavor, but contributions and suggestions are welcome for:
- Additional window manager support
- More development environment options
- VM optimization improvements
- Theme and customization enhancements

## License

This project is provided as-is for educational and personal use.

## Troubleshooting

### Common Issues

1. **Permission Denied**
   - Ensure user has sudo access
   - Make scripts executable: `chmod +x script.sh`

2. **Network Issues**
   - Check internet connection
   - Verify DNS resolution
   - Try alternative package mirrors

3. **VM Detection Issues**
   - Manual override: Set `VM_GUEST_ADDITIONS="force"` in config
   - Check virtualization platform documentation

4. **Display Issues**
   - Install appropriate graphics drivers
   - Check X11 configuration
   - Verify display manager settings

### Getting Help

- Check module logs for specific errors
- Review system logs: `journalctl -xe`
- Test individual modules separately
- Verify configuration syntax