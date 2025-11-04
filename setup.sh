#!/bin/bash

# ============================================================================
# VIM CONFIGURATION SETUP SCRIPT
# ============================================================================
# This script installs vim configuration with interactive plugin installation
# and idempotent dependency management
# ============================================================================

set -uo pipefail

# Error handling
handle_error() {
    local line=$1
    local command=$2
    log_error "Error occurred at line $line: $command"
    return 1
}

trap 'handle_error $LINENO "$BASH_COMMAND"' ERR

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Global variables
OS=""
PACKAGE_MANAGER=""
VIMRC_SOURCE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/.vimrc"
VIMRC_TARGET="$HOME/.vimrc"
VIMRC_BACKUP="$HOME/.vimrc.bak"
VIM_PLUG_DIR="$HOME/.vim/autoload"
VIM_PLUG_FILE="$VIM_PLUG_DIR/plug.vim"
VIM_PLUG_URL="https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim"
PLUGINS_TO_INSTALL=()

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

prompt_yes_no() {
    local prompt="$1"
    local default="${2:-no}"
    local response

    while true; do
        if [ "$default" = "yes" ]; then
            read -p "$prompt [Y/n]: " response
        else
            read -p "$prompt [y/N]: " response
        fi

        response=${response:-$default}
        case "$response" in
            [Yy][Ee][Ss]|[Yy])
                return 0
                ;;
            [Nn][Oo]|[Nn])
                return 1
                ;;
            *)
                log_error "Please answer yes or no"
                ;;
        esac
    done
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# ============================================================================
# OS DETECTION AND PACKAGE MANAGER
# ============================================================================

detect_os() {
    log_info "Detecting operating system..."
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macos"
        if command_exists brew; then
            PACKAGE_MANAGER="brew"
            log_success "Detected macOS with Homebrew"
        else
            log_error "Homebrew not found. Please install Homebrew first:"
            log_info "  /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
            exit 1
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS="linux"
        if command_exists apt-get; then
            PACKAGE_MANAGER="apt"
            log_success "Detected Linux with apt"
        elif command_exists yum; then
            PACKAGE_MANAGER="yum"
            log_success "Detected Linux with yum"
        else
            log_error "No supported package manager found (apt or yum)"
            exit 1
        fi
    else
        log_error "Unsupported operating system: $OSTYPE"
        exit 1
    fi
}

check_vim() {
    log_info "Checking for vim or neovim..."
    
    local vim_has_python=0
    local vim_cmd=""
    
    # Check for Homebrew vim first (has Python support)
    local brew_prefix="/opt/homebrew"
    if [ -d "/usr/local/opt/vim" ]; then
        brew_prefix="/usr/local"
    fi
    
    if [ -f "$brew_prefix/bin/vim" ]; then
        vim_cmd="$brew_prefix/bin/vim"
        log_info "Found Homebrew vim at: $vim_cmd"
    elif command_exists vim; then
        vim_cmd="vim"
    fi
    
    if [ -n "$vim_cmd" ]; then
        local vim_version=$($vim_cmd --version | head -n 1)
        log_info "Found vim: $vim_version"
        
        # Check if vim has Python support
        if $vim_cmd --version | grep -q "+python3"; then
            log_success "vim has Python 3 support"
            vim_has_python=1
        elif $vim_cmd --version | grep -q "+python"; then
            log_success "vim has Python support"
            vim_has_python=1
        else
            log_warning "vim does not have Python support"
            if [ "$OS" = "macos" ] && [ "$PACKAGE_MANAGER" = "brew" ]; then
                if prompt_yes_no "Install vim with Python support via Homebrew?" "yes"; then
                    install_vim_with_python
                    vim_has_python=1
                fi
            else
                log_warning "YouCompleteMe will not work without Python support in vim"
            fi
        fi
        return 0
    elif command_exists nvim; then
        log_success "Found neovim: $(nvim --version | head -n 1)"
        log_info "Neovim has built-in Python support via Lua"
        return 0
    else
        log_error "Neither vim nor neovim found."
        if [ "$OS" = "macos" ] && [ "$PACKAGE_MANAGER" = "brew" ]; then
            if prompt_yes_no "Install vim with Python support via Homebrew?" "yes"; then
                install_vim_with_python
                return 0
            fi
        fi
        log_error "Please install vim or neovim first."
        exit 1
    fi
}

install_vim_with_python() {
    log_info "Installing vim with Python support via Homebrew..."
    
    if ! command_exists brew; then
        log_error "Homebrew not found. Cannot install vim with Python support."
        return 1
    fi
    
    # Install vim with Python support
    if brew install vim; then
        log_success "vim installed with Python support"
        
        # Determine Homebrew prefix
        local brew_prefix="/opt/homebrew"
        if [ -d "/usr/local/opt/vim" ]; then
            brew_prefix="/usr/local"
        fi
        
        # Check if installed vim has Python support
        if "$brew_prefix/bin/vim" --version 2>/dev/null | grep -q "+python3"; then
            log_success "Verification: vim has Python 3 support"
            log_info "Homebrew vim is available at: $brew_prefix/bin/vim"
            log_warning "You may need to add $brew_prefix/bin to your PATH or use:"
            log_info "  alias vim='$brew_prefix/bin/vim'"
            log_info "  Or add to ~/.zshrc: export PATH=\"$brew_prefix/bin:\$PATH\""
        else
            log_warning "Installed vim may not have Python support. Check manually:"
            log_info "  $brew_prefix/bin/vim --version | grep python"
        fi
        return 0
    else
        log_error "Failed to install vim via Homebrew"
        return 1
    fi
}

# ============================================================================
# BACKUP EXISTING .vimrc
# ============================================================================

backup_vimrc() {
    if [ -f "$VIMRC_TARGET" ]; then
        log_info "Existing .vimrc found at $VIMRC_TARGET"
        
        if [ -f "$VIMRC_BACKUP" ]; then
            if cmp -s "$VIMRC_TARGET" "$VIMRC_BACKUP"; then
                log_info "Backup already exists and is identical. Skipping backup."
                return 0
            else
                log_warning "Backup exists but differs. Creating new backup with timestamp..."
                local timestamp=$(date +%Y%m%d_%H%M%S)
                mv "$VIMRC_BACKUP" "${VIMRC_BACKUP}.${timestamp}"
            fi
        fi
        
        log_info "Creating backup: $VIMRC_BACKUP"
        cp "$VIMRC_TARGET" "$VIMRC_BACKUP"
        log_success "Backup created successfully"
    else
        log_info "No existing .vimrc found. Skipping backup."
    fi
}

# ============================================================================
# INSTALL .vimrc
# ============================================================================

install_vimrc() {
    log_info "Installing .vimrc..."
    
    if [ ! -f "$VIMRC_SOURCE" ]; then
        log_error "Source .vimrc not found at: $VIMRC_SOURCE"
        exit 1
    fi
    
    cp "$VIMRC_SOURCE" "$VIMRC_TARGET"
    log_success ".vimrc installed to $VIMRC_TARGET"
}

# ============================================================================
# INSTALL vim-plug
# ============================================================================

install_vim_plug() {
    log_info "Checking for vim-plug..."
    
    if [ -f "$VIM_PLUG_FILE" ]; then
        log_success "vim-plug already installed"
        return 0
    fi
    
    log_info "Installing vim-plug..."
    mkdir -p "$VIM_PLUG_DIR"
    
    if curl -fLo "$VIM_PLUG_FILE" --create-dirs "$VIM_PLUG_URL"; then
        log_success "vim-plug installed successfully"
    else
        log_error "Failed to install vim-plug"
        exit 1
    fi
}

# ============================================================================
# DEPENDENCY INSTALLATION FUNCTIONS
# ============================================================================

check_and_install_fzf() {
    log_info "Checking for fzf..."
    
    if command_exists fzf; then
        log_success "fzf already installed: $(fzf --version 2>/dev/null || echo 'installed')"
        return 0
    fi
    
    log_info "fzf not found. Installing..."
    
    if [ "$PACKAGE_MANAGER" = "brew" ]; then
        if brew install fzf; then
            log_success "fzf installed via Homebrew"
        else
            log_error "Failed to install fzf via Homebrew"
            return 1
        fi
    elif [ "$PACKAGE_MANAGER" = "apt" ]; then
        if sudo apt-get update && sudo apt-get install -y fzf; then
            log_success "fzf installed via apt"
        else
            log_error "Failed to install fzf via apt"
            return 1
        fi
    elif [ "$PACKAGE_MANAGER" = "yum" ]; then
        if sudo yum install -y fzf; then
            log_success "fzf installed via yum"
        else
            log_error "Failed to install fzf via yum"
            return 1
        fi
    else
        log_warning "fzf installation skipped. Please install manually."
        return 1
    fi
}

check_and_install_python3() {
    log_info "Checking for Python 3..."
    
    if command_exists python3; then
        local python_version=$(python3 --version 2>&1)
        log_success "Python 3 already installed: $python_version"
        return 0
    fi
    
    log_info "Python 3 not found. Installing..."
    
    if [ "$PACKAGE_MANAGER" = "brew" ]; then
        if brew install python3; then
            log_success "Python 3 installed via Homebrew"
        else
            log_error "Failed to install Python 3 via Homebrew"
            return 1
        fi
    elif [ "$PACKAGE_MANAGER" = "apt" ]; then
        if sudo apt-get update && sudo apt-get install -y python3 python3-dev python3-pip; then
            log_success "Python 3 installed via apt"
        else
            log_error "Failed to install Python 3 via apt"
            return 1
        fi
    elif [ "$PACKAGE_MANAGER" = "yum" ]; then
        if sudo yum install -y python3 python3-devel python3-pip; then
            log_success "Python 3 installed via yum"
        else
            log_error "Failed to install Python 3 via yum"
            return 1
        fi
    else
        log_warning "Python 3 installation skipped. Please install manually."
        return 1
    fi
}

check_and_install_node() {
    log_info "Checking for Node.js..."
    
    if command_exists node; then
        local node_version=$(node --version 2>&1)
        log_success "Node.js already installed: $node_version"
        return 0
    fi
    
    log_info "Node.js not found. Installing..."
    
    if [ "$PACKAGE_MANAGER" = "brew" ]; then
        if brew install node; then
            log_success "Node.js installed via Homebrew"
        else
            log_error "Failed to install Node.js via Homebrew"
            return 1
        fi
    elif [ "$PACKAGE_MANAGER" = "apt" ]; then
        if sudo apt-get update && sudo apt-get install -y nodejs npm; then
            log_success "Node.js installed via apt"
        else
            log_error "Failed to install Node.js via apt"
            return 1
        fi
    elif [ "$PACKAGE_MANAGER" = "yum" ]; then
        if sudo yum install -y nodejs npm; then
            log_success "Node.js installed via yum"
        else
            log_error "Failed to install Node.js via yum"
            return 1
        fi
    else
        log_warning "Node.js installation skipped. Please install manually."
        return 1
    fi
}

check_and_install_yarn() {
    log_info "Checking for yarn..."
    
    if command_exists yarn; then
        local yarn_version=$(yarn --version 2>&1)
        log_success "yarn already installed: $yarn_version"
        return 0
    fi
    
    if ! command_exists npm; then
        log_warning "npm not found. Installing Node.js first..."
        check_and_install_node
    fi
    
    if ! command_exists npm; then
        log_error "Cannot install yarn without npm"
        return 1
    fi
    
    log_info "yarn not found. Installing via npm..."
    if npm install -g yarn; then
        log_success "yarn installed via npm"
    else
        log_warning "Failed to install yarn via npm. Trying package manager..."
        
        if [ "$PACKAGE_MANAGER" = "brew" ]; then
            brew install yarn
        elif [ "$PACKAGE_MANAGER" = "apt" ]; then
            curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | sudo apt-key add -
            echo "deb https://dl.yarnpkg.com/debian/ stable main" | sudo tee /etc/apt/sources.list.d/yarn.list
            sudo apt-get update && sudo apt-get install -y yarn
        elif [ "$PACKAGE_MANAGER" = "yum" ]; then
            curl -sS https://dl.yarnpkg.com/rpm/pubkey.gpg | sudo apt-key add -
            echo "[yarn]" | sudo tee /etc/yum.repos.d/yarn.repo
            echo "name=Yarn Repository" | sudo tee -a /etc/yum.repos.d/yarn.repo
            echo "baseurl=https://dl.yarnpkg.com/rpm/" | sudo tee -a /etc/yum.repos.d/yarn.repo
            echo "enabled=1" | sudo tee -a /etc/yum.repos.d/yarn.repo
            sudo yum install -y yarn
        fi
        
        if command_exists yarn; then
            log_success "yarn installed"
        else
            log_error "Failed to install yarn"
            return 1
        fi
    fi
}

check_and_install_prettier() {
    log_info "Checking for prettier..."
    
    if command_exists prettier; then
        local prettier_version=$(prettier --version 2>&1)
        log_success "prettier already installed: $prettier_version"
        return 0
    fi
    
    if ! command_exists npm; then
        log_warning "npm not found. Installing Node.js first..."
        check_and_install_node
    fi
    
    if ! command_exists npm; then
        log_error "Cannot install prettier without npm"
        return 1
    fi
    
    log_info "prettier not found. Installing globally via npm..."
    if npm install -g prettier; then
        log_success "prettier installed via npm"
    else
        log_error "Failed to install prettier"
        return 1
    fi
}

check_and_install_go() {
    log_info "Checking for Go..."
    
    if command_exists go; then
        local go_version=$(go version 2>&1 | head -n 1)
        log_success "Go already installed: $go_version"
    else
        log_info "Go not found. Installing..."
        
        if [ "$PACKAGE_MANAGER" = "brew" ]; then
            if brew install go; then
                log_success "Go installed via Homebrew"
            else
                log_error "Failed to install Go via Homebrew"
                return 1
            fi
        elif [ "$PACKAGE_MANAGER" = "apt" ]; then
            if sudo apt-get update && sudo apt-get install -y golang-go; then
                log_success "Go installed via apt"
            else
                log_error "Failed to install Go via apt"
                return 1
            fi
        elif [ "$PACKAGE_MANAGER" = "yum" ]; then
            if sudo yum install -y golang; then
                log_success "Go installed via yum"
            else
                log_error "Failed to install Go via yum"
                return 1
            fi
        else
            log_warning "Go installation skipped. Please install manually."
            return 1
        fi
    fi
    
    # Install gopls (Go language server) for YouCompleteMe
    log_info "Checking for gopls (Go language server)..."
    if command_exists gopls; then
        log_success "gopls already installed: $(gopls version 2>&1 | head -n 1)"
    else
        log_info "gopls not found. Installing..."
        if command_exists go; then
            if go install golang.org/x/tools/gopls@latest; then
                log_success "gopls installed"
                # Add Go bin to PATH if not already there
                if [[ ":$PATH:" != *":$HOME/go/bin:"* ]]; then
                    log_info "Add $HOME/go/bin to your PATH for gopls to work"
                fi
            else
                log_warning "Failed to install gopls. You may need to install it manually:"
                log_info "  go install golang.org/x/tools/gopls@latest"
            fi
        else
            log_warning "Go not available. Cannot install gopls."
        fi
    fi
}

check_and_install_php() {
    log_info "Checking for PHP..."
    
    if command_exists php; then
        local php_version=$(php --version 2>&1 | head -n 1)
        log_success "PHP already installed: $php_version"
    else
        log_info "PHP not found. Installing..."
        
        if [ "$PACKAGE_MANAGER" = "brew" ]; then
            if brew install php; then
                log_success "PHP installed via Homebrew"
            else
                log_warning "Failed to install PHP via Homebrew"
            fi
        elif [ "$PACKAGE_MANAGER" = "apt" ]; then
            if sudo apt-get update && sudo apt-get install -y php php-cli; then
                log_success "PHP installed via apt"
            else
                log_warning "Failed to install PHP via apt"
            fi
        elif [ "$PACKAGE_MANAGER" = "yum" ]; then
            if sudo yum install -y php php-cli; then
                log_success "PHP installed via yum"
            else
                log_warning "Failed to install PHP via yum"
            fi
        fi
    fi
    
    # Check for Composer (recommended for PHP development)
    if command_exists composer; then
        log_success "Composer already installed: $(composer --version 2>&1 | head -n 1)"
    else
        log_info "Composer not found. Installing..."
        if command_exists php; then
            local composer_installer=$(mktemp)
            if curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer 2>&1 | tee "$composer_installer"; then
                log_success "Composer installed"
            else
                log_warning "Failed to install Composer. You can install it manually from https://getcomposer.org"
            fi
            rm -f "$composer_installer"
        else
            log_warning "PHP not available. Cannot install Composer."
        fi
    fi
}

check_and_install_powerline_fonts() {
    log_info "Checking for Powerline fonts..."
    
    local fonts_dir="$HOME/.local/share/fonts"
    local powerline_fonts_dir="$HOME/.local/share/fonts/powerline-fonts"
    
    if [ -d "$powerline_fonts_dir" ] || [ -f "$fonts_dir/DejaVu Sans Mono for Powerline.otf" ] 2>/dev/null; then
        log_success "Powerline fonts appear to be installed"
        return 0
    fi
    
    log_info "Powerline fonts not found."
    if prompt_yes_no "Install Powerline fonts? (Recommended for vim-airline)" "yes"; then
        log_info "Installing Powerline fonts..."
        
        local temp_dir=$(mktemp -d)
        if git clone https://github.com/powerline/fonts.git "$temp_dir/powerline-fonts"; then
            cd "$temp_dir/powerline-fonts"
            ./install.sh
            cd - >/dev/null
            rm -rf "$temp_dir"
            log_success "Powerline fonts installed"
            log_info "Please restart your terminal or reload font settings"
        else
            log_error "Failed to install Powerline fonts"
            return 1
        fi
    else
        log_info "Skipping Powerline fonts installation"
    fi
}

# ============================================================================
# PLUGIN PARSING
# ============================================================================

parse_plugins() {
    log_info "Parsing plugins from .vimrc..."
    
    local in_plugins_section=0
    local description_lines=()
    local temp_file=$(mktemp)
    
    # Read .vimrc and extract plugin information
    while IFS= read -r line || [ -n "$line" ]; do
        # Check if we're entering plugins section
        if [[ "$line" =~ "call plug#begin" ]]; then
            in_plugins_section=1
            continue
        fi
        
        # Check if we're leaving plugins section
        if [[ "$line" =~ "call plug#end" ]]; then
            in_plugins_section=0
            continue
        fi
        
        if [ "$in_plugins_section" -eq 1 ]; then
            # Check if line is a comment with description
            if [[ "$line" =~ ^\"[[:space:]]*[A-Z] ]]; then
                # Extract description (remove leading quote and spaces)
                local desc="${line#\"}"
                desc="${desc#"${desc%%[![:space:]]*}"}"  # trim leading spaces
                description_lines+=("$desc")
            fi
            
            # Check if line is a Plug command
            if [[ "$line" =~ ^[[:space:]]*Plug[[:space:]]+[\'\"]([^\'\"]+)[\'\"] ]]; then
                local plugin_name="${BASH_REMATCH[1]}"
                local full_line="$line"
                
                # Build description from accumulated lines
                local description=""
                if [ ${#description_lines[@]} -gt 0 ]; then
                    # Take the first meaningful description line
                    for desc_line in "${description_lines[@]}"; do
                        if [[ "$desc_line" =~ ^[A-Z] ]] && [[ ! "$desc_line" =~ "Commands:" ]] && [[ ! "$desc_line" =~ "Usage:" ]] && [[ ! "$desc_line" =~ "Options:" ]] && [[ ! "$desc_line" =~ "Alternative:" ]]; then
                            description="$desc_line"
                            # Remove common prefixes
                            description="${description#File Explorer - }"
                            description="${description#Fuzzy File Finder - }"
                            description="${description#Code Completion - }"
                            description="${description#Auto Pairs - }"
                            description="${description#Git Integration - }"
                            description="${description#Git Status Indicator - }"
                            description="${description#Motion Enhancement - }"
                            description="${description#Code Formatting - }"
                            description="${description#Status Line - }"
                            description="${description#Color Schemes Collection - }"
                            description="${description#Color Scheme - }"
                            break
                        fi
                    done
                fi
                
                # Store plugin info: line_number|plugin_name|description|full_line
                PLUGINS_TO_INSTALL+=("${#PLUGINS_TO_INSTALL[@]}|$plugin_name|$description|$full_line")
                description_lines=()
            fi
        fi
    done < "$VIMRC_TARGET"
    
    rm -f "$temp_file"
    log_success "Found ${#PLUGINS_TO_INSTALL[@]} plugins"
}

# ============================================================================
# INTERACTIVE PLUGIN INSTALLATION
# ============================================================================

interactive_plugin_installation() {
    log_info "Starting interactive plugin installation..."
    
    if [ ${#PLUGINS_TO_INSTALL[@]} -eq 0 ]; then
        log_warning "No plugins found to install"
        return 0
    fi
    
    local selected_plugins=()
    local skipped_plugins=()
    
    # First pass: ask user for each plugin
    for plugin_entry in "${PLUGINS_TO_INSTALL[@]}"; do
        IFS='|' read -r index plugin_name plugin_desc full_line <<< "$plugin_entry"
        
        echo ""
        log_info "Plugin: $plugin_name"
        if [ -n "$plugin_desc" ] && [ "$plugin_desc" != "" ]; then
            echo "  Description: $plugin_desc"
        fi
        
        if prompt_yes_no "Install this plugin?" "yes"; then
            selected_plugins+=("$plugin_entry")
            log_info "Plugin $plugin_name will be installed"
        else
            skipped_plugins+=("$plugin_entry")
            log_info "Skipping plugin: $plugin_name"
        fi
    done
    
    # If no plugins selected, skip installation
    if [ ${#selected_plugins[@]} -eq 0 ]; then
        log_warning "No plugins selected for installation"
        return 0
    fi
    
    # Create list of selected plugin names for filtering
    local selected_names=()
    for plugin_entry in "${selected_plugins[@]}"; do
        IFS='|' read -r index plugin_name plugin_desc full_line <<< "$plugin_entry"
        selected_names+=("$plugin_name")
    done
    
    # Create temporary .vimrc with only selected plugins (comment out unselected)
    log_info "Preparing .vimrc with selected plugins..."
    local temp_vimrc=$(mktemp)
    local in_plugins_section=0
    
    while IFS= read -r line || [ -n "$line" ]; do
        # Check if we're in plugins section
        if [[ "$line" =~ "call plug#begin" ]]; then
            in_plugins_section=1
            echo "$line" >> "$temp_vimrc"
            continue
        fi
        
        if [[ "$line" =~ "call plug#end" ]]; then
            in_plugins_section=0
            echo "$line" >> "$temp_vimrc"
            continue
        fi
        
        if [ "$in_plugins_section" -eq 1 ]; then
            # Check if line is a Plug command
            if [[ "$line" =~ ^[[:space:]]*Plug[[:space:]]+[\'\"]([^\'\"]+)[\'\"] ]]; then
                local plugin_name="${BASH_REMATCH[1]}"
                local is_selected=0
                
                # Check if this plugin is in selected list
                for selected_name in "${selected_names[@]}"; do
                    if [ "$plugin_name" = "$selected_name" ]; then
                        is_selected=1
                        break
                    fi
                done
                
                if [ $is_selected -eq 1 ]; then
                    # Keep plugin line as-is
                    echo "$line" >> "$temp_vimrc"
                else
                    # Comment out unselected plugin
                    echo "\" DISABLED BY SETUP: $line" >> "$temp_vimrc"
                fi
            else
                # Keep all other lines (comments, etc.)
                echo "$line" >> "$temp_vimrc"
            fi
        else
            # Keep all lines outside plugins section
            echo "$line" >> "$temp_vimrc"
        fi
    done < "$VIMRC_TARGET"
    
    # Backup original and use temp version
    local vimrc_backup_temp="${VIMRC_TARGET}.setup_backup"
    if ! cp "$VIMRC_TARGET" "$vimrc_backup_temp"; then
        log_error "Failed to backup .vimrc before plugin installation"
        rm -f "$temp_vimrc"
        return 1
    fi
    
    if ! cp "$temp_vimrc" "$VIMRC_TARGET"; then
        log_error "Failed to prepare .vimrc for plugin installation"
        mv "$vimrc_backup_temp" "$VIMRC_TARGET"
        rm -f "$temp_vimrc"
        return 1
    fi
    rm -f "$temp_vimrc"
    
    # Install all selected plugins at once
    echo ""
    log_info "Installing ${#selected_plugins[@]} selected plugins (this may take a while)..."
    
    local install_status=0
    local vim_cmd=""
    
    if command_exists vim; then
        vim_cmd="vim"
    elif command_exists nvim; then
        vim_cmd="nvim"
    else
        log_error "Neither vim nor nvim found for plugin installation"
        install_status=1
    fi
    
    if [ -n "$vim_cmd" ]; then
        # Use direct command execution: +PlugInstall installs, +qa! quits
        # -u flag uses our modified .vimrc
        # -E -s flags for ex mode and silent
        if ! $vim_cmd -E -s -u "$VIMRC_TARGET" +PlugInstall +qa! 2>&1 | tee /tmp/vim_plug_install.log; then
            install_status=1
            log_warning "Plugin installation may have completed with warnings"
        fi
    fi
    
    # Restore original .vimrc
    if ! mv "$vimrc_backup_temp" "$VIMRC_TARGET"; then
        log_error "Failed to restore original .vimrc"
        log_warning "Backup is available at: $vimrc_backup_temp"
    fi
    
    if [ $install_status -eq 0 ]; then
        echo ""
        log_success "Plugin installation complete: ${#selected_plugins[@]} installed, ${#skipped_plugins[@]} skipped"
    else
        log_warning "Plugin installation completed with warnings. Check /tmp/vim_plug_install.log for details"
    fi
}

# ============================================================================
# COMPILE YouCompleteMe
# ============================================================================

compile_ycm() {
    local ycm_dir="$HOME/.vim/plugged/youcompleteme"
    
    if [ ! -d "$ycm_dir" ]; then
        return 0  # YCM not installed, skip
    fi
    
    log_info "YouCompleteMe found. Compilation may be required."
    
    if prompt_yes_no "Compile YouCompleteMe now? (This may take a while)" "yes"; then
        log_info "Compiling YouCompleteMe with language support..."
        cd "$ycm_dir"
        
        if ! command_exists python3; then
            log_error "Python 3 required for YouCompleteMe compilation"
            cd - >/dev/null
            return 1
        fi
        
        # Build arguments for language support
        local build_args=()
        
        # Check for Go support
        if command_exists go || command_exists gopls; then
            build_args+=("--go-completer")
            log_info "Go completer will be included"
        else
            log_warning "Go/gopls not found. Go completer will be skipped"
        fi
        
        # Python support (always available if Python 3 is installed)
        build_args+=("--python3-completer")
        log_info "Python 3 completer will be included"
        
        # Check for PHP support (requires composer)
        if command_exists composer || command_exists php; then
            build_args+=("--php-completer")
            log_info "PHP completer will be included"
        else
            log_warning "PHP/Composer not found. PHP completer will be skipped"
        fi
        
        # Compile with selected language support
        local compile_cmd="python3 install.py ${build_args[*]}"
        log_info "Running: $compile_cmd"
        
        # Set GOPATH if needed for Go completer
        if [[ " ${build_args[*]} " =~ " --go-completer " ]]; then
            if [ -z "$GOPATH" ] && [ -d "$HOME/go" ]; then
                export GOPATH="$HOME/go"
                export PATH="$PATH:$HOME/go/bin"
            fi
        fi
        
        if eval "$compile_cmd" 2>&1 | tee /tmp/ycm_compile.log; then
            log_success "YouCompleteMe compiled successfully with language support"
            log_info "Supported languages: $(echo ${build_args[@]} | sed 's/--/-/g' | sed 's/-completer//g' | sed 's/3//g')"
        else
            log_warning "YouCompleteMe compilation had issues. Check /tmp/ycm_compile.log"
            log_info "You may need to install additional dependencies manually"
        fi
        
        cd - >/dev/null
    else
        log_info "Skipping YouCompleteMe compilation. You can compile it later manually:"
        log_info "  cd ~/.vim/plugged/youcompleteme"
        log_info "  python3 install.py --go-completer --python3-completer --php-completer"
    fi
}

# ============================================================================
# MAIN INSTALLATION FLOW
# ============================================================================

main() {
    echo "=========================================="
    echo "  Vim Configuration Setup Script"
    echo "=========================================="
    echo ""
    
    # Step 1: Detect OS and check vim
    detect_os
    check_vim
    
    # Step 2: Backup existing .vimrc
    backup_vimrc
    
    # Step 3: Install .vimrc
    install_vimrc
    
    # Step 4: Install vim-plug
    install_vim_plug
    
    # Step 5: Install dependencies
    echo ""
    log_info "Installing dependencies..."
    set +e  # Allow errors in dependency installation
    check_and_install_fzf || log_warning "fzf installation failed, continuing..."
    check_and_install_python3 || log_warning "Python 3 installation failed, continuing..."
    check_and_install_yarn || log_warning "yarn installation failed, continuing..."
    check_and_install_prettier || log_warning "prettier installation failed, continuing..."
    check_and_install_go || log_warning "Go installation failed, continuing..."
    check_and_install_php || log_warning "PHP installation failed, continuing..."
    check_and_install_powerline_fonts || log_warning "Powerline fonts installation failed, continuing..."
    set -e  # Re-enable error checking
    
    # Step 6: Parse plugins
    echo ""
    parse_plugins
    
    # Step 7: Interactive plugin installation
    echo ""
    interactive_plugin_installation
    
    # Step 8: Compile YouCompleteMe if installed
    echo ""
    compile_ycm
    
    echo ""
    echo "=========================================="
    log_success "Installation complete!"
    echo "=========================================="
    echo ""
    log_info "Your vim configuration is ready to use!"
    log_info "If you installed Powerline fonts, please restart your terminal."
    echo ""
}

# Run main function
main "$@"

