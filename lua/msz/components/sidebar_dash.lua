local icons = require("msz.assets.icons")
local names = require("msz.assets.names")

local M = {}

local ns = vim.api.nvim_create_namespace("msz_sidebar_dash")

M.sessions = {}

local actions = {
  { key = "f", label = icons.Common.Search .. "Find Files", cmd = function() vim.cmd("Telescope find_files") end },
  { key = "g", label = icons.Common.Code .. "Live Grep", cmd = function() vim.cmd("Telescope live_grep") end },
  { key = "i", label = icons.Misc.Lightbulb .. "AI Chat", cmd = function() require("sidekick.cli").select({ filter = { installed = true } }) end },
  { key = "s", label = icons.Common.History .. "Restore Session", cmd = function() require("persistence").load() end },
  { key = "u", label = icons.KindIcons.Event .. "Lazy Sync", cmd = function() vim.cmd("Lazy sync") end },
  { key = "q", label = icons.Action.CloseAlt .. "Quit", cmd = function() vim.cmd("qa") end },
}

local function get_git_branch()
  local out = vim.fn.systemlist("git rev-parse --abbrev-ref HEAD")
  if vim.v.shell_error == 0 and out[1] and out[1] ~= "" then
    return out[1]
  end
  return "no git"
end

local function format_session_label(file)
  local base = vim.fn.fnamemodify(file, ":t:r")
  local path_part, branch = base:match("^(.-)%%%%(.+)$")
  if not path_part then
    path_part = base
  end
  local decoded = path_part:gsub("%%", "/")
  local parts = vim.split(decoded, "/", { trimempty = true })
  local name
  if #parts >= 2 then
    name = parts[#parts - 1] .. "/" .. parts[#parts]
  else
    name = parts[1] or base
  end
  if branch and branch ~= "" then
    return name .. " (" .. branch .. ")"
  end
  return name
end

local function get_recent_sessions(limit)
  limit = limit or 3
  local files = {}
  local ok, persistence = pcall(require, "persistence")
  if ok and type(persistence.list) == "function" then
    local ok_list, list = pcall(persistence.list)
    if ok_list and type(list) == "table" then
      files = list
    end
  end
  if #files == 0 then
    local dir = vim.fn.stdpath("state") .. "/sessions"
    files = vim.fn.glob(dir .. "/*.vim", false, true)
  end

  local entries = {}
  for _, file in ipairs(files) do
    local stat = vim.uv.fs_stat(file)
    if stat then
      table.insert(entries, {
        file = file,
        label = format_session_label(file),
        mtime = stat.mtime.sec,
      })
    end
  end

  table.sort(entries, function(a, b)
    return a.mtime > b.mtime
  end)

  local result = {}
  for i = 1, math.min(limit, #entries) do
    table.insert(result, entries[i])
  end
  return result
end

local function load_session(item)
  if item and item.file then
    vim.cmd("silent! source " .. vim.fn.fnameescape(item.file))
  end
end

function M.refresh()
  if not M.buf or not vim.api.nvim_buf_is_valid(M.buf) then
    return
  end

  local branch = get_git_branch()
  local folder = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
  M.sessions = get_recent_sessions(3)

  local lines = {
    " " .. icons.Misc.Vim .. "NEOVIM  " .. names.Me.Tag,
    " " .. icons.Git.BranchAlt .. " " .. branch .. "  (" .. folder .. ")",
    " ─────────────────────────────",
  }

  for _, item in ipairs(actions) do
    table.insert(lines, string.format(" [%s] %s", item.key, item.label))
  end

  local sessions_divider_row = #lines
  table.insert(lines, " ─────────────────────────────")
  local sessions_header_row = #lines
  table.insert(lines, " " .. icons.Common.History .. "Recent Sessions")

  local sessions_start_row = #lines
  if #M.sessions == 0 then
    table.insert(lines, "  (none yet)")
  else
    for i, item in ipairs(M.sessions) do
      table.insert(lines, string.format(" [%d] %s", i, item.label))
    end
  end

  vim.bo[M.buf].modifiable = true
  vim.api.nvim_buf_set_lines(M.buf, 0, -1, false, lines)
  vim.bo[M.buf].modifiable = false

  vim.api.nvim_buf_clear_namespace(M.buf, ns, 0, -1)
  vim.api.nvim_buf_set_extmark(M.buf, ns, 0, 0, { line_hl_group = "Title" })
  vim.api.nvim_buf_set_extmark(M.buf, ns, 1, 0, { line_hl_group = "Directory" })
  vim.api.nvim_buf_set_extmark(M.buf, ns, 2, 0, { line_hl_group = "Comment" })

  for i = 1, #actions do
    vim.api.nvim_buf_set_extmark(M.buf, ns, i + 2, 1, {
      end_col = 4,
      hl_group = "Special",
    })
  end

  vim.api.nvim_buf_set_extmark(M.buf, ns, sessions_divider_row, 0, { line_hl_group = "Comment" })
  vim.api.nvim_buf_set_extmark(M.buf, ns, sessions_header_row, 0, { line_hl_group = "Directory" })
  for i = 1, #M.sessions do
    vim.api.nvim_buf_set_extmark(M.buf, ns, sessions_start_row + i - 1, 1, {
      end_col = 4,
      hl_group = "Special",
    })
  end
end

local function ensure_buf()
  if M.buf and vim.api.nvim_buf_is_valid(M.buf) then
    return M.buf
  end

  M.buf = vim.api.nvim_create_buf(false, true)
  vim.bo[M.buf].buftype = "nofile"
  vim.bo[M.buf].bufhidden = "hide"
  vim.bo[M.buf].swapfile = false
  vim.bo[M.buf].buflisted = false
  vim.bo[M.buf].filetype = "msz_sidebar_dash"

  for _, item in ipairs(actions) do
    MapBuffFunction(M.buf, "n", item.key, item.cmd, item.label)
  end

  for i = 1, 3 do
    MapBuffFunction(M.buf, "n", tostring(i), function()
      load_session(M.sessions[i])
    end, "Load Recent Session " .. i)
  end

  MapBuffFunction(M.buf, "n", "S", function()
    require("persistence").select()
  end, "Select Session")

  MapBuffFunction(M.buf, "n", "<CR>", function()
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local action = actions[line - 3]
    if action then
      action.cmd()
      return
    end
    local session_idx = line - (#actions + 5)
    if session_idx >= 1 and M.sessions[session_idx] then
      load_session(M.sessions[session_idx])
    end
  end, "Run Sidebar Action")

  vim.api.nvim_create_autocmd({ "FocusGained", "DirChanged" }, {
    group = vim.api.nvim_create_augroup("msz_sidebar_dash_refresh", { clear = true }),
    callback = function()
      M.refresh()
    end,
  })

  return M.buf
end

function M.open()
  local buf = ensure_buf()
  M.refresh()

  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    vim.cmd("topleft 10split")
    win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, buf)
  end

  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].cursorline = true
  vim.wo[win].wrap = false
  vim.wo[win].winfixheight = true
  vim.wo[win].winfixwidth = true

  return buf
end

return M
