return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      local treesitter = require 'nvim-treesitter'
      treesitter.setup {}

      local languages = {
        'bash',
        'c',
        'cpp',
        'diff',
        'go',
        'html',
        'odin',
        'python',
        'rust',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'javascript',
        'typescript',
        'tsx',
        'zig',
        'nix',
      }
      local group = vim.api.nvim_create_augroup('user-treesitter', { clear = true })

      local function enable(bufnr)
        local ft = vim.bo[bufnr].filetype
        local lang = vim.treesitter.language.get_lang(ft)
        if not lang or not vim.treesitter.language.add(lang) then
          return
        end
        vim.treesitter.start(bufnr, lang)
        if ft == 'ruby' then
          vim.bo[bufnr].syntax = 'ruby'
        elseif #vim.treesitter.query.get_files(lang, 'indents') > 0 then
          vim.bo[bufnr].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        callback = function(args)
          enable(args.buf)
        end,
      })

      local function install_parsers()
        if vim.fn.executable 'tree-sitter' == 0 then
          return
        end
        treesitter.install(languages):await(function(err)
          if not err then
            vim.schedule(function()
              for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype ~= '' then
                  enable(buf)
                end
              end
            end)
          end
        end)
        return true
      end

      vim.schedule(function()
        if not install_parsers() then
          vim.api.nvim_create_autocmd('User', {
            group = group,
            pattern = 'MasonToolsUpdateCompleted',
            callback = install_parsers,
          })
        end
      end)
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    config = function()
      require('nvim-treesitter-textobjects').setup {
        select = {
          lookahead = true,
          selection_modes = {
            ['@function.outer'] = 'V',
            ['@class.outer'] = '<C-v>',
          },
          include_surrounding_whitespace = true,
        },
      }

      local selections = {
        af = { '@function.outer', 'Select outer function' },
        ['if'] = { '@function.inner', 'Select inner function' },
        ac = { '@class.outer', 'Select outer class' },
        ic = { '@class.inner', 'Select inner class' },
        as = { '@local.scope', 'Select language scope', 'locals' },
      }
      local select = require('nvim-treesitter-textobjects.select').select_textobject
      for key, selection in pairs(selections) do
        vim.keymap.set({ 'x', 'o' }, key, function()
          select(selection[1], selection[3] or 'textobjects')
        end, { desc = selection[2] })
      end
    end,
  },
}
