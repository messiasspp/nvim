local terminals = {}

function TerminalComponent(props)
  local key = props.count or props.cmd
  if not terminals[key] then
    local Terminal = require('toggleterm.terminal').Terminal
    terminals[key] = Terminal:new({
      display_name = props.display_name,
      cmd = props.cmd,
      hidden = true,
      direction = props.direction,
      float_opts = {
        border = 'rounded',
      },
      count = props.count,
      on_open = function(term)
        vim.cmd('startinsert!')

        MapBuffFunction(term.bufnr, 'n', 'q', '<cmd>close<CR>', "Close Terminal")
      end,
      on_close = function()
        vim.cmd('stopinsert')
      end,
    })
  end

  terminals[key]:toggle()
end
