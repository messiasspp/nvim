return {
  {
    'stevearc/oil.nvim',
    cmd = 'Oil',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    keys = {
      { '-', '<CMD>Oil<CR>', desc = 'Open Parent Directory (Oil)' },
    },
    opts = {
      default_file_explorer = false,
      view_options = {
        show_hidden = true,
      },
      float = { border = 'rounded' },
      confirmation = { border = 'rounded' },
      progress = { border = 'rounded' },
    },
  },
}
