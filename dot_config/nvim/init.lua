-- Neovim config, ported from my old .vimrc; plugins are managed by the built-in
-- vim.pack (see the Plugins section).
-- Neovim already defaults to: nocompatible, hidden, utf-8, backspace=indent,eol,start,
-- laststatus=2, filetype plugin indent on, syntax on.

-- Use ripgrep for :grep
vim.opt.grepprg = 'rg --vimgrep --smart-case --follow'

-- Line numbers and spell check
vim.opt.number = true
vim.opt.spell = true

-- Indent with 2 spaces
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2

-- Flag trailing whitespace (coloured in the Theme section)
vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  command = [[match BadWhitespace /\s\+$/]],
})

-- Leader is space
vim.g.mapleader = ' '

-- Split navigation with leader
for _, key in ipairs({ 'h', 'j', 'k', 'l' }) do
  vim.keymap.set('n', '<leader>' .. key, '<C-W>' .. key, { desc = 'Go to split ' .. key })
  vim.keymap.set('n', '<leader>' .. key:upper(), '<C-W>' .. key:upper(), { desc = 'Move split ' .. key:upper() })
end

-- Open new splits to the right and below
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Status line: file, type, line position
vim.opt.ruler = false
vim.opt.statusline = '%f %y editing line %-4l/ %-4L'

-- Plugins ---------------------------------------------------------------------
-- Update with :packupdate, review, then :write to accept or :quit to discard.
-- To remove one: delete it here, :restart, then :packdel <name>.
-- Exact versions are recorded in nvim-pack-lock.json, next to this file.

-- Keep treesitter parsers in step with the plugin (must be set before pack.add)
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update'
      and vim.fn.executable('tree-sitter') == 1 then
      if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

local gh = function(repo) return 'https://github.com/' .. repo end
vim.pack.add({
  gh('folke/tokyonight.nvim'),
  gh('nvim-mini/mini.nvim'),
  gh('folke/which-key.nvim'),
  gh('ibhagwan/fzf-lua'),
  -- Language support
  gh('neovim/nvim-lspconfig'),
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
  -- Completion: stay on stable v1, v2 is still changing
  { src = gh('saghen/blink.cmp'), version = vim.version.range('1') },
  gh('rafamadriz/friendly-snippets'),
  -- File tree and git (plenary and nui are libraries they need)
  gh('nvim-lua/plenary.nvim'),
  gh('MunifTanjim/nui.nvim'),
  { src = gh('nvim-neo-tree/neo-tree.nvim'), version = vim.version.range('3') },
  gh('NeogitOrg/neogit'),
})

-- Theme: Tokyo Night, shifted to the navy and orange used by foot, sway and tmux
require('tokyonight').setup({
  style = 'night',
  on_colors = function(c)
    c.bg = '#1e2030'
    -- File tree, popups and floats: a shade darker, still navy
    c.bg_dark, c.bg_float, c.bg_sidebar, c.bg_popup = '#191b29', '#191b29', '#191b29', '#191b29'
    c.comment = '#636da6'
  end,
  on_highlights = function(hl, c)
    local accent, red = '#e8955a', '#e05561'
    hl.CursorLineNr = { fg = accent, bold = true }
    hl.WinSeparator = { fg = '#3b4261' }
    hl.StatusLine = { fg = c.fg, bg = '#2f334d' }
    hl.StatusLineNC = { fg = '#a9b1d6', bg = c.bg }
    hl.SpellBad = { fg = red, underline = true, bold = true }
    hl.BadWhitespace = { bg = red }
  end,
})
vim.cmd.colorscheme('tokyonight')

-- mini.nvim: the whole suite is installed, these are the modules in use. Left
-- off because something else does the job: pick (fzf-lua), files (neo-tree),
-- completion and snippets (blink), clue (which-key), git (neogit).
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()      -- gives neo-tree and fzf-lua their icons
require('mini.ai').setup({              -- more text objects: cif, daa, ciq
  -- Leave an/in to Neovim's own syntax node selection
  mappings = { around_next = '', inside_next = '', around_last = '', inside_last = '' },
})
require('mini.surround').setup()        -- sa add, sd delete, sr replace
require('mini.pairs').setup()           -- auto-close brackets and quotes
require('mini.move').setup()            -- Alt+hjkl moves lines or selections
require('mini.splitjoin').setup()       -- gS splits or joins arguments
require('mini.align').setup()           -- ga aligns, gA with preview
require('mini.bracketed').setup()       -- [b ]b buffers, [q ]q quickfix, ...
require('mini.diff').setup({            -- git changes in the sign column, ]h next
  view = { style = 'sign' },
})

require('which-key').setup({ delay = 400 })
require('which-key').add({
  { '<leader>s', group = 'search' },
  { '<leader>g', group = 'git' },
})

-- Search
local fzf = require('fzf-lua')
fzf.setup()
fzf.register_ui_select()
vim.keymap.set('n', '<leader><leader>', fzf.files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>/', fzf.live_grep, { desc = 'Grep project' })
vim.keymap.set('n', '<leader>sb', fzf.buffers, { desc = 'Buffers' })
vim.keymap.set('n', '<leader>sr', fzf.oldfiles, { desc = 'Recent files' })
vim.keymap.set('n', '<leader>sw', fzf.grep_cword, { desc = 'Word under cursor' })
vim.keymap.set('n', '<leader>ss', fzf.lsp_document_symbols, { desc = 'Symbols in file' })
vim.keymap.set('n', '<leader>sd', fzf.diagnostics_workspace, { desc = 'Diagnostics' })
vim.keymap.set('n', '<leader>sh', fzf.helptags, { desc = 'Help' })
vim.keymap.set('n', '<leader>sk', fzf.keymaps, { desc = 'Keymaps' })
vim.keymap.set('n', '<leader>s.', fzf.resume, { desc = 'Resume last search' })

-- File tree
require('neo-tree').setup({
  close_if_last_window = true,
  filesystem = {
    follow_current_file = { enabled = true },
    use_libuv_file_watcher = true,
  },
})
vim.keymap.set('n', '<leader>e', '<cmd>Neotree toggle reveal<cr>', { desc = 'File tree' })

-- Git
require('neogit').setup()
vim.keymap.set('n', '<leader>gg', '<cmd>Neogit cwd=%:p:h<cr>', { desc = 'Git status' })
vim.keymap.set('n', '<leader>gl', fzf.git_bcommits, { desc = 'Log for this file' })
vim.keymap.set('n', '<leader>gb', fzf.git_blame, { desc = 'Blame this file' })
vim.keymap.set('n', '<leader>gd', function() MiniDiff.toggle_overlay(0) end, { desc = 'Show changes inline' })

-- Completion: Ctrl-y accepts, Ctrl-n/Ctrl-p move, Ctrl-Space opens, Ctrl-e closes
require('blink.cmp').setup({
  signature = { enabled = true },
  completion = { documentation = { auto_show = true } },
})

-- Treesitter: better highlighting. Compiling parsers needs tree-sitter-cli.
if vim.fn.executable('tree-sitter') == 1 then
  require('nvim-treesitter').install({
    'bash', 'css', 'diff', 'dockerfile', 'gitcommit', 'html', 'javascript',
    'json', 'python', 'rust', 'sql', 'toml', 'yaml',
  })
end
vim.api.nvim_create_autocmd('FileType', {
  -- Does nothing for filetypes that have no parser
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
})

-- Language servers. nvim-lspconfig supplies the commands and project detection;
-- only differences from its defaults go here. Neovim's default maps: K hover,
-- grn rename, gra code action, grr references, Ctrl-] definition.
vim.lsp.config('pyright', {
  -- Use the project's uv venv when there is one
  before_init = function(_, config)
    local python = config.root_dir and config.root_dir .. '/.venv/bin/python'
    if python and vim.uv.fs_stat(python) then
      config.settings.python.pythonPath = python
    end
  end,
})
-- Run clippy on save for extra lints
vim.lsp.config('rust_analyzer', {
  settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } },
})
-- Teach the Lua server about Neovim's API, for editing this config
vim.lsp.config('lua_ls', {
  settings = { Lua = {
    runtime = { version = 'LuaJIT' },
    workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
  } },
})
-- Only start servers that are installed on this machine
for name, cmd in pairs({
  pyright = 'pyright-langserver',
  ruff = 'ruff',
  rust_analyzer = 'rust-analyzer',
  lua_ls = 'lua-language-server',
  bashls = 'bash-language-server',
}) do
  if vim.fn.executable(cmd) == 1 then vim.lsp.enable(name) end
end

-- Format the buffer with the language server (ruff for Python, rustfmt for Rust)
vim.keymap.set('n', '<leader>f', vim.lsp.buf.format, { desc = 'Format buffer' })
