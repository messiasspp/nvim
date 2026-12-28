local icons = require('msz.assets.icons')

return {
  'nvim-neo-tree/neo-tree.nvim',
  branch = 'v3.x',
  cmd = 'Neotree',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-tree/nvim-web-devicons',
    'MunifTanjim/nui.nvim',
  },
  keys = {
    { "<leader>ju", "<CMD>Neotree filesystem position=left<CR>", desc = "Neotree Filesystem" },
    { "<leader>ji", "<CMD>Neotree buffers position=left<CR>", desc = "Neotree Buffers" },
    { "<leader>jo", "<CMD>Neotree git_status position=left<CR>", desc = "Neotree Git Status" },
    { "<leader>jp", "<CMD>Neotree document_symbols position=left<CR>", desc = "Neotree Symbols" },
  },
  opts = {
    close_if_last_window = true,
    open_files_do_not_replace_types = { 'terminal', 'Trouble', 'trouble', 'qf', 'Outline', 'edgy', 'msz_sidebar_dash', 'msz_ai_sessions', 'sidekick_terminal' },
    popup_border_style = 'rounded',
    enable_git_status = true,
    enable_diagnostics = true,
    window = {
      position = 'left',
      width = 34,
      mappings = {
        ['<space>'] = 'none',
        ['l'] = 'open',
        ['h'] = 'close_node',
        ['P'] = { 'toggle_preview', config = { use_float = true, use_image_nvim = false } },
      },
    },
    mapping_options = {
      noremap = true,
      nowait = true,
    },
    filesystem = {
      follow_current_file = {
        enabled = true,
      },
      use_libuv_file_watcher = true,
      group_empty_dirs = true,
      hijack_netrw_behavior = 'open_default',
      filtered_items = {
        hide_dotfiles = false,
        hide_gitignored = false,
        never_show = { '.git', '.DS_Store' },
      },
    },
    default_component_configs = {
      icon = {
        folder_closed = icons.Folder.Default,
        folder_open = icons.Folder.Opened,
        folder_empty = icons.Folder.Empty,
        folder_empty_open = icons.Folder.EmptyOpened,
      },
      modified = {
        symbol = icons.Git.Modified,
        highlight = 'NeoTreeModified',
      },
      indent = {
        indent_size = 2,
        with_markers = true,
        indent_marker = "│",
        last_indent_marker = "└",
        highlight = "NeoTreeIndentMarker",
        with_expanders = true,
        expander_collapsed = icons.Folder.ArrowClosed,
        expander_expanded = icons.Folder.ArrowOpened,
        expander_highlight = "NeoTreeExpander",
      },
      file_size = {
        enabled = true,
        required_width = 60,
      },
      last_modified = {
        enabled = true,
        required_width = 80,
      },
      created = {
        enabled = true,
        required_width = 100,
      },
      type = {
        enabled = true,
        required_width = 120,
      },
      symlink_target = {
        enabled = true,
        required_width = 140
      },
      git_status = {
        align = 'right',
        symbols = {
          -- Change type
          added     = icons.Git.Add,
          modified  = icons.Git.Modified,
          deleted   = icons.Git.Deleted,
          renamed   = icons.Git.Renamed,
          -- Status type
          untracked = "",
          ignored   = "",
          unstaged  = icons.Git.Unstaged,
          staged    = icons.Git.Staged,
          conflict  = icons.Git.Unmerged,
        },
      },
    },
    sources = {
      'filesystem',
      'buffers',
      'git_status',
      'document_symbols',
    },
    source_selector = {
      winbar = true,
      statusline = false,
      content_layout = 'center',
      tabs_layout = 'equal',
      sources = {
        { source = 'filesystem', display_name = icons.Folder.Default .. 'Files' },
        { source = 'buffers', display_name = icons.KindIcons.File .. 'Buffers' },
        { source = 'git_status', display_name = icons.Git.BranchAlt .. ' Git' },
        { source = 'document_symbols', display_name = icons.KindIcons.Struct .. 'Symbols' },
      },
    },
  },
}
