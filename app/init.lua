local auth = require("app.middleware.auth")
local config = require("lapis.config").get()
local lapis = require("lapis")
local static = require("app.static")

local app = lapis.Application()
app.actions_prefix = "app.actions"

local log = require("app.logger")
log:info("server starting")
require("app.db.ensure")

local serve_any_static = static.serve_dir("static", {
  precompressed = true,
  cache_seconds = 86400,
})

local serve_spa_index = static.serve_path("static/index.html", {
  precompressed = true,
  cache_seconds = 60, -- обычно index лучше кэшировать меньше
})

function app:handle_404()
  -- не ломаем API/POST и т.п.
  if self.req.cmd_mth ~= "GET" then return { status = 404, "Not Found" } end

  local path = (self.req.parsed_url and self.req.parsed_url.path) or "/"
  -- если хочешь исключить API:
  -- if path:match("^/api/") then return { status = 404, "Not Found" } end

  -- 1) пробуем отдать реальный файл (например /assets/app.js)
  self.params = self.params or {}
  self.params.splat = path:gsub("^/", "") -- важно: без ведущего /

  if self.params.splat ~= "" then
    local res = serve_any_static(self)
    -- если файл найден — вернём его
    if res and res.status ~= 404 then return res end
  end

  -- 2) иначе SPA fallback
  return serve_spa_index(self)
end

-- Open routes
app:get("index", "/", function(self) return serve_spa_index(self) end)
app:get("login", "/login", "login")
app:post("request", "/request", "send_request")

-- Protected routes (требуют аутентификации)
app:get("profile", "/profile", auth.require_auth(true)) -- actions.profile
app:get("requests", "/requests", auth.require_auth("requests")) -- actions.dashboard

-- Development only
if config._name == "development" then
  app:get(
    "/docs",
    function(_self) return { redirect_to = "/docs/index.html" } end
  )

  app:get("/docs/index.html", function(self)
    self.app.layout = false
    local file_path = "static/api.html"

    local file = io.open(file_path, "rb")
    if not file then
      return { status = 404, layout = false, "File not found" }
    end
    local content = file:read("*all")
    file:close()

    self.res.headers["Content-Type"] = "text/html"
    return content
  end)
end

return app
