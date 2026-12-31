-- Headless test: which auras of the modified pack load for each of Simonize's builds.
-- Models ForeverAuras 1.4.85 load evaluation for the options this pack uses:
--   use_never, class_and_spec (single 1488 = Rogue), talent/talent2/talent3 (multi,
--   tristate, AND inside one option, OR across the three), use_combat (optional).
-- Also checks the custom hostile-target function of "Use Death Mark" with stub APIs.
local ROOT = ""
local M = dofile(ROOT .. "tests/codec.lua")
local B = dofile(ROOT .. "tests/builds.lua")
local packPath = arg[1] or (ROOT .. "out/Simonize-Rogue-Auras-Forever-auto.txt")
local t = M.decode(M.readFile(packPath))

local pass, fail = 0, 0
local function check(cond, msg)
  if cond then pass = pass + 1 else fail = fail + 1; print("FAIL: " .. msg) end
end

local auras = {}
auras[#auras + 1] = t.d
for _, c in ipairs(t.c) do auras[#auras + 1] = c end
local byId = {}
for _, a in ipairs(auras) do byId[a.id] = a end

local function talentOption(load, key, selected)
  local use = load["use_" .. key]
  local opt = load[key]
  if use == true and opt and opt.single ~= nil then
    return selected[tonumber(opt.single)] == true
  end
  if use == false and opt and opt.multi then
    local any = false
    for k, positive in pairs(opt.multi) do
      any = true
      local has = selected[tonumber(k)] == true
      if positive and not has then return false end
      if not positive and has then return false end
    end
    return any
  end
  return nil -- option not used
end

-- inCombat: nil means ignore the combat load (report "would load in combat")
local function loads(a, selected, classSpec, inCombat)
  if a.controlledChildren then return nil end -- groups have no load conditions
  local load = a.load or {}
  if load.use_never == true then return false end
  if load.use_class_and_spec == true then
    if (load.class_and_spec and load.class_and_spec.single) ~= classSpec then return false end
  elseif load.use_class_and_spec == false then
    local m = load.class_and_spec and load.class_and_spec.multi or {}
    if not m[classSpec] then return false end
  end
  local ors, used = false, false
  for _, key in ipairs({ "talent", "talent2", "talent3" }) do
    local r = talentOption(load, key, selected)
    if r ~= nil then used = true; if r then ors = true end end
  end
  if used and not ors then return false end
  if inCombat ~= nil and load.use_combat ~= nil then
    if (load.combat == true) ~= inCombat then return false end
  end
  return true
end

local function entriesOf(build)
  local sel = {}
  for name, rank in pairs(build.talents) do
    local e = B.entries[name]
    assert(e, "no entry id for " .. name)
    if rank > 0 then sel[e] = true end
  end
  return sel
end

-- Expected loads per build. "on" = loaded (combat-only auras: loaded while in combat).
local DM, HEMO = "Death Mark", "Hemorrhage"
local function has(build, talent) return (build.talents[talent] or 0) > 0 end

local matrix = {}
local header = { "Aura" }
for _, b in ipairs(B.builds) do header[#header + 1] = b.name end
matrix[#matrix + 1] = header

local watch = {
  "Death Mark", "Death Mark CD", "Use Death Mark", "Rupture", "Garrote", "Rupture Missing", "Garrote Missing",
  "Slice and Dice", "Slice and Dice Missing", "Ghostly Strike", "Adrenaline Rush", "Blade Flurry", "Cold Blood",
  "Venom", "Shank", "Evasion", "Expose Armor", "Sprint", "Simonize Rogue Energy",
}
for _, id in ipairs(watch) do check(byId[id] ~= nil, "aura exists: " .. id) end

for _, b in ipairs(B.builds) do
  local sel = entriesOf(b)
  local dm, hemo = has(b, DM), has(b, HEMO)
  local expect = {
    ["Death Mark"] = dm, ["Death Mark CD"] = dm, ["Use Death Mark"] = dm,
    ["Rupture Missing"] = hemo, ["Garrote Missing"] = hemo,
    ["Rupture"] = true, ["Garrote"] = true, ["Slice and Dice"] = true,
    ["Slice and Dice Missing"] = not dm,
    ["Ghostly Strike"] = has(b, "Ghostly Strike"),
    ["Adrenaline Rush"] = has(b, "Adrenaline Rush"),
    ["Blade Flurry"] = has(b, "Blade Flurry"),
    ["Cold Blood"] = has(b, "Cold Blood"),
    ["Venom"] = has(b, "Venom"),
    ["Shank"] = true, ["Evasion"] = true, ["Expose Armor"] = true, ["Sprint"] = true,
    ["Simonize Rogue Energy"] = true,
  }
  for id, want in pairs(expect) do
    local got = loads(byId[id], sel, 1488, true)
    check(got == want, ("%s / %s: expected %s, got %s"):format(b.name, id, tostring(want), tostring(got)))
  end
  -- combat-only reminders must not load out of combat
  for _, id in ipairs({ "Use Death Mark", "Rupture Missing", "Garrote Missing", "Slice and Dice Missing" }) do
    check(loads(byId[id], sel, 1488, false) == false, b.name .. " / " .. id .. " hidden out of combat")
  end
  -- disabled-by-default auras stay disabled
  for _, id in ipairs({ "Thistle Tea BIG", "Preparation BIG", "Evasion BIG", "Premed BIG", "Ghostly BIG",
      "Food Buff", "Camp Rested XP", "Combo Point Circle 1" }) do
    check(loads(byId[id], sel, 1488, true) == false, b.name .. " / " .. id .. " stays disabled")
  end
  -- non-rogue never loads rogue auras
  check(loads(byId["Slice and Dice"], sel, 1489, true) == false, b.name .. " / non-rogue excluded")
end

-- Build classification (reporting only): signature talents
local function classify(b)
  if has(b, DM) then
    if has(b, "Riposte") then return "Subtlety Solo Dungeon Farming" end
    return "Subtlety Hemorrhage 12/8/31"
  end
  if has(b, "Hemorrhage") then
    if has(b, "Cold Blood") then return "Assassination Hemorrhage 28/2/21" end
    return "Subtlety Ambush leveling"
  end
  if has(b, "Mutilate") then
    if has(b, "Seal Fate") and (b.talents["Seal Fate"] or 0) >= 3 and has(b, "Vile Poisons") then return "Assassination Mutilate 31/20/0" end
    return "Assassination leveling"
  end
  if has(b, "Venom") then return "Combat Sinister Strike Venom 21/30/0" end
  if has(b, "Adrenaline Rush") then
    if has(b, "Cold Blood") then
      if has(b, "Riposte") then return "Combat leveling" end
      return "Combat Sinister Strike 16/35/0"
    end
    return "Combat Backstab 13/33/5"
  end
  return "generic"
end
for _, b in ipairs(B.builds) do
  check(classify(b) == b.name, "classify " .. b.name .. " -> " .. classify(b))
end
check(classify({ talents = {} }) == "generic", "no talents -> generic")
check(classify({ talents = { ["Malice"] = 5 } }) == "generic", "partial talents -> generic")

-- Matrix
for _, id in ipairs(watch) do
  local row = { id }
  for _, b in ipairs(B.builds) do
    local a = byId[id]
    local r = loads(a, entriesOf(b), 1488, true)
    local s = r and "on" or "-"
    if r and a.load and a.load.use_combat then s = "combat" end
    row[#row + 1] = s
  end
  matrix[#matrix + 1] = row
end
local lines = {}
for _, row in ipairs(matrix) do lines[#lines + 1] = "| " .. table.concat(row, " | ") .. " |" end
local sep = {}
for i = 1, #header do sep[i] = "---" end
table.insert(lines, 2, "| " .. table.concat(sep, " | ") .. " |")
M.writeFile(ROOT .. "tests/load-matrix.md", table.concat(lines, "\n") .. "\n")

-- Custom code of "Use Death Mark": hostile target check
local udm = byId["Use Death Mark"]
local code = udm and udm.triggers[2] and udm.triggers[2].trigger.custom
check(code ~= nil, "Use Death Mark has custom hostile-target trigger")
if code then
  local fn = assert(loadstring("return " .. code))()
  local state = {}
  local env = {
    pcall = pcall,
    issecretvalue = function(v) return type(v) == "table" and v.secret == true end,
    UnitExists = function() return state.exists end,
    UnitCanAttack = function() return state.attack end,
    UnitIsDead = function() return state.dead end,
  }
  setfenv(fn, env)
  local SECRET = { secret = true }
  local cases = {
    { "hostile target", { exists = true, attack = true, dead = false }, true },
    { "no target", { exists = false, attack = false, dead = false }, false },
    { "friendly target", { exists = true, attack = false, dead = false }, false },
    { "dead target", { exists = true, attack = true, dead = true }, false },
    { "secret exists", { exists = SECRET, attack = true, dead = false }, false },
    { "secret attack", { exists = true, attack = SECRET, dead = false }, false },
    { "secret dead flag", { exists = true, attack = true, dead = SECRET }, true },
  }
  for _, c in ipairs(cases) do
    state = c[2]
    local ok, r = pcall(fn, "PLAYER_TARGET_CHANGED")
    check(ok and (r == true) == c[3], "hostile check: " .. c[1] .. " -> " .. tostring(r))
  end
  -- API errors are swallowed by pcall
  env.UnitExists = function() error("blocked") end
  local ok, r = pcall(fn, "x")
  check(ok and r == false, "hostile check: API error -> false")
  check(udm.triggers.disjunctive == "all", "Use Death Mark requires all triggers")
  check(udm.triggers[1].trigger.genericShowOn == "showOnReady", "Use Death Mark shows when ready")
end

-- Missing reminders use Show On Missing, expiring glows exist
for _, id in ipairs({ "Rupture Missing", "Garrote Missing", "Slice and Dice Missing" }) do
  check(byId[id].triggers[1].trigger.secretShowOn == "showOnMissing", id .. " uses Show On Missing")
end
for _, id in ipairs({ "Rupture", "Garrote", "Slice and Dice" }) do
  local found = false
  for _, cond in ipairs(byId[id].conditions or {}) do
    if cond.check and cond.check.variable == "faAuraRemaining" then found = true end
  end
  check(found, id .. " has expiring glow condition")
end

print(("tests: %d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
