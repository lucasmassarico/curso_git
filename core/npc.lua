local board = require("core.board")
local config = require("config")

local npc = {
  available_attack_positions = {},
  npc_board = nil
}

local function is_within_bounds(row, column)
  return row >= 1 and row <= config.BOARD_SIZE
    and column >= 1 and column <= config.BOARD_SIZE
end

local function generate_available_attacks(self)
  self.available_attack_positions = {}

  for row=1, config.BOARD_SIZE do
    for column=1, config.BOARD_SIZE do
      table.insert(self.available_attack_positions, {
        row = row,
        column = column
      })
    end
  end
end

local function remove_attack_position(self, target_row, target_column)
  for i = #self.available_attack_positions, 1, -1 do
    local position = self.available_attack_positions[i]

    if position.row == target_row and position.column == target_column then
      table.remove(self.available_attack_positions, i)
    end
  end
end

local function remove_adjacent_attack_positions(self, row, column)
  for row_offset = -1, 1 do
    for column_offset = -1, 1 do
      if not(row_offset == 0 and column_offset == 0) then
        local adjacent_row = row + row_offset
        local adjacent_column = column + column_offset

        if is_within_bounds(adjacent_row, adjacent_column) then
          remove_attack_position(self, adjacent_row, adjacent_column)
        end
      end
    end
  end
end

function npc.initialize()
  npc.npc_board = board.create()
  generate_available_attacks(npc)
end

function npc.choose_attack()
  local total_positions = #npc.available_attack_positions

  if total_positions == 0 then
    return false, "No available attacks left."
  end

  local random_index = math.random(1, total_positions)
  local selected_position = npc.available_attack_positions[random_index]

  table.remove(npc.available_attack_positions, random_index)

  return true, selected_position.row, selected_position.column
end

function npc.process_attack_result(row, column, status)
  if status == "hit" then
    remove_adjacent_attack_positions(npc, row, column)
  end
end

return npc
