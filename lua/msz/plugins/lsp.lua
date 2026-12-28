local icons = require('msz.assets.icons')

return {
  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      'mason-org/mason.nvim',
      'mason-org/mason-lspconfig.nvim',
      'saghen/blink.cmp',
    },
    config = function()
      require('msz.configs.lsp')
    end
  },
  {
    'mason-org/mason.nvim',
    cmd = { 'Mason', 'MasonInstall', 'MasonUpdate', 'MasonUninstall', 'MasonUninstallAll', 'MasonLog' },
    opts = {
      registries = {
        'github:mason-org/mason-registry',
        'github:Crashdummyy/mason-registry',
      },
      ui = {
        border = 'rounded',
        icons = {
          package_installed = icons.Lsp.server_installed,
          package_pending = icons.Lsp.server_pending,
          package_uninstalled = icons.Lsp.server_uninstalled
        },
      },
    },
  },
  {
    'smjonas/inc-rename.nvim',
    cmd = 'IncRename',
    opts = {},
  },
  { 'mason-org/mason-lspconfig.nvim' },
  {
    'folke/trouble.nvim',
    opts = {},
    cmd = 'Trouble',
  },
}
