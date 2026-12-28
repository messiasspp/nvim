local M = {}

M.list = {
  {
    id = 'lua_ls',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {
        Lua = {
          completion = {
            callSnippet = 'Replace',
          },
        },
      },
    },
  },
  {
    id = 'pyright',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'eslint',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'html',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'cssls',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'jsonls',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'dockerls',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'marksman',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'clojure_lsp',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'lemminx',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'bashls',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'angularls',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
  {
    id = 'gopls',
    version = nil,
    install_by_mason = true,
    ensure_installed = true,
    setup = {
      settings = {},
    },
  },
}

M.get_ensure_installed = function()
  local res = {}
  for _, server in pairs(M.list) do
    if server['ensure_installed'] then
      local serverVersion = server['version']
          and '@' .. server['version']
          or ''
      table.insert(res, server['id'] .. serverVersion)
    end
  end
  return res
end

return M
