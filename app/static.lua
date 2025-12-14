-- static.lua
local ok_mimetypes, mimetypes = pcall(require, "mimetypes")
local ok_lfs, lfs = pcall(require, "lfs")
local log = require("app.logger")

local function guess_type(path)
  if ok_mimetypes and mimetypes.guess_type then
    return mimetypes.guess_type(path) or "application/octet-stream"
  end

  local ext = path:match("%.([%w]+)$")
  local map = {
    html = "text/html; charset=utf-8",
    css = "text/css; charset=utf-8",
    js = "application/javascript; charset=utf-8",
    json = "application/json; charset=utf-8",
    svg = "image/svg+xml",
    png = "image/png",
    jpg = "image/jpeg",
    jpeg = "image/jpeg",
    webp = "image/webp",
    ico = "image/x-icon",
    txt = "text/plain; charset=utf-8",
    wasm = "application/wasm",
  }
  return map[ext] or "application/octet-stream"
end

local function sanitize(rel)
  rel = (rel or ""):gsub("\\", "/")
  rel = rel:gsub("^/+", "") -- убираем ведущие /
  rel = rel:gsub("%z", "") -- no NUL byte
  if rel:find("%.%.", 1, true) then -- простая защита от traversal
    return nil
  end
  return rel
end

local function file_read_all(path)
  log:infoF("file path %s", path)
  local f = io.open(path, "rb")
  if not f then
    log:errorF("failed to read file: %s", f or "nil")
    return nil
  end
  local data = f:read("*all")
  f:close()
  return data
end

local function stat(path)
  if not ok_lfs then return nil end
  return lfs.attributes(path) -- size, modification, mode, etc
end

local function make_etag(st)
  if not st or not st.size or not st.modification then return nil end
  -- слабый ETag: размер + mtime
  return string.format('W/"%x-%x"', st.size, st.modification)
end

local function serve_path(full_path, opts)
  opts = opts or {}
  local cache_seconds = opts.cache_seconds or 3600
  local precompressed = opts.precompressed or false

  return function(self)
    local method = (self.req and self.req.method) or "GET"
    if method ~= "GET" and method ~= "HEAD" then
      return { status = 405, layout = false, "Method Not Allowed" }
    end

    local chosen_path = full_path
    local encoding

    if precompressed then
      local ae = (self.req.headers["accept-encoding"] or ""):lower()
      if ae:find("br", 1, true) then
        local br = full_path .. ".br"
        if io.open(br, "rb") then
          encoding, chosen_path = "br", br
        end
      end
      if not encoding and ae:find("gzip", 1, true) then
        local gz = full_path .. ".gz"
        if io.open(gz, "rb") then
          encoding, chosen_path = "gzip", gz
        end
      end
      if encoding then
        self.res.headers["Vary"] = "Accept-Encoding"
        self.res.headers["Content-Encoding"] = encoding
      end
    end

    local st = stat(chosen_path)
    local etag = make_etag(st)
    if etag and self.req.headers["if-none-match"] == etag then
      self.res.headers["ETag"] = etag
      self.res.headers["Cache-Control"] = ("public, max-age=%d"):format(
        cache_seconds
      )
      return { status = 304, layout = false }
    end

    local body = file_read_all(chosen_path)
    if not body then return { status = 404, layout = false, "Not Found" } end

    local ctype_base = chosen_path:gsub("%.br$", ""):gsub("%.gz$", "")
    self.res.headers["Content-Type"] = guess_type(ctype_base)
    self.res.headers["Cache-Control"] = ("public, max-age=%d"):format(
      cache_seconds
    )
    self.res.headers["X-Content-Type-Options"] = "nosniff"
    if etag then self.res.headers["ETag"] = etag end

    if method == "HEAD" then return { status = 200, layout = false } end

    return { status = 200, layout = false, body }
  end
end

local function serve_dir(root, opts)
  opts = opts or {}
  local index = opts.index or "index.html"

  return function(self)
    local rel = sanitize(self.params.splat)
    if not rel then return { status = 400, layout = false, "Bad path" } end

    if rel == "" or rel:sub(-1) == "/" then rel = rel .. index end

    -- по желанию можно запретить dotfiles
    if opts.forbid_dotfiles ~= false and rel:match("/%.") then
      return { status = 404, layout = false }
    end

    return serve_path(root .. "/" .. rel, opts)(self)
  end
end

return {
  serve_path = serve_path, -- конкретный файл
  serve_dir = serve_dir, -- директория как /static/*
}
