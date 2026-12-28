return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      spec = {
        { "<leader>a", group = "harpoon" },
        { "<leader>b", group = "comment" },
        { "<leader>c", group = "codesnap" },
        { "<leader>d", group = "debug" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "diffview" },
        { "<leader>j", group = "neotree" },
        { "<leader>m", group = "markdown" },
        { "<leader>q", group = "session" },
        { "<leader>t", group = "terminal" },
        { "<leader>n", group = "git (signs)" },
        { "<leader>k", group = "folding" },
        { "<leader>l", group = "lsp/tools" },
        { "<leader>h", group = "history" },
        { "<leader>i", group = "ai (sidekick)" },
      },
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    },
  },
}
