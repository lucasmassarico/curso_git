local terminal_ui = {}

function terminal_ui.clear_screen()
  local is_windows = package.config:sub(1, 1) == "\\"

  if is_windows then
    os.execute("cls")
  else
    os.execute("clear")
  end
end

function terminal_ui.sleep_seconds(seconds)
  local is_windows = package.config:sub(1, 1) == "\\"

  if is_windows then
    os.execute("timeout /t " .. tonumber(seconds) .. " /nobreak > nul")
  else
    os.execute("sleep " .. tonumber(seconds))
  end
end

function terminal_ui.show_temporary_message(message, seconds)
  print(message)
  terminal_ui.sleep_seconds(seconds or 2)
end

function terminal_ui.fail_with_message(message, seconds)
  terminal_ui.show_temporary_message(message, seconds)
  return false
end

function terminal_ui.succeed_with_message(message, seconds)
  terminal_ui.show_temporary_message(message, seconds)
  return true
end

return terminal_ui
