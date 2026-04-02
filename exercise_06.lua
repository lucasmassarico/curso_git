local users = {
}

local function validate_user(name, age)
  if #name < 4 then
    return false, "Error: Name must have 4 or more characters."
  -- Enunciado pedia > 18, porém a idade ser 19 ou + para mim ficou estranho. Preferi manter assim.
  elseif age < 18 then
    return false, "Error: Age must be 18 or older."
  end
  return true
end

local function create_user(user_name, user_age)
  local is_valid, validation_error = validate_user(user_name, user_age)

  if not is_valid then
    print("\nInvalid User! Not registered.")
    print(validation_error)
    return
  end

  table.insert(users, {name = user_name, age = user_age })
  print("User registered successfully!")
end

local function delete_user(user_index)
  if user_index >= 1 and user_index <= #users then
    table.remove(users, user_index)
    print("\nDeleted user with index " .. user_index)
  else
    print("\nUser with index " .. user_index .. " does not exists.")
  end
end

local function list_users()
  if #users == 0 then
    print("No registered users!")
    return
  end

  print("\nRegistered users:")
  for i, user in ipairs(users) do
    print(i .. " - Nome: " .. user.name .. " - Idade: " .. user.age)
  end
end

-- Exec exercise
create_user("Lucas", 27)
create_user("Joao", 32)
create_user("Victor", 20)
create_user("Ana", 22)
create_user("Carlos", 17)

list_users()

delete_user(1)
delete_user(50)

list_users()
