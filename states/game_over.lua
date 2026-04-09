local GAME_STATES = require("game_states")
local terminal_ui = require("ui.terminal_ui")

local game_over = {}

function game_over.enter(game)
  io.write("+----------------------------------+\n")
  io.write("|            GAME OVER             |\n")
  io.write("+----------------------------------+\n")

  if game.winner == "player" then
    print("You won the battle!")
  elseif game.winner == "npc" then
    print("The NPC won the battle!")
    print("You lose!")
  else
    print("The match has ended.")
  end
  print()
end

function game_over.show_options()
  io.write("+----------------------------------+\n")
  io.write("|  1. Play Again                   |\n")
  io.write("|  2. Back to Menu                 |\n")
  io.write("|  3. Exit                         |\n")
  io.write("+----------------------------------+\n")
  io.write("Select an option: ")
end

function game_over.handle_play_again(game)
  local ok, err = game.start_new_match()

  if not ok then
    terminal_ui.show_temporary_message(err or "Could not start a new match.")
    return false
  end

  return true
end

function game_over.handle_menu(game)
  game.current_state = GAME_STATES.MENU
  return true
end

function game_over.handle_exit(game)
  game.is_running = false
  return true
end

function game_over.run(game)
  while game.current_state == GAME_STATES.GAME_OVER do
    terminal_ui.clear_screen()
    game_over.enter(game)
    game_over.show_options()

    local option = tostring(io.read() or ""):match("^%s*(.-)%s*$")

    if option == "1" then
      game_over.handle_play_again(game)
    elseif option == "2" then
      game_over.handle_menu(game)
    elseif option == "3" then
      game_over.handle_exit(game)
      return true
    else
      terminal_ui.show_temporary_message("Invalid option. Please choose 1, 2 or 3.")
    end
  end

  return true
end

return game_over
