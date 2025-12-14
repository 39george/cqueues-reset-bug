local argon2 = require("argon2")
local log = require("app.logger")
local models = require("app.models")

-- Login
return function(self)
  if not self.params.password or self.params.password == "" then
    return { status = 401 }
  end
  if not self.params.username or self.params.username == "" then
    return { status = 401 }
  end
  local user = models.Users:find_by_username(self.params.username)
  if user == nil then return { status = 404 } end

  local ok, err = argon2.verify(user.password_hash, self.params.password)
  if err then
    print("failed to verify password")
    return { status = 500 }
  end

  if not ok then
    log:error("The password does not match the supplied hash")
    return { status = 403 }
  end

  self.session.user_id = user.id
  return { redirect_to = "/" }
end
