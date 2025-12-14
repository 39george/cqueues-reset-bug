local cfg = require "lapis.config".get()
local pgmoon = require "pgmoon"
local pg_cfg = assert(cfg.postgres, "missing config.postgres")
local inspect = require "inspect"
local log = require "app.logger"

local host = pg_cfg.host or "127.0.0.1"
local port = pg_cfg.port

do
  local h, p = host:match("^(.+):(%d+)$")
  if h then
    host, port = h, tonumber(p)
  end
end
port = port or 5432

local target_db = assert(pg_cfg.database, "missing postgres.database")

local admin_db = pg_cfg.maintenance_database or "postgres"

local pg = pgmoon.new({
  host = host,
  port = tostring(port),
  user = pg_cfg.user,
  password = pg_cfg.password,
  database = admin_db,
  ssl = pg_cfg.ssl,
  ssl_verify = pg_cfg.ssl_verify,
  ssl_required = pg_cfg.ssl_required,
})

assert(pg:connect())

local exists = assert(
  pg:query(
    "SELECT 1 FROM pg_database WHERE datname = "
      .. pg:escape_literal(target_db)
      .. " LIMIT 1"
  )
)

if #exists == 0 then
  log:info("no database found, creating...")
  local ok, err =
    pg:query("CREATE DATABASE " .. pg:escape_identifier(target_db))
  if not ok then
    if not tostring(err):match("already exists") then error(err) end
  end
  local migrations = require("lapis.db.migrations")
  pcall(function() migrations.create_migrations_table() end)
  pcall(function() migrations.run_migrations(require("app.db.migrations")) end)
  log:info("migrations applied")
else
  log:info("database exists already")
end

pg:disconnect()
