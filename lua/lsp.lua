vim.lsp.config('*', {
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
})

vim.lsp.enable {
  'lua_ls',
  'vtsls',
  'tailwindcss',
  'zls',
  'ols',
  'eslint_lsp',
  'pyright',
  'jsonls',
  'bashls',
  'rust',
  'golang',
  'cpp',
  'cmake',
  'meson',
}

vim.diagnostic.config {
  virtual_text = true,
  underline = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  },
  update_in_insert = false,
  severity_sort = true,
}
