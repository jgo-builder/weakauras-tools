-- Builds an unofficial, talent-aware modified copy of Simonize's Rogue Auras
-- (https://wago.io/NK39Hktel) for ForeverAuras. Original pack by Simonize.
local M = dofile("tests/codec.lua")
local input = arg[1] or ("original/rogue-auras.txt")
local t = M.decode(M.readFile(input))
assert(t.d and t.d.id == "Simonize Forever Rogue Auras" and type(t.c) == "table",
  "input is not Simonize Forever Rogue Auras")
if t.d.semver ~= "1.0.12" then
  io.stderr:write("Warning: these scripts were made for version 1.0.12; input is " ..
    tostring(t.d.semver) .. ". Check the result before importing.\n")
end

local function copy(v)
  if type(v) ~= "table" then return v end
  local r = {}
  for k, x in pairs(v) do r[k] = copy(x) end
  return r
end

local byId = {}
for _, c in ipairs(t.c) do byId[c.id] = c end
byId[t.d.id] = t.d

-- Trait entry IDs (what ForeverAuras' "Talent" load option stores), from the
-- Forever 1.60.1.71619 TraitNodeEntry/TraitDefinition data on wago.tools.
local TALENT = {
  deathMark = 137864,
  hemorrhage = 130477,
  ghostlyStrike = 130483,
  premeditation = 130472,
  preparation = 130475,
  coldBlood = 130444,
  adrenalineRush = 130453,
  bladeFlurry = 130457,
  venom = 130441,
  mutilate = 130438,
}

local changes = {}
local function note(id, text) changes[#changes + 1] = { id = id, text = text } end

-- Talent load: list of {entry=, selected=bool}. All listed must match (AND).
local function setTalentLoad(id, list, label)
  local c = assert(byId[id], id)
  local multi = {}
  for _, e in ipairs(list) do multi[tostring(e.entry)] = e.selected end
  c.load.talent = { multi = multi }
  c.load.use_talent = false
  c.load.talent2, c.load.use_talent2 = nil, nil
  c.load.talent3, c.load.use_talent3 = nil, nil
  note(id, label)
end

-- Existing auras -----------------------------------------------------------
setTalentLoad("Death Mark", { { entry = TALENT.deathMark, selected = true } },
  "Load only while the Death Mark talent (entry 137864) is selected.")
note("Death Mark CD", "Unchanged: already loads only with the Death Mark talent (entry 137864).")
setTalentLoad("Ghostly Strike", { { entry = TALENT.ghostlyStrike, selected = true } },
  "Load only while the Ghostly Strike talent (entry 130483) is selected.")
setTalentLoad("Adrenaline Rush", { { entry = TALENT.adrenalineRush, selected = true } },
  "Load only while the Adrenaline Rush talent (entry 130453) is selected.")
setTalentLoad("Blade Flurry", { { entry = TALENT.bladeFlurry, selected = true } },
  "Load only while the Blade Flurry talent (entry 130457) is selected.")
setTalentLoad("Cold Blood", { { entry = TALENT.coldBlood, selected = true } },
  "Load only while the Cold Blood talent (entry 130444) is selected.")
setTalentLoad("Venom", { { entry = TALENT.venom, selected = true } },
  "Load only while the Venom talent (entry 130441) is selected.")
-- BIG icons stay disabled by default (use_never); talent loads apply if enabled.
setTalentLoad("Premed BIG", { { entry = TALENT.premeditation, selected = true } },
  "Still disabled by default. If enabled, loads only with the Premeditation talent (entry 130472).")
setTalentLoad("Preparation BIG", { { entry = TALENT.preparation, selected = true } },
  "Still disabled by default. If enabled, loads only with the Preparation talent (entry 130475).")
setTalentLoad("Ghostly BIG", { { entry = TALENT.ghostlyStrike, selected = true } },
  "Still disabled by default. If enabled, loads only with the Ghostly Strike talent (entry 130483).")

-- Expiring glow on the existing DoT / SnD trackers --------------------------
local function glowSub()
  return {
    type = "subglow", glow = false, useGlowColor = true, glowColor = { 1, 0.82, 0, 1 },
    glowType = "buttonOverlay", glowLines = 8, glowFrequency = 0.25, glowDuration = 1,
    glowLength = 10, glowThickness = 1, glowScale = 1, glowBorder = false,
    glowXOffset = 0, glowYOffset = 0,
  }
end

local function addExpiringGlow(id, seconds)
  local c = assert(byId[id], id)
  c.subRegions[#c.subRegions + 1] = glowSub()
  local idx = #c.subRegions
  c.conditions = c.conditions or {}
  c.conditions[#c.conditions + 1] = {
    check = { trigger = 1, variable = "faAuraRemaining", op = "<", value = seconds },
    changes = { { property = "sub." .. idx .. ".glow", value = true } },
  }
  note(id, ("Added a glow (off by default) that turns on while the aura has less than %d s left (Remaining Time condition). Load unchanged."):format(seconds))
end
addExpiringGlow("Rupture", 4)
addExpiringGlow("Garrote", 4)
addExpiringGlow("Slice and Dice", 3)

-- New auras ----------------------------------------------------------------
local uidN = 0
local function newUid(tag)
  uidN = uidN + 1
  return ("FQA25" .. tag .. string.format("%03d", uidN)):sub(1, 11)
end

local function addChild(parentId, id)
  local p = byId[parentId]
  p.controlledChildren[#p.controlledChildren + 1] = id
end

local function baseIcon(template, id, uid)
  local c = copy(assert(byId[template], template))
  c.id = id
  c.uid = uid
  c.conditions = {}
  return c
end

local function talentLoad(entries)
  local multi = {}
  for _, e in ipairs(entries) do multi[tostring(e.entry)] = e.selected end
  return {
    class = { multi = {} }, size = { multi = {} }, spec = { multi = {} },
    class_and_spec = { single = 1488 }, use_class_and_spec = true,
    talent = { multi = multi }, use_talent = false,
  }
end

-- Missing reminders: clone of the matching tracker, Show On Missing.
local function missingReminder(template, id, label, load, x, y)
  local c = baseIcon(template, id, newUid("M"))
  local trig = c.triggers[1].trigger
  trig.secretShowOn = "showOnMissing"
  c.parent = "Simonize Forever Rogue Auras"
  c.anchorFrameType = "SCREEN"
  c.xOffset, c.yOffset = x, y
  c.width, c.height = 40, 40
  c.desaturate = true
  c.load = load
  c.load.use_combat = true
  c.load.combat = true
  -- label text under the icon
  c.subRegions[#c.subRegions + 1] = {
    type = "subtext", text_text = label, text_visible = true,
    anchor_point = "OUTER_BOTTOM", text_selfPoint = "AUTO", text_justify = "CENTER",
    anchorXOffset = 0, anchorYOffset = 0, text_anchorXOffset = 0, text_anchorYOffset = 0,
    rotateText = "NONE", text_alpha = 1, text_automaticWidth = "Auto", text_fixedWidth = 64,
    text_color = { 1, 0.3, 0.3, 1 }, text_font = "Friz Quadrata TT", text_fontSize = 12,
    text_fontType = "THICKOUTLINE|SLUG", text_shadowColor = { 0, 0, 0, 1 },
    text_shadowXOffset = 0, text_shadowYOffset = 0, text_wordWrap = "WordWrap",
  }
  t.c[#t.c + 1] = c
  byId[id] = c
  addChild("Simonize Forever Rogue Auras", id)
  return c
end

local hemo = talentLoad({ { entry = TALENT.hemorrhage, selected = true } })
missingReminder("Rupture", "Rupture Missing", "Rupture", copy(hemo), -60, -150)
note("Rupture Missing", "NEW: desaturated Rupture icon with a red 'Rupture' label, shown while in combat and your Rupture is missing from the target. Loads only with the Hemorrhage talent (entry 130477).")
missingReminder("Garrote", "Garrote Missing", "Garrote", copy(hemo), 0, -150)
note("Garrote Missing", "NEW: desaturated Garrote icon with a red 'Garrote' label, shown while in combat and your Garrote is missing from the target. Loads only with the Hemorrhage talent (entry 130477).")
local sndLoad = talentLoad({})
sndLoad.talent, sndLoad.use_talent = { multi = {} }, nil
missingReminder("Slice and Dice", "Slice and Dice Missing", "SnD", sndLoad, 60, -150)
note("Slice and Dice Missing", "NEW: desaturated Slice and Dice icon with a red 'SnD' label, shown while in combat and Slice and Dice is missing. Loads for every rogue build except those with the Death Mark talent, where Simonize says Slice and Dice is not part of the rotation.")
do
  local c = byId["Slice and Dice Missing"]
  c.load.talent = { multi = { [tostring(TALENT.deathMark)] = false } }
  c.load.use_talent = false
end

-- Death Mark ready reminder ------------------------------------------------
local hostileCheck = [=[function(event)
  local secret = issecretvalue or function() return false end
  local okE, exists = pcall(UnitExists, "target")
  if not okE or secret(exists) or not exists then return false end
  local okA, attack = pcall(UnitCanAttack, "player", "target")
  if not okA or secret(attack) or not attack then return false end
  local okD, dead = pcall(UnitIsDead, "target")
  if okD and not secret(dead) and dead then return false end
  return true
end]=]

do
  local c = baseIcon("Death Mark CD", "Use Death Mark", newUid("D"))
  c.parent = "Simonize Forever Rogue Auras"
  c.xOffset, c.yOffset = 185, -261
  c.width, c.height = 50, 50
  c.triggers[1].trigger.genericShowOn = "showOnReady"
  c.triggers[2] = {
    trigger = {
      type = "custom", custom_type = "status", check = "event",
      events = "PLAYER_TARGET_CHANGED PLAYER_REGEN_DISABLED PLAYER_REGEN_ENABLED UNIT_FLAGS PLAYER_ENTERING_WORLD",
      custom = hostileCheck,
      debuffType = "HELPFUL", unit = "target",
    },
    untrigger = {},
  }
  c.triggers.disjunctive = "all"
  c.triggers.activeTriggerMode = 1
  c.subRegions[#c.subRegions + 1] = glowSub()
  local glowIdx = #c.subRegions
  c.subRegions[#c.subRegions + 1] = {
    type = "subtext", text_text = "Death Mark!", text_visible = true,
    anchor_point = "OUTER_TOP", text_selfPoint = "AUTO", text_justify = "CENTER",
    anchorXOffset = 0, anchorYOffset = 0, text_anchorXOffset = 0, text_anchorYOffset = 0,
    rotateText = "NONE", text_alpha = 1, text_automaticWidth = "Auto", text_fixedWidth = 64,
    text_color = { 1, 0.82, 0, 1 }, text_font = "Friz Quadrata TT", text_fontSize = 14,
    text_fontType = "THICKOUTLINE|SLUG", text_shadowColor = { 0, 0, 0, 1 },
    text_shadowXOffset = 0, text_shadowYOffset = 0, text_wordWrap = "WordWrap",
  }
  -- glow whenever shown
  c.subRegions[glowIdx].glow = true
  c.load = talentLoad({ { entry = TALENT.deathMark, selected = true } })
  c.load.use_combat = true
  c.load.combat = true
  t.c[#t.c + 1] = c
  byId[c.id] = c
  addChild("Simonize Forever Rogue Auras", c.id)
  note(c.id, "NEW: Death Mark icon with a glow and a 'Death Mark!' label, shown while Death Mark is off cooldown, you are in combat, and you have a living hostile target. Loads only with the Death Mark talent, in combat.")
end

M.ensureDir("out")
M.ensureDir("work")
local out = M.encode(t)
M.writeFile("out/Simonize-Rogue-Auras-Forever-auto.txt", out)
M.writeFile("work/modified.json", M.toJSON(t, "  ") .. "\n")
print("written", #out, "auras", #t.c + 1)
for _, ch in ipairs(changes) do print(ch.id, "::", ch.text) end
