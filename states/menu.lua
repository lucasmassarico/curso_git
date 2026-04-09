local GAME_STATES = require("game_states")
local terminal_ui = require("ui.terminal_ui")

local menu = {}

function menu.enter()
  io.write("+----------------------------------+\n")
  io.write("|               MENU               |\n")
  io.write("+----------------------------------+\n")
  io.write("|  1. Start                        |\n")
  io.write("|  2. Exit                         |\n")
  io.write("+----------------------------------+\n")
  io.write("Select an option: ")
end

function menu.run(game)
  while game.current_state == GAME_STATES.MENU do
    terminal_ui.clear_screen()
    menu.enter()

    local option = tostring(io.read() or ""):match("^%s*(.-)%s*$")

    if option == "1" then
      local ok, err = game.start_new_match()

      if not ok then
        terminal_ui.show_temporary_message(err or "Could not start a new match.")
      end
    elseif option == "2" then
      game.is_running = false
      return
    else
      terminal_ui.show_temporary_message("Invalid option. Please choose 1 or 2.")
    end
  end
end

return menu
