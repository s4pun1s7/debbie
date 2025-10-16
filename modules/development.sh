#!/bin/bash
# Development Tools Module for Debbie

source "$(dirname "$0")/../lib/utils.sh"

install_development() {
    log "Installing development tools and environments..."
    
    # Basic development tools
    install_basic_dev_tools
    
    # Version control
    install_git_tools
    
    # Programming languages and runtimes
    if [[ "$INSTALL_NODEJS" == "true" ]]; then
        install_nodejs
    fi
    
    if [[ "$INSTALL_PYTHON_DEV" == "true" ]]; then
        install_python_dev
    fi
    
    if [[ "$INSTALL_RUST" == "true" ]]; then
        install_rust
    fi
    
    if [[ "$INSTALL_GO" == "true" ]]; then
        install_golang
    fi
    
    # Editors and IDEs
    install_editors
    
    # Database tools
    install_database_tools
    
    # API and web development tools
    install_web_dev_tools
    
    success "Development tools installation completed!"
}

install_basic_dev_tools() {
    log "Installing basic development tools..."
    
    local dev_packages=(
        build-essential
        cmake
        make
        autoconf
        automake
        libtool
        pkg-config
        git
        curl
        wget
        unzip
        zip
        tree
        jq
        httpie
        ripgrep
        fd-find
        bat
        exa
        fzf
        tmux
        screen
        strace
        ltrace
        gdb
        valgrind
        hexdump
        xxd
        nc
        nmap
        tcpdump
        wireshark-qt
        mtr
        iperf3
        siege
        apache2-utils
    )
    
    install_packages "${dev_packages[@]}"
    
    # Install modern alternatives
    install_modern_cli_tools
}

install_modern_cli_tools() {
    log "Installing modern CLI tools..."
    
    # Install via cargo if available, otherwise use package manager
    if command_exists cargo; then
        cargo install bat exa ripgrep fd-find
    fi
    
    # Create useful aliases
    add_to_file "alias ll='exa -la'" "$HOME/.bashrc"
    add_to_file "alias la='exa -a'" "$HOME/.bashrc"
    add_to_file "alias tree='exa --tree'" "$HOME/.bashrc"
    add_to_file "alias cat='bat'" "$HOME/.bashrc"
    add_to_file "alias find='fd'" "$HOME/.bashrc"
    add_to_file "alias grep='rg'" "$HOME/.bashrc"
}

install_git_tools() {
    log "Installing Git and related tools..."
    
    install_packages git git-lfs tig gitk git-gui
    
    if [[ "$INSTALL_GIT_LFS" == "true" ]]; then
        git lfs install --system
    fi
    
    # Configure Git with some useful aliases
    setup_git_config
}

setup_git_config() {
    log "Setting up Git configuration..."
    
    # Global Git aliases
    git config --global alias.co checkout
    git config --global alias.br branch
    git config --global alias.ci commit
    git config --global alias.st status
    git config --global alias.unstage 'reset HEAD --'
    git config --global alias.last 'log -1 HEAD'
    git config --global alias.visual '!gitk'
    git config --global alias.lg "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
    
    # Set default branch to main
    git config --global init.defaultBranch main
    
    # Set default editor
    if command_exists nvim; then
        git config --global core.editor nvim
    elif command_exists vim; then
        git config --global core.editor vim
    fi
}

install_nodejs() {
    log "Installing Node.js and npm..."
    
    # Install Node.js via NodeSource repository
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    install_packages nodejs
    
    # Install global npm packages
    local npm_packages=(
        yarn
        pnpm
        typescript
        ts-node
        eslint
        prettier
        nodemon
        pm2
        http-server
        live-server
        create-react-app
        @vue/cli
        @angular/cli
        express-generator
    )
    
    for package in "${npm_packages[@]}"; do
        sudo npm install -g "$package"
    done
    
    success "Node.js $(node --version) and npm $(npm --version) installed"
}

install_python_dev() {
    log "Installing Python development environment..."
    
    local python_packages=(
        python3
        python3-pip
        python3-venv
        python3-dev
        python3-setuptools
        python3-wheel
        python-is-python3
        ipython3
        jupyter
        black
        flake8
        mypy
        pipenv
        poetry
    )
    
    install_packages "${python_packages[@]}"
    
    # Install useful Python packages
    pip3 install --user \
        requests \
        beautifulsoup4 \
        pandas \
        numpy \
        matplotlib \
        seaborn \
        flask \
        django \
        fastapi \
        pytest \
        autopep8 \
        virtualenv
    
    success "Python $(python3 --version) development environment installed"
}

install_rust() {
    log "Installing Rust development environment..."
    
    # Install Rust via rustup
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
    
    # Install common Rust tools
    cargo install \
        cargo-watch \
        cargo-edit \
        cargo-outdated \
        cargo-audit \
        cargo-tree \
        ripgrep \
        fd-find \
        bat \
        exa \
        tokei
    
    success "Rust $(rustc --version) installed"
}

install_golang() {
    log "Installing Go development environment..."
    
    # Download and install Go
    local go_version="1.21.0"
    wget "https://golang.org/dl/go${go_version}.linux-amd64.tar.gz"
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "go${go_version}.linux-amd64.tar.gz"
    rm "go${go_version}.linux-amd64.tar.gz"
    
    # Add Go to PATH
    add_to_file 'export PATH=$PATH:/usr/local/go/bin' "$HOME/.bashrc"
    add_to_file 'export GOPATH=$HOME/go' "$HOME/.bashrc"
    add_to_file 'export PATH=$PATH:$GOPATH/bin' "$HOME/.bashrc"
    
    # Source the changes
    export PATH=$PATH:/usr/local/go/bin
    export GOPATH=$HOME/go
    
    # Install common Go tools
    go install golang.org/x/tools/gopls@latest
    go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
    go install github.com/cosmtrek/air@latest
    
    success "Go $(go version) installed"
}

install_editors() {
    log "Installing editors and IDEs..."
    
    # Install Neovim
    if [[ "$INSTALL_NEOVIM" == "true" ]]; then
        install_packages neovim
        
        # Create basic Neovim config
        ensure_dir "$HOME/.config/nvim"
        cat > "$HOME/.config/nvim/init.vim" << 'EOF'
" Debbie Neovim Configuration
set number
set relativenumber
set tabstop=4
set shiftwidth=4
set expandtab
set smartindent
set wrap
set smartcase
set noswapfile
set nobackup
set undofile
set incsearch
set scrolloff=8
set colorcolumn=80

" Enable syntax highlighting
syntax enable

" Set leader key
let mapleader = " "

" Basic key mappings
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader>e :e .<CR>
EOF
    fi
    
    # Install VS Code
    if [[ "$INSTALL_VSCODE" == "true" ]]; then
        install_vscode
    fi
    
    # Install Emacs
    if [[ "$INSTALL_EMACS" == "true" ]]; then
        install_packages emacs
    fi
}

install_vscode() {
    log "Installing Visual Studio Code..."
    
    # Add Microsoft GPG key and repository
    wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
    sudo install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
    sudo sh -c 'echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/trusted.gpg.d/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list'
    
    sudo apt update
    install_packages code
    
    # Install useful extensions
    local extensions=(
        "ms-python.python"
        "rust-lang.rust-analyzer"
        "golang.go"
        "ms-vscode.vscode-typescript-next"
        "esbenp.prettier-vscode"
        "ms-vscode.vscode-json"
        "redhat.vscode-yaml"
        "ms-azuretools.vscode-docker"
        "gitpod.gitpod-desktop"
        "vscodevim.vim"
    )
    
    for ext in "${extensions[@]}"; do
        code --install-extension "$ext" 2>/dev/null || true
    done
}

install_database_tools() {
    log "Installing database tools..."
    
    local db_packages=(
        sqlite3
        postgresql-client
        mysql-client
        redis-tools
        mongodb-clients
    )
    
    install_packages "${db_packages[@]}"
}

install_web_dev_tools() {
    log "Installing web development tools..."
    
    # Install browser for testing
    if [[ "$DEFAULT_BROWSER" == "firefox" ]]; then
        install_packages firefox-esr
    elif [[ "$DEFAULT_BROWSER" == "chromium" ]]; then
        install_packages chromium
    fi
    
    # Install REST client
    install_packages curl httpie
    
    # Install web testing tools
    if command_exists npm; then
        sudo npm install -g \
            lighthouse \
            @web/dev-server \
            serve \
            browser-sync
    fi
}

create_dev_scripts() {
    log "Creating development scripts..."
    
    ensure_dir "$HOME/.local/bin"
    
    # Project initializer script
    cat > "$HOME/.local/bin/init-project" << 'EOF'
#!/bin/bash
# Project initialization script

usage() {
    echo "Usage: init-project <type> <name>"
    echo "Types: node, python, rust, go, web"
    exit 1
}

if [[ $# -ne 2 ]]; then
    usage
fi

type="$1"
name="$2"

case "$type" in
    "node")
        mkdir "$name" && cd "$name"
        npm init -y
        echo "node_modules/" > .gitignore
        git init
        ;;
    "python")
        mkdir "$name" && cd "$name"
        python -m venv venv
        echo "venv/" > .gitignore
        echo "__pycache__/" >> .gitignore
        echo "*.pyc" >> .gitignore
        git init
        ;;
    "rust")
        cargo new "$name"
        cd "$name"
        ;;
    "go")
        mkdir "$name" && cd "$name"
        go mod init "$name"
        echo "vendor/" > .gitignore
        git init
        ;;
    "web")
        mkdir "$name" && cd "$name"
        mkdir -p src css js
        touch src/index.html css/style.css js/script.js
        echo "node_modules/" > .gitignore
        git init
        ;;
    *)
        echo "Unknown project type: $type"
        usage
        ;;
esac

echo "Project '$name' initialized successfully!"
EOF
    
    chmod +x "$HOME/.local/bin/init-project"
}

# Main execution
install_development
create_dev_scripts