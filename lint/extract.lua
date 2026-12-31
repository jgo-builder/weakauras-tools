-- Extracts every custom Lua snippet from an import string into lint/snippets/
local M = dofile("tests/codec.lua")
local src = arg[1] or "out/Simonize-Rogue-Auras-Forever-auto.txt"
local outdir = "lint/snippets"
M.ensureDir(outdir)
M.clearSnippets()
local t = M.decode(M.readFile(src))
local n = 0
local codeKeys = { custom = true, customDuration = true, customName = true, customIcon = true, customTexture = true,
  customStacks = true, customVariables = true, customTriggerLogic = true, customOnLoad = true, customOnUnload = true,
  customText = true }
local function safe(s) return (s:gsub("[^%w]+", "_")) end
local function walk(v, path, aura)
  if type(v) ~= "table" then return end
  for k, x in pairs(v) do
    local p = path .. "." .. tostring(k)
    if type(x) == "string" and (codeKeys[k] or (type(k) == "string" and k:match("^customOverlay%d"))) and x:match("%S") then
      n = n + 1
      local body = x
      -- WA wraps these as "return <code>"; functions are stored as "function(...) ... end"
      M.writeFile(outdir .. "/" .. string.format("%02d_", n) .. safe(aura) .. "_" .. safe(p) .. ".lua", "return " .. body .. "\n")
    elseif type(x) == "table" then
      walk(x, p, aura)
    end
  end
  -- condition custom checks / changes and animation custom
end
walk(t.d, "d", t.d.id)
for _, c in ipairs(t.c) do walk(c, "c", c.id) end
-- actions custom code
local function actions(c)
  for _, phase in pairs(c.actions or {}) do
    if type(phase) == "table" and type(phase.custom) == "string" and phase.custom:match("%S") then
      n = n + 1
      M.writeFile(outdir .. "/" .. string.format("%02d_", n) .. safe(c.id) .. "_action.lua", phase.custom .. "\n")
    end
  end
end
actions(t.d)
for _, c in ipairs(t.c) do actions(c) end
print("snippets", n)
