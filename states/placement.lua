local coordinate = require("core.coordinate")
local ship_placement = require("core.ship_placement")
local board = require("core.board")
local GAME_STATES = require("game_states")
local config = require("config")
local terminal_ui = require("ui.terminal_ui")
local renderer = require("ui.renderer")

local placement = {}

function placement.enter(game)
  io.write("+----------------------------------+\n")
  io.write("|            PLACEMENT             |\n")
  io.write("+----------------------------------+\n")
  io.write("Your ships were placed automatically.\n")
  io.write("Check the board and choose what to do next.\n")

  renderer.render_player_placement_board(game.player_board)
  placement.show_options()
end

function placement.show_options()
  io.write("\n")
  io.write("+----------------------------------+\n")
  io.write("|  1. Confirm                      |\n")
  io.write("|  2. Randomize Ships              |\n")
  io.write("|  3. Move Ship                    |\n")
  io.write("|  4. Back                         |\n")
  io.write("+----------------------------------+\n")
  io.write("Select an option: ")
end

function placement.handle_confirm(game)
  game.decide_first_turn()

  game.current_state = GAME_STATES.BATTLE
end

function placement.handle_reroll(game)
  local temp_board = board.create()

  local temp_ok, temp_err = ship_placement.auto_place(temp_board, {
    max_board_attempts = 20,
    debug_enabled = config.DEBUG_SHIP_PLACEMENT,
    debug_prefix = "PLAYER"
  })

  if not temp_ok then
    return false, temp_err
  end

  game.player_board = temp_board

  return true
end

function placement.handle_move_ship(game)
  print("\nWhich ship do you want to move?")

  local ships = game.player_board:list_ship_positions()

  if #ships == 0 then
    return terminal_ui.fail_with_message("There are no ships on the board.")
  end

  for index, ship in ipairs(ships) do
    local label = coordinate.to_label(ship.row, ship.column)
    print(index .. ") " .. label)
  end

  io.write("Choose a ship by number: ")
  local selected_index = tonumber(io.read())

  if not selected_index or not ships[selected_index] then
    return terminal_ui.fail_with_message("Invalid ship selection.")
  end

  local selected_ship = ships[selected_index]

  print("Selected Ship: " .. coordinate.to_label(selected_ship.row, selected_ship.column))
  io.write("Enter the new position: ")
  local input = io.read()

  local is_valid, error_message, new_row, new_column = coordinate.parse_and_validate(input)

  if not is_valid then
    return terminal_ui.fail_with_message(error_message)
  end

  local moved, move_error = game.player_board:move_ship(
    selected_ship.row,
    selected_ship.column,
    new_row,
    new_column
  )

  if not moved then
    return terminal_ui.fail_with_message(move_error)
  end

  return terminal_ui.succeed_with_message("Ship moved successfully.")
end

function placement.run(game)
  while game.current_state == GAME_STATES.SHIP_PLACEMENT do
    terminal_ui.clear_screen()
    placement.enter(game)

    local option = tostring(io.read() or ""):match("^%s*(.-)%s*$")

    if option == "1" then
      placement.handle_confirm(game)
    elseif option == "2" then
      local ok, err = placement.handle_reroll(game)

      if not ok then
        terminal_ui.show_temporary_message(err)
      else
        terminal_ui.show_temporary_message("Ships randomized successfully.")
      end
    elseif option == "3" then
      placement.handle_move_ship(game)
    elseif option == "4" then
      game.current_state = GAME_STATES.MENU
      return true
    else
      terminal_ui.show_temporary_message("Invalid option. Please choose 1, 2, 3 or 4.")
    end
  end

  return true
end

return placement
