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
REMOVE_FRAMEWORKS=false
RESTORE_BACKUPS=false
BACKUP_DIR=""
DRY_RUN=false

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

remove_symlink() {
    local target="$1"

    if [[ -L "$target" ]]; then
        local link_target=$(readlink "$target")
        if [[ "$link_target" == "$DOTFILES_DIR"* ]]; then
            if [[ "$DRY_RUN" == true ]]; then
                print_info "Would remove: $target -> $link_target"
            else
                rm "$target"
                print_success "Removed: $target"
            fi
        else
            print_warning "Skipped (not managed by dotfiles): $target"
        fi
    elif [[ -e "$target" ]]; then
        print_warning "Not a symlink, skipping: $target"
    fi
}

remove_symlinks() {
    print_header "Removing Symlinks"

    # Zsh
    remove_symlink "$HOME/.zshrc"
    if [[ -d "$HOME/.oh-my-zsh/custom" ]]; then
        for item in "$HOME/.oh-my-zsh/custom"/*; do
            if [[ -L "$item" ]]; then
                remove_symlink "$item"
            fi
        done
    fi

    # Neovim
    remove_symlink "$HOME/.config/nvim"

    # Tmux
    remove_symlink "$HOME/.tmux.conf"
    remove_symlink "$HOME/.tmux.conf.local"

    # Git (note: .gitconfig is generated, not symlinked)
    if [[ -f "$HOME/.gitconfig" ]]; then
        print_info "Note: .gitconfig is not a symlink (generated from template)"
        print_info "To remove, manually delete: rm ~/.gitconfig"
    fi
}

remove_frameworks_func() {
    if [[ "$REMOVE_FRAMEWORKS" != true ]]; then
        return
    fi

    print_header "Removing Frameworks"

    if [[ "$DRY_RUN" == true ]]; then
        print_info "Would remove: ~/.oh-my-zsh"
        print_info "Would remove: ~/.tmux"
        return
    fi

    read -p "Are you sure you want to remove oh-my-zsh and oh-my-tmux? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        if [[ -d "$HOME/.oh-my-zsh" ]]; then
            rm -rf "$HOME/.oh-my-zsh"
            print_success "Removed: ~/.oh-my-zsh"
        fi

        if [[ -d "$HOME/.tmux" ]]; then
            rm -rf "$HOME/.tmux"
            print_success "Removed: ~/.tmux"
        fi
    else
        print_info "Frameworks not removed"
    fi
}

find_latest_backup() {
    local backup_pattern="$HOME/.config-backup-*"
    local latest=""

    for dir in $backup_pattern; do
        if [[ -d "$dir" ]]; then
            latest="$dir"
        fi
    done

    echo "$latest"
}

restore_backups_func() {
    if [[ "$RESTORE_BACKUPS" != true ]]; then
        return
    fi

    print_header "Restoring Backups"

    if [[ -z "$BACKUP_DIR" ]]; then
        BACKUP_DIR=$(find_latest_backup)
    fi

    if [[ -z "$BACKUP_DIR" ]] || [[ ! -d "$BACKUP_DIR" ]]; then
        print_error "No backup directory found"
        return
    fi

    print_info "Found backup: $BACKUP_DIR"

    if [[ "$DRY_RUN" == true ]]; then
        print_info "Would restore from: $BACKUP_DIR"
        return
    fi

    read -p "Restore backups from $BACKUP_DIR? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Restore files from backup
        for item in "$BACKUP_DIR"/*; do
            if [[ -e "$item" ]]; then
                local basename=$(basename "$item")
                local target="$HOME/$basename"

                # Special handling for .config/nvim
                if [[ "$basename" == "nvim" ]]; then
                    target="$HOME/.config/nvim"
                fi

                cp -r "$item" "$target"
                print_success "Restored: $target"
            fi
        done
    else
        print_info "Backups not restored"
    fi
}

show_usage() {
    cat << EOF
Usage: $(basename "$0") [OPTIONS]

Options:
    --remove-frameworks     Also remove oh-my-zsh and oh-my-tmux
    --restore-backups       Restore configurations from backup
    --backup-dir DIR        Specify backup directory to restore from
    --dry-run               Show what would be done without making changes
    -h, --help              Show this help message

Examples:
    $(basename "$0")                           # Remove symlinks only
    $(basename "$0") --remove-frameworks       # Also remove frameworks
    $(basename "$0") --restore-backups         # Restore from latest backup
    $(basename "$0") --dry-run                 # Preview what would be removed

EOF
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --remove-frameworks)
            REMOVE_FRAMEWORKS=true
            shift
            ;;
        --restore-backups)
            RESTORE_BACKUPS=true
            shift
            ;;
        --backup-dir)
            BACKUP_DIR="$2"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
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

# Main uninstallation
main() {
    echo -e "${BLUE}"
    cat << "EOF"
    ╔═══════════════════════════════════════╗
    ║   Linux/macOS Setup Uninstaller      ║
    ╚═══════════════════════════════════════╝
EOF
    echo -e "${NC}"

    if [[ "$DRY_RUN" == true ]]; then
        print_warning "DRY RUN MODE - No changes will be made"
    fi

    print_warning "This will remove dotfile symlinks managed by this repository"

    if [[ "$DRY_RUN" == false ]]; then
        read -p "Continue with uninstallation? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Uninstallation cancelled"
            exit 0
        fi
    fi

    remove_symlinks
    remove_frameworks_func
    restore_backups_func

    if [[ "$DRY_RUN" == false ]]; then
        print_header "Uninstallation Complete!"
        echo ""
        print_info "Your configurations have been unlinked from the repository"
        if [[ "$REMOVE_FRAMEWORKS" == true ]]; then
            print_info "Frameworks have been removed"
        fi
        if [[ "$RESTORE_BACKUPS" == true ]]; then
            print_info "Backups have been restored"
        fi
    else
        print_info "Dry run complete - no changes made"
    fi
}

main
