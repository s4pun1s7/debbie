#!/bin/bash
# Window Manager Module for Debbie

source "$(dirname "$0")/../lib/utils.sh"

install_window_manager() {
    log "Installing window manager and X11 components..."
    
    # Base X11 packages
    local x11_packages=(
        xorg
        xserver-xorg
        xinit
        x11-xserver-utils
        x11-utils
        x11-apps
        xclip
        xsel
        arandr
        autorandr
        redshift
        picom
        feh
        rofi
        dmenu
        nitrogen
        lxappearance
        pavucontrol
        pulseaudio
        pulseaudio-utils
        alsa-utils
        fonts-dejavu
        fonts-liberation
        fonts-noto
        ttf-mscorefonts-installer
    )
    
    install_packages "${x11_packages[@]}"
    
    # Install display manager
    install_display_manager
    
    # Install window manager
    case "$DEFAULT_WM" in
        "i3")
            install_i3
            ;;
        "dwm")
            install_dwm
            ;;
        "bspwm")
            install_bspwm
            ;;
        "awesome")
            install_awesome
            ;;
        *)
            warn "Unknown window manager: $DEFAULT_WM. Installing i3 as default."
            install_i3
            ;;
    esac
    
    # Install terminal emulator
    install_terminal_emulator
    
    # Configure X11
    configure_x11
    
    success "Window manager installation completed!"
}

install_display_manager() {
    case "$DISPLAY_MANAGER" in
        "lightdm")
            log "Installing LightDM..."
            install_packages lightdm lightdm-gtk-greeter lightdm-gtk-greeter-settings
            enable_service lightdm
            ;;
        "gdm3")
            log "Installing GDM3..."
            install_packages gdm3
            enable_service gdm3
            ;;
        "sddm")
            log "Installing SDDM..."
            install_packages sddm
            enable_service sddm
            ;;
        "none")
            log "Skipping display manager installation"
            ;;
        *)
            warn "Unknown display manager: $DISPLAY_MANAGER. Installing LightDM as default."
            install_packages lightdm lightdm-gtk-greeter
            enable_service lightdm
            ;;
    esac
}

install_i3() {
    log "Installing i3 window manager..."
    
    install_packages i3 i3status i3blocks i3lock dunst
    
    # Create i3 config directory
    ensure_dir "$HOME/.config/i3"
    ensure_dir "$HOME/.config/i3status"
    
    # Copy configuration files
    copy_i3_configs
}

install_dwm() {
    log "Installing DWM (will be compiled from source)..."
    
    # Dependencies for building DWM
    install_packages build-essential libx11-dev libxft-dev libxinerama-dev
    
    # This would typically involve cloning and building DWM
    warn "DWM installation requires manual compilation. Please refer to documentation."
}

install_bspwm() {
    log "Installing bspwm..."
    
    install_packages bspwm sxhkd polybar
    
    ensure_dir "$HOME/.config/bspwm"
    ensure_dir "$HOME/.config/sxhkd"
    ensure_dir "$HOME/.config/polybar"
}

install_awesome() {
    log "Installing Awesome WM..."
    
    install_packages awesome
    
    ensure_dir "$HOME/.config/awesome"
}

install_terminal_emulator() {
    case "$TERMINAL_EMULATOR" in
        "alacritty")
            log "Installing Alacritty..."
            install_packages alacritty
            ensure_dir "$HOME/.config/alacritty"
            ;;
        "kitty")
            log "Installing Kitty..."
            install_packages kitty
            ensure_dir "$HOME/.config/kitty"
            ;;
        "urxvt")
            log "Installing URxvt..."
            install_packages rxvt-unicode
            ;;
        *)
            log "Installing default terminal (xterm)..."
            install_packages xterm
            ;;
    esac
}

copy_i3_configs() {
    log "Setting up i3 configuration..."
    
    # Basic i3 config
    cat > "$HOME/.config/i3/config" << 'EOF'
# Debbie i3 Configuration
# Anarchy-inspired setup

set $mod Mod4

# Font
font pango:DejaVu Sans Mono 10

# Use Mouse+$mod to drag floating windows
floating_modifier $mod

# Start a terminal
bindsym $mod+Return exec alacritty

# Kill focused window
bindsym $mod+Shift+q kill

# Start rofi (program launcher)
bindsym $mod+d exec rofi -show run

# Change focus
bindsym $mod+j focus left
bindsym $mod+k focus down
bindsym $mod+l focus up
bindsym $mod+semicolon focus right

# Move focused window
bindsym $mod+Shift+j move left
bindsym $mod+Shift+k move down
bindsym $mod+Shift+l move up
bindsym $mod+Shift+semicolon move right

# Split in horizontal orientation
bindsym $mod+h split h

# Split in vertical orientation
bindsym $mod+v split v

# Enter fullscreen mode
bindsym $mod+f fullscreen toggle

# Change container layout
bindsym $mod+s layout stacking
bindsym $mod+w layout tabbed
bindsym $mod+e layout toggle split

# Toggle tiling / floating
bindsym $mod+Shift+space floating toggle

# Workspaces
set $ws1 "1"
set $ws2 "2"
set $ws3 "3"
set $ws4 "4"
set $ws5 "5"
set $ws6 "6"
set $ws7 "7"
set $ws8 "8"
set $ws9 "9"
set $ws10 "10"

# Switch to workspace
bindsym $mod+1 workspace $ws1
bindsym $mod+2 workspace $ws2
bindsym $mod+3 workspace $ws3
bindsym $mod+4 workspace $ws4
bindsym $mod+5 workspace $ws5
bindsym $mod+6 workspace $ws6
bindsym $mod+7 workspace $ws7
bindsym $mod+8 workspace $ws8
bindsym $mod+9 workspace $ws9
bindsym $mod+0 workspace $ws10

# Move container to workspace
bindsym $mod+Shift+1 move container to workspace $ws1
bindsym $mod+Shift+2 move container to workspace $ws2
bindsym $mod+Shift+3 move container to workspace $ws3
bindsym $mod+Shift+4 move container to workspace $ws4
bindsym $mod+Shift+5 move container to workspace $ws5
bindsym $mod+Shift+6 move container to workspace $ws6
bindsym $mod+Shift+7 move container to workspace $ws7
bindsym $mod+Shift+8 move container to workspace $ws8
bindsym $mod+Shift+9 move container to workspace $ws9
bindsym $mod+Shift+0 move container to workspace $ws10

# Reload configuration
bindsym $mod+Shift+c reload

# Restart i3
bindsym $mod+Shift+r restart

# Exit i3
bindsym $mod+Shift+e exec "i3-nagbar -t warning -m 'Exit i3?' -B 'Yes' 'i3-msg exit'"

# Status bar
bar {
    status_command i3status
    position top
    
    colors {
        background #000000
        statusline #ffffff
        separator #666666
    }
}

# Autostart applications
exec --no-startup-id picom
exec --no-startup-id nitrogen --restore
exec --no-startup-id dunst
EOF

    # Basic i3status config
    cat > "$HOME/.config/i3status/config" << 'EOF'
# i3status configuration

general {
    colors = true
    interval = 5
}

order += "load"
order += "disk /"
order += "wireless _first_"
order += "ethernet _first_"
order += "battery all"
order += "tztime local"

wireless _first_ {
    format_up = "W: (%quality at %essid)"
    format_down = "W: down"
}

ethernet _first_ {
    format_up = "E: %ip"
    format_down = "E: down"
}

battery all {
    format = "%status %percentage %remaining"
}

disk "/" {
    format = "%avail"
}

load {
    format = "%1min"
}

tztime local {
    format = "%Y-%m-%d %H:%M:%S"
}
EOF
}

configure_x11() {
    log "Configuring X11..."
    
    # Create xinitrc
    cat > "$HOME/.xinitrc" << 'EOF'
#!/bin/sh
# Debbie .xinitrc

# Load X resources
[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources

# Set background
[ -f ~/.fehbg ] && ~/.fehbg

# Start compositor
picom -b

# Start window manager
exec i3
EOF
    
    chmod +x "$HOME/.xinitrc"
    
    # Basic Xresources
    cat > "$HOME/.Xresources" << 'EOF'
! Debbie X Resources
! Terminal colors and fonts

*foreground: #ffffff
*background: #000000

! Black
*color0:  #000000
*color8:  #555753

! Red
*color1:  #cc0000
*color9:  #ef2929

! Green
*color2:  #4e9a06
*color10: #8ae234

! Yellow
*color3:  #c4a000
*color11: #fce94f

! Blue
*color4:  #3465a4
*color12: #729fcf

! Magenta
*color5:  #75507b
*color13: #ad7fa8

! Cyan
*color6:  #06989a
*color14: #34e2e2

! White
*color7:  #d3d7cf
*color15: #eeeeec

! Font settings
*font: xft:DejaVu Sans Mono:size=10
EOF
}

# Main execution
install_window_manager