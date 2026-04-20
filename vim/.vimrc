" Minimal Vim fallback for SSH boxes without Neovim.
" Uses vim-plug (self-bootstrapping). Keep this lean.

set nocompatible

" ---- vim-plug bootstrap ----------------------------------------------------
let s:plug = expand('~/.vim/autoload/plug.vim')
if empty(glob(s:plug))
  silent execute '!curl -fLo ' . s:plug . ' --create-dirs '
    \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin('~/.vim/plugged')
Plug 'tpope/vim-sensible'
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-repeat'
Plug 'airblade/vim-gitgutter'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'folke/tokyonight.nvim', { 'branch': 'main' }
call plug#end()

" ---- look & feel -----------------------------------------------------------
set termguicolors
silent! colorscheme tokyonight
set background=dark
set number
set relativenumber
set cursorline
set laststatus=2
set showcmd
set scrolloff=8
set sidescrolloff=8
set mouse=a
set title
syntax enable
filetype plugin indent on

" ---- editing ---------------------------------------------------------------
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set smartindent
set backspace=indent,eol,start
set clipboard^=unnamed,unnamedplus

" ---- search ----------------------------------------------------------------
set ignorecase
set smartcase
set incsearch
set hlsearch
nnoremap <silent> <Space> :nohlsearch<CR>

" ---- backups (out of the way) ---------------------------------------------
set undofile
set undodir=~/.vim/undo
set directory=~/.vim/swap
set backupdir=~/.vim/backup
silent! call mkdir(expand('~/.vim/undo'),   'p')
silent! call mkdir(expand('~/.vim/swap'),   'p')
silent! call mkdir(expand('~/.vim/backup'), 'p')

" ---- keys (mirror nvim) ----------------------------------------------------
let mapleader = " "

nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <S-j> <C-d>zz
nnoremap <S-k> <C-u>zz

" fzf
nnoremap <C-p>     :Files<CR>
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fg :Rg<CR>
nnoremap <leader>fb :Buffers<CR>

" Files Vim-specific
autocmd BufNewFile,BufRead BUILD,WORKSPACE set filetype=python
