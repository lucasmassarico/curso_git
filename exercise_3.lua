function format_text(value)
  return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower())
end


while true do
  io.write("Enter an email address: ")
  local read_input = io.read()

  if read_input == nil then
    break
  end
  
  local email = format_text(read_input)

  local user, domain = email:match("^([^@%s]+)@([^@%s]+)$")

  if user and domain then
    print("Email address is valid.")
    print("User: " ..user)
    print("Provider: " ..domain)
    print("Email: " ..email)
  else
    print("Invalid email address. Please try again.")
  end
  print("")
end
