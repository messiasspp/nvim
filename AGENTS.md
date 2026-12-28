# AGENTS.md

## Repository Overview

This repository contains a modular, personal Neovim configuration written entirely in Lua, scoped under the `msz` namespace, and managed using [lazy.nvim](https://github.com/folke/lazy.nvim).

The configuration is structured for full-stack and backend development, with dedicated setups for .NET (C#), TypeScript/JavaScript, Python, Go, Docker, and Clojure, integrating Mason, LSP, DAP (debugging), and custom UI components.

---

## Directory Architecture & Responsibilities

```
~/.config/nvim/
├── init.lua                   # Root entrypoint: calls require('msz')
├── lazy-lock.json             # Pinned plugin lockfile (managed by lazy.nvim)
├── .luarc.json                # Lua language server diagnostic configuration
├── README.md                  # System dependencies & manual install instructions
└── lua/
    └── msz/
        ├── init.lua           # Orchestrates startup & module loading order
        ├── core/              # Vim settings, lazy setup, autocommands, commands
        ├── plugins/           # Lazy.nvim plugin specifications (one file per feature/plugin)
        ├── lsp/               # LSP server declarations and attach/diagnostic handlers
        ├── configs/           # Keymaps and LSP configurations
        ├── components/        # Custom UI & terminal wrappers (LazyGit, Bpytop, Terminal)
        └── functions/         # Reusable Lua helpers (.NET builder, path tools, mapping helpers)
```

### Module Loading Order (`lua/msz/init.lua`)

When modifying or adding new subsystems, strictly respect the startup sequence:

1. `msz.core` (bootstraps lazy.nvim, core vim options, autocmds)
2. `msz.functions` (defines global helpers such as `MapFunction`, `MapBuffFunction`, `BuildDotnetProject`)
3. `msz.components` (defines custom terminal/UI components like `LazyGitComponent`, `BpytopComponent`)
4. `msz.configs.maps` (registers non-plugin keybindings)
   _(LSP, blink.cmp, and plugins are loaded on-demand via Lazy plugin specs)._

---

## Code Style & Formatting Guidelines

- **Indent**: 2 spaces (`tabstop = 2`, `softtabstop = 2`, `shiftwidth = 2`, `expandtab = true`). Never use tabs.
- **Formatter**: [StyLua](https://github.com/JohnnyMorganz/StyLua) is used for Lua formatting.
- **Diagnostics**:
  - Global `vim` is defined in `.luarc.json` and must be recognized.
  - Avoid unnecessary global variables; when defining intentional global helpers (e.g. within `msz/functions/` or `msz/components/`), use `PascalCase`.
- **Naming Conventions**:
  - **Files**: `kebab-case` or `snake_case` in `lua/msz/plugins/` (e.g., `dashboard-nvim.lua`, `treesitter-context.lua`, `dev-tools.lua`).
  - **Global helpers/components**: `PascalCase` (e.g., `MapFunction`, `MapBuffFunction`, `TerminalComponent`, `LazyGitComponent`, `NotifyComponent`, `BuildDotnetProject`).
  - **Local variables & functions**: `snake_case` (e.g., `on_attach_buff`, `file_content`, `opts`).
  - **Module exports**: Standard Lua table pattern `local M = {} ... return M`.

---

## Key Patterns & Conventions

### 1. Plugin Specifications (`lua/msz/plugins/*.lua`)

- Keep plugins modular: Each plugin or cohesive plugin group must have its own file inside `lua/msz/plugins/`.
- Never dump plugin setups into `lua/msz/core/lazy.lua` or `init.lua`.
- Leverage lazy-loading triggers (`event`, `cmd`, `ft`, `keys`) rather than loading everything eagerly.
- Return a standard lazy.nvim table (or list of tables):
  ```lua
  return {
    "author/plugin-name",
    event = "VeryLazy",
    opts = {
      -- configuration options
    },
  }
  ```

### 2. Keymap Definitions (`lua/msz/functions/maps.lua`)

- Use the global helper functions `MapFunction` and `MapBuffFunction` instead of calling `vim.keymap.set` directly for custom keybindings to ensure consistent `noremap = true`, `silent = true`, and descriptions:
  ```lua
  MapFunction("n", "<leader>z", "<CMD>set wrap!<CR>", "Toggle Wrap")
  MapBuffFunction(buff, "n", "<leader>li", "<CMD>lua vim.lsp.buf.definition()<CR>", "Definition")
  ```
- **Leader Key**: `<Space>` (`vim.g.mapleader = " "`).
- **Keymap Conventions**:
  - `<leader>l...`: LSP / Language tooling prefix (e.g., `<leader>li` definition, `<leader>lo` hover, `<leader>ly` rename, `<leader>lyy` format).
  - `<leader>i...`: Sidekick AI CLI panel (`<leader>ii` toggle, `<leader>is` select CLI, `<leader>ia` toggle `agy`).
  - `<leader>jj`: Toggle `edgy.nvim` left sidebar (mini-dashboard + Neo-tree).
  - `<leader>lg`: LazyGit floating window.
  - `<leader>lt`: Bpytop system monitor.
  - `<C-h>`, `<C-j>`, `<C-k>`, `<C-l>`: Window navigation.
  - `<Tab>` / `<S-Tab>` and `<S-l>` / `<S-h>`: Next / previous buffer (`bufferline.nvim`).
  - `<C-s>` / `<leader><C-s>`: Save current / save all.
  - `<leader>[` / `<leader>]`: Horizontal / vertical splits.

### 3. LSP & Formatter Setup

- **LSP Servers**: Registered in `lua/msz/lsp/servers.lua` within `M.list`. When adding an LSP server, specify:
  ```lua
  {
    id = "server_name",
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  ```
- **Formatters**: Managed via `conform.nvim` (`lua/msz/plugins/conform.lua`). Add formatters by filetype mapping inside `formatters_by_ft`.
- **LSP Keybindings**: Attach in `lua/msz/configs/maps.lua` via `on_attach_buff(buff)`.

### 4. Custom Components & Terminal Integrations

- Floating terminals and external CLI monitors (LazyGit, Bpytop) use the `TerminalComponent` wrapper built around `toggleterm.nvim` (`lua/msz/components/terminal.lua`).
- Always use `NotifyComponent` (`lua/msz/components/notify.lua`) for user-facing feedback from custom Lua functions.

---

## Validation & Workflow Rules for Agents

- **Syntax Check**: Before finalizing any Lua file edit, verify there are no syntax errors or unclosed Lua blocks/tables.
- **Do Not Pollute Globals**: Only declare functions globally if they are explicitly part of the repository's component or utility layer and are loaded in `lua/msz/init.lua`.
- **Preserve User Preferences**: Do not override user settings in `lua/msz/core/settings.lua` unless explicitly requested.
- **Avoid Breaking Lazy Lock**: Do not modify `lazy-lock.json` manually; it is managed by `lazy.nvim`.
