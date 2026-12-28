local M = {}

M.on_attach = function() end

M.capabilities = vim.lsp.protocol.make_client_capabilities()
M.capabilities.textDocument.completion.completionItem.snippetSupport = true
if M.capabilities.textDocument and M.capabilities.textDocument.semanticTokens then
  M.capabilities.textDocument.semanticTokens.multilineTokenSupport = true
end

local has_blink, blink = pcall(require, 'blink.cmp')
if has_blink then
  M.capabilities = blink.get_lsp_capabilities(M.capabilities)
end

M.setup = function()
  local icons = require('msz.assets.icons')

  -- Global floating window border
  vim.o.winborder = 'rounded'

  -- Global Diagnostic Config
  vim.diagnostic.config({
    virtual_text = false,
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = icons.Diagnostics.Error,
        [vim.diagnostic.severity.WARN] = icons.Diagnostics.Warn,
        [vim.diagnostic.severity.INFO] = icons.Diagnostics.Info,
        [vim.diagnostic.severity.HINT] = icons.Diagnostics.Hint,
      },
    },
    float = {
      border = 'rounded',
    },
  })

  -- Attach LSP keymaps for all attached servers
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('msz_lsp_attach', { clear = true }),
    callback = function(args)
      require('msz.configs.maps').on_attach_buff(args.buf)
    end,
  })

  -- Global LSP Config
  vim.lsp.config('*', {
    root_markers = { '.git' },
    capabilities = M.capabilities,
  })
end

return M
