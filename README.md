# Vim Configuration

A comprehensive, production-ready Vim configuration with modern plugins, code completion, and developer-friendly features for Golang, Python, and PHP development.

## What is this?

This project provides a complete Vim/Neovim configuration setup that transforms your editor into a powerful IDE-like environment. It includes:

- **File navigation** - Tree explorer and fuzzy file finder
- **Code completion** - Intelligent autocomplete with YouCompleteMe
- **Git integration** - Full Git workflow support
- **Code formatting** - Automatic code formatting with Prettier
- **Language support** - Golang, Python, and PHP with language servers
- **Modern UI** - Beautiful status bar and color schemes

## Quick Start

### Prerequisites

- macOS or Linux
- Vim or Neovim installed (or let the script install it)
- Homebrew (macOS) or apt/yum (Linux) package manager

### Installation

1. **Clone or download this repository:**
   ```bash
   git clone <repository-url>
   cd vimrc
   ```

2. **Run the setup script:**
   ```bash
   ./setup.sh
   ```

3. **Follow the interactive prompts:**
   - The script will check for vim with Python support
   - Install missing dependencies automatically
   - Ask you which plugins to install (yes/no for each)
   - Compile YouCompleteMe with language support

4. **Start using Vim:**
   ```bash
   vim
   ```

That's it! Your Vim is now configured and ready to use.

## Installation Details

The setup script (`setup.sh`) performs the following steps automatically:

### 1. System Detection
- Detects your operating system (macOS/Linux)
- Identifies package manager (Homebrew/apt/yum)
- Checks for vim/neovim installation

### 2. Vim Installation (if needed)
- Installs vim with Python 3 support via Homebrew (macOS)
- Ensures vim is compiled with Python support for YouCompleteMe

### 3. Configuration Backup
- Backs up existing `~/.vimrc` to `~/.vimrc.bak` (if exists)
- Preserves your original configuration

### 4. Configuration Installation
- Copies `.vimrc` to `~/.vimrc`
- Installs vim-plug plugin manager

### 5. Dependency Installation
Installs the following dependencies (idempotent - safe to run multiple times):

#### Core Dependencies
- **vim-plug** - Plugin manager for Vim
- **fzf** - Fast fuzzy finder binary
- **Python 3** - Required for YouCompleteMe
- **Node.js** - Required for Prettier and yarn
- **yarn** - Package manager for JavaScript
- **prettier** - Code formatter

#### Language-Specific Dependencies
- **Go** - Golang compiler and tools
- **gopls** - Go language server (installed via `go install`)
- **PHP** - PHP interpreter
- **Composer** - PHP dependency manager

#### Optional Dependencies
- **Powerline Fonts** - Enhanced status bar appearance (optional, with confirmation)

### 6. Plugin Installation
Interactively installs the following plugins (you choose yes/no for each):

#### File Management
- **NERDTree** - File tree explorer sidebar
- **fzf.vim** - Fast fuzzy file finder
- **ctrlp.vim** - Alternative fuzzy finder

#### Code Completion
- **YouCompleteMe** - Intelligent code completion engine
  - Supports: Golang, Python, PHP
  - Requires Python support in vim

#### Code Quality
- **vim-prettier** - Automatic code formatting
- **auto-pairs** - Auto-close brackets and quotes

#### Git Integration
- **vim-fugitive** - Full Git wrapper
- **vim-gitgutter** - Git diff indicators in gutter

#### Navigation
- **vim-easymotion** - Fast navigation with jump-to-location

#### UI Enhancement
- **vim-airline** - Beautiful status line
- **vim-airline-themes** - Status line themes
- **vim-colorschemes** - Large collection of color schemes
- **gruvbox** - Popular warm color scheme

### 7. YouCompleteMe Compilation
- Compiles YouCompleteMe with language completers:
  - `--go-completer` (if Go is installed)
  - `--python3-completer` (if Python 3 is installed)
  - `--php-completer` (if PHP is installed)

## What Gets Installed

### Plugins (via vim-plug)

| Plugin | Purpose | Required |
|--------|---------|----------|
| **scrooloose/nerdtree** | File tree explorer | No |
| **junegunn/fzf** | Fuzzy finder binary | No |
| **junegunn/fzf.vim** | Fuzzy finder Vim plugin | No |
| **ycm-core/youcompleteme** | Code completion | No* |
| **jiangmiao/auto-pairs** | Auto-close brackets | No |
| **tpope/vim-fugitive** | Git integration | No |
| **airblade/vim-gitgutter** | Git diff signs | No |
| **kien/ctrlp.vim** | Alternative fuzzy finder | No |
| **easymotion/vim-easymotion** | Fast navigation | No |
| **prettier/vim-prettier** | Code formatting | No |
| **vim-airline/vim-airline** | Status line | No |
| **vim-airline/vim-airline-themes** | Status line themes | No |
| **flazz/vim-colorschemes** | Color schemes collection | No |
| **morhetz/gruvbox** | Gruvbox color scheme | No |

*YouCompleteMe requires vim compiled with Python support

### System Dependencies

| Dependency | Purpose | Platform |
|-----------|---------|----------|
| **vim** | Text editor with Python support | macOS/Linux |
| **fzf** | Fuzzy finder binary | All |
| **python3** | Python interpreter | All |
| **node** | Node.js runtime | All |
| **yarn** | JavaScript package manager | All |
| **prettier** | Code formatter | All |
| **go** | Golang compiler | All |
| **gopls** | Go language server | All |
| **php** | PHP interpreter | All |
| **composer** | PHP package manager | All |

### Configuration Files

| File | Location | Description |
|------|----------|-------------|
| **.vimrc** | `~/.vimrc` | Main Vim configuration |
| **.vimrc.bak** | `~/.vimrc.bak` | Backup of original config (if existed) |
| **vim-plug** | `~/.vim/autoload/plug.vim` | Plugin manager |
| **Plugins** | `~/.vim/plugged/` | Installed plugins directory |

## Features

### Code Completion
- **YouCompleteMe** with language support for:
  - Golang (via gopls)
  - Python (built-in completer)
  - PHP (via completer)

### Git Integration
- Full Git workflow in Vim
- Git status, commit, blame, diff
- Visual diff indicators
- Navigate between changes

### File Navigation
- Tree-style file explorer (NERDTree)
- Fuzzy file finder (fzf, ctrlp)
- Buffer navigation
- Tag navigation

### Code Formatting
- Automatic formatting on save (Prettier)
- Manual formatting commands
- Supports multiple file types

### Navigation
- EasyMotion for fast navigation
- Jump to words, lines, characters
- Visual jump targets

### UI Enhancements
- Beautiful status line with git branch
- Multiple color schemes
- Powerline fonts support
- Line numbers and cursor highlighting

## Key Bindings

Leader key: `,` (comma)

### Essential Shortcuts

| Key | Action |
|-----|--------|
| `Ctrl+N` | Toggle NERDTree |
| `Ctrl+P` | Search files (fzf) |
| `Ctrl+S` | Save file |
| `,nf` | Find current file in tree |
| `,gs` | Git status |
| `,gc` | Git commit |
| `,ff` | Search files |
| `,fb` | Search buffers |
| `,g` | Go to definition (YCM) |
| `,w` | Jump to word (EasyMotion) |

See `.vimrc` for complete hotkey reference.

## Troubleshooting

### YouCompleteMe not working
- Ensure vim has Python support: `vim --version | grep python`
- On macOS, install vim via Homebrew: `brew install vim`
- Compile YCM manually: `cd ~/.vim/plugged/youcompleteme && python3 install.py --go-completer --python3-completer --php-completer`

### Plugins not loading
- Run `:PlugInstall` in vim to install plugins
- Check plugin directory: `ls ~/.vim/plugged/`

### fzf not found
- Install fzf: `brew install fzf` (macOS) or `sudo apt install fzf` (Linux)
- Or let setup.sh install it automatically

### Powerline fonts not showing correctly
- Install Powerline fonts: https://github.com/powerline/fonts
- Configure your terminal to use Powerline font
- Restart terminal after installation

## Manual Installation

If you prefer to install manually:

1. **Install vim-plug:**
   ```bash
   curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
       https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
   ```

2. **Copy .vimrc:**
   ```bash
   cp .vimrc ~/.vimrc
   ```

3. **Install plugins:**
   ```bash
   vim +PlugInstall +qa!
   ```

4. **Install dependencies** (see list above)

5. **Compile YouCompleteMe** (if installed):
   ```bash
   cd ~/.vim/plugged/youcompleteme
   python3 install.py --go-completer --python3-completer --php-completer
   ```

## Uninstallation

To remove this configuration:

1. **Restore backup:**
   ```bash
   mv ~/.vimrc.bak ~/.vimrc
   ```

2. **Remove plugins:**
   ```bash
   rm -rf ~/.vim/plugged
   ```

3. **Remove vim-plug:**
   ```bash
   rm ~/.vim/autoload/plug.vim
   ```

## Customization

All settings are in `~/.vimrc`. Key sections:

- **Plugin list** - Lines 129-235 (add/remove plugins)
- **Key mappings** - Lines 347-642 (customize hotkeys)
- **Plugin settings** - Lines 680-784 (configure plugins)
- **Color scheme** - Line 269 (change `colorscheme gruvbox`)

## Requirements

### Minimum Requirements
- Vim 8.0+ or Neovim
- Unix-like system (macOS, Linux)
- Internet connection (for plugin installation)

### Recommended Requirements
- Vim compiled with Python 3 support
- 500MB+ free disk space (for plugins)
- Modern terminal with 256 colors support

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review `.vimrc` comments for configuration details
3. Check plugin documentation on GitHub

## License

This configuration is provided as-is. Individual plugins have their own licenses.

