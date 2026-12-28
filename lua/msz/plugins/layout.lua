local icons = require("msz.assets.icons")

local mainSeparator = {
  left = icons.Circle.LeftHalf,
  right = icons.Circle.RightHalf,
}

local leftSeparator = {
  left = icons.Circle.LeftHalf,
}

local rightSeparator = {
  right = icons.Circle.RightHalf,
}

local function macro_recording()
  local parts = {}
  local recorded = vim.fn.reg_recorded()
  local recording = vim.fn.reg_recording()

  if recorded ~= "" then
    table.insert(parts, icons.Action.Select .. " @" .. recorded)
  end

  if recording ~= "" then
    table.insert(parts, icons.Circle.Big .. " @" .. recording)
  end

  return table.concat(parts, " ")
end

local function active_lsp()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then
    return ""
  end
  local names = {}
  for _, client in ipairs(clients) do
    table.insert(names, client.name)
  end
  return icons.Common.Gears .. table.concat(names, ", ")
end

return {
  {
    "nvim-tree/nvim-web-devicons",
    opts = function()
      local by_filename = {}
      local by_extension = {}
      for name, spec in pairs(icons.WebDevIcons) do
        if name == "angular.json" then
          by_filename[name] = spec
        else
          by_extension[name] = spec
        end
      end
      return {
        override_by_filename = by_filename,
        override_by_extension = by_extension,
      }
    end,
  },
  {
    "rcarriga/nvim-notify",
    opts = {
      render = "wrapped-compact",
      stages = "fade_in_slide_out",
      background_colour = "#000000",
      fps = 60,
      timeout = 2000,
      top_down = false,
    },
    config = function(_, opts)
      local notify = require("notify")
      notify.setup(opts)
      vim.notify = notify
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    event = "BufEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
        icons_enabled = true,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        always_divide_middle = true,
        globalstatus = true,
        disabled_filetypes = {
          statusline = { "snacks_dashboard" },
          winbar = { "snacks_dashboard" },
        },
        refresh = {
          statusline = 100,
          tabline = 100,
          winbar = 100,
        },
      },
      sections = {
        lualine_a = {
          {
            "mode",
            separator = mainSeparator,
          },
        },
        lualine_b = {
          {
            "branch",
            icon = icons.Git.BranchAlt,
          },
          { "diff" },
          {
            "diagnostics",
            symbols = {
              error = icons.Diagnostics.Error,
              warn = icons.Diagnostics.Warn,
              info = icons.Diagnostics.Info,
              hint = icons.Diagnostics.Hint,
            },
            separator = rightSeparator,
          },
        },
        lualine_c = {
          { "filename", path = 1 },
          { macro_recording },
        },
        lualine_x = {
          { active_lsp },
          { "selectioncount" },
          { "searchcount" },
        },
        lualine_y = {
          {
            "filetype",
            separator = leftSeparator,
          },
          "encoding",
          "fileformat",
        },
        lualine_z = {
          { "progress" },
          {
            "location",
            separator = mainSeparator,
          },
        },
      },
      extensions = {
        "lazy",
        "mason",
        "neo-tree",
        "nvim-dap-ui",
        "oil",
        "quickfix",
        "toggleterm",
        "trouble",
      },
    },
  },
}
