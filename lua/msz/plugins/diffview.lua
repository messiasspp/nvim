return {
  {
    'sindrets/diffview.nvim',
    cmd = {
      'DiffviewOpen',
      'DiffviewClose',
      'DiffviewToggleFiles',
      'DiffviewFocusFiles',
      'DiffviewFileHistory',
    },
    opts = {},
    keys = {
      { '<leader>gd', '<CMD>DiffviewOpen<CR>', desc = 'Diffview Open' },
      { '<leader>gq', '<CMD>DiffviewClose<CR>', desc = 'Diffview Close' },
      { '<leader>gh', '<CMD>DiffviewFileHistory %<CR>', desc = 'Diffview File History' },
      { '<leader>gH', '<CMD>DiffviewFileHistory<CR>', desc = 'Diffview Repo History' },
    },
  },
}
