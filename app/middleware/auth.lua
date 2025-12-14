local models = require("app.models")

local function require_auth(handler)
  return function(self, ...)
    if not self.session.user_id then
      return { redirect_to = "/login", status = 401 }
    end

    local user = models.Users:find({ id = self.session.user_id })

    if not user then return { redirect_to = "/login", status = 403 } end

    self.user = user

    if handler == true then
      local route_name = self.route_name
      local module_name = self.app.actions_prefix .. "." .. route_name
      local action = require(module_name)
      return action(self, ...)
    elseif type(handler) == "string" then
      local module_name = self.app.actions_prefix .. "." .. handler
      local action = require(module_name)
      return action(self, ...)
    elseif type(handler) == "function" then
      return handler(self, ...)
    end

    return { status = 500, layout = false }
  end
end

return { require_auth = require_auth }
