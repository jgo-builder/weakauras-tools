-- ForeverAuras / WeakAuras !WA:2! codec for standalone Lua 5.1
-- Run scripts from the repository root.
-- Set FOREVERAURAS_DIR to the installed ForeverAuras addon folder,
-- or copy the three libraries into libs/ beside README.md.
local addon = os.getenv("FOREVERAURAS_DIR")
if addon and addon ~= "" then
  addon = addon:gsub("[/\\]+$", "")
  dofile(addon .. "/Libs/LibStub/LibStub.lua")
  dofile(addon .. "/Libs/LibDeflate/LibDeflate.lua")
  dofile(addon .. "/Libs/LibSerialize/LibSerialize.lua")
else
  for _, name in ipairs({ "LibStub.lua", "LibDeflate.lua", "LibSerialize.lua" }) do
    local path = "libs/" .. name
    local f = io.open(path, "rb")
    assert(f, "Missing " .. path .. ". See README.md for setup.")
    f:close()
    dofile(path)
  end
end
local LibDeflate = LibStub("LibDeflate")
local LibSerialize = LibStub("LibSerialize")

local M = {}

local windows = package.config:sub(1, 1) == "\\"

function M.ensureDir(path)
  -- Only fixed, repository-relative directory names are passed here.
  if windows then
    os.execute('if not exist "' .. path:gsub("/", "\\") .. '" mkdir "' .. path:gsub("/", "\\") .. '"')
  else
    os.execute("mkdir -p '" .. path .. "'")
  end
end

function M.clearSnippets()
  if windows then
    os.execute('if exist "lint\\snippets" del /q "lint\\snippets\\*.lua"')
  else
    os.execute("rm -f lint/snippets/*.lua")
  end
end

function M.readFile(p)
  local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return s
end
function M.writeFile(p, s)
  local f = assert(io.open(p, "wb")); f:write(s); f:close()
end

function M.decode(str)
  str = str:match("^%s*(.-)%s*$")
  local tag, ver, body = str:match("^!([FW]A):(%d+)!(.+)$")
  assert(tag, "not a !WA:n! string")
  ver = tonumber(ver)
  assert(ver >= 2, "only LibSerialize versions supported")
  local decoded = assert(LibDeflate:DecodeForPrint(body), "decode failed")
  local raw = assert(LibDeflate:DecompressDeflate(decoded), "decompress failed")
  local ok, t = LibSerialize:Deserialize(raw)
  assert(ok, "deserialize failed: " .. tostring(t))
  return t, raw, ver
end

function M.serialize(t)
  return LibSerialize:SerializeEx({ errorOnUnserializableType = false }, t)
end

function M.encode(t)
  local s = M.serialize(t)
  local c = LibDeflate:CompressDeflate(s, { level = 9 })
  return "!WA:2!" .. LibDeflate:EncodeForPrint(c)
end

-- JSON writer that keeps array vs object and records key order isn't needed;
-- we emit objects with sorted keys. Mixed tables become objects with string keys.
local function isArray(t)
  local n = 0
  for k in pairs(t) do
    if type(k) ~= "number" or k % 1 ~= 0 or k < 1 then return false end
    n = n + 1
  end
  return n == #t, n
end
local esc = { ['"'] = '\\"', ['\\'] = '\\\\', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
local function jstr(s)
  return '"' .. s:gsub('[%c"\\]', function(c) return esc[c] or string.format('\\u%04x', c:byte()) end) .. '"'
end
function M.toJSON(v, indent, level)
  indent = indent or ""; level = level or 0
  local tv = type(v)
  if tv == "nil" then return "null" end
  if tv == "boolean" then return tostring(v) end
  if tv == "number" then
    if v ~= v or v == math.huge or v == -math.huge then return jstr(tostring(v)) end
    if v % 1 == 0 and math.abs(v) < 2^53 then return string.format("%d", v) end
    return string.format("%.17g", v)
  end
  if tv == "string" then return jstr(v) end
  if tv ~= "table" then return jstr("<" .. tv .. ">") end
  local nl = indent ~= "" and "\n" or ""
  local pad = indent ~= "" and string.rep(indent, level + 1) or ""
  local endpad = indent ~= "" and string.rep(indent, level) or ""
  local arr = isArray(v)
  local parts = {}
  if arr then
    for i = 1, #v do parts[#parts+1] = pad .. M.toJSON(v[i], indent, level + 1) end
    if #parts == 0 then return "[]" end
    return "[" .. nl .. table.concat(parts, "," .. nl) .. nl .. endpad .. "]"
  else
    local keys = {}
    for k in pairs(v) do keys[#keys+1] = k end
    table.sort(keys, function(a, b)
      if type(a) ~= type(b) then return type(a) < type(b) end
      return a < b
    end)
    for _, k in ipairs(keys) do
      parts[#parts+1] = pad .. jstr(tostring(k)) .. (indent ~= "" and ": " or ":") .. M.toJSON(v[k], indent, level + 1)
    end
    if #parts == 0 then return "{}" end
    return "{" .. nl .. table.concat(parts, "," .. nl) .. nl .. endpad .. "}"
  end
end

return M
