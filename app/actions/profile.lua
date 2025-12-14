local inspect = require("inspect")

-- Profile
return function(self)
  return "Profile page for user: " .. self.user.username
end
