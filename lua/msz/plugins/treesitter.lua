return {
  {
    "norcalli/nvim-colorizer.lua",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("colorizer").setup()
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      local ensure_installed = {
        "html",
        "css",
        "javascript",
        "c_sharp",
        "json",
        "lua",
        "dart",
        "java",
        "typescript",
        "markdown",
        "vim",
        "c",
        "bash",
        "regex",
      }

      local ok, installed = pcall(ts.get_installed)
      if ok and type(installed) == "table" then
        local installed_set = {}
        for _, lang in ipairs(installed) do
          installed_set[lang] = true
        end
        local missing = vim.tbl_filter(function(lang)
          return not installed_set[lang]
        end, ensure_installed)
        if #missing > 0 and vim.fn.executable("tree-sitter") == 1 then
          ts.install(missing)
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("msz_treesitter", { clear = true }),
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
