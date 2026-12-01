return {
  'nvim-tree/nvim-tree.lua',
  version = '*',
  lazy = false,
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  opts = {
    on_attach = function(bufnr)
      local api = require 'nvim-tree.api'
      api.map.on_attach.default(bufnr)
      vim.keymap.del('n', 'H', { buffer = bufnr })
      vim.keymap.del('n', 'L', { buffer = bufnr })
      vim.keymap.set('n', 'gH', api.filter.dotfiles.toggle, {
        buffer = bufnr,
        desc = 'NvimTree: Toggle Filter: Dotfiles',
      })
      vim.keymap.set('n', 'gL', api.node.open.toggle_group_empty, {
        buffer = bufnr,
        desc = 'NvimTree: Toggle Group Empty',
      })
    end,
    hijack_netrw = false,
    hijack_directories = { enable = false },
    sort = {
      sorter = 'case_sensitive',
    },
    view = {
      width = 36,
      side = 'left',
    },
    renderer = {
      group_empty = true,
      highlight_git = true,
      highlight_opened_files = 'name',
    },
    filters = {
      dotfiles = false,
      custom = { '^%.git$' },
    },
    sync_root_with_cwd = true,
    respect_buf_cwd = true,
    update_focused_file = {
      enable = true,
      update_root = true,
    },
  },
  keys = {
    {
      '<leader>e',
      '<cmd>NvimTreeToggle<cr>',
      desc = 'Explorer: Toggle sidebar tree',
    },
  },
}
