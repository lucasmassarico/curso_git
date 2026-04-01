local matrix = {
  {".", ".", "."},
  {".", ".", "."},
  {".", ".", "."}
}

local player = {
  name = "Player 1",
  pos_x = 2,
  pos_y = 2,
}
matrix[player.pos_y][player.pos_x] = "P"

function clear_position(y, x)
  matrix[y][x] = "."
end

function move_player(direction)
  clear_position(player.pos_y, player.pos_x)

  if direction == "up" then
    player.pos_y = player.pos_y - 1
  elseif direction == "down" then
    player.pos_y = player.pos_y + 1
  elseif direction == "left" then
    player.pos_x = player.pos_x - 1
  elseif direction == "right" then
    player.pos_x = player.pos_x + 1
  end

  matrix[player.pos_y][player.pos_x] = "P"
end

function print_matrix(print_arrow)
  for _, value in ipairs(matrix) do
    for _, cell in ipairs(value) do
      io.write(cell .. " ")
    end
    print()
  end

  if print_arrow then
    print("\n  \\/")
  end
end

print_matrix(true)
move_player("up")

print_matrix(true)
move_player("right")

print_matrix()
