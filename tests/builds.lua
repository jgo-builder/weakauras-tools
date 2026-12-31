-- Simonize's 10 rogue builds, decoded from the talent links he shared in his Discord.
-- The builds are Simonize's; they are included here only as test fixtures.
-- Talent keys are Forever trait ENTRY ids (what ForeverAuras' Talent load option stores).
-- Sources: wowhead Forever talent-calc links (leveling + solo farming) and
-- wowsims forever links (max-level builds), decoded Dec 30, 2026.
return {
  entries = {
    ["Adrenaline Rush"] = 130453, ["Aggression"] = 130459, ["Blade Flurry"] = 130457,
    ["Composure"] = 130488, ["Coup de Grace"] = 130437, ["Deflection"] = 130467,
    ["Dual Wield Specialization"] = 141297, ["Efficient Strikes"] = 130470, ["Endurance"] = 130465,
    ["Flash of Steel"] = 130469, ["Flawless Execution"] = 133482, ["Hack and Slash"] = 130456,
    ["Improved Kick"] = 130462, ["Improved Sprint"] = 130461, ["Lightning Reflexes"] = 140697,
    ["Precision"] = 130466, ["Puncturing Wounds"] = 130448, ["Riposte"] = 130464,
    ["Weapon Expertise"] = 130455,
    ["Blood Splatter"] = 130447, ["Cold Blood"] = 130444, ["Improved Expose Armor"] = 130446,
    ["Improved Gouge"] = 130471, ["Improved Kidney Shot"] = 130440, ["Improved Poisons"] = 130442,
    ["Improved Slice and Dice"] = 130468, ["Lethality"] = 130445, ["Malice"] = 130451,
    ["Mutilate"] = 130438, ["Relentless Strikes"] = 141295, ["Remorseless Attacks"] = 130452,
    ["Ruthlessness"] = 130450, ["Seal Fate"] = 130439, ["Venom"] = 130441, ["Vigor"] = 130449,
    ["Vile Poisons"] = 130443,
    ["Boot Knife"] = 130479, ["Camouflage"] = 130485, ["Death Mark"] = 137864,
    ["Dirty Deeds"] = 130474, ["Dirty Tricks"] = 130486, ["Elusiveness"] = 130482,
    ["Ghostly Strike"] = 130483, ["Heightened Senses"] = 130476, ["Hemorrhage"] = 130477,
    ["Improved Ambush"] = 130478, ["Initiative"] = 130484, ["Master of Deception"] = 130490,
    ["Opportunity"] = 130489, ["Premeditation"] = 130472, ["Preparation"] = 130475,
    ["Quick Getaway"] = 137865, ["Serrated Blades"] = 130481, ["Setup"] = 130480,
  },
  builds = {
    { name = "Combat leveling", talents = {
      ["Remorseless Attacks"] = 2, ["Malice"] = 5, ["Ruthlessness"] = 1, ["Improved Slice and Dice"] = 3,
      ["Vigor"] = 2, ["Lethality"] = 2, ["Cold Blood"] = 1, ["Coup de Grace"] = 3, ["Efficient Strikes"] = 2,
      ["Deflection"] = 3, ["Precision"] = 3, ["Endurance"] = 1, ["Riposte"] = 1, ["Composure"] = 2,
      ["Flawless Execution"] = 1, ["Weapon Expertise"] = 2, ["Aggression"] = 3,
      ["Dual Wield Specialization"] = 2, ["Blade Flurry"] = 1, ["Hack and Slash"] = 5,
      ["Flash of Steel"] = 5, ["Adrenaline Rush"] = 1 } },
    { name = "Subtlety Ambush leveling", talents = {
      ["Remorseless Attacks"] = 2, ["Coup de Grace"] = 3, ["Efficient Strikes"] = 2, ["Deflection"] = 3,
      ["Precision"] = 3, ["Endurance"] = 2, ["Riposte"] = 1, ["Composure"] = 2, ["Flawless Execution"] = 1,
      ["Weapon Expertise"] = 2, ["Aggression"] = 1, ["Dual Wield Specialization"] = 2, ["Blade Flurry"] = 1,
      ["Hack and Slash"] = 2, ["Flash of Steel"] = 2, ["Master of Deception"] = 2, ["Opportunity"] = 5,
      ["Camouflage"] = 2, ["Improved Ambush"] = 3, ["Initiative"] = 3, ["Premeditation"] = 1,
      ["Serrated Blades"] = 3, ["Ghostly Strike"] = 1, ["Preparation"] = 1, ["Hemorrhage"] = 1 } },
    { name = "Assassination leveling", talents = {
      ["Malice"] = 5, ["Ruthlessness"] = 3, ["Improved Slice and Dice"] = 3, ["Vigor"] = 1,
      ["Blood Splatter"] = 1, ["Lethality"] = 2, ["Cold Blood"] = 1, ["Improved Poisons"] = 5,
      ["Relentless Strikes"] = 5, ["Venom"] = 1, ["Seal Fate"] = 3, ["Mutilate"] = 1,
      ["Coup de Grace"] = 3, ["Lightning Reflexes"] = 2, ["Puncturing Wounds"] = 3, ["Precision"] = 3,
      ["Endurance"] = 2, ["Composure"] = 2, ["Opportunity"] = 5 } },
    { name = "Combat Sinister Strike 16/35/0", talents = {
      ["Malice"] = 5, ["Ruthlessness"] = 3, ["Improved Slice and Dice"] = 3, ["Vigor"] = 2,
      ["Lethality"] = 2, ["Cold Blood"] = 1, ["Coup de Grace"] = 3, ["Efficient Strikes"] = 2,
      ["Deflection"] = 1, ["Precision"] = 3, ["Improved Sprint"] = 2, ["Endurance"] = 2, ["Composure"] = 2,
      ["Flawless Execution"] = 1, ["Weapon Expertise"] = 2, ["Aggression"] = 3,
      ["Dual Wield Specialization"] = 2, ["Blade Flurry"] = 1, ["Hack and Slash"] = 5,
      ["Flash of Steel"] = 5, ["Adrenaline Rush"] = 1 } },
    { name = "Combat Sinister Strike Venom 21/30/0", talents = {
      ["Malice"] = 5, ["Ruthlessness"] = 3, ["Improved Slice and Dice"] = 3, ["Vigor"] = 2,
      ["Lethality"] = 2, ["Vile Poisons"] = 2, ["Cold Blood"] = 1, ["Improved Poisons"] = 2, ["Venom"] = 1,
      ["Coup de Grace"] = 3, ["Efficient Strikes"] = 2, ["Deflection"] = 1, ["Precision"] = 3,
      ["Improved Sprint"] = 2, ["Endurance"] = 2, ["Composure"] = 2, ["Flawless Execution"] = 1,
      ["Weapon Expertise"] = 2, ["Aggression"] = 3, ["Dual Wield Specialization"] = 2, ["Blade Flurry"] = 1,
      ["Hack and Slash"] = 1, ["Flash of Steel"] = 5 } },
    { name = "Assassination Hemorrhage 28/2/21", talents = {
      ["Malice"] = 5, ["Ruthlessness"] = 3, ["Improved Slice and Dice"] = 3, ["Vigor"] = 1,
      ["Blood Splatter"] = 1, ["Lethality"] = 2, ["Vile Poisons"] = 3, ["Cold Blood"] = 1,
      ["Improved Poisons"] = 1, ["Relentless Strikes"] = 5, ["Venom"] = 1, ["Seal Fate"] = 2,
      ["Efficient Strikes"] = 2, ["Master of Deception"] = 2, ["Opportunity"] = 5, ["Dirty Deeds"] = 2,
      ["Camouflage"] = 3, ["Initiative"] = 3, ["Premeditation"] = 1, ["Serrated Blades"] = 3,
      ["Ghostly Strike"] = 1, ["Hemorrhage"] = 1 } },
    { name = "Combat Backstab 13/33/5", talents = {
      ["Malice"] = 5, ["Ruthlessness"] = 3, ["Improved Slice and Dice"] = 3, ["Lethality"] = 2,
      ["Coup de Grace"] = 3, ["Efficient Strikes"] = 2, ["Puncturing Wounds"] = 3, ["Precision"] = 3,
      ["Endurance"] = 2, ["Composure"] = 2, ["Flawless Execution"] = 1, ["Weapon Expertise"] = 2,
      ["Aggression"] = 2, ["Dual Wield Specialization"] = 2, ["Blade Flurry"] = 1, ["Hack and Slash"] = 4,
      ["Flash of Steel"] = 5, ["Adrenaline Rush"] = 1, ["Opportunity"] = 5 } },
    { name = "Subtlety Hemorrhage 12/8/31", talents = {
      ["Malice"] = 5, ["Ruthlessness"] = 3, ["Improved Slice and Dice"] = 2, ["Blood Splatter"] = 1,
      ["Lethality"] = 1, ["Coup de Grace"] = 3, ["Efficient Strikes"] = 2, ["Precision"] = 3,
      ["Master of Deception"] = 3, ["Opportunity"] = 5, ["Dirty Deeds"] = 2, ["Camouflage"] = 3,
      ["Initiative"] = 3, ["Premeditation"] = 1, ["Serrated Blades"] = 3, ["Elusiveness"] = 2,
      ["Ghostly Strike"] = 1, ["Preparation"] = 1, ["Hemorrhage"] = 1, ["Boot Knife"] = 5,
      ["Death Mark"] = 1 } },
    { name = "Assassination Mutilate 31/20/0", talents = {
      ["Malice"] = 5, ["Ruthlessness"] = 3, ["Improved Slice and Dice"] = 3, ["Vigor"] = 2,
      ["Lethality"] = 2, ["Vile Poisons"] = 3, ["Cold Blood"] = 1, ["Improved Poisons"] = 2,
      ["Relentless Strikes"] = 5, ["Venom"] = 1, ["Seal Fate"] = 3, ["Mutilate"] = 1,
      ["Coup de Grace"] = 3, ["Lightning Reflexes"] = 2, ["Puncturing Wounds"] = 3, ["Precision"] = 3,
      ["Endurance"] = 2, ["Composure"] = 2, ["Flawless Execution"] = 1, ["Weapon Expertise"] = 1,
      ["Aggression"] = 3 } },
    { name = "Subtlety Solo Dungeon Farming", talents = {
      ["Malice"] = 5, ["Improved Expose Armor"] = 2, ["Coup de Grace"] = 3, ["Efficient Strikes"] = 2,
      ["Lightning Reflexes"] = 4, ["Deflection"] = 3, ["Riposte"] = 1, ["Setup"] = 3, ["Opportunity"] = 4,
      ["Dirty Deeds"] = 2, ["Camouflage"] = 3, ["Dirty Tricks"] = 2, ["Initiative"] = 3,
      ["Premeditation"] = 1, ["Serrated Blades"] = 3, ["Ghostly Strike"] = 1, ["Quick Getaway"] = 1,
      ["Preparation"] = 1, ["Hemorrhage"] = 1, ["Boot Knife"] = 5, ["Death Mark"] = 1 } },
  },
}
