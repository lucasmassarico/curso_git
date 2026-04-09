local config = require("config")

local coordinates = {}

local function transform_letter_in_number(letter)
  return string.byte(letter:upper()) - string.byte("A") + 1
end

local function normalize_input(input)
  if type(input) ~= "string" then
    return nil, "Input must be a string."
  end

  return input:match("^%s*(.-)%s*$")
end

local function parse_coordinate(input)
  local letter, number = input:match("^([A-Za-z])(%d+)$")

  if not letter or not number then
    local max_letter = string.char(string.byte("A") + config.BOARD_SIZE - 1)
    return false, "Invalid coordinate. Use something like A1 to " .. max_letter .. config.BOARD_SIZE .. "."
  end

  local column = transform_letter_in_number(letter)
  local row = tonumber(number)

  return row, column
end

local function validate_bounds(row, column)
  if column < 1 or column > config.BOARD_SIZE then
    local max_letter = string.char(string.byte("A") + config.BOARD_SIZE - 1)
    return false, "Invalid column. Use letters from A to " .. max_letter .. "."
  end

  if row < 1 or row > config.BOARD_SIZE then
    return false, "Invalid row. Use numbers from 1 to " .. config.BOARD_SIZE .. "."
  end

  return true
end

function coordinates.to_label(row, column)
  local letter = string.char(string.byte("A") + column -1)
  return letter .. row
end

function coordinates.parse_and_validate(input)
  local normalized_input, input_error = normalize_input(input)

  if not normalized_input then
    return false, input_error
  end

  local row, column_or_error = parse_coordinate(normalized_input)
  if not row then
    return false, column_or_error
  end

  local column = column_or_error

  local is_valid, bounds_error = validate_bounds(row, column)
  if not is_valid then
    return false, bounds_error
  end

  return true, nil, row, column
end

return coordinates
