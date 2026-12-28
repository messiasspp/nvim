local icons = require("msz.assets.icons")

return {
  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<S-h>", "<CMD>BufferLineCyclePrev<CR>", desc = "Previous Buffer" },
      { "<S-l>", "<CMD>BufferLineCycleNext<CR>", desc = "Next Buffer" },
      { "<Tab>", "<CMD>BufferLineCycleNext<CR>", desc = "Next Buffer" },
      { "<S-Tab>", "<CMD>BufferLineCyclePrev<CR>", desc = "Previous Buffer" },
      { "<A-h>", "<CMD>BufferLineMovePrev<CR>", desc = "Move Buffer Left" },
      { "<A-l>", "<CMD>BufferLineMoveNext<CR>", desc = "Move Buffer Right" },
      { "<leader>X", "<CMD>BufferLineCloseOthers<CR>", desc = "Close Other Buffers" },
      { "<leader><Tab>", "<CMD>BufferLinePick<CR>", desc = "Pick Buffer" },
      { "<leader>P", "<CMD>BufferLineTogglePin<CR>", desc = "Pin Buffer" },
    },
    opts = function()
      local ok, palettes = pcall(require, "catppuccin.palettes")
      local c = ok and palettes.get_palette("mocha")
        or { surface0 = "#313244", text = "#cdd6f4", subtext0 = "#a6adc8" }
      local active_bg = c.surface0

      return {
        options = {
          close_command = function(n)
            Snacks.bufdelete(n)
          end,
          right_mouse_command = function(n)
            Snacks.bufdelete(n)
          end,
          diagnostics = "nvim_lsp",
          diagnostics_indicator = function(_, _, diag)
            local ret = (diag.error and icons.Diagnostics.Error .. diag.error .. " " or "")
              .. (diag.warning and icons.Diagnostics.Warn .. diag.warning or "")
            return vim.trim(ret)
          end,
          indicator = { style = "none" },
          separator_style = { "", "" },
          always_show_bufferline = false,
          offsets = {
            {
              filetype = "neo-tree",
              text = icons.Folder.Opened .. "Explorer",
              text_align = "center",
              highlight = "Directory",
              separator = false,
            },
            {
              filetype = "msz_sidebar_dash",
              text = icons.Misc.Vim .. "NEOVIM",
              text_align = "center",
              highlight = "Title",
              separator = false,
            },
          },
        },
        highlights = {
          fill = { bg = "none" },
          background = { bg = "none" },
          close_button = { bg = "none" },
          modified = { bg = "none" },
          duplicate = { bg = "none" },
          separator = { bg = "none" },
          separator_visible = { bg = "none" },
          buffer_visible = { bg = "none" },
          close_button_visible = { bg = "none" },
          modified_visible = { bg = "none" },
          duplicate_visible = { bg = "none" },
          indicator_visible = { bg = "none" },
          hint = { bg = "none" },
          hint_visible = { bg = "none" },
          hint_diagnostic = { bg = "none" },
          hint_diagnostic_visible = { bg = "none" },
          info = { bg = "none" },
          info_visible = { bg = "none" },
          info_diagnostic = { bg = "none" },
          info_diagnostic_visible = { bg = "none" },
          warning = { bg = "none" },
          warning_visible = { bg = "none" },
          warning_diagnostic = { bg = "none" },
          warning_diagnostic_visible = { bg = "none" },
          error = { bg = "none" },
          error_visible = { bg = "none" },
          error_diagnostic = { bg = "none" },
          error_diagnostic_visible = { bg = "none" },
          diagnostic = { bg = "none" },
          diagnostic_visible = { bg = "none" },
          pick = { bg = "none" },
          pick_visible = { bg = "none" },

          buffer_selected = { fg = c.text, bg = active_bg, bold = true, italic = false },
          close_button_selected = { fg = c.text, bg = active_bg },
          modified_selected = { bg = active_bg },
          duplicate_selected = { bg = active_bg },
          indicator_selected = { bg = active_bg },
          separator_selected = { fg = active_bg, bg = active_bg },
          diagnostic_selected = { bg = active_bg },
          hint_selected = { bg = active_bg },
          hint_diagnostic_selected = { bg = active_bg },
          info_selected = { bg = active_bg },
          info_diagnostic_selected = { bg = active_bg },
          warning_selected = { bg = active_bg },
          warning_diagnostic_selected = { bg = active_bg },
          error_selected = { bg = active_bg },
          error_diagnostic_selected = { bg = active_bg },
          pick_selected = { bg = active_bg, bold = true },
        },
      }
    end,
  },
}
