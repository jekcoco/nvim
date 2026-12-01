return {
  'mason-org/mason.nvim',
  lazy = false,
  build = ':MasonUpdate',

  dependencies = {
    'whoissethdaniel/mason-tool-installer.nvim',
  },

  config = function()
    require('mason').setup()

    require('mason-tool-installer').setup {
      ensure_installed = {
        'bash-language-server',
        'clangd',
        'clang-format',
        'cmake-language-server',
        'eslint-lsp',
        'gopls',
        'json-lsp',
        'lua-language-server',
        'mesonlsp',
        'ols',
        'pyright',
        'rust-analyzer',
        'shellcheck',
        'shfmt',
        'stylua',
        'prettierd',
        'tailwindcss-language-server',
        'tree-sitter-cli',
        'vtsls',
        'zls',
      },
      run_on_start = true,
      auto_update = true,
    }
  end,
}
