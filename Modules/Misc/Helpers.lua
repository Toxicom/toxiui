local TXUI, F, E, I = unpack((select(2, ...)))
local M = TXUI:GetModule("Misc")
local SS = TXUI:GetModule("WunderBar"):GetModule("SpecSwitch")

local format = string.format
local gsub = string.gsub
local C_SpecializationInfo = C_SpecializationInfo

function M:GetCoordinates(col, row)
  local width = 64
  local height = 64

  local x1 = (col - 1) * width
  local x2 = col * width
  local y1 = (row - 1) * height
  local y2 = row * height

  -- Return the formatted string
  return format("%d:%d:%d:%d", x1, x2, y1, y2)
end

M.ClassIcons = {
  WARRIOR = M:GetCoordinates(1, 1),
  MAGE = M:GetCoordinates(2, 1),
  ROGUE = M:GetCoordinates(3, 1),
  DRUID = M:GetCoordinates(4, 1),
  EVOKER = M:GetCoordinates(5, 1),
  HUNTER = M:GetCoordinates(1, 2),
  SHAMAN = M:GetCoordinates(2, 2),
  PRIEST = M:GetCoordinates(3, 2),
  WARLOCK = M:GetCoordinates(4, 2),
  PALADIN = M:GetCoordinates(1, 3),
  DEATHKNIGHT = M:GetCoordinates(2, 3),
  MONK = M:GetCoordinates(3, 3),
  DEMONHUNTER = M:GetCoordinates(4, 3),
}

M.SpecIcons = {
  -- Unknown
  [0] = M:GetCoordinates(8, 8),

  [I.Specs.DeathKnight.Blood] = M:GetCoordinates(1, 1),
  [I.Specs.DeathKnight.Frost] = M:GetCoordinates(2, 1),
  [I.Specs.DeathKnight.Unholy] = M:GetCoordinates(3, 1),

  [I.Specs.DemonHunter.Havoc] = M:GetCoordinates(3, 5),
  [I.Specs.DemonHunter.Vengeance] = M:GetCoordinates(4, 5),
  [I.Specs.DemonHunter.Devourer] = M:GetCoordinates(8, 5),

  [I.Specs.Druid.Balance] = M:GetCoordinates(4, 1),
  [I.Specs.Druid.Feral] = M:GetCoordinates(5, 1),
  [I.Specs.Druid.Guardian] = M:GetCoordinates(6, 1),
  [I.Specs.Druid.Restoration] = M:GetCoordinates(7, 1),

  [I.Specs.Evoker.Devastation] = M:GetCoordinates(5, 5),
  [I.Specs.Evoker.Preservation] = M:GetCoordinates(6, 5),
  [I.Specs.Evoker.Augmentation] = M:GetCoordinates(7, 5),

  [I.Specs.Hunter.BeastMastery] = M:GetCoordinates(8, 1),
  [I.Specs.Hunter.Marksmanship] = M:GetCoordinates(1, 2),
  [I.Specs.Hunter.Survival] = M:GetCoordinates(2, 2),

  [I.Specs.Mage.Arcane] = M:GetCoordinates(3, 2),
  [I.Specs.Mage.Fire] = M:GetCoordinates(4, 2),
  [I.Specs.Mage.Frost] = M:GetCoordinates(5, 2),

  [I.Specs.Monk.Brewmaster] = M:GetCoordinates(6, 2),
  [I.Specs.Monk.Mistweaver] = M:GetCoordinates(7, 2),
  [I.Specs.Monk.Windwalker] = M:GetCoordinates(8, 2),

  [I.Specs.Paladin.Holy] = M:GetCoordinates(1, 3),
  [I.Specs.Paladin.Protection] = M:GetCoordinates(2, 3),
  [I.Specs.Paladin.Retribution] = M:GetCoordinates(3, 3),

  [I.Specs.Priest.Discipline] = M:GetCoordinates(4, 3),
  [I.Specs.Priest.Holy] = M:GetCoordinates(5, 3),
  [I.Specs.Priest.Shadow] = M:GetCoordinates(6, 3),

  [I.Specs.Rogue.Assassination] = M:GetCoordinates(7, 3),
  [I.Specs.Rogue.Outlaw] = M:GetCoordinates(8, 3),
  [I.Specs.Rogue.Subtlety] = M:GetCoordinates(1, 4),

  [I.Specs.Shaman.Elemental] = M:GetCoordinates(2, 4),
  [I.Specs.Shaman.Enhancement] = M:GetCoordinates(3, 4),
  [I.Specs.Shaman.Restoration] = M:GetCoordinates(4, 4),

  [I.Specs.Warlock.Affliction] = M:GetCoordinates(5, 4),
  [I.Specs.Warlock.Demonology] = M:GetCoordinates(6, 4),
  [I.Specs.Warlock.Destruction] = M:GetCoordinates(7, 4),

  [I.Specs.Warrior.Arms] = M:GetCoordinates(8, 4),
  [I.Specs.Warrior.Fury] = M:GetCoordinates(1, 5),
  [I.Specs.Warrior.Protection] = M:GetCoordinates(2, 5),
}

local iconStyleDefs = {
  ToxiClasses = { "class", "stylized" },
  UggColored = { "class", "ugg", "colored" },
  UggColoredStroke = { "class", "ugg", "colored", "stroke" },
  UggWhiteStroke = { "class", "ugg", "white", "stroke" },
  ToxiSpecStylized = { "spec", "stylized" },
  ToxiSpecWhite = { "spec", "white" },
  ToxiSpecWhiteStroke = { "spec", "white", "stroke" },
  ToxiSpecColored = { "spec", "colored" },
  ToxiSpecColoredStroke = { "spec", "colored", "stroke" },
}

local tokenFormatters = {
  stylized = function()
    return F.String.ToxiUI("Stylized")
  end,
  ugg = function()
    return F.String.Ugg()
  end,
  colored = function()
    return F.String.Class("Colored")
  end,
  stroke = function()
    return F.String.Silver("Stroke")
  end,
  white = function()
    return "White"
  end,
}

local function FormatIconStyleLabel(def)
  local parts = { def[1]:upper() .. " -" }
  for i = 2, #def do
    local fn = tokenFormatters[def[i]]
    parts[#parts + 1] = fn and fn() or def[i]
  end
  return table.concat(parts, " ")
end

function M:GetClassIconStyleValues()
  local result = {}
  for key, def in pairs(iconStyleDefs) do
    if def[1] == "class" then result[key] = FormatIconStyleLabel(def) end
  end
  return result
end

function M:GetSpecIconStyleValues()
  local result = {}
  for key, def in pairs(iconStyleDefs) do
    if def[1] == "spec" then result[key] = FormatIconStyleLabel(def) end
  end
  return result
end

function M:GetClassIconPath(theme)
  if not theme or theme == "" then theme = "ToxiClasses" end

  return [[|TInterface\AddOns\ElvUI_ToxiUI\Media\Textures\Icons\]] .. theme .. [[:32:32:0:0:512:512:%s|t]]
end

function M:GetEffectiveClassIconTheme(theme)
  if not theme or theme:match("ToxiSpec") then return "ToxiClasses" end
  return theme
end

-- Player class icon markup at the given size, using the "Class & Spec Icons" theme (spec themes fall back to ToxiClasses).
-- Used where a spec glyph is expected but none exists, e.g. Forever's class-wide specs (Priest = 1487)
function M:GetPlayerClassIconTexture(size)
  local coords = self.ClassIcons[E.myclass]
  if not coords then return end

  local classIcons = E.db.TXUI.elvUIIcons and E.db.TXUI.elvUIIcons.classIcons
  local theme = self:GetEffectiveClassIconTheme(classIcons and classIcons.theme)

  return format(gsub(self:GetClassIconPath(theme), "32:32", size .. ":" .. size), coords)
end

function M:ReverseIconCoords(coords)
  local x1, x2, y1, y2 = strsplit(":", coords)
  return format("%s:%s:%s:%s", x2, x1, y1, y2)
end

function M:GenerateSpecIcon(dbPath)
  local specIcon
  local iconPath = self:GetClassIconPath(dbPath or "ToxiSpecStylized")
  local classIconPath = self:GetClassIconPath(self:GetEffectiveClassIconTheme(dbPath))
  local iconsFont = F.GetFontPath(I.Fonts.Icons)
  local isSpecTheme = iconPath ~= classIconPath

  if TXUI.IsRetail then
    local _, classId = UnitClassBase("player")
    local specIndex = GetSpecialization()
    local id = GetSpecializationInfoForClassID(classId, specIndex)

    if isSpecTheme and id and id ~= 0 and M.SpecIcons[id] then
      specIcon = format(iconPath, M.SpecIcons[id])
    else
      specIcon = format(classIconPath, M.ClassIcons[E.myclass])
    end
  elseif TXUI.IsClassic or TXUI.IsForever then
    local specIndex = C_SpecializationInfo.GetSpecialization()
    local specId = C_SpecializationInfo.GetSpecializationInfo(specIndex)

    if isSpecTheme and specId and M.SpecIcons[specId] then
      specIcon = format(iconPath, M.SpecIcons[specId])
    else
      specIcon = format(classIconPath, M.ClassIcons[E.myclass])
    end
  else
    local spec
    local talents = GetActiveTalentGroup()

    if talents then spec = SS:GetWrathCacheForSpec(talents) end

    if isSpecTheme and spec and spec.id and spec.id ~= 0 and M.SpecIcons[spec.id] then
      specIcon = format(iconPath, M.SpecIcons[spec.id])
    else
      specIcon = format(classIconPath, M.ClassIcons[E.myclass])
    end
  end

  return specIcon, iconsFont
end
