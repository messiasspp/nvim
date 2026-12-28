return {
  {
    'ThePrimeagen/harpoon',
    branch = 'harpoon2',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      require('harpoon'):setup()
    end,
    keys = {
      { '<leader>aa', function() require('harpoon'):list():add() end, desc = 'Harpoon Add File' },
      {
        '<leader>ae',
        function()
          local h = require('harpoon')
          h.ui:toggle_quick_menu(h:list())
        end,
        desc = 'Harpoon Menu',
      },
      { '<leader>a1', function() require('harpoon'):list():select(1) end, desc = 'Harpoon File 1' },
      { '<leader>a2', function() require('harpoon'):list():select(2) end, desc = 'Harpoon File 2' },
      { '<leader>a3', function() require('harpoon'):list():select(3) end, desc = 'Harpoon File 3' },
      { '<leader>a4', function() require('harpoon'):list():select(4) end, desc = 'Harpoon File 4' },
      { '<leader>ap', function() require('harpoon'):list():prev() end, desc = 'Harpoon Prev' },
      { '<leader>an', function() require('harpoon'):list():next() end, desc = 'Harpoon Next' },
    },
  },
}
