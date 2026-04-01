local health = 100
local defense = 15

for i=1, 5, 1 do
  local damage = math.random(10, 30)

  local final_damage = damage - defense

  if final_damage < 0 then
    final_damage = 0
  end

  if final_damage > 20 then
    print("Critical hit! You took " .. final_damage .. " damage.")
  end

  health = health - final_damage

  if health <= 0 then
    print("You have been defeated!")
    break
  end
end

if health > 0 then
  print("You survived with " .. health .. " health remaining.")
end
