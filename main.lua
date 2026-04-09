local game = require("core.game")

local function seed_random()
  math.randomseed(os.time())
end

seed_random()
game.initialize()
game.run()
