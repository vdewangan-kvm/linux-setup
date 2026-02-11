#!/usr/bin/env bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
DRY_RUN=false
INTERACTIVE=true
INSTALL_ALL=true
declare -A INSTALL_COMPONENTS

# Default: install everything
INSTALL_COMPONENTS[zsh]=true
INSTALL_COMPONENTS[nvim]=true
INSTALL_COMPONENTS[tmux]=true
INSTALL_COMPONENTS[git]=true

# Functions
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_header() {
    echo -e "\n${BLUE}=== $1 ===${NC}\n"
}

detect_platform() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macos"
        PKG_MANAGER="brew"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS="linux"
        if command -v apt-get &> /dev/null; then
            PKG_MANAGER="apt"
        elif command -v dnf &> /dev/null; then
            PKG_MANAGER="dnf"
        elif command -v pacman &> /dev/null; then
            PKG_MANAGER="pacman"
        elif command -v zypper &> /dev/null; then
            PKG_MANAGER="zypper"
        else
            print_error "Could not detect package manager"
            exit 1
        fi
    else
        print_error "Unsupported OS: $OSTYPE"
        exit 1
    fi
}

check_command() {
    command -v "$1" &> /dev/null
}

install_dependencies() {
    print_header "Checking Dependencies"

    local deps=()

    [[ "${INSTALL_COMPONENTS[zsh]}" == true ]] && ! check_command zsh && deps+=("zsh")
    [[ "${INSTALL_COMPONENTS[tmux]}" == true ]] && ! check_command tmux && deps+=("tmux")
    [[ "${INSTALL_COMPONENTS[nvim]}" == true ]] && ! check_command nvim && deps+=("neovim")
    [[ "${INSTALL_COMPONENTS[git]}" == true ]] && ! check_command git && deps+=("git")

    if [[ ${#deps[@]} -eq 0 ]]; then
        print_success "All dependencies already installed"
        return
    fi

    print_info "Missing dependencies: ${deps[*]}"

    if [[ "$DRY_RUN" == true ]]; then
        print_info "Would install: ${deps[*]}"
        return
    fi

    if [[ "$INTERACTIVE" == true ]]; then
        read -p "Install missing dependencies? (y/n) " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && return
    fi

    case "$PKG_MANAGER" in
        brew)
            brew install "${deps[@]}"
            ;;
        apt)
            sudo apt-get update
            sudo apt-get install -y "${deps[@]}"
            ;;
        dnf)
            sudo dnf install -y "${deps[@]}"
            ;;
        pacman)
            sudo pacman -S --noconfirm "${deps[@]}"
            ;;
        zypper)
            sudo zypper install -y "${deps[@]}"
            ;;
    esac

    print_success "Dependencies installed"
}

backup_file() {
    local file="$1"
    if [[ -e "$file" ]] || [[ -L "$file" ]]; then
        if [[ "$DRY_RUN" == true ]]; then
            print_info "Would backup: $file"
            return
        fi
        mkdir -p "$BACKUP_DIR"
        cp -rL "$file" "$BACKUP_DIR/" 2>/dev/null || cp -r "$file" "$BACKUP_DIR/"
        print_info "Backed up: $file"
    fi
}

create_symlink() {
    local source="$1"
    local target="$2"

    if [[ "$DRY_RUN" == true ]]; then
        print_info "Would symlink: $target -> $source"
        return
    fi

    # Backup if exists
    backup_file "$target"

    # Remove existing file/symlink
    rm -rf "$target"

    # Create parent directory if needed
    mkdir -p "$(dirname "$target")"

    # Create symlink
    ln -sf "$source" "$target"
    print_success "Linked: $target -> $source"
}

install_oh_my_zsh() {
    if [[ "${INSTALL_COMPONENTS[zsh]}" != true ]]; then
        return
    fi

    print_header "Installing oh-my-zsh"

    if [[ -d "$HOME/.oh-my-zsh" ]]; then
        print_success "oh-my-zsh already installed"
        return
    fi

    if [[ "$DRY_RUN" == true ]]; then
        print_info "Would install oh-my-zsh"
        return
    fi

    print_info "Installing oh-my-zsh..."
    RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" || true
    print_success "oh-my-zsh installed"
}

install_oh_my_tmux() {
    if [[ "${INSTALL_COMPONENTS[tmux]}" != true ]]; then
        return
    fi

    print_header "Installing oh-my-tmux"

    if [[ -d "$HOME/.tmux" ]]; then
        print_success "oh-my-tmux already installed"
        return
    fi

    if [[ "$DRY_RUN" == true ]]; then
        print_info "Would install oh-my-tmux"
        return
    fi

    print_info "Installing oh-my-tmux..."
    git clone https://github.com/gpakosz/.tmux.git "$HOME/.tmux"
    print_success "oh-my-tmux installed"
}

install_zsh_config() {
    if [[ "${INSTALL_COMPONENTS[zsh]}" != true ]]; then
        return
    fi

    print_header "Installing Zsh Configuration"

    # Symlink .zshrc
    create_symlink "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"

    # Symlink custom oh-my-zsh configs
    if [[ -d "$DOTFILES_DIR/zsh/custom" ]]; then
        for item in "$DOTFILES_DIR/zsh/custom"/*; do
            if [[ -e "$item" ]]; then
                local basename=$(basename "$item")
                create_symlink "$item" "$HOME/.oh-my-zsh/custom/$basename"
            fi
        done
    fi
}

install_nvim_config() {
    if [[ "${INSTALL_COMPONENTS[nvim]}" != true ]]; then
        return
    fi

    print_header "Installing Neovim Configuration"

    create_symlink "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
}

install_tmux_config() {
    if [[ "${INSTALL_COMPONENTS[tmux]}" != true ]]; then
        return
    fi

    print_header "Installing Tmux Configuration"

    # Symlink base tmux.conf from oh-my-tmux
    if [[ -f "$HOME/.tmux/.tmux.conf" ]]; then
        create_symlink "$HOME/.tmux/.tmux.conf" "$HOME/.tmux.conf"
    fi

    # Symlink local config
    create_symlink "$DOTFILES_DIR/tmux/.tmux.conf.local" "$HOME/.tmux.conf.local"
}

install_git_config() {
    if [[ "${INSTALL_COMPONENTS[git]}" != true ]]; then
        return
    fi

    print_header "Installing Git Configuration"

    if [[ "$DRY_RUN" == true ]]; then
        print_info "Would configure git (user.name, user.email, core.editor)"
        return
    fi

    local git_name=""
    local git_email=""
    local git_editor="vim"

    # Detect preferred editor (nvim > vim)
    if check_command nvim; then
        git_editor="nvim"
    elif check_command vim; then
        git_editor="vim"
    fi

    if [[ "$INTERACTIVE" == true ]]; then
        read -p "Enter your Git user name: " git_name
        read -p "Enter your Git email: " git_email
    else
        print_warning "Non-interactive mode: using default values"
        git_name="Your Name"
        git_email="your.email@example.com"
    fi

    # Generate .gitconfig from template
    sed -e "s/{{USER_NAME}}/$git_name/g" \
        -e "s/{{USER_EMAIL}}/$git_email/g" \
        -e "s/{{EDITOR}}/$git_editor/g" \
        "$DOTFILES_DIR/git/gitconfig.template" > "$HOME/.gitconfig.new"

    backup_file "$HOME/.gitconfig"
    mv "$HOME/.gitconfig.new" "$HOME/.gitconfig"

    print_success "Git configured: $git_name <$git_email>, editor: $git_editor"
}

show_manual_steps() {
    print_header "Installation Complete!"

    if [[ -d "$BACKUP_DIR" ]]; then
        print_info "Backups saved to: $BACKUP_DIR"
    fi

    echo ""
    echo "Manual steps to complete setup:"
    echo ""

    if [[ "${INSTALL_COMPONENTS[zsh]}" == true ]]; then
        echo "1. Set zsh as default shell:"
        echo "   chsh -s \$(which zsh)"
        echo ""
        echo "2. Restart your terminal or run:"
        echo "   source ~/.zshrc"
        echo ""
    fi

    if [[ "${INSTALL_COMPONENTS[nvim]}" == true ]]; then
        echo "3. Launch nvim to auto-install plugins:"
        echo "   nvim"
        echo ""
    fi

    if [[ "${INSTALL_COMPONENTS[tmux]}" == true ]]; then
        echo "4. Start tmux to load configuration:"
        echo "   tmux"
        echo ""
    fi
}

show_usage() {
    cat << EOF
Usage: $(basename "$0") [OPTIONS]

Options:
    --all               Install all components (default)
    --only COMPONENT    Install only specified component (zsh|nvim|tmux|git)
    --skip COMPONENT    Skip specified component
    --dry-run           Show what would be done without making changes
    --non-interactive   Run without prompts (use defaults)
    -h, --help          Show this help message

Examples:
    $(basename "$0")                    # Install everything interactively
    $(basename "$0") --only zsh         # Install only zsh configuration
    $(basename "$0") --skip tmux        # Install everything except tmux
    $(basename "$0") --dry-run          # Preview what would be installed
    $(basename "$0") --non-interactive  # Install without prompts

EOF
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --all)
            INSTALL_ALL=true
            shift
            ;;
        --only)
            INSTALL_ALL=false
            # Reset all to false
            for key in "${!INSTALL_COMPONENTS[@]}"; do
                INSTALL_COMPONENTS[$key]=false
            done
            INSTALL_COMPONENTS[$2]=true
            shift 2
            ;;
        --skip)
            INSTALL_COMPONENTS[$2]=false
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --non-interactive)
            INTERACTIVE=false
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Main installation
main() {
    echo -e "${BLUE}"
    cat << "EOF"
    ╔═══════════════════════════════════════╗
    ║   Linux/macOS Setup Installer        ║
    ╚═══════════════════════════════════════╝
EOF
    echo -e "${NC}"

    if [[ "$DRY_RUN" == true ]]; then
        print_warning "DRY RUN MODE - No changes will be made"
    fi

    detect_platform
    print_info "Detected: $OS ($PKG_MANAGER)"

    echo ""
    print_info "Installing components:"
    for component in "${!INSTALL_COMPONENTS[@]}"; do
        if [[ "${INSTALL_COMPONENTS[$component]}" == true ]]; then
            echo "  - $component"
        fi
    done

    if [[ "$INTERACTIVE" == true ]] && [[ "$DRY_RUN" == false ]]; then
        echo ""
        read -p "Continue with installation? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Installation cancelled"
            exit 0
        fi
    fi

    # Installation steps
    install_dependencies
    install_oh_my_zsh
    install_oh_my_tmux
    install_zsh_config
    install_nvim_config
    install_tmux_config
    install_git_config

    if [[ "$DRY_RUN" == false ]]; then
        show_manual_steps
    else
        print_info "Dry run complete - no changes made"
    fi
}

main
