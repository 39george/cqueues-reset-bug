local config = require("lapis.config")

config("development", {
  port = 8080,
  server = "cqueues",
  code_cache = "off",
  num_workers = "1",
  redis = {
    password = "admin",
    host = "127.0.0.1",
    port = "6379",
  },
  postgres = {
    host = "127.0.0.1",
    password = "admin",
    user = "postgres",
    database = "valdai3ndfl",
    socket_type = "cqueues",
  },
})

config("production", {
  port = 8080,
  server = "cqueues",
  code_cache = "on",
  num_workers = 4,
  postgres = {
    host = "127.0.0.1",
    password = "admin",
    user = "postgres",
    database = "valdai3ndfl",
    socket_type = "cqueues",
  },
})
