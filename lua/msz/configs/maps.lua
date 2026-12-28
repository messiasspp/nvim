-- Custom
MapFunction("n", "<C-s>", "<CMD>w<CR>", "Save")
MapFunction("n", "<leader><C-s>", "<CMD>wa<CR>", "Save All")
MapFunction("n", "<C-z>", "<CMD>u<CR>", "Undo")
MapFunction("n", "<leader>z", "<CMD>set wrap!<CR>", "Toggle Wrap")
MapFunction("i", "<C-s>", "<CMD>w<CR>", "Save")
MapFunction("i", "<C-z>", "<CMD>u<CR>", "Undo")
MapFunction("n", "<leader>]", "<CMD>vsplit<CR>", "Vertical Split")
MapFunction("n", "<leader>[", "<CMD>split<CR>", "Horizontal Split")
MapFunction("n", "<Esc>", "<CMD>nohlsearch<CR>", "Clear Search Highlight")
MapFunction("v", "<", "<gv", "Indent Left")
MapFunction("v", ">", ">gv", "Indent Right")
MapFunction("n", "n", "nzzzv", "Next Search Result")
MapFunction("n", "N", "Nzzzv", "Prev Search Result")

-- Buffer
MapFunction("n", "<leader>x", function()
  if Snacks and Snacks.bufdelete then
    Snacks.bufdelete()
  else
    vim.cmd("bdelete")
  end
end, "Close Buffer")

-- Window Navigation
MapFunction("n", "<C-h>", "<C-w>h", "Move Left")
MapFunction("n", "<C-l>", "<C-w>l", "Move Right")
MapFunction("n", "<C-k>", "<C-w>k", "Move Up")
MapFunction("n", "<C-j>", "<C-w>j", "Move Down")

-- Resize Window
MapFunction("n", "<C-Left>", "5<C-w><", "Resize Left")
MapFunction("n", "<C-Right>", "5<C-w>>", "Resize Right")
MapFunction("n", "<C-Up>", "2<C-w>+", "Resize Up")
MapFunction("n", "<C-Down>", "2<C-w>-", "Resize Down")

-- Folding
MapFunction("n", "<leader>kp", "<CMD>foldclose<CR>", "Fold Close")
MapFunction("n", "<leader>ko", "<CMD>foldopen<CR>", "Fold Open")

-- Undotree
MapFunction("n", "<leader>ho", "<CMD>UndotreeToggle<CR>", "Toggle Undotree")

-- Bpytop
MapFunction("n", "<leader>lt", BpytopComponent, "Bpytop")

-- LazyGit
MapFunction("n", "<leader>lg", LazyGitComponent, "LazyGit")

-- LSP
local on_attach_buff = function(buff)
  MapBuffFunction(buff, "n", "<leader>lo", vim.lsp.buf.hover, "Hover")
  MapBuffFunction(buff, "n", "<leader>loo", vim.lsp.buf.signature_help, "Signature Help")
  MapBuffFunction(buff, "n", "<leader>li", vim.lsp.buf.definition, "Definition")
  MapBuffFunction(buff, "n", "<leader>lii", vim.lsp.buf.references, "References")
  MapBuffFunction(buff, "n", "<leader>lu", vim.diagnostic.open_float, "Open Diagnostic")
  MapBuffFunction(buff, "n", "<leader>luu", function()
    vim.diagnostic.open_float(nil, { focus = false })
  end, "Open Float")
  vim.keymap.set("n", "<leader>ly", function()
    return ":IncRename " .. vim.fn.expand("<cword>")
  end, { expr = true, buffer = buff, desc = "Rename" })
  MapBuffFunction(buff, "n", "<leader>lp", vim.lsp.buf.code_action, "Code Action")
  MapBuffFunction(buff, "n", "<leader>lpp", "<CMD>Trouble toggle lsp win.position=right<CR>", "Trouble LSP")
end

return {
  on_attach_buff = on_attach_buff,
}
