  local coordinate = require("core.coordinate")
  local renderer = require("ui.renderer")
  local terminal_ui = require("ui.terminal_ui")
  local GAME_STATES = require("game_states")
  local npc = require("core.npc")

  local battle = {}

  function battle.enter(game)
    print("+----------------------------------+")
    print("|             BATTLE               |")
    print("+----------------------------------+")
    if game.current_turn == "player" then
      print("Turn: You")
    elseif game.current_turn == "npc" then
      print("Turn: NPC")
    end
    print("Your ships alive: " .. game.player_board.ships_alive)
    print("Enemy ships alive: " .. npc.npc_board.ships_alive)
    print()
  end

  function battle.player_turn(game)
    renderer.render_player_battle_board(game.player_board)
    print()
    renderer.render_npc_battle_board(npc.npc_board)
    print()

    io.write("Enter attack coordinate: ")
    local input = io.read()

    local is_valid, error_message, row, column = coordinate.parse_and_validate(input)

    if not is_valid then
      terminal_ui.show_temporary_message(error_message)
      return
    end

    local attacked, status = game.player_attack(row, column)

    if not attacked then
      terminal_ui.show_temporary_message(status)
      return
    end

    if status == "hit" then
      terminal_ui.show_temporary_message("You destroyed an enemy ship!")
    else
      terminal_ui.show_temporary_message("Attack missed.")
    end

    if game.current_state ~= GAME_STATES.GAME_OVER then
      game.switch_turn()
    end
  end

  function battle.npc_turn(game)
    renderer.render_player_battle_board(game.player_board)
    print()
    renderer.render_npc_battle_board(npc.npc_board)
    print()

    local attacked, status = game.npc_attack()

    if not attacked then
      terminal_ui.show_temporary_message(status, 3)
      return
    end

    if status == "hit" then
      terminal_ui.show_temporary_message("The NPC destroyed one of your ships!", 3)
    else
      terminal_ui.show_temporary_message("The NPC missed the attack.", 3)
    end

    if game.current_state ~= GAME_STATES.GAME_OVER then
      game.switch_turn()
    end
  end

  function battle.run(game)
    while game.current_state == GAME_STATES.BATTLE do
      terminal_ui.clear_screen()
      battle.enter(game)

      if game.current_turn == "player" then
        battle.player_turn(game)
      elseif game.current_turn == "npc" then
        battle.npc_turn(game)
      else
        terminal_ui.show_temporary_message("Invalid battle turn state.")
        game.current_state = GAME_STATES.MENU
        return false
      end
    end

    return true
  end

  return battle
