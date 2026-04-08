local config = require("config")
local symbols = require("ui.symbols")

local renderer = {}

local function get_column_letter(column)
  return string.char(string.byte("A") + column - 1)
end

local function get_cell_symbol(board_instance, row, column, options)
  options = options or {}

  local attack_status = board_instance.attacked_positions[row .. "," .. column]

  if options.show_attacks and attack_status then
    if attack_status == "hit" then
      return symbols.hit
    elseif attack_status == "miss" then
      return symbols.miss
    end
  end

  if options.show_ships and board_instance:has_ship(row, column) then
    return symbols.ship
  end

  return symbols.water
end

local function render_column_header(board_size)
  io.write("   ")

  for column = 1, board_size do
    io.write(get_column_letter(column) .. " ")
  end

  io.write("\n")
end

local function render_board_rows(board_instance, options)
  for row = 1, board_instance.size do
    io.write(string.format("%2d ", row))

    for column = 1, board_instance.size do
      local cell_symbol = get_cell_symbol(board_instance, row, column, options)
      io.write(cell_symbol .. " ")
    end

    io.write("\n")
  end
end

function renderer.render_player_placement_board(board_instance)
  renderer.render_board(board_instance, {
    title = "Your Board",
    show_ships = true,
    show_attacks = false
  })
end

function renderer.render_player_battle_board(player_board)
  renderer.render_board(player_board, {
    title = "Your board",
    show_ships = true,
    show_attacks = true,
  })
end

function renderer.render_npc_battle_board(npc_board)
  renderer.render_board(npc_board, {
    title = "Opponent's board",
    show_ships = config.DEBUG_NPC_BOATS,
    show_attacks = true,
  })
end

function renderer.render_board(board_instance, options)
  options = options or {}

  if not board_instance then
    print("No board available to render.")
    return
  end

  if options.title then
    print(" " .. options.title)
  end

  render_column_header(board_instance.size)
  render_board_rows(board_instance, options)
end

return renderer