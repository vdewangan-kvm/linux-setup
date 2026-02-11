# Linux/macOS Setup

Cross-platform dotfiles repository for setting up a consistent development environment on new Linux or macOS machines.

## What's Included

- **Zsh** with oh-my-zsh framework and custom configurations
- **Neovim** with lazy.nvim plugin manager
- **Tmux** with oh-my-tmux framework and custom settings
- **Git** configuration with customized colors and aliases

## Quick Start

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
./install.sh
```

The installer will:
1. Detect your OS (Linux or macOS) and package manager
2. Install missing dependencies (zsh, tmux, neovim, git)
3. Install frameworks (oh-my-zsh, oh-my-tmux)
4. Backup existing configurations
5. Create symlinks from repository to your home directory
6. Configure git with your name and email

## Installation Options

### Interactive Installation (Default)
```bash
./install.sh
```
Prompts for confirmation before making changes and asks for git user information.

### Selective Installation
```bash
./install.sh --only zsh          # Install only zsh configuration
./install.sh --only nvim         # Install only neovim
./install.sh --only tmux         # Install only tmux
./install.sh --only git          # Install only git config
./install.sh --skip tmux         # Install everything except tmux
```

### Non-Interactive Mode
```bash
./install.sh --non-interactive
```
Uses default values, no prompts. Useful for automation.

### Dry Run
```bash
./install.sh --dry-run
```
Shows what would be installed without making any changes.

## Manual Steps After Installation

### 1. Set Zsh as Default Shell
```bash
chsh -s $(which zsh)
```
Then restart your terminal or run:
```bash
source ~/.zshrc
```

### 2. Launch Neovim
Start nvim to trigger automatic plugin installation:
```bash
nvim
```
lazy.nvim will automatically download and install all configured plugins.

### 3. Start Tmux
```bash
tmux
```
Your custom configuration will be loaded automatically.

## How It Works

### Symlink Strategy
All configuration files are symlinked from the repository to your home directory:

```
Repository → Home Directory
────────────────────────────
zsh/.zshrc              → ~/.zshrc
zsh/custom/*            → ~/.oh-my-zsh/custom/*
nvim/                   → ~/.config/nvim/
tmux/.tmux.conf.local   → ~/.tmux.conf.local
(generated .gitconfig)  → ~/.gitconfig
```

This means:
- ✅ Changes in your home directory are automatically tracked in the repository
- ✅ Easy to commit and push updates
- ✅ Symlinks survive across system updates

### What Gets Versioned

**Included in Repository:**
- Your custom configurations (.zshrc, .tmux.conf.local, etc.)
- Complete neovim setup (init.lua, lua/ directory, lazy-lock.json)
- oh-my-zsh custom plugins and themes
- Git configuration template (privacy-safe with placeholders)

**Not Included (Installed Fresh):**
- oh-my-zsh framework (30MB+, maintained upstream)
- oh-my-tmux framework (maintained upstream)
- Neovim plugins (managed by lazy.nvim)

This keeps your repository lean and maintainable.

## Customization

### Making Changes
Simply edit the files in your home directory:
```bash
vim ~/.zshrc        # Changes automatically tracked
vim ~/.config/nvim/init.lua
vim ~/.tmux.conf.local
```

### Committing Changes
```bash
cd ~/dotfiles
git status          # See what changed
git add .
git commit -m "Update zsh aliases"
git push
```

### Adding Custom oh-my-zsh Plugins
Place custom plugins in `~/.oh-my-zsh/custom/plugins/` and they'll be tracked via symlinks.

## Updating

### Pull Latest Changes
```bash
cd ~/dotfiles
git pull
```
Changes take effect immediately (symlinks automatically reflect updates).

### Update Frameworks
```bash
# Update oh-my-zsh
cd ~/.oh-my-zsh && git pull

# Update oh-my-tmux
cd ~/.tmux && git pull

# Update neovim plugins
nvim
:Lazy update
```

### Re-run Installer
If you've added new components or frameworks were accidentally deleted:
```bash
cd ~/dotfiles
./install.sh
```
The installer is idempotent (safe to run multiple times).

## Uninstallation

### Remove Symlinks Only
```bash
./uninstall.sh
```

### Remove Everything (Including Frameworks)
```bash
./uninstall.sh --remove-frameworks
```

### Restore from Backup
```bash
./uninstall.sh --restore-backups
```
Restores configurations from the most recent backup.

### Dry Run
```bash
./uninstall.sh --dry-run
```
Preview what would be removed.

## Troubleshooting

### Broken Symlinks
If symlinks get broken or you've moved the repository:
```bash
./install.sh --force
```

### Neovim Plugin Issues
Delete plugin data and relaunch:
```bash
rm -rf ~/.local/share/nvim/
nvim
```

### Zsh Configuration Not Loading
Ensure zsh is your default shell:
```bash
echo $SHELL                    # Should show /bin/zsh or similar
chsh -s $(which zsh)           # Set as default
```
Then restart your terminal.

### Tmux Configuration Not Loading
Ensure symlinks are correct:
```bash
ls -la ~/.tmux.conf            # Should point to ~/.tmux/.tmux.conf
ls -la ~/.tmux.conf.local      # Should point to ~/dotfiles/tmux/.tmux.conf.local
```

### Git Configuration Lost
The .gitconfig is generated (not symlinked). Re-run:
```bash
./install.sh --only git
```

## Repository Structure

```
linux-setup/
├── README.md                    # This file
├── install.sh                   # Installation script
├── uninstall.sh                 # Uninstallation script
│
├── zsh/
│   ├── .zshrc                   # Zsh configuration
│   └── custom/                  # oh-my-zsh custom plugins/themes
│
├── nvim/
│   ├── init.lua                 # Neovim entry point
│   ├── lua/                     # Neovim configurations
│   └── lazy-lock.json           # Plugin version lock file
│
├── tmux/
│   └── .tmux.conf.local         # Tmux customizations
│
├── git/
│   └── gitconfig.template       # Git config with placeholders
│
└── docs/
    └── plans/                   # Design documents
```

## Platform Support

**Tested On:**
- Ubuntu/Debian (apt)
- Fedora/RHEL (dnf)
- Arch Linux (pacman)
- macOS (Homebrew)

**Package Managers:**
- Linux: apt, dnf, pacman, zypper
- macOS: Homebrew

## Security & Privacy

### Template System
`.gitconfig` uses placeholders (`{{USER_NAME}}`, `{{USER_EMAIL}}`) to avoid committing personal information. The actual config is generated during installation.

### Backups
All existing configurations are automatically backed up to `~/.config-backup-TIMESTAMP/` before any changes are made.

### Safe to Share
This repository is designed to be safely shared publicly. Review before committing to ensure no secrets are accidentally included.

## Tips & Best Practices

1. **Commit Often**: Small, frequent commits make it easier to track changes
2. **Test on Fresh System**: Occasionally test your setup on a clean VM or container
3. **Document Custom Changes**: Add comments to configs explaining non-obvious customizations
4. **Use Branches**: Try experimental configs on a branch before merging to main
5. **Keep Frameworks Updated**: Periodically update oh-my-zsh and oh-my-tmux

## Contributing

This is a personal dotfiles repository, but feel free to fork and adapt for your own use!

## License

MIT License - Feel free to use and modify as needed.

## Acknowledgments

- [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh) - Zsh framework
- [oh-my-tmux](https://github.com/gpakosz/.tmux) - Tmux configuration
- [lazy.nvim](https://github.com/folke/lazy.nvim) - Neovim plugin manager
