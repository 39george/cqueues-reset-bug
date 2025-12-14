local schema = assert(require("lapis.db.schema"))
local types = schema.types
local db = assert(require("lapis.db"))

return {
  [1765024256] = function()
    schema.create_table("users", {
      { "id", types.serial },
      { "username", types.varchar },
      { "email", types.varchar },
      { "password_hash", types.varchar },
      {
        "created_at",
        types.time({ timezone = true, default = db.raw("CURRENT_TIMESTAMP") }),
      },
      {
        "updated_at",
        types.time({ timezone = true, default = db.raw("CURRENT_TIMESTAMP") }),
      },
      "PRIMARY KEY (id)",
    })
  end,
  [1765039490] = function()
    schema.create_table("requests", {
      { "id", types.serial },
      { "name", types.varchar },
      { "phone_number", types.varchar },
      {
        "created_at",
        types.time({ timezone = true, default = db.raw("CURRENT_TIMESTAMP") }),
      },
      "PRIMARY KEY (id)",
    })
  end,
  [1765703351] = function()
    schema.add_column("requests", "text", "character varying(1000) NOT NULL")
  end,
}
