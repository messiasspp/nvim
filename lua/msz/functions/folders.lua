function ListFolders(dir)
  local target = dir or vim.fn.getcwd()
  local folders = {}

  for name, type in vim.fs.dir(target) do
    if type == "directory" then
      table.insert(folders, name .. "/")
    end
  end

  table.sort(folders)
  return folders
end

function GetLocalFolderName()
  return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
end

function GetLocalFoldersName(message, dir)
  if message == nil then
    message = "Choose a folder: "
  end

  local folders = ListFolders(dir)

  if folders == nil or #folders == 0 then
    return nil
  end

  local inputs = { message }

  for i, folder in ipairs(folders) do
    table.insert(inputs, string.format("%d. %s", i, folder))
  end

  local res = vim.fn.inputlist(inputs)

  if res < 1 or res > #folders then
    return nil
  end

  print("\n")

  return folders[res]:gsub("/$", "")
end
