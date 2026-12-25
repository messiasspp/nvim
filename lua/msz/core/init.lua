require("msz.core.settings")

local mise_shims = (vim.env.XDG_DATA_HOME or (vim.env.HOME .. "/.local/share")) .. "/mise/shims"
if vim.fn.isdirectory(mise_shims) == 1 and not string.find(vim.env.PATH or "", mise_shims, 1, true) then
  vim.env.PATH = mise_shims .. ":" .. (vim.env.PATH or "")
end

require("msz.core.lazy")
require("msz.core.commands")
require("msz.core.autocmds")
require("msz.core.configs")
