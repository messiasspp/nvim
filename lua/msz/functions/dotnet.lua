function BuildDotnetProject()
  vim.system(
    { 'dotnet', 'build' },
    { text = true },
    vim.schedule_wrap(function(obj)
      if obj.code == 0 then
        NotifyComponent({
          title = 'Build success',
          type = 'info',
          content = 'dotnet build succeeded',
        })
        return
      end

      NotifyComponent({
        title = 'Build error',
        type = 'error',
        content = 'dotnet build failed (exit ' .. obj.code .. ')',
      })

      local output = (obj.stdout or '') .. (obj.stderr or '')
      local lines = vim.split(output, '\n', { plain = true })

      vim.cmd('45vnew')
      local buf = vim.api.nvim_get_current_buf()
      vim.bo[buf].buftype = 'nofile'
      vim.bo[buf].bufhidden = 'wipe'
      vim.bo[buf].swapfile = false
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    end)
  )
end
