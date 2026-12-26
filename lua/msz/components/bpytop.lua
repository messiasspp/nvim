function BpytopComponent()
  local cmd = vim.fn.executable('btop') == 1 and 'btop' or 'bpytop'
  TerminalComponent({
    display_name = cmd == 'btop' and 'Btop' or 'Bpytop',
    cmd = cmd,
    direction = 'float',
    count = 2,
  })
end
