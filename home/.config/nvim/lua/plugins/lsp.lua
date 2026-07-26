return {
  {
    'saghen/blink.cmp',
    version = '1.*',
    opts = {
      keymap = { preset = 'default' },
      appearance = {
        nerd_font_variant = 'mono',
      },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
      },
    },
    opts_extend = { 'sources.default' },
  },
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      {
        'mason-org/mason-lspconfig.nvim',
        opts = {
          ensure_installed = {
            'lua_ls',
            'pyright',
            'ts_ls',
            'gopls',
            'rust_analyzer',
            'marksman',
          },
          automatic_enable = false,
        },
      },
    },
    config = function()
      local capabilities = require('blink.cmp').get_lsp_capabilities()
      local lspconfig = require('lspconfig')

      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = { globals = { 'vim' } },
            },
          },
        },
        pyright = {},
        ts_ls = {},
        gopls = {},
        rust_analyzer = {},
        marksman = {},
      }

      for server, config in pairs(servers) do
        config.capabilities = capabilities
        lspconfig[server].setup(config)
      end

      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(event)
          local opts = { buffer = event.buf }
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, vim.tbl_extend('force', opts, { desc = 'LSP Hover' }))
          vim.keymap.set('n', 'gr', function() Snacks.picker.lsp_references() end,
            vim.tbl_extend('force', opts, { desc = 'LSP References' }))
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename,
            vim.tbl_extend('force', opts, { desc = 'LSP Rename' }))
          vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action,
            vim.tbl_extend('force', opts, { desc = 'LSP Code Action' }))
          vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float,
            vim.tbl_extend('force', opts, { desc = 'Line Diagnostics' }))
          vim.keymap.set('n', '[d', vim.diagnostic.goto_prev,
            vim.tbl_extend('force', opts, { desc = 'Previous Diagnostic' }))
          vim.keymap.set('n', ']d', vim.diagnostic.goto_next,
            vim.tbl_extend('force', opts, { desc = 'Next Diagnostic' }))
        end,
      })
    end,
  },
}
