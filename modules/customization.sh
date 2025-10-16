#!/bin/bash
# Customization Module for Debbie
# Themes, fonts, icons, and visual customizations

source "$(dirname "$0")/../lib/utils.sh"

install_customization() {
    log "Installing customization packages..."
    
    # Install fonts
    if [[ "$INSTALL_FONTS" == "true" ]]; then
        install_fonts
    fi
    
    # Install themes
    if [[ "$INSTALL_THEMES" == "true" ]]; then
        install_themes
    fi
    
    # Install icons
    if [[ "$INSTALL_ICONS" == "true" ]]; then
        install_icons
    fi
    
    # Configure terminal
    configure_terminal
    
    # Set up wallpapers
    setup_wallpapers
    
    # Configure file manager
    configure_file_manager
    
    success "Customization installation completed!"
}

install_fonts() {
    log "Installing fonts..."
    
    local font_packages=(
        fonts-dejavu
        fonts-dejavu-core
        fonts-dejavu-extra
        fonts-liberation
        fonts-liberation2
        fonts-noto
        fonts-noto-color-emoji
        fonts-roboto
        fonts-ubuntu
        fonts-hack
        fonts-firacode
        fonts-sourcecodepro
        ttf-mscorefonts-installer
    )
    
    install_packages "${font_packages[@]}"
    
    # Install Nerd Fonts
    install_nerd_fonts
    
    # Update font cache
    fc-cache -fv
    
    success "Fonts installed and cache updated"
}

install_nerd_fonts() {
    log "Installing Nerd Fonts..."
    
    ensure_dir "$HOME/.local/share/fonts"
    
    # Download popular Nerd Fonts
    local fonts=(
        "FiraCode"
        "JetBrainsMono"
        "Hack"
        "SourceCodePro"
        "UbuntuMono"
    )
    
    for font in "${fonts[@]}"; do
        if [[ ! -d "$HOME/.local/share/fonts/$font" ]]; then
            log "Downloading $font Nerd Font..."
            wget -q "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${font}.zip" -O "/tmp/${font}.zip"
            unzip -q "/tmp/${font}.zip" -d "$HOME/.local/share/fonts/$font"
            rm "/tmp/${font}.zip"
        fi
    done
}

install_themes() {
    log "Installing GTK themes..."
    
    local theme_packages=(
        arc-theme
        adapta-gtk-theme
        materia-gtk-theme
        numix-gtk-theme
        greybird-gtk-theme
        adwaita-qt
        qt5-style-plugins
        lxappearance
        gtk2-engines-murrine
        gtk2-engines-pixbuf
    )
    
    install_packages "${theme_packages[@]}"
    
    # Install additional themes from GitHub
    install_custom_themes
    
    # Set default theme
    set_default_theme
}

install_custom_themes() {
    log "Installing custom themes..."
    
    ensure_dir "$HOME/.themes"
    
    # Install Dracula theme
    if [[ ! -d "$HOME/.themes/Dracula" ]]; then
        log "Installing Dracula theme..."
        git clone https://github.com/dracula/gtk.git "$HOME/.themes/Dracula"
    fi
    
    # Install Nordic theme
    if [[ ! -d "$HOME/.themes/Nordic" ]]; then
        log "Installing Nordic theme..."
        git clone https://github.com/EliverLara/Nordic.git "$HOME/.themes/Nordic"
    fi
}

set_default_theme() {
    log "Setting default theme..."
    
    # Set GTK theme
    gsettings set org.gnome.desktop.interface gtk-theme 'Arc-Dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.wm.preferences theme 'Arc-Dark' 2>/dev/null || true
    
    # Create GTK config files
    ensure_dir "$HOME/.config/gtk-3.0"
    
    cat > "$HOME/.config/gtk-3.0/settings.ini" << 'EOF'
[Settings]
gtk-theme-name=Arc-Dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Ubuntu 10
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_BOTH_HORIZ
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=0
gtk-menu-images=0
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=1
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintfull
gtk-xft-rgba=rgb
EOF

    cat > "$HOME/.gtkrc-2.0" << 'EOF'
# Debbie GTK2 Configuration
gtk-theme-name="Arc-Dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Ubuntu 10"
gtk-cursor-theme-name="Adwaita"
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_BOTH_HORIZ
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=0
gtk-menu-images=0
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=1
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle="hintfull"
gtk-xft-rgba="rgb"
EOF
}

install_icons() {
    log "Installing icon themes..."
    
    local icon_packages=(
        papirus-icon-theme
        numix-icon-theme
        numix-icon-theme-circle
        elementary-xfce-icon-theme
        tango-icon-theme
        gnome-icon-theme
        hicolor-icon-theme
    )
    
    install_packages "${icon_packages[@]}"
    
    # Install custom icon themes
    install_custom_icons
}

install_custom_icons() {
    log "Installing custom icon themes..."
    
    ensure_dir "$HOME/.icons"
    
    # Install Papirus folders color variants
    if command_exists papirus-folders; then
        papirus-folders -C violet
    fi
}

configure_terminal() {
    log "Configuring terminal customization..."
    
    case "$TERMINAL_EMULATOR" in
        "alacritty")
            configure_alacritty
            ;;
        "kitty")
            configure_kitty
            ;;
        *)
            configure_generic_terminal
            ;;
    esac
    
    # Configure shell prompt
    configure_shell_prompt
}

configure_alacritty() {
    log "Configuring Alacritty..."
    
    ensure_dir "$HOME/.config/alacritty"
    
    cat > "$HOME/.config/alacritty/alacritty.yml" << 'EOF'
# Debbie Alacritty Configuration

window:
  padding:
    x: 10
    y: 10
  decorations: full
  opacity: 0.95

scrolling:
  history: 10000
  multiplier: 3

font:
  normal:
    family: "FiraCode Nerd Font"
    style: Regular
  bold:
    family: "FiraCode Nerd Font"
    style: Bold
  italic:
    family: "FiraCode Nerd Font"
    style: Italic
  size: 12

# Dracula theme colors
colors:
  primary:
    background: '#282a36'
    foreground: '#f8f8f2'

  normal:
    black:   '#000000'
    red:     '#ff5555'
    green:   '#50fa7b'
    yellow:  '#f1fa8c'
    blue:    '#bd93f9'
    magenta: '#ff79c6'
    cyan:    '#8be9fd'
    white:   '#bfbfbf'

  bright:
    black:   '#4d4d4d'
    red:     '#ff6e67'
    green:   '#5af78e'
    yellow:  '#f4f99d'
    blue:    '#caa9fa'
    magenta: '#ff92d0'
    cyan:    '#9aedfe'
    white:   '#e6e6e6'

selection:
  text: CellBackground
  background: CellForeground

cursor:
  style: Block
  unfocused_hollow: true

live_config_reload: true

key_bindings:
  - { key: V,        mods: Control|Shift, action: Paste            }
  - { key: C,        mods: Control|Shift, action: Copy             }
  - { key: Plus,     mods: Control,       action: IncreaseFontSize }
  - { key: Minus,    mods: Control,       action: DecreaseFontSize }
  - { key: Key0,     mods: Control,       action: ResetFontSize    }
EOF
}

configure_kitty() {
    log "Configuring Kitty..."
    
    ensure_dir "$HOME/.config/kitty"
    
    cat > "$HOME/.config/kitty/kitty.conf" << 'EOF'
# Debbie Kitty Configuration

# Font configuration
font_family      FiraCode Nerd Font
bold_font        auto
italic_font      auto
bold_italic_font auto
font_size        12.0

# Cursor
cursor_shape block
cursor_blink_interval 0

# Scrollback
scrollback_lines 10000

# Mouse
mouse_hide_wait 3.0
url_style curly

# Window layout
remember_window_size  yes
initial_window_width  640
initial_window_height 400
window_padding_width 10

# Tab bar
tab_bar_edge bottom
tab_bar_style powerline

# Color scheme (Dracula)
foreground            #f8f8f2
background            #282a36
selection_foreground  #ffffff
selection_background  #44475a

url_color #8be9fd

# Black
color0  #21222c
color8  #6272a4

# Red
color1  #ff5555
color9  #ff6e6e

# Green
color2  #50fa7b
color10 #69ff94

# Yellow
color3  #f1fa8c
color11 #ffffa5

# Blue
color4  #bd93f9
color12 #d6acff

# Magenta
color5  #ff79c6
color13 #ff92df

# Cyan
color6  #8be9fd
color14 #a4ffff

# White
color7  #f8f8f2
color15 #ffffff

# Key bindings
map ctrl+shift+c copy_to_clipboard
map ctrl+shift+v paste_from_clipboard
map ctrl+plus increase_font_size
map ctrl+minus decrease_font_size
map ctrl+0 restore_font_size
EOF
}

configure_generic_terminal() {
    log "Configuring generic terminal settings..."
    
    # Set terminal colors via dircolors
    if command_exists dircolors; then
        dircolors -p > "$HOME/.dircolors"
        add_to_file 'eval "$(dircolors ~/.dircolors)"' "$HOME/.bashrc"
    fi
}

configure_shell_prompt() {
    log "Configuring shell prompt..."
    
    # Install starship prompt
    if ! command_exists starship; then
        curl -sS https://starship.rs/install.sh | sh -s -- --yes
    fi
    
    # Configure starship
    ensure_dir "$HOME/.config"
    
    cat > "$HOME/.config/starship.toml" << 'EOF'
# Debbie Starship Configuration

format = """
[](#9A348E)\
$username\
[](bg:#DA627D fg:#9A348E)\
$directory\
[](fg:#DA627D bg:#FCA17D)\
$git_branch\
$git_status\
[](fg:#FCA17D bg:#86BBD8)\
$c\
$elixir\
$elm\
$golang\
$haskell\
$java\
$julia\
$nodejs\
$nim\
$rust\
$scala\
[](fg:#86BBD8 bg:#06969A)\
$docker_context\
[](fg:#06969A bg:#33658A)\
$time\
[ ](fg:#33658A)\
"""

# Disable the blank line at the start of the prompt
add_newline = false

# You can also replace your username with a neat symbol like  or disable this
# and use the os module below
[username]
show_always = true
style_user = "bg:#9A348E"
style_root = "bg:#9A348E"
format = '[$user ]($style)'
disabled = false

# An alternative to the username module which displays a symbol that
# represents the current operating system
[os]
style = "bg:#9A348E"
disabled = true # Disabled by default

[directory]
style = "bg:#DA627D"
format = "[ $path ]($style)"
truncation_length = 3
truncation_symbol = "…/"

# Here is how you can shorten some long paths by text replacement
# similar to mapped_locations in Oh My Posh:
[directory.substitutions]
"Documents" = " "
"Downloads" = " "
"Music" = " "
"Pictures" = " "

[c]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[docker_context]
symbol = " "
style = "bg:#06969A"
format = '[ $symbol $context ]($style) $path'

[elixir]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[elm]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[git_branch]
symbol = ""
style = "bg:#FCA17D"
format = '[ $symbol $branch ]($style)'

[git_status]
style = "bg:#FCA17D"
format = '[$all_status$ahead_behind ]($style)'

[golang]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[haskell]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[java]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[julia]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[nodejs]
symbol = ""
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[nim]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[rust]
symbol = ""
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[scala]
symbol = " "
style = "bg:#86BBD8"
format = '[ $symbol ($version) ]($style)'

[time]
disabled = false
time_format = "%R" # Hour:Minute Format
style = "bg:#33658A"
format = '[ ♰ $time ]($style)'
EOF
    
    # Add starship to shell config
    add_to_file 'eval "$(starship init bash)"' "$HOME/.bashrc"
    
    if [[ "$INSTALL_ZSH" == "true" && -f "$HOME/.zshrc" ]]; then
        add_to_file 'eval "$(starship init zsh)"' "$HOME/.zshrc"
    fi
}

setup_wallpapers() {
    log "Setting up wallpapers..."
    
    ensure_dir "$HOME/Pictures/Wallpapers"
    
    # Download some cool anarchy-themed wallpapers
    local wallpapers=(
        "https://wallpapersmug.com/download/1920x1080/a55f7f/anarchy-symbol-dark.jpg"
        "https://images.wallpapersden.com/image/download/anarchy-symbol_bGppbmuUmZqaraWkpJRmZ21lrWdma2U.jpg"
    )
    
    for wallpaper in "${wallpapers[@]}"; do
        local filename=$(basename "$wallpaper")
        if [[ ! -f "$HOME/Pictures/Wallpapers/$filename" ]]; then
            log "Downloading wallpaper: $filename"
            wget -q "$wallpaper" -O "$HOME/Pictures/Wallpapers/$filename" || true
        fi
    done
    
    # Set a default wallpaper with feh
    if command_exists feh && [[ -n "$(ls -A "$HOME/Pictures/Wallpapers" 2>/dev/null)" ]]; then
        feh --bg-scale "$HOME/Pictures/Wallpapers/"* 2>/dev/null || true
    fi
}

configure_file_manager() {
    case "$FILE_MANAGER" in
        "thunar")
            configure_thunar
            ;;
        "nautilus")
            install_packages nautilus
            ;;
        "pcmanfm")
            install_packages pcmanfm
            ;;
        "ranger")
            install_packages ranger
            configure_ranger
            ;;
    esac
}

configure_thunar() {
    log "Configuring Thunar file manager..."
    
    install_packages thunar thunar-volman thunar-archive-plugin thunar-media-tags-plugin
    
    # Configure Thunar
    ensure_dir "$HOME/.config/Thunar"
    
    cat > "$HOME/.config/Thunar/thunarrc" << 'EOF'
[Configuration]
DefaultView=ThunarIconView
LastCompactViewZoomLevel=THUNAR_ZOOM_LEVEL_SMALLER
LastDetailsViewColumnOrder=THUNAR_COLUMN_NAME,THUNAR_COLUMN_SIZE,THUNAR_COLUMN_TYPE,THUNAR_COLUMN_DATE_MODIFIED
LastDetailsViewColumnWidths=50,50,50,50
LastDetailsViewFixedColumns=FALSE
LastDetailsViewVisibleColumns=THUNAR_COLUMN_DATE_MODIFIED,THUNAR_COLUMN_NAME,THUNAR_COLUMN_SIZE,THUNAR_COLUMN_TYPE
LastDetailsViewZoomLevel=THUNAR_ZOOM_LEVEL_SMALLER
LastIconViewZoomLevel=THUNAR_ZOOM_LEVEL_NORMAL
LastLocationBar=ThunarLocationEntry
LastSeparatorPosition=170
LastShowHidden=FALSE
LastSidePane=ThunarShortcutsPane
LastSortColumn=THUNAR_COLUMN_NAME
LastSortOrder=GTK_SORT_ASCENDING
LastStatusbarVisible=TRUE
LastView=ThunarIconView
LastWindowHeight=480
LastWindowWidth=640
LastWindowMaximized=FALSE
MiscVolumeManagement=TRUE
MiscCaseSensitive=FALSE
MiscDateStyle=THUNAR_DATE_STYLE_SIMPLE
MiscFoldersFirst=TRUE
MiscHorizontalWheelNavigates=FALSE
MiscRecursivePermissions=THUNAR_RECURSIVE_PERMISSIONS_ASK
MiscRememberGeometry=TRUE
MiscShowAboutTemplates=TRUE
MiscShowThumbnails=TRUE
MiscSingleClick=FALSE
MiscSingleClickTimeout=500
MiscTextBesideIcons=FALSE
EOF
}

configure_ranger() {
    log "Configuring Ranger file manager..."
    
    ensure_dir "$HOME/.config/ranger"
    
    # Generate ranger config
    ranger --copy-config=all 2>/dev/null || true
    
    # Customize ranger
    if [[ -f "$HOME/.config/ranger/rc.conf" ]]; then
        # Enable image previews
        sed -i 's/set preview_images false/set preview_images true/' "$HOME/.config/ranger/rc.conf"
        sed -i 's/set use_preview_script false/set use_preview_script true/' "$HOME/.config/ranger/rc.conf"
    fi
}

create_customization_scripts() {
    log "Creating customization scripts..."
    
    ensure_dir "$HOME/.local/bin"
    
    # Theme switcher script
    cat > "$HOME/.local/bin/theme-switch" << 'EOF'
#!/bin/bash
# Theme switcher for Debbie

usage() {
    echo "Usage: theme-switch <theme-name>"
    echo "Available themes:"
    ls ~/.themes/ 2>/dev/null | sed 's/^/  /'
    exit 1
}

if [[ $# -ne 1 ]]; then
    usage
fi

theme="$1"

if [[ ! -d "$HOME/.themes/$theme" && ! -d "/usr/share/themes/$theme" ]]; then
    echo "Theme '$theme' not found!"
    usage
fi

# Set GTK theme
gsettings set org.gnome.desktop.interface gtk-theme "$theme" 2>/dev/null || true
gsettings set org.gnome.desktop.wm.preferences theme "$theme" 2>/dev/null || true

# Update GTK config files
sed -i "s/gtk-theme-name=.*/gtk-theme-name=$theme/" ~/.config/gtk-3.0/settings.ini 2>/dev/null || true
sed -i "s/gtk-theme-name=\".*\"/gtk-theme-name=\"$theme\"/" ~/.gtkrc-2.0 2>/dev/null || true

echo "Theme switched to: $theme"
echo "You may need to restart applications for the theme to take effect."
EOF
    
    chmod +x "$HOME/.local/bin/theme-switch"
    
    # Wallpaper rotator script
    cat > "$HOME/.local/bin/wallpaper-rotate" << 'EOF'
#!/bin/bash
# Random wallpaper rotator

wallpaper_dir="$HOME/Pictures/Wallpapers"

if [[ ! -d "$wallpaper_dir" ]]; then
    echo "Wallpaper directory not found: $wallpaper_dir"
    exit 1
fi

# Get random wallpaper
wallpaper=$(find "$wallpaper_dir" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | shuf -n 1)

if [[ -n "$wallpaper" ]]; then
    feh --bg-scale "$wallpaper"
    echo "Wallpaper set to: $(basename "$wallpaper")"
else
    echo "No wallpapers found in $wallpaper_dir"
fi
EOF
    
    chmod +x "$HOME/.local/bin/wallpaper-rotate"
}

# Main execution
install_customization
create_customization_scripts