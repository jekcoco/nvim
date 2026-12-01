require 'tmux_keybind'
local keymap_helper = require 'keymaps_helper'

vim.keymap.set('i', 'jk', '<Esc>', { desc = 'Exit insert mode' })

vim.keymap.set(
  'n',
  '<leader>pr',
  keymap_helper.run_project,
  { desc = 'Project: Run Project' }
)

local function centered_picker_window()
  local lines = vim.o.lines - vim.o.cmdheight
  local height = math.max(1, math.floor(lines * 0.6))
  local width = math.max(1, math.floor(vim.o.columns * 0.7))
  return {
    anchor = 'NW',
    height = height,
    width = width,
    row = math.max(0, math.floor((lines - height - 2) / 2)),
    col = math.max(0, math.floor((vim.o.columns - width - 2) / 2)),
  }
end

local function project_picker(fzf_picker, mini_picker, opts)
  return function()
    if vim.fn.executable 'fzf' == 1 then
      return require('fzf-lua')[fzf_picker] {
        winopts = { fullscreen = false, height = 0.6, width = 0.7, row = 0.5, col = 0.5 },
      }
    end

    local pick = require 'mini.pick'
    if not _G.MiniPick then
      pick.setup()
    end
    return pick.builtin[mini_picker](opts, {
      window = { config = centered_picker_window },
    })
  end
end

vim.keymap.set('n', '<leader>ff', project_picker('files', 'files'), { desc = 'Find files' })
vim.keymap.set('n', '<leader>fw', project_picker('live_grep', 'grep_live', {
  globs = { vim.fn.executable 'rg' == 1 and '!package-lock.json' or ':!package-lock.json' },
}), { desc = 'Live grep' })

vim.keymap.set('n', '<leader>fG', function()
  vim.cmd 'GitChangedFzf'
end, { desc = 'Find: Changed Update File' })

vim.keymap.set({ 'n', 'i', 'v' }, '<C-c>', function()
  if _G.vim_state.hard_mode then
    return
  end
  return '<Esc>'
end, { expr = true, silent = true })

vim.keymap.set('n', '<leader>nX', function()
  _G.vim_state.hard_mode = not _G.vim_state.hard_mode
end, { desc = 'Toggle Hardmode' })

vim.keymap.set(
  'n',
  '<leader>pR',
  keymap_helper.tmux_pane_right,
  { desc = 'Project: Run in tmux right 35%' }
)

vim.keymap.set(
  'n',
  '<leader>tb',
  ':tabedit %<cr>',
  { desc = 'Tab: Promote current buffer to new tab' }
)
vim.keymap.set('n', '<leader>td', ':tabc<cr>', { desc = 'Tab: close tab' })
vim.keymap.set(
  'n',
  '<leader>tD',
  ':tabo<cr>',
  { desc = 'Tab: close all tab except this' }
)
vim.keymap.set('n', '<leader>tn', ':tabn<cr>', { desc = 'Tab: move next tab' })
vim.keymap.set(
  'n',
  '<leader>tp',
  ':tabp<cr>',
  { desc = 'Tab: move previous tab' }
)

vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = 'LSP: goto def' })
vim.keymap.set('n', 'gI', vim.lsp.buf.implementation, { desc = 'LSP: impl' })
vim.keymap.set(
  'n',
  'gy',
  vim.lsp.buf.type_definition,
  { desc = 'LSP: type def' }
)
vim.keymap.set('n', '<leader>lr', vim.lsp.buf.rename, { desc = 'LSP: rename' })
vim.keymap.set({ 'n', 'x' }, '<leader>la', vim.lsp.buf.code_action, {
  desc = 'LSP: action',
})
vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = 'LSP: hover' })

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set(
  'n',
  '<leader>lq',
  vim.diagnostic.setloclist,
  { desc = 'Open diagnostic location list' }
)

vim.keymap.set('n', '<leader>bd', function()
  require('mini.bufremove').delete()
end, { desc = 'Close Current Buffer' })

vim.keymap.set(
  'n',
  '<leader>bD',
  keymap_helper.close_other_buffer,
  { desc = 'Close all buffers except current' }
)

local last_closed_file
vim.api.nvim_create_autocmd('BufDelete', {
  group = vim.api.nvim_create_augroup('user-last-closed-file', { clear = true }),
  callback = function(args)
    local path = vim.api.nvim_buf_get_name(args.buf)
    if vim.bo[args.buf].buftype == '' and vim.fn.filereadable(path) == 1 then
      last_closed_file = path
    end
  end,
})

vim.keymap.set('n', '<leader>bl', function()
  if last_closed_file then
    vim.cmd.edit { args = { last_closed_file } }
  else
    vim.notify('No closed file to reopen', vim.log.levels.INFO)
  end
end, { desc = 'Reopen last closed file' })

vim.keymap.set('n', '<C-s>', '<cmd>:w<cr>', { desc = 'Save current file' })
vim.keymap.set(
  'n',
  '<leader>ld',
  ':lua vim.diagnostic.open_float()<cr>',
  { desc = 'Open diagnostic float' }
)
vim.keymap.set(
  'n',
  '<C-h>',
  '<C-w><C-h>',
  { desc = 'Move focus to the left window' }
)
vim.keymap.set(
  'n',
  '<C-l>',
  '<C-w><C-l>',
  { desc = 'Move focus to the right window' }
)
vim.keymap.set(
  'n',
  '<C-j>',
  '<C-w><C-j>',
  { desc = 'Move focus to the lower window' }
)
vim.keymap.set(
  'n',
  '<C-k>',
  '<C-w><C-k>',
  { desc = 'Move focus to the upper window' }
)

vim.keymap.set('n', '[b', '<cmd>bn<cr>', { desc = 'Move to next buffer' })
vim.keymap.set('n', ']b', '<cmd>bp<cr>', { desc = 'Move to previous buffer' })

vim.keymap.set('n', '<A-j>', function()
  vim.cmd 'm .+1'
end, { desc = 'Move: move current line down' })

vim.keymap.set('n', '<A-k>', '<cmd>move .-2<CR>==', { desc = 'Move line up' })
vim.keymap.set('x', '<A-j>', ":move '>+1<CR>gv=gv", { desc = 'Move selection down' })
vim.keymap.set('x', '<A-k>', ":move '<-2<CR>gv=gv", { desc = 'Move selection up' })

vim.keymap.set({ 'n', 'x' }, 'D', '<C-d>zz', { desc = 'Scroll half a page down' })
vim.keymap.set({ 'n', 'x' }, 'U', '<C-u>zz', { desc = 'Scroll half a page up' })

if os.getenv 'TMUX' then
  vim.keymap.set('n', '<leader>fp', function()
    local sessionizer = vim.fn.exepath 'tmux-sessionizer'
    if sessionizer == '' then
      vim.notify('tmux-sessionizer was not found on PATH', vim.log.levels.WARN)
      return
    end
    vim.fn.jobstart { 'tmux', 'split-window', '-v', sessionizer }
  end, { desc = 'tmux-sessionizer in split' })

  vim.keymap.set('n', '<leader>nx', function()
    os.execute 'tmux kill-window'
  end, { desc = 'Kill tmux window' })
end

-- You can also specify a list of valid jump keywords
vim.keymap.set(
  'n',
  '<c-q>',
  keymap_helper.toggle_quickfix,
  { desc = 'Toggle Quickfix Window' }
)

-- Resize buffer width with Ctrl + Arrow keys
vim.keymap.set(
  'n',
  '<C-Left>',
  ':vertical resize -2<CR>',
  { noremap = true, silent = true, desc = 'Resize width -2' }
)
vim.keymap.set(
  'n',
  '<C-Right>',
  ':vertical resize +2<CR>',
  { noremap = true, silent = true, desc = 'Resize width +2' }
)
vim.keymap.set(
  'n',
  '<C-Up>',
  ':resize +2<CR>',
  { noremap = true, silent = true, desc = 'Resize height +2' }
)
vim.keymap.set(
  'n',
  '<C-Down>',
  ':resize -2<CR>',
  { noremap = true, silent = true, desc = 'Resize height -2' }
)

vim.keymap.set(
  'n',
  '<leader>gd',
  ':CodeDiff file HEAD<cr>',
  { noremap = true, silent = true, desc = 'Codediff current file' }
)

vim.keymap.set(
  'n',
  '<leader>gD',
  ':CodeDiff<cr>',
  { noremap = true, silent = true, desc = 'Codediff current all' }
)

--auto command
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup(
    'kickstart-highlight-yank',
    { clear = true }
  ),
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.keymap.set(
  'n',
  '<leader>pa',
  keymap_helper.remove_ansi_codes,
  { desc = 'Print: Remove ANSI codes' }
)

vim.keymap.set(
  'n',
  '<leader>pc',
  keymap_helper.clean_print_log,
  { desc = 'Print: Clean CR and ANSI codes' }
)
