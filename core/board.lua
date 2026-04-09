local config = require("config")

local board = {}
board.__index = board

local function make_key(row, column)
  return row .. "," .. column
end

local function parse_key(key)
  local row, column = key:match("^(%d+),(%d+)$")
  return tonumber(row), tonumber(column)
end

function board.create()
  local new_board = {
    size = config.BOARD_SIZE,
    ships_positions = {},
    attacked_positions = {},
    ships_alive = 0,
    placed_ships_count = 0,
    max_ships = config.SHIP_COUNT
  }

  setmetatable(new_board, board)

  return new_board
end


local function is_within_bounds(self, row, column)
  return row >= 1 and row <= self.size
    and column >= 1 and column <= self.size
end

local function has_adjacent_ship(self, row, column)
  for row_offset = -1, 1 do
    for column_offset = -1, 1 do
      if not (row_offset == 0 and column_offset == 0) then
        local adjacent_row = row + row_offset
        local adjacent_column = column + column_offset

        if is_within_bounds(self, adjacent_row, adjacent_column) then
          if self:has_ship(adjacent_row, adjacent_column) then
            return true
          end
        end
      end
    end
  end

  return false
end

local function can_occupy_position(self, row, column)
  if not is_within_bounds(self, row, column) then
    return false, "Coordinate is outside the board."
  end

  if self:has_ship(row, column) then
    return false, "There is already a ship in this position."
  end
  if has_adjacent_ship(self, row, column) then
    return false, "You cannot place a ship adjacent to another ship."
  end

  return true
end

function board:can_place_ship(row, column)
  if self.placed_ships_count >= self.max_ships then
    return false, "You can't put more than " .. self.max_ships .. " ships on board."
  end

  return can_occupy_position(self, row, column)
end

function board:place_ship(row, column)
  local can_place, error_message = self:can_place_ship(row, column)

  if not can_place then
    return false, error_message
  end

  local key = make_key(row, column)

  self.ships_positions[key] = true
  self.placed_ships_count = self.placed_ships_count + 1
  self.ships_alive = self.ships_alive + 1

  return true
end

function board:has_ship(row, column)
  local key = make_key(row, column)

  return self.ships_positions[key] ~= nil
end

function board:was_attacked(row, column)
  local key = make_key(row, column)

  return self.attacked_positions[key] ~= nil
end

function board:receive_attack(row, column)
  if not is_within_bounds(self, row, column) then
    return false, "Coordinate is outside the board."
  end

  if self:was_attacked(row, column) then
    return false, "This position was already attacked."
  end

  local key = make_key(row, column)

  if self:has_ship(row, column) then
    self.ships_positions[key] = nil
    self.ships_alive = self.ships_alive - 1
    self.attacked_positions[key] = "hit"
    return true, "hit"
  end

  self.attacked_positions[key] = "miss"
  return true, "miss"
end

function board:all_ships_destroyed()
  if self.placed_ships_count == 0 then
    return false
  end

  return self.ships_alive == 0
end

function board:move_ship(old_row, old_column, new_row, new_column)
  local old_key = make_key(old_row, old_column)
  local new_key = make_key(new_row, new_column)

  if not self:has_ship(old_row, old_column) then
    return false, "There is no ship in the selected position."
  end

  if old_row == new_row and old_column == new_column then
    return true
  end

  self.ships_positions[old_key] = nil

  local can_move, error_message = can_occupy_position(self, new_row, new_column)

  if not can_move then
    self.ships_positions[old_key] = true
    return false, error_message
  end

  self.ships_positions[new_key] = true

  return true
end

function board:list_ship_positions()
  local positions = {}

  for key in pairs(self.ships_positions) do
    local row, column = parse_key(key)

    table.insert(positions, {
      row = row,
      column = column
    })
  end

  table.sort(positions, function(a, b)
    if a.row ~= b.row then
      return a.row < b.row
    end

    return a.column < b.column
  end)

  return positions
end

function board:reset()
  self.ships_positions = {}
  self.attacked_positions = {}
  self.ships_alive = 0
  self.placed_ships_count = 0
end

return board
