" ============================================================================
" VIM CONFIGURATION FILE
" ============================================================================
" This file contains vim/neovim configuration with plugins and settings.
" All settings are simple and well-commented for easy understanding.
"
" INSTALLATION:
" 1. Install vim-plug: 
"    curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
"        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
" 2. Open vim and run: :PlugInstall
"
" ============================================================================
" QUICK HOTKEYS REFERENCE
" ============================================================================
" Leader key: , (comma) - easy to reach with thumb
" Note: Option/Alt cannot be used as Leader directly, comma is recommended alternative
"
" NERDTree (File Explorer):
"   Ctrl+N          - Toggle file tree
"   ,nf             - Find current file in tree
"   ,nc             - Close NERDTree
"
" fzf (Fuzzy Finder):
"   Ctrl+P          - Search files
"   ,ff             - Search files (alternative)
"   ,fb             - Search buffers
"   ,fg             - Search in file contents (ripgrep)
"   ,fc             - Search git commits
"
" Git (vim-fugitive):
"   ,gs             - Git status
"   ,gc             - Git commit
"   ,gb             - Git blame
"   ,gd             - Git diff
"   ,gl             - Git log
"
" Git Changes (vim-gitgutter):
"   ,gn             - Next change
"   ,gpp            - Previous change
"   ,gh             - Preview change
"   ,gu             - Undo change
"
" EasyMotion (Fast Navigation):
"   ,w              - Jump to word (forward)
"   ,b              - Jump to word (backward)
"   ,s              - Search for 2 characters
"   ,j              - Jump to line (down)
"   ,k              - Jump to line (up)
"
" YouCompleteMe (Code Completion):
"   ,g              - Go to definition
"   ,gd             - Go to definition
"   ,gr             - Go to references
"   ,rr             - Refactor rename
"
" Universal:
"   Ctrl+S          - Save file
"   ,ss             - Save file (alternative)
"   ,q              - Quit
"   ,sq             - Save and quit
"   ,h              - Clear search highlighting
"
" Buffers:
"   ,bn             - Next buffer
"   ,bb             - Previous buffer
"   ,bd             - Delete buffer
"
" Windows:
"   ,wh             - Move to window left
"   ,wj             - Move to window down
"   ,wk             - Move to window up
"   ,wl             - Move to window right
"   ,ws             - Split window horizontally
"   ,wv             - Split window vertically
"
" For full hotkeys reference, see section "KEY MAPPINGS - HOTKEYS" below
" ============================================================================

" Suppress "Press ENTER" prompts and shorten messages
set shortmess+=a
set cmdheight=1

" ============================================================================
" PLUGIN MANAGEMENT - vim-plug
" ============================================================================
" vim-plug is a minimalist vim plugin manager that allows installing plugins
" directly from GitHub repositories.
"
" Usage:
" - Plug 'username/repository' - installs plugin from GitHub
" - :PlugInstall - installs all plugins listed below
" - :PlugUpdate - updates all plugins
" - :PlugClean - removes plugins not listed
"
" Alternative plugin managers:
" - Vundle (older, less maintained)
" - Pathogen (simpler but manual)
" - dein.vim (faster, more complex)
" ============================================================================

" Suppress YouCompleteMe error messages if Python support is not available
if !has('python3') && !has('python')
  let g:ycm_show_diagnostics_ui = 0
  let g:ycm_enable_diagnostic_signs = 0
  let g:ycm_enable_diagnostic_highlighting = 0
  let g:loaded_youcompleteme = 1
  let g:ycm_server_log_level = 'error'
  let g:ycm_auto_trigger = 0
  " Suppress error messages from YouCompleteMe
  function! s:suppress_ycm_message()
    if v:exception =~ 'YouCompleteMe'
      return ''
    endif
    return v:exception
  endfunction
endif

" Initialize vim-plug
" Specify the directory where plugins will be installed
" Options:
" - '~/.vim/plugged' - standard location for vim
" - '~/.config/nvim/plugged' - for neovim
call plug#begin('~/.vim/plugged')

" ============================================================================
" PLUGINS FROM GITHUB
" ============================================================================

" File Explorer - NERDTree
" Provides a tree-style file explorer sidebar
" Commands:
" - :NERDTree - open file tree
" - :NERDTreeToggle - toggle file tree
" - :NERDTreeFind - find current file in tree
" Alternative: vim-vinegar, netrw (built-in)
Plug 'scrooloose/nerdtree'

" Fuzzy File Finder - fzf
" Fast fuzzy finder for files, buffers, and more
" Requires: fzf binary installed separately
" Commands:
" - :Files - find files
" - :Buffers - find buffers
" - :Rg - search with ripgrep
" Alternative: ctrlp.vim (also listed below)
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

" Code Completion - YouCompleteMe
" Powerful code completion engine
" Requires: Python support, compilation after install
" Usage: Auto-completes as you type
" Alternative: coc.nvim, deoplete, nvim-cmp
if has('python3') || has('python')
  Plug 'ycm-core/youcompleteme'
endif

" Auto Pairs - auto-pairs
" Automatically closes brackets, quotes, etc.
" Usage: Type '(' and it automatically adds ')'
" Options:
" - Can be disabled per filetype
" - Customizable pairs
" Alternative: delimitMate, vim-surround
Plug 'jiangmiao/auto-pairs'

" Git Integration - vim-fugitive
" Git wrapper for vim
" Commands:
" - :Git - run git command
" - :Gstatus - git status
" - :Gcommit - git commit
" - :Gblame - git blame
" Alternative: vim-git, lazygit (external tool)
Plug 'tpope/vim-fugitive'

" Git Status Indicator - vim-gitgutter
" Shows git diff signs in the gutter (left margin)
" Shows: + for added, - for removed, ~ for modified
" Options:
" - Can customize update frequency
" - Can change sign symbols
" Alternative: vim-signify, gitsigns.nvim
Plug 'airblade/vim-gitgutter'

" Fuzzy File Finder - ctrlp
" Alternative to fzf for finding files
" Commands:
" - Ctrl+P - open file finder
" - Ctrl+B - find buffers
" - Ctrl+T - find tags
" Note: You can use either fzf or ctrlp, both are included
Plug 'kien/ctrlp.vim'

" Motion Enhancement - vim-easymotion
" Makes navigation faster by jumping to locations
" Usage: Press leader key (\) then trigger key
" Commands:
" - \w - jump to word
" - \s - search for character
" Alternative: vim-sneak, hop.nvim
Plug 'easymotion/vim-easymotion'

" Code Formatting - Prettier
" Automatically formats code using Prettier
" Requires: Prettier installed (npm install -g prettier)
" Commands:
" - :Prettier - format current file
" - Can auto-format on save
" Alternative: vim-autoformat, Neoformat
Plug 'prettier/vim-prettier', { 'do': 'yarn install' }

" Status Line - vim-airline
" Beautiful status line with themes and extensions
" Shows: file name, mode, line numbers, git branch, etc.
" Options:
" - Many themes available
" - Extensible with plugins
" Alternative: lightline.vim, vim-powerline
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'

" Color Schemes Collection - vim-colorschemes
" Large collection of color schemes
" Usage: :colorscheme <name> to try different schemes
" Alternative: Individual colorscheme plugins
Plug 'flazz/vim-colorschemes'

" Color Scheme - gruvbox
" Popular dark/light colorscheme with warm colors
" Options:
" - Dark and light variants
" - High contrast options
" Alternative: One Dark, Dracula, Nord
Plug 'morhetz/gruvbox'

" End plugin list
call plug#end()

" Handle YouCompleteMe if Python support is not available
if !has('python3') && !has('python')
  " Disable YouCompleteMe completely to prevent error messages
  let g:loaded_youcompleteme = 1
  " Remove YouCompleteMe from runtimepath if it exists
  if isdirectory(expand('~/.vim/plugged/youcompleteme'))
    let &runtimepath = substitute(&runtimepath, ',[^,]*youcompleteme[^,]*', '', 'g')
  endif
endif

" ============================================================================
" BASIC SETTINGS
" ============================================================================

" Enable syntax highlighting
" This colors code based on file type (syntax)
" Options:
" - syntax on - enables syntax highlighting
" - syntax off - disables it
" - syntax enable - same as 'on' but preserves other settings
syntax on

" Set color scheme
" Options:
" - gruvbox (dark/light) - warm, comfortable colors
" - desert - warm colors
" - solarized - designed for eye comfort
" - molokai - popular dark theme
" - many others from vim-colorschemes
colorscheme gruvbox

" Set background color
" This affects how colorscheme is rendered
" Options:
" - dark - for dark themes
" - light - for light themes
" Note: Some colorschemes auto-detect, but explicit is better
set background=dark

" Enable line numbers
" Shows line numbers on the left side
" Options:
" - set number (or set nu) - shows absolute line numbers
" - set relativenumber (or set rnu) - shows relative line numbers
" - set number relativenumber - shows current line number, others relative
" - set nonumber (or set nonu) - hides line numbers
set number

" Enable cursor line highlighting
" Highlights the line where cursor is located
" Options:
" - set cursorline (or set cul) - highlights current line
" - set nocursorline (or set nocul) - disables highlighting
" - set cursorcolumn - highlights current column (can be distracting)
set cursorline

" ============================================================================
" INDENTATION SETTINGS
" ============================================================================

" Use spaces instead of tabs
" When you press Tab, inserts spaces instead of tab character
" Options:
" - set expandtab (or set et) - use spaces
" - set noexpandtab (or set noet) - use actual tabs
" - set tabstop=2 - width of tab character (when displayed)
" - set softtabstop=2 - width when editing (insert/delete)
" - set shiftwidth=2 - width for auto-indent and >> commands
set expandtab
set tabstop=2
set softtabstop=2
set shiftwidth=2

" Alternative settings for different languages:
" - For Python (4 spaces): set tabstop=4 softtabstop=4 shiftwidth=4
" - For Go (tabs): set noexpandtab tabstop=4 shiftwidth=4
" - For JavaScript/JSON (2 spaces): set tabstop=2 softtabstop=2 shiftwidth=2

" ============================================================================
" SEARCH SETTINGS
" ============================================================================

" Highlight search results
" Highlights all matches when searching
" Options:
" - set hlsearch (or set hls) - highlights all matches
" - set nohlsearch (or set nohls) - no highlighting
" - :noh - temporarily disable highlighting (until next search)
set hlsearch

" Incremental search
" Shows matches as you type the search pattern
" Options:
" - set incsearch (or set inc) - incremental search
" - set noincsearch (or set noinc) - search only after pressing Enter
set incsearch

" Case-insensitive search (unless pattern contains uppercase)
" Smart case: if search contains uppercase, search is case-sensitive
" Options:
" - set ignorecase (or set ic) - always case-insensitive
" - set smartcase (or set scs) - case-sensitive if pattern has uppercase
" - set noignorecase - always case-sensitive
set ignorecase
set smartcase

" ============================================================================
" KEY MAPPINGS - HOTKEYS
" ============================================================================
"
" HOTKEYS REFERENCE:
" macOS:     Command = Cmd, Ctrl = Ctrl, Option = Alt
" Windows:   Ctrl = Ctrl, Alt = Alt, Win = Windows key
" Linux:     Ctrl = Ctrl, Alt = Alt, Super = Windows key
"
" Notation:
"   <C-*> = Ctrl+* (works on all platforms)
"   <leader> = comma (,) by default (changed from backslash for better ergonomics)
"   <CR> = Enter/Return
"
" ============================================================================

" Set leader key
" Leader key is a prefix for custom key combinations
" Default is backslash (\), but comma (,) or space ( ) are popular
" Options:
" - let mapleader = "\\" - default (backslash)
" - let mapleader = "," - comma (easier to reach)
" - let mapleader = " " - space (most ergonomic)
" - let mapleader = "<A-*>" - Option/Alt key (macOS) or Alt key (Windows/Linux)
"
" Note: Option/Alt key cannot be used directly as Leader key in Vim.
" Instead, we'll use a special character that's easy to reach.
" Option 1: Use comma (,) - very convenient
" Option 2: Use space ( ) - most ergonomic
" Option 3: Use semicolon (;) - convenient and rarely used
let mapleader = ","

" ============================================================================
" NERDTree - File Explorer
" ============================================================================
" macOS/Windows/Linux: Ctrl+N
" Toggle file tree explorer
nnoremap <C-n> :NERDTreeToggle<CR>

" macOS/Windows/Linux: Leader+N+F
" Find current file in tree
nnoremap <leader>nf :NERDTreeFind<CR>

" macOS/Windows/Linux: Leader+N+C
" Close NERDTree
nnoremap <leader>nc :NERDTreeClose<CR>

" macOS/Windows/Linux: Leader+N+O
" Focus NERDTree window
nnoremap <leader>no :NERDTreeFocus<CR>

" ============================================================================
" fzf - Fuzzy File Finder
" ============================================================================
" macOS/Windows/Linux: Ctrl+P
" Search for files
nnoremap <C-p> :Files<CR>

" macOS/Windows/Linux: Leader+F+F
" Search for files (alternative)
nnoremap <leader>ff :Files<CR>

" macOS/Windows/Linux: Leader+F+B
" Search buffers
nnoremap <leader>fb :Buffers<CR>

" macOS/Windows/Linux: Leader+F+G
" Search in file contents (ripgrep)
nnoremap <leader>fg :Rg<CR>

" macOS/Windows/Linux: Leader+F+T
" Search tags
nnoremap <leader>ft :Tags<CR>

" macOS/Windows/Linux: Leader+F+C
" Search git commits
nnoremap <leader>fc :Commits<CR>

" macOS/Windows/Linux: Leader+F+H
" File history
nnoremap <leader>fh :History<CR>

" ============================================================================
" ctrlp - Alternative Fuzzy Finder
" ============================================================================
" macOS/Windows/Linux: Leader+P
" Open CtrlP file finder
nnoremap <leader>p :CtrlP<CR>

" macOS/Windows/Linux: Leader+B+P
" Search buffers with CtrlP
nnoremap <leader>bp :CtrlPBuffer<CR>

" macOS/Windows/Linux: Leader+T+P
" Search tags with CtrlP
nnoremap <leader>tp :CtrlPTag<CR>

" ============================================================================
" vim-fugitive - Git Integration
" ============================================================================
" macOS/Windows/Linux: Leader+G+S
" Git status
nnoremap <leader>gs :Gstatus<CR>

" macOS/Windows/Linux: Leader+G+C
" Git commit
nnoremap <leader>gc :Gcommit<CR>

" macOS/Windows/Linux: Leader+G+B
" Git blame
nnoremap <leader>gb :Gblame<CR>

" macOS/Windows/Linux: Leader+G+D
" Git diff
nnoremap <leader>gd :Gdiff<CR>

" macOS/Windows/Linux: Leader+G+L
" Git log
nnoremap <leader>gl :Glog<CR>

" macOS/Windows/Linux: Leader+G+P (push)
" Git push
nnoremap <leader>gp :Git push<CR>

" macOS/Windows/Linux: Leader+G+P (pull) - uppercase P
" Git pull
nnoremap <leader>gP :Git pull<CR>

" ============================================================================
" vim-gitgutter - Git Changes Indicator
" ============================================================================
" macOS/Windows/Linux: Leader+G+N
" Next hunk (next change)
nnoremap <leader>gn :GitGutterNextHunk<CR>

" macOS/Windows/Linux: Leader+G+P
" Previous hunk (previous change)
nnoremap <leader>gpp :GitGutterPrevHunk<CR>

" macOS/Windows/Linux: Leader+G+H
" Preview hunk (preview change)
nnoremap <leader>gh :GitGutterPreviewHunk<CR>

" macOS/Windows/Linux: Leader+G+U
" Undo hunk (undo change)
nnoremap <leader>gu :GitGutterUndoHunk<CR>

" ============================================================================
" EasyMotion - Fast Navigation
" ============================================================================
" macOS/Windows/Linux: Leader+W
" Jump to word (forward)
map <leader>w <Plug>(easymotion-w)

" macOS/Windows/Linux: Leader+W (uppercase)
" Jump to WORD (forward, big words)
map <leader>W <Plug>(easymotion-W)

" macOS/Windows/Linux: Leader+B
" Jump to word (backward)
map <leader>b <Plug>(easymotion-b)

" macOS/Windows/Linux: Leader+B (uppercase)
" Jump to WORD (backward, big words)
map <leader>B <Plug>(easymotion-B)

" macOS/Windows/Linux: Leader+S
" Search for 2 characters
map <leader>s <Plug>(easymotion-s2)

" macOS/Windows/Linux: Leader+J
" Jump to line (down)
map <leader>j <Plug>(easymotion-j)

" macOS/Windows/Linux: Leader+K
" Jump to line (up)
map <leader>k <Plug>(easymotion-k)

" macOS/Windows/Linux: Leader+F
" Jump to character (forward)
map <leader>f <Plug>(easymotion-f)

" macOS/Windows/Linux: Leader+F (uppercase)
" Jump to character (backward)
map <leader>F <Plug>(easymotion-F)

" ============================================================================
" Prettier - Code Formatting
" ============================================================================
" macOS/Windows/Linux: Leader+P+F
" Format current file
nnoremap <leader>pf :Prettier<CR>

" macOS/Windows/Linux: Leader+P+A
" Format asynchronously
nnoremap <leader>pa :PrettierAsync<CR>

" ============================================================================
" YouCompleteMe - Code Completion
" ============================================================================
" macOS/Windows/Linux: Leader+G
" Go to definition/declaration
nnoremap <leader>g :YcmCompleter GoTo<CR>

" macOS/Windows/Linux: Leader+G+D
" Go to definition
nnoremap <leader>gd :YcmCompleter GoToDefinition<CR>

" macOS/Windows/Linux: Leader+G+T
" Get type
nnoremap <leader>gt :YcmCompleter GetType<CR>

" macOS/Windows/Linux: Leader+G+R
" Go to references
nnoremap <leader>gr :YcmCompleter GoToReferences<CR>

" macOS/Windows/Linux: Leader+R+R
" Refactor rename
nnoremap <leader>rr :YcmCompleter RefactorRename<CR>

" macOS/Windows/Linux: Leader+Y+D
" Get documentation
nnoremap <leader>yd :YcmCompleter GetDoc<CR>

" macOS/Windows/Linux: Leader+Y+F
" Fix it (auto-fix issues)
nnoremap <leader>yf :YcmCompleter FixIt<CR>

" macOS/Windows/Linux: Leader+Y+R
" Restart YCM server
nnoremap <leader>yr :YcmCompleter RestartServer<CR>

" ============================================================================
" Universal Useful Mappings
" ============================================================================
" macOS/Windows/Linux: Leader+S
" Save file (note: Leader+S conflicts with EasyMotion, use Leader+S+S or Ctrl+S)
nnoremap <leader>ss :w<CR>

" macOS/Windows/Linux: Ctrl+S (macOS may need terminal settings)
" Save file (alternative)
nnoremap <C-s> :w<CR>

" macOS/Windows/Linux: Leader+Q
" Quit/close file
nnoremap <leader>q :q<CR>

" macOS/Windows/Linux: Leader+Q (uppercase)
" Quit all files
nnoremap <leader>Q :qa<CR>

" macOS/Windows/Linux: Leader+S+Q
" Save and quit
nnoremap <leader>sq :wq<CR>

" macOS/Windows/Linux: Leader+H
" Clear search highlighting
nnoremap <leader>h :nohlsearch<CR>

" ============================================================================
" Buffer Navigation
" ============================================================================
" macOS/Windows/Linux: Leader+B+N
" Next buffer
nnoremap <leader>bn :bnext<CR>

" macOS/Windows/Linux: Leader+B+P
" Previous buffer (note: Leader+B+P also used for CtrlP buffers)
nnoremap <leader>bb :bprev<CR>

" macOS/Windows/Linux: Leader+B+D
" Delete/close buffer
nnoremap <leader>bd :bdelete<CR>

" ============================================================================
" Window Navigation
" ============================================================================
" macOS/Windows/Linux: Leader+W+H
" Move to window left
nnoremap <leader>wh <C-w>h

" macOS/Windows/Linux: Leader+W+J
" Move to window down
nnoremap <leader>wj <C-w>j

" macOS/Windows/Linux: Leader+W+K
" Move to window up
nnoremap <leader>wk <C-w>k

" macOS/Windows/Linux: Leader+W+L
" Move to window right
nnoremap <leader>wl <C-w>l

" macOS/Windows/Linux: Leader+W+S
" Split window horizontally
nnoremap <leader>ws <C-w>s

" macOS/Windows/Linux: Leader+W+V
" Split window vertically
nnoremap <leader>wv <C-w>v

" macOS/Windows/Linux: Leader+W+Q
" Close current window
nnoremap <leader>wQ <C-w>q

" ============================================================================
" ADDITIONAL USEFUL SETTINGS
" ============================================================================

" Enable mouse support
" Allows using mouse to click, scroll, select
" Options:
" - set mouse=a - all modes (normal, visual, insert, command)
" - set mouse=n - normal mode only
" - set mouse=v - visual mode only
" - set mouse= - disable mouse
set mouse=a

" Show command in bottom right
" Shows incomplete commands as you type them
" Options:
" - set showcmd (or set sc) - shows command
" - set noshowcmd - hides command
set showcmd

" Show matching brackets
" Briefly highlights matching bracket when cursor is on one
" Options:
" - set showmatch (or set sm) - shows match
" - set matchtime=2 - how long to highlight (in tenths of seconds)
set showmatch
set matchtime=2

" Auto-indent new lines
" Automatically indents new line to match previous line
" Options:
" - set autoindent (or set ai) - auto-indent
" - set noautoindent - no auto-indent
set autoindent

" ============================================================================
" PLUGIN-SPECIFIC SETTINGS
" ============================================================================

" NERDTree settings
" Automatically close NERDTree when opening a file
" Options:
" - NERDTreeAutoDeleteBuffer - auto-delete buffer when file is deleted
" - NERDTreeShowHidden - show hidden files
let NERDTreeAutoDeleteBuffer = 1
let NERDTreeShowHidden = 1

" vim-gitgutter settings
" Update git signs more frequently (default is 4000ms)
" Options:
" - updatetime - milliseconds between updates (lower = more frequent)
set updatetime=100

" vim-airline settings
" Enable powerline fonts for better appearance
" Requires: Powerline fonts installed
" Options:
" - let g:airline_powerline_fonts = 1 - use powerline fonts
" - let g:airline_theme = 'gruvbox' - match colorscheme
let g:airline_powerline_fonts = 1
let g:airline_theme = 'gruvbox'

" Prettier settings
" Auto-format on save
" Options:
" - let g:prettier#autoformat = 1 - format on save
" - let g:prettier#autoformat_require_pragma = 0 - don't require pragma comment
let g:prettier#autoformat = 1
let g:prettier#autoformat_require_pragma = 0

" Easymotion settings
" Use different highlight colors
" Options:
" - let g:EasyMotion_do_mapping = 0 - disable default mappings (use your own)
" - let g:EasyMotion_smartcase = 1 - case-sensitive if uppercase in pattern
let g:EasyMotion_do_mapping = 0
let g:EasyMotion_smartcase = 1

" ctrlp settings
" Ignore files in .gitignore
" Options:
" - let g:ctrlp_user_command - custom command for file listing
" - let g:ctrlp_use_caching = 1 - enable caching for speed
let g:ctrlp_user_command = ['.git', 'cd %s && git ls-files -co --exclude-standard']
let g:ctrlp_use_caching = 1

" YouCompleteMe settings
" Code completion for Golang, Python, PHP
if has('python3') || has('python')
  " Enable YCM for all file types
  let g:ycm_global_ycm_extra_conf = '~/.vim/.ycm_extra_conf.py'
  let g:ycm_confirm_extra_conf = 0
  
  " Language-specific settings
  " Golang support
  if executable('gopls')
    let g:ycm_language_server = [
      \ { 'name': 'go',
      \   'filetypes': ['go'],
      \   'cmdline': ['gopls'] }
      \ ]
  endif
  
  " Python support - use Jedi or default
  let g:ycm_python_binary_path = 'python3'
  let g:ycm_python_interpreter_path = 'python3'
  
  " PHP support
  " Note: YouCompleteMe PHP support may require phpactor or other language server
  " For basic PHP completion, YouCompleteMe uses semantic completion if available
  
  " Completion settings
  let g:ycm_auto_trigger = 1
  let g:ycm_min_num_of_chars_for_completion = 2
  let g:ycm_complete_in_comments = 1
  let g:ycm_complete_in_strings = 1
  let g:ycm_collect_identifiers_from_comments_and_strings = 1
  
  " Show completion menu
  let g:ycm_add_preview_to_completeopt = 1
  let g:ycm_autoclose_preview_window_after_completion = 1
  let g:ycm_autoclose_preview_window_after_insertion = 1
  
  " Key mappings
  nnoremap <leader>g :YcmCompleter GoTo<CR>
  nnoremap <leader>gd :YcmCompleter GoToDefinition<CR>
  nnoremap <leader>gt :YcmCompleter GetType<CR>
  nnoremap <leader>gr :YcmCompleter GoToReferences<CR>
  nnoremap <leader>rr :YcmCompleter RefactorRename<CR>
  
  " Filetype-specific settings
  augroup YCMFileTypes
    autocmd!
    " Golang
    autocmd FileType go setlocal omnifunc=go#complete#Complete
    " Python
    autocmd FileType python setlocal omnifunc=python3#complete
    " PHP
    autocmd FileType php setlocal omnifunc=phpcomplete#CompletePHP
  augroup END
endif

" ============================================================================
" END OF CONFIGURATION
" ============================================================================