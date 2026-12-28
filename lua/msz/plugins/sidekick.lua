return {
  {
    "folke/sidekick.nvim",
    event = "VeryLazy",
    cmd = "Sidekick",
    opts = {
      nes = { enabled = false },
      cli = {
        win = {
          layout = "right",
          split = { width = 65 },
        },
        tools = {
          agy = { cmd = { "agy" } },
        },
      },
    },
    keys = {
      {
        "<leader>ii",
        function()
          require("sidekick.cli").toggle()
        end,
        desc = "AI Toggle CLI",
      },
      {
        "<leader>il",
        function()
          require("edgy").toggle("right")
        end,
        desc = "AI Toggle Right Panel",
      },
      {
        "<leader>is",
        function()
          require("sidekick.cli").select({ filter = { installed = true } })
        end,
        desc = "AI Select CLI",
      },
      {
        "<leader>ia",
        function()
          require("sidekick.cli").toggle({ name = "agy", focus = true })
        end,
        desc = "AI Toggle Agy",
      },
      {
        "<leader>it",
        function()
          require("sidekick.cli").send({ msg = "{this}" })
        end,
        mode = { "x", "n" },
        desc = "AI Send This",
      },
      {
        "<leader>if",
        function()
          require("sidekick.cli").send({ msg = "{file}" })
        end,
        desc = "AI Send File",
      },
      {
        "<leader>iv",
        function()
          require("sidekick.cli").send({ msg = "{selection}" })
        end,
        mode = "x",
        desc = "AI Send Selection",
      },
      {
        "<leader>ip",
        function()
          require("sidekick.cli").prompt()
        end,
        mode = { "n", "x" },
        desc = "AI Prompt",
      },
    },
  },
}
