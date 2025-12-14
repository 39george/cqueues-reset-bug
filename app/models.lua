-- src/models.lua
local Model = require("lapis.db.model").Model

local Users = Model:extend("users", {
  timestamp = true,
  constraints = {
    username = function(_self, value)
      if not value or value == "" then
        return "Username is required"
      end
      if #value < 3 then
        return "Username must be at least 3 characters"
      end
    end,
    email = function(_self, value)
      if not value or value == "" then
        return "Email is required"
      end
      if not value:match("^.+@.+%..+$") then
        return "Email format is invalid"
      end
    end,
  },
})

function Users:find_by_email(email)
  return self:find({ email = email })
end

function Users:find_by_username(username)
  return self:find({ username = username })
end

local Requests = Model:extend("requests", {
  constraints = {
    name = function(_self, value)
      if not value or value == "" then
        return "Name is required"
      end
    end,
    phone_number = function(_self, value)
      if not value or value == "" then
        return "Phone number is required"
      end
    end,
  },
})

function Requests:recent(limit)
  limit = limit or 10
  return self:select("order by created_at desc limit ?", limit)
end

function Requests:today()
  return self:select(
    "where DATE(created_at) = CURRENT_DATE order by created_at desc"
  )
end

function Requests.count_today()
  local db = require("lapis.db")
  local result = db.query(
    "SELECT COUNT(*) as count FROM requests WHERE DATE(created_at) = CURRENT_DATE"
  )
  return result[1].count or 0
end

return {
  Users = Users,
  Requests = Requests,
}
