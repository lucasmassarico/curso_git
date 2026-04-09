local ship_placement = {}

local function make_key(row, column)
  return row .. "," .. column
end

local function reset_board(board_instance)
  board_instance.ships_positions = {}
  board_instance.attacked_positions = {}
  board_instance.ships_alive = 0
  board_instance.placed_ships_count = 0
end

function ship_placement.auto_place(board_instance, options)
  options = options or {}

  local max_board_attempts = options.max_board_attempts or 20
  local debug_enabled = options.debug_enabled or false
  local debug_prefix = options.debug_prefix or "AUTO_PLACEMENT"

  for attempt = 1, max_board_attempts do
    reset_board(board_instance)

    local tried_positions = {}
    local tried_count = 0
    local max_positions = board_instance.size * board_instance.size

    while board_instance.placed_ships_count < board_instance.max_ships and tried_count < max_positions do
      local row = math.random(1, board_instance.size)
      local column = math.random(1, board_instance.size)
      local key = make_key(row, column)

      if not tried_positions[key] then
        tried_positions[key] = true
        tried_count = tried_count + 1

        local was_placed, error_message = board_instance:place_ship(row, column)

        if not was_placed and debug_enabled then
          print(debug_prefix .. " could not place ship: " .. error_message)
        end
      end
    end

    if board_instance.placed_ships_count == board_instance.max_ships then
      return true
    end
  end

  return false, "All attempts to place ships on the board have been exhausted."
end

return ship_placement
