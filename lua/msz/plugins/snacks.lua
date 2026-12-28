local icons = require('msz.assets.icons')
local names = require('msz.assets.names')

return {
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      indent = { enabled = true },
      quickfile = { enabled = true },
      words = { enabled = true },
      dashboard = {
        enabled = true,
        preset = {
          header = table.concat({
            '███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗',
            '████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║',
            '██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║',
            '██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║',
            '██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║',
            '╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝',
            '',
            icons.Misc.Vim .. names.Me.Tag,
          }, '\n'),
          keys = {
            { icon = icons.Common.Search, key = 'f', desc = 'Find File', action = ':Telescope find_files' },
            { icon = icons.Common.NewFile, key = 'n', desc = 'New File', action = ':ene | startinsert' },
            { icon = icons.Common.Code, key = 'g', desc = 'Find Text', action = ':Telescope live_grep' },
            { icon = icons.Folder.Opened, key = 'e', desc = 'File Tree', action = ':Neotree reveal' },
            {
              icon = icons.Common.Dashboard,
              key = 'w',
              desc = 'Workspace (Dash + Files + AI)',
              action = function()
                vim.cmd('enew')
                local editor_win = vim.api.nvim_get_current_win()
                vim.schedule(function()
                  require('edgy').open('left')
                  if vim.fn.executable('agy') == 1 then
                    require('sidekick.cli').toggle({ name = 'agy', focus = false })
                  else
                    require('sidekick.cli').select({ filter = { installed = true } })
                  end
                  if vim.api.nvim_win_is_valid(editor_win) then
                    pcall(vim.api.nvim_set_current_win, editor_win)
                  end
                end)
              end,
            },
            {
              icon = icons.Common.History,
              key = 's',
              desc = 'Restore Session',
              action = function()
                require('persistence').load()
              end,
            },
            {
              icon = icons.Common.List,
              key = 'S',
              desc = 'Select Session',
              action = function()
                require('persistence').select()
              end,
            },
            {
              icon = icons.Common.Gear,
              key = 'c',
              desc = 'Config',
              action = function()
                require('telescope.builtin').find_files({ cwd = vim.fn.stdpath('config') })
              end,
            },
            { icon = icons.KindIcons.Event, key = 'u', desc = 'Lazy Sync', action = ':Lazy sync' },
            { icon = icons.Action.CloseAlt, key = 'q', desc = 'Quit', action = ':qa' },
          },
        },
        sections = {
          { section = 'header' },
          { section = 'keys', gap = 1, padding = 1 },
          { section = 'startup' },
          {
            pane = 2,
            icon = icons.Common.History,
            title = 'Recent Files',
            section = 'recent_files',
            cwd = true,
            limit = 6,
            indent = 2,
            padding = 1,
          },
          {
            pane = 2,
            icon = icons.Common.Project,
            title = 'Projects',
            section = 'projects',
            limit = 4,
            indent = 2,
            padding = 1,
          },
          {
            pane = 2,
            icon = icons.Git.BranchAlt .. ' ',
            title = 'Git Status',
            section = 'terminal',
            enabled = function()
              return Snacks.git.get_root() ~= nil
            end,
            cmd = 'git status --short --branch --renames',
            height = 5,
            padding = 1,
            ttl = 5 * 60,
            indent = 2,
          },
          {
            pane = 2,
            icon = icons.Common.List,
            title = 'Recent Commits',
            section = 'terminal',
            enabled = function()
              return Snacks.git.get_root() ~= nil
            end,
            cmd = 'git log -n 5 --oneline --decorate',
            height = 6,
            padding = 1,
            ttl = 5 * 60,
            indent = 2,
          },
        },
      },
    },
  },
}
