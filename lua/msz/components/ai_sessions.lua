local icons = require("msz.assets.icons")

local M = {}

local ns = vim.api.nvim_create_namespace("msz_ai_sessions")

M.selected_tool = "agy"
M.recent = {}

local fetching = false

local function truncate(str, max_len)
  if #str <= max_len then
    return str
  end
  return str:sub(1, max_len - 1) .. "…"
end

local function format_mtime(path)
  local stat = vim.uv.fs_stat(path)
  if stat and stat.mtime then
    return os.date("%Y-%m-%d %H:%M", stat.mtime.sec)
  end
  return nil
end

local function get_agy_mtime(id)
  if not id then
    return "----/--/-- --:--"
  end
  local base = vim.fn.expand("~/.gemini/antigravity")
  return format_mtime(base .. "/conversations/" .. id .. ".pb")
    or format_mtime(base .. "/brain/" .. id)
    or "----/--/-- --:--"
end

local function get_installed_tools()
  local seen = {}
  local tools = {}

  local ok, State = pcall(require, "sidekick.cli.state")
  if ok then
    local ok_get, states = pcall(State.get, { installed = true })
    if ok_get and type(states) == "table" then
      for _, s in ipairs(states) do
        local name = s.tool and s.tool.name
        if name and not seen[name] then
          seen[name] = true
          table.insert(tools, name)
        end
      end
    end
  end

  if vim.fn.executable("agy") == 1 and not seen["agy"] then
    table.insert(tools, 1, "agy")
  end

  table.sort(tools)
  return tools
end

local function find_ai_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "sidekick_terminal" then
      return win
    end
  end
  return nil
end

local function open_session_cmd(cmd)
  local win = find_ai_win()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_current_win(win)
  else
    vim.cmd("botright vsplit")
    win = vim.api.nvim_get_current_win()
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(win, buf)
  vim.bo[buf].buflisted = false
  vim.fn.jobstart(cmd, { term = true })
  vim.bo[buf].filetype = "sidekick_terminal"
  vim.cmd("startinsert")
end

local function new_chat()
  local ok_cli, cli = pcall(require, "sidekick.cli")
  if ok_cli then
    local ok_toggle = pcall(cli.toggle, { name = M.selected_tool, focus = true })
    if ok_toggle then
      return
    end
  end
  if vim.fn.executable(M.selected_tool) == 1 then
    open_session_cmd({ M.selected_tool })
  end
end

local function continue_last()
  if M.selected_tool == "agy" and vim.fn.executable("agy") == 1 then
    open_session_cmd({ "agy", "--continue" })
  elseif M.selected_tool == "claude" and vim.fn.executable("claude") == 1 then
    open_session_cmd({ "claude", "--continue" })
  else
    new_chat()
  end
end

local function render(status_msg)
  if not M.buf or not vim.api.nvim_buf_is_valid(M.buf) then
    return
  end

  local lines = {
    " " .. icons.Misc.Lightbulb .. "AI: " .. M.selected_tool .. "  ([1-5] resume  [c] continue  [n] new  [s] tool)",
    " ──────────────────────────────────────────────────────────",
  }

  local spans = {}
  if status_msg then
    table.insert(lines, "  " .. status_msg)
  elseif #M.recent == 0 then
    table.insert(lines, "  No recent sessions for " .. M.selected_tool .. " (press [n] for new chat)")
  else
    for i, item in ipairs(M.recent) do
      local idx_part = string.format("[%d]", i)
      local date_part = string.format("[%s]", item.date)
      local code_part = string.format("[%s]", item.code)
      local line = string.format(" %s %s %s %s", idx_part, date_part, item.name, code_part)
      table.insert(lines, line)

      local date_start = 1 + #idx_part + 1
      local date_end = date_start + #date_part
      local code_start = #line - #code_part
      table.insert(spans, {
        row = #lines - 1,
        idx_start = 1,
        idx_end = 1 + #idx_part,
        date_start = date_start,
        date_end = date_end,
        code_start = code_start,
        code_end = #line,
      })
    end
  end

  vim.bo[M.buf].modifiable = true
  vim.api.nvim_buf_set_lines(M.buf, 0, -1, false, lines)
  vim.bo[M.buf].modifiable = false

  vim.api.nvim_buf_clear_namespace(M.buf, ns, 0, -1)
  vim.api.nvim_buf_set_extmark(M.buf, ns, 0, 0, { line_hl_group = "Title" })
  vim.api.nvim_buf_set_extmark(M.buf, ns, 1, 0, { line_hl_group = "Comment" })

  for _, sp in ipairs(spans) do
    vim.api.nvim_buf_set_extmark(M.buf, ns, sp.row, sp.idx_start, {
      end_col = sp.idx_end,
      hl_group = "Special",
    })
    vim.api.nvim_buf_set_extmark(M.buf, ns, sp.row, sp.date_start, {
      end_col = sp.date_end,
      hl_group = "Comment",
    })
    vim.api.nvim_buf_set_extmark(M.buf, ns, sp.row, sp.code_start, {
      end_col = sp.code_end,
      hl_group = "Directory",
    })
  end
end

local function fetch_agy_sessions()
  if vim.fn.executable("agy") ~= 1 then
    M.recent = {}
    render()
    return
  end

  if fetching then
    return
  end
  fetching = true

  vim.system(
    { "agy", "conversations", "list", "--sort", "age", "--limit", "5" },
    { text = true, timeout = 5000 },
    vim.schedule_wrap(function(obj)
      fetching = false
      if M.selected_tool ~= "agy" then
        return
      end

      local items = {}
      if obj.code == 0 and obj.stdout then
        for _, raw in ipairs(vim.split(obj.stdout, "\n", { plain = true })) do
          local line = vim.trim(raw)
          if
            line ~= ""
            and not line:match("^No saved conversations")
            and not line:match("^[─%-=]+$")
            and not line:match("^ID%s+")
            and not line:match("^CONVERSATION")
          then
            local id = line:match("([0-9a-f]+%-[0-9a-f]+%-[0-9a-f]+%-[0-9a-f]+%-[0-9a-f]+)")
              or line:match("([0-9a-f]+%-[0-9a-f%-]+)")
            local code = id and id:sub(1, 8) or "--------"
            local date = line:match("(%d%d%d%d%-%d%d%-%d%d %d%d:%d%d)") or get_agy_mtime(id)

            local name = line
            if id then
              name = name:gsub(vim.pesc(id), "")
            end
            name = name:gsub("%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:?%d?%d?", "")
            name = name:gsub("%d+%.?%d*%s*[KMGT]?B", "")
            name = name:gsub("%d+[smhdw]%s*ago", "")
            name = vim.trim(name:gsub("%s+", " "))
            if name == "" then
              name = "Conversation"
            end

            table.insert(items, {
              id = id,
              date = date,
              name = truncate(name, 24),
              code = code,
              cmd = id and { "agy", "--resume", id } or { "agy", "--continue" },
            })
            if #items >= 5 then
              break
            end
          end
        end
      end

      M.recent = items
      render()
    end)
  )
end

local function fetch_claude_sessions()
  local files = vim.fn.glob(vim.fn.expand("~/.claude/projects/*/*.jsonl"), false, true)
  local entries = {}
  for _, file in ipairs(files) do
    local stat = vim.uv.fs_stat(file)
    if stat then
      local id = vim.fn.fnamemodify(file, ":t:r")
      local project = vim.fn.fnamemodify(file, ":h:t")
      table.insert(entries, {
        id = id,
        date = os.date("%Y-%m-%d %H:%M", stat.mtime.sec),
        name = truncate(project, 24),
        code = id:sub(1, 8),
        mtime = stat.mtime.sec,
        cmd = { "claude", "--resume", id },
      })
    end
  end

  table.sort(entries, function(a, b)
    return a.mtime > b.mtime
  end)

  local items = {}
  for i = 1, math.min(5, #entries) do
    table.insert(items, entries[i])
  end
  M.recent = items
  render()
end

local function fetch_fallback_sessions()
  local items = {}
  local ok, State = pcall(require, "sidekick.cli.state")
  if ok then
    local ok_get, states = pcall(State.get)
    if ok_get and type(states) == "table" then
      for _, s in ipairs(states) do
        local name = s.tool and s.tool.name
        if name == M.selected_tool and (s.terminal ~= nil or s.attached == true) then
          local status = s.attached and " (active)" or " (running)"
          table.insert(items, {
            date = os.date("%Y-%m-%d %H:%M"),
            name = truncate(name .. status, 24),
            code = name:sub(1, 8),
            cmd = { name },
          })
        end
      end
    end
  end
  M.recent = items
  render()
end

function M.refresh()
  if not M.buf or not vim.api.nvim_buf_is_valid(M.buf) then
    return
  end

  if M.selected_tool == "agy" then
    if #M.recent == 0 then
      render("Loading agy sessions...")
    end
    fetch_agy_sessions()
  elseif M.selected_tool == "claude" then
    fetch_claude_sessions()
  else
    fetch_fallback_sessions()
  end
end

local function select_tool()
  local tools = get_installed_tools()
  if #tools == 0 then
    vim.notify("No installed AI CLIs found", vim.log.levels.WARN)
    return
  end

  vim.ui.select(tools, { prompt = "Select AI CLI:" }, function(choice)
    if choice then
      M.selected_tool = choice
      M.recent = {}
      M.refresh()
    end
  end)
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
  vim.bo[M.buf].filetype = "msz_ai_sessions"

  MapBuffFunction(M.buf, "n", "<CR>", function()
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local item = M.recent[line - 2]
    if item and item.cmd then
      open_session_cmd(item.cmd)
    end
  end, "Resume AI Session")

  for i = 1, 5 do
    MapBuffFunction(M.buf, "n", tostring(i), function()
      local item = M.recent[i]
      if item and item.cmd then
        open_session_cmd(item.cmd)
      end
    end, "Resume AI Session " .. i)
  end

  MapBuffFunction(M.buf, "n", "c", continue_last, "Continue Last AI Session")
  MapBuffFunction(M.buf, "n", "n", new_chat, "New AI Chat")
  MapBuffFunction(M.buf, "n", "s", select_tool, "Select AI CLI Tool")
  MapBuffFunction(M.buf, "n", "r", function()
    M.refresh()
  end, "Refresh AI Sessions")
  MapBuffFunction(M.buf, "n", "q", function()
    require("edgy").close("right")
  end, "Close AI Right Panel")

  local group = vim.api.nvim_create_augroup("msz_ai_sessions_refresh", { clear = true })
  vim.api.nvim_create_autocmd("TermClose", {
    group = group,
    callback = function()
      vim.schedule(function()
        M.refresh()
      end)
    end,
  })

  return M.buf
end

function M.open()
  local buf = ensure_buf()
  M.refresh()

  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    vim.cmd("split")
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
