local with_params = require("lapis.validate").with_params
local json_params = require("lapis.application").json_params
local types = require("lapis.validate.types")
local capture_errors_json = require("lapis.application").capture_errors_json
-- local inspect = require("inspect")

local models = require("app.models")

local RequestSchema = types.params_shape({
  {
    "text",
    types.limited_text(1000),
    label = "text",
  },
  {
    "name",
    types.trimmed_text + types.limited_text(100),
    label = "name",
  },
  {
    "phone_number",
    types.string + types.limited_text(50),
    label = "phone_number",
  },
})

return capture_errors_json({
  json_params(with_params(RequestSchema, function(_self, params)
    local request, err = models.Requests:create({
      text = params.text,
      name = params.name,
      phone_number = params.phone_number,
    })

    if err then print(err) end

    return {
      json = {
        success = true,
        request_id = request.id,
      },
      status = 201,
    }
  end)),
  on_error = function(self)
    return { json = { errors = self.errors }, status = 400 }
  end,
})
