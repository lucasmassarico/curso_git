local list = {0, 1, 1, 2, 3}

print("First value: " ..list[1])
print("Last value: " ..list[#list])
print("")

list[2] = 8
list[4] = 13

table.insert(list, 5)

for i, value in ipairs(list) do
  print("Value " ..i.. ": " ..value)
end
print("")

local number = 21
table.insert(list, number)
print("New value: " ..list[#list])

number = 34

print("Same value in list: " ..list[#list])
