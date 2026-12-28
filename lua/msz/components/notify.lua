function NotifyComponent(props)
  local notify = require("notify")
  local level = props.type == "success" and "info" or props.type
  notify(props.content, level, {
    title = props.title,
  })
end
