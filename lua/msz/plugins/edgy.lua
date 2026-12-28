return {
  {
    "folke/edgy.nvim",
    event = "VeryLazy",
    keys = {
      {
        "<leader>jj",
        function()
          require("edgy").toggle("left")
        end,
        desc = "Toggle Sidebar (Dash + Files)",
      },
    },
    opts = {
      animate = { enabled = false },
      exit_when_last = true,
      options = {
        left = { size = 34 },
        right = { size = 65 },
      },
      left = {
        {
          title = "",
          ft = "msz_sidebar_dash",
          pinned = true,
          open = function()
            require("msz.components.sidebar_dash").open()
          end,
          size = { height = 15 },
          wo = { winbar = false },
        },
        {
          title = "Explorer",
          ft = "neo-tree",
          filter = function(buf)
            return vim.b[buf].neo_tree_source == "filesystem"
          end,
          pinned = true,
          open = "Neotree position=left filesystem",
        },
        {
          title = "Buffers",
          ft = "neo-tree",
          filter = function(buf)
            return vim.b[buf].neo_tree_source == "buffers"
          end,
          open = "Neotree position=left buffers",
        },
        {
          title = "Git Status",
          ft = "neo-tree",
          filter = function(buf)
            return vim.b[buf].neo_tree_source == "git_status"
          end,
          open = "Neotree position=left git_status",
        },
        {
          title = "Symbols",
          ft = "neo-tree",
          filter = function(buf)
            return vim.b[buf].neo_tree_source == "document_symbols"
          end,
          open = "Neotree position=left document_symbols",
        },
      },
      bottom = {
        { ft = "qf", title = "QuickFix", size = { height = 12 } },
        {
          ft = "help",
          size = { height = 20 },
          filter = function(buf)
            return vim.bo[buf].buftype == "help"
          end,
        },
      },
      right = {
        {
          title = "",
          ft = "msz_ai_sessions",
          pinned = true,
          open = function()
            require("msz.components.ai_sessions").open()
          end,
          size = { height = 9 },
          wo = { winbar = false },
        },
        {
          title = "AI Chat",
          ft = "sidekick_terminal",
        },
      },
    },
    config = function(_, opts)
      require("edgy").setup(opts)

      local opened = false
      vim.api.nvim_create_autocmd("BufReadPost", {
        group = vim.api.nvim_create_augroup("msz_edgy_auto_open", { clear = true }),
        callback = function(args)
          if opened then
            return
          end
          if vim.bo[args.buf].buftype ~= "" then
            return
          end
          if vim.bo[args.buf].filetype == "snacks_dashboard" then
            return
          end
          if vim.api.nvim_buf_get_name(args.buf) == "" then
            return
          end

          opened = true
          local editor_win = vim.api.nvim_get_current_win()
          vim.schedule(function()
            require("edgy").open("left")
            if vim.api.nvim_win_is_valid(editor_win) then
              pcall(vim.api.nvim_set_current_win, editor_win)
            end
          end)
        end,
      })
    end,
  },
}
