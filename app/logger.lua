local maple = require("maple")

local colorFormatter = require("maple.formatters.colors")
local consoleTransport = require("maple.transports.console")
local fileTransport = require("maple.transports.file")
local simpleFormatter = require("maple.formatters.simple")

local logger = maple.createLogger({
  formatters = { colorFormatter(), simpleFormatter() },
  transports = {
    consoleTransport({ destination = "stderr" }),
    fileTransport({ filepath = "app.log" }),
  },
})

maple.defaultLogger = logger
return maple
