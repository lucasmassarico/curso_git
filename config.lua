local config = {
  BOARD_SIZE = 6,
  SHIP_COUNT = 5,
  DEBUG_NPC_BOATS = true,
  DEBUG_SHIP_PLACEMENT = false
}

local function is_positive_integer(value)
  return type(value) == "number"
    and value > 0
    and value % 1 == 0
end

local function is_boolean(value)
  return type(value) == "boolean"
end

local function validate_config(current_config)
  if not is_positive_integer(current_config.BOARD_SIZE) then
    error("Invalid cofnig: BOARD_SIZE must be a positive integer.")
  end

  if current_config.BOARD_SIZE <= 1 then
    error("Invalid config: BOARD_SIZE must be greater than 1.")
  end

  if not is_positive_integer(current_config.SHIP_COUNT) then
    error("Invalid config: SHIP_COUNT must be a positive integer.")
  end

  local max_ships_allowed = math.ceil(current_config.BOARD_SIZE / 2) ^ 2

  if current_config.SHIP_COUNT > max_ships_allowed then
    error("Invalid config: SHIP_COUNT = " .. current_config.SHIP_COUNT ..
      " is impossible for BOARD_SIZE = " .. current_config.BOARD_SIZE ..
      " because ships cannot touch, even diagonally."
    )
  end

  if not is_boolean(current_config.DEBUG_NPC_BOATS) then
    error("Invalid config: DEBUG_NPC_BOATS must be boolean.")
  end

  if not is_boolean(current_config.DEBUG_SHIP_PLACEMENT) then
    error("Invalid config: DEBUG_SHIP_PLACEMENT must be boolean.")
  end
end

validate_config(config)

return config
