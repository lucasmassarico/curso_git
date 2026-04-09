local board = require("core.board")
local npc = require("core.npc")
local ship_placement = require("core.ship_placement")
local config = require("config")
local GAME_STATES = require("game_states")
local placement = require("states.placement")
local menu = require("states.menu")
local game_over = require("states.game_over")
local battle = require("states.battle")

local game = {
  current_state = nil,
  player_board = nil,
  current_turn = nil,
  winner = nil,
  is_running = true
}

local TURN_STATES = {
  PLAYER = "player",
  NPC = "npc"
}

local function perform_attack(target_board, row, column, winner_name)
  local attacked, status = target_board:receive_attack(row, column)

  if not attacked then
    return false, status
  end

  if target_board:all_ships_destroyed() then
    game.current_state = GAME_STATES.GAME_OVER
    game.winner = winner_name
  end

  return true, status
end

function game.initialize()
  game.winner = nil
  game.current_state = GAME_STATES.MENU
  game.current_turn = nil
  game.player_board = nil
  game.is_running = true
end

function game.start_new_match()
  game.player_board = board.create()

  npc.initialize()

  local npc_ok, npc_err = ship_placement.auto_place(npc.npc_board, {
    max_board_attempts = 20,
    debug_enabled = config.DEBUG_SHIP_PLACEMENT,
    debug_prefix = "NPC"
  })

  if not npc_ok then
    return false, npc_err
  end

  local player_ok, player_err = game.randomize_player_board()

  if not player_ok then
    return false, player_err
  end

  game.winner = nil
  game.current_turn = nil
  game.current_state = GAME_STATES.SHIP_PLACEMENT

  return true
end

function game.randomize_player_board()
  local new_board = board.create()

  local ok, err = ship_placement.auto_place(new_board, {
    max_board_attempts = 20,
    debug_enabled = config.DEBUG_SHIP_PLACEMENT,
    debug_prefix = "PLAYER"
  })

  if not ok then
    return false, err
  end

  game.player_board = new_board
  return true
end

function game.decide_first_turn()
  local choice = math.random(1, 2)

  if choice == 1 then
    game.current_turn = TURN_STATES.PLAYER
  else
    game.current_turn = TURN_STATES.NPC
  end
end

function game.switch_turn()
  if game.current_turn == TURN_STATES.PLAYER then
    game.current_turn = TURN_STATES.NPC
  else
    game.current_turn = TURN_STATES.PLAYER
  end
end

function game.player_attack(row, column)
  return perform_attack(npc.npc_board, row, column, TURN_STATES.PLAYER)
end

function game.npc_attack()
  local can_attack, row_or_error, column = npc.choose_attack()

  if not can_attack then
    return false, row_or_error
  end

  local attacked, status = perform_attack(game.player_board, row_or_error, column, TURN_STATES.NPC)

  if not attacked then
    return false, status
  end

  npc.process_attack_result(row_or_error, column, status)

  return true, status
end

function game.set_state(new_state)
  game.current_state = new_state
end

function game.update()
  if game.current_state == GAME_STATES.MENU then
    menu.run(game)
  elseif game.current_state == GAME_STATES.SHIP_PLACEMENT then
    placement.run(game)
  elseif game.current_state == GAME_STATES.BATTLE then
    battle.run(game)
  elseif game.current_state == GAME_STATES.GAME_OVER then
    game_over.run(game)
  end
end

function game.run()
  while game.is_running do
    game.update()
  end
end

return game
