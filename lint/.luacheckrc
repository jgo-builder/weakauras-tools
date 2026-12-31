-- luacheck config for ForeverAuras / WeakAuras custom code snippets (WoW globals)
std = "lua51"
max_line_length = false
ignore = { "212/event", "212/self" }
read_globals = {
  "issecretvalue", "issecrettable", "canaccessvalue", "UnitExists", "UnitCanAttack", "UnitIsDead",
  "UnitIsDeadOrGhost", "UnitAffectingCombat", "UnitClass", "UnitName", "UnitGUID", "GetTime",
  "GetSpellCooldown", "GetSpellInfo", "IsPlayerSpell", "IsSpellKnown", "GetComboPoints",
  "LibStub", "WeakAuras", "aura_env", "C_Spell", "C_UnitAuras", "C_Traits", "C_Timer", "InCombatLockdown",
}
