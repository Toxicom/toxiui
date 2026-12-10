local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))
local O = TXUI:GetModule("Options")
local ACH = LibStub("LibAceConfigHelper")

local _G = _G
local FACTION_BAR_COLORS = _G.FACTION_BAR_COLORS
local LOCALIZED_CLASS_NAMES_FEMALE = _G.LOCALIZED_CLASS_NAMES_FEMALE
local LOCALIZED_CLASS_NAMES_MALE = _G.LOCALIZED_CLASS_NAMES_MALE
local PowerBarColor = _G.PowerBarColor

-- Writes a class color preset into the profile, keeping the existing color tables
function O:ApplyGradientClassPreset(preset)
  local db = E.db.TXUI.themes.gradientMode.classColorMap
  local defaults = P.themes.gradientMode.classColorMap

  local function apply(colorType, colors)
    local target = db[colorType]
    for class, default in pairs(defaults[colorType]) do
      local color = default
      if colors and colors[class] then color = F.Table.HexToRGB(colors[class]) end

      local entry = target[class]
      if not entry then
        entry = {}
        target[class] = entry
      end
      entry.r, entry.g, entry.b = color.r, color.g, color.b
    end
  end

  apply(I.Enum.GradientMode.Color.SHIFT, preset.shift)
  apply(I.Enum.GradientMode.Color.NORMAL, preset.normal)

  F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Health")
  E.Libs.AceConfigRegistry:NotifyChange("ElvUI")
end

function O:ToxiUI_Themes_GradientMode()
  local gradientTitle = "|cffff97f6G|r|cfff8b0f2ra|r|cfff5c6f1di|r|cfff3d9f1en|r|cffffeafdt"

  -- Create Tab
  self.options.themes.args.gradientMode = {
    order = self:GetOrder(),
    type = "group",
    childGroups = "tab",
    name = gradientTitle .. " Mode|r",
    get = function(info)
      return E.db.TXUI.themes.gradientMode[info[#info]]
    end,
    set = function(info, value)
      E.db.TXUI.themes.gradientMode[info[#info]] = value
      F.Event.TriggerEvent("ThemesGradients.DatabaseUpdate")
    end,
    args = {},
  }

  -- Options
  local options = self.options.themes.args.gradientMode.args

  -- General
  do
    -- General Group
    local generalGroup = self:AddInlineRequirementsDesc(options, {
      name = "Description",
    }, {
      name = "We provide different themes for "
        .. TXUI.Title
        .. ", you can enable or disable them below."
        .. "\n\n"
        .. "Some colors (like Details dark mode gradient text) will update only after a reload."
        .. "\n\n"
        .. F.String.Error(
          "Warning: Enabling one of these settings may overwrite colors or textures in ElvUI and Details, they also prevent you from changing certain settings in ElvUI!"
        )
        .. "\n\n",
    }, I.Requirements.GradientMode).args

    -- Enable
    generalGroup.enabled = {
      order = self:GetOrder(),
      type = "toggle",
      desc = "Toggling this on enables fancy gradients for " .. TXUI.Title .. ".\n\n" .. F.String.Error(
        "Warning: Enabling this setting will overwrite textures in ElvUI and Details!!"
      ),
      name = function()
        return self:GetEnableName(E.db.TXUI.themes.gradientMode.enabled, generalGroup)
      end,
      get = function()
        return E.db.TXUI.themes.gradientMode.enabled
      end,
      set = function(_, value)
        TXUI:GetModule("Themes"):Toggle("gradientMode", value)
      end,
    }
  end

  -- Shared description for every color group
  local shiftsDesc = function(what)
    return "Here you can change the " .. F.String.Class("gradient shifts", "MONK") .. " of " .. what .. ".\n\n"
  end

  -- Units
  do
    local tab = self:AddGroup(options, {
      name = "Units",
    }).args

    -- Class Colors
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "Class Colors",
      }, {
        name = TXUI.Title
          .. " Gradient theme "
          .. F.String.Class("shifts", "MONK")
          .. " from one color to another. You can change the "
          .. F.String.Class("shifts", "MONK")
          .. " below.\n\n",
      }).args

      -- Get correct classname table
      local classNames = LOCALIZED_CLASS_NAMES_MALE
      if UnitSex("player") == 3 then classNames = LOCALIZED_CLASS_NAMES_FEMALE end

      -- Presets, one button each, labels use the preset's colors for the player's class
      local presetDefaults = P.themes.gradientMode.classColorMap
      local presetClass = E.myclass

      local function presetLabel(preset)
        if preset.shift and preset.shift[presetClass] and preset.normal and preset.normal[presetClass] then
          return F.String.FastGradientHex(preset.name, preset.shift[presetClass], preset.normal[presetClass])
        end

        local shift = presetDefaults[I.Enum.GradientMode.Color.SHIFT][presetClass]
        local normal = presetDefaults[I.Enum.GradientMode.Color.NORMAL][presetClass]
        if not shift or not normal then return preset.name end

        return F.String.FastGradient(preset.name, shift.r, shift.g, shift.b, normal.r, normal.g, normal.b)
      end

      for index, preset in ipairs(I.GradientMode.ClassPresets) do
        if index > 1 then self:AddInlineSoloDesc(colorGroup, { width = 1, customWidth = 12, name = "" }) end

        colorGroup["preset_" .. preset.key] = {
          order = self:GetOrder(),
          type = "execute",
          name = presetLabel(preset),
          desc = "Replaces all class gradient colors with the " .. preset.name .. " preset. You can still edit every color afterwards.",
          width = 0.7,
          func = function()
            self:ApplyGradientClassPreset(preset)
          end,
        }
      end

      self:AddSpacer(colorGroup)

      local rows = {}
      for class, _ in pairs(P.themes.gradientMode.classColorMap[I.Enum.GradientMode.Color.SHIFT]) do
        if classNames[class] ~= nil then rows[#rows + 1] = { key = class, label = F.String.Class(classNames[class], class), sort = classNames[class] } end
      end

      self:AddGradientColorRows(colorGroup, "classColorMap", rows, "ThemesGradients.SettingsUpdate.Health")
    end

    self:AddSpacer(tab)

    -- NPC Colors
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "NPC Colors",
      }, {
        name = shiftsDesc("NPC colors"),
      }).args

      -- Blizzard faction bar colors for the labels
      self:AddGradientColorRows(colorGroup, "reactionColorMap", {
        { key = "GOOD", label = F.String.RGB("Friendly", FACTION_BAR_COLORS[5]), sort = 1 },
        { key = "NEUTRAL", label = F.String.RGB("Neutral", FACTION_BAR_COLORS[4]), sort = 2 },
        { key = "BAD", label = F.String.RGB("Enemy", FACTION_BAR_COLORS[1]), sort = 3 },
      }, "ThemesGradients.SettingsUpdate.Health")
    end

    self:AddSpacer(tab)

    -- State Colors
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "State Colors",
      }, {
        name = shiftsDesc("State colors"),
      }).args

      local rows = {}
      for special, _ in pairs(P.themes.gradientMode.specialColorMap[I.Enum.GradientMode.Color.SHIFT]) do
        local nameColor = P.themes.gradientMode.specialColorMap[I.Enum.GradientMode.Color.NORMAL][special]
        if special == "DEAD" then nameColor = F.Table.HexToRGB("#ffffff") end

        local label = F.String.LowercaseEnum(special)
        rows[#rows + 1] = { key = special, label = F.String.RGB(label, nameColor), sort = label }
      end

      self:AddGradientColorRows(colorGroup, "specialColorMap", rows, "ThemesGradients.SettingsUpdate.Health")
    end
  end

  -- Bars
  do
    local tab = self:AddGroup(options, {
      name = "Bars",
    }).args

    -- Power Colors
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "Power Colors",
      }, {
        name = shiftsDesc("Power colors"),
      }).args

      -- Power types that only exist on Retail
      local retailOnly = {
        ["PAIN"] = true,
        ["FURY"] = true,
        ["LUNAR_POWER"] = true,
        ["INSANITY"] = true,
        ["MAELSTROM"] = true,
      }

      -- Power types that only exist on Retail & Mists (Death Knights)
      local wrathPlus = {
        ["RUNIC_POWER"] = true,
      }

      local rows = {}
      for power, _ in pairs(P.themes.gradientMode.powerColorMap[I.Enum.GradientMode.Color.SHIFT]) do
        local available
        if retailOnly[power] then
          available = TXUI.IsRetail
        elseif wrathPlus[power] then
          available = TXUI.IsRetail or TXUI.IsClassic
        else
          available = true
        end

        if available then
          local colorIndex = (power == "ALT_POWER") and "MANA" or power
          local label = F.String.LowercaseEnum(power)
          rows[#rows + 1] = { key = power, label = F.String.RGB(label, { F.CalculateMultiplierColorArray(1.35, PowerBarColor[colorIndex]) }), sort = label }
        end
      end

      self:AddGradientColorRows(colorGroup, "powerColorMap", rows, "ThemesGradients.SettingsUpdate.Power")
    end

    self:AddSpacer(tab)

    -- Castbar Colors
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "Castbar Colors",
      }, {
        name = shiftsDesc("Castbar colors"),
      }).args

      local castNormal = P.themes.gradientMode.castColorMap[I.Enum.GradientMode.Color.NORMAL]
      self:AddGradientColorRows(colorGroup, "castColorMap", {
        { key = "DEFAULT", label = F.String.RGB("Regular", castNormal.DEFAULT), sort = 1 },
        { key = "NOINTERRUPT", label = F.String.RGB("Non-interruptible", castNormal.NOINTERRUPT), sort = 2 },
      }, "ThemesGradients.SettingsUpdate")
    end

    self:AddSpacer(tab)

    -- Class Resources
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "Class Resources " .. E.NewSign,
      }, {
        name = shiftsDesc("your class bar"),
      }).args

      colorGroup.classResources = {
        order = self:GetOrder(),
        type = "toggle",
        name = function()
          return self:GetEnableName(E.db.TXUI.themes.gradientMode.classResources)
        end,
        desc = "Color the pips of your class bar (combo points, holy power, runes, ...) with gradients.",
        get = function()
          return E.db.TXUI.themes.gradientMode.classResources
        end,
        set = function(_, value)
          E.db.TXUI.themes.gradientMode.classResources = value
          F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.ClassResources")
        end,
      }

      self:AddTinySpacer(colorGroup)

      -- Resources per client, in class bar order
      local resources = {
        { key = "COMBO_POINT_1", label = "Combo Point 1" },
        { key = "COMBO_POINT_2", label = "Combo Point 2" },
        { key = "COMBO_POINT_3", label = "Combo Point 3" },
        { key = "COMBO_POINT_4", label = "Combo Point 4" },
        { key = "COMBO_POINT_5", label = "Combo Point 5" },
        { key = "COMBO_POINT_6", label = "Combo Point 6", retail = true },
        { key = "COMBO_POINT_7", label = "Combo Point 7", retail = true },
        { key = "COMBO_POINT_CHARGED", label = "Charged Point", retail = true },
        { key = "HOLY_POWER", label = "Holy Power", classic = true },
        { key = "CHI", label = "Chi", classic = true },
        { key = "SOUL_SHARDS", label = "Soul Shards", classic = true },
        { key = "SHADOW_ORBS", label = "Shadow Orbs", classic = true, retail = false },
        { key = "ARCANE_CHARGES", label = "Arcane Charges", retail = true },
        { key = "FROST_ICICLES", label = "Icicles", retail = true },
        { key = "FIRE_BLAST", label = "Fire Blast", retail = true },
        { key = "ESSENCE", label = "Essence", retail = true },
        { key = "SOUL_FRAGMENTS", label = "Soul Fragments", retail = true },
        { key = "SPEAR_TIP", label = "Tip of the Spear", retail = true },
        { key = "RUNE_BLOOD", label = "Blood Runes", classic = true },
        { key = "RUNE_FROST", label = "Frost Runes", classic = true },
        { key = "RUNE_UNHOLY", label = "Unholy Runes", classic = true },
        { key = "RUNE_DEATH", label = "Death Runes", classic = true, retail = false },
      }

      local resourceNormal = P.themes.gradientMode.classResourceMap[I.Enum.GradientMode.Color.NORMAL]
      local rows = {}
      for index, resource in ipairs(resources) do
        -- retail = true: Retail only, classic = true: Retail & Mists, retail = false: Mists only, neither: every client
        local available
        if resource.retail == false then
          available = TXUI.IsClassic
        elseif resource.classic then
          available = TXUI.IsRetail or TXUI.IsClassic
        elseif resource.retail then
          available = TXUI.IsRetail
        else
          available = true
        end

        if available then rows[#rows + 1] = { key = resource.key, label = F.String.RGB(resource.label, resourceNormal[resource.key]), sort = index } end
      end

      self:AddGradientColorRows(colorGroup, "classResourceMap", rows, "ThemesGradients.SettingsUpdate.ClassResources")
    end
  end

  -- Nameplates
  do
    local tab = self:AddGroup(options, {
      name = "Nameplates " .. E.NewSign,
    }).args

    -- General
    do
      local generalGroup = self:AddInlineDesc(tab, {
        name = "Nameplates",
      }, {
        name = "Color the health of "
          .. F.String.ElvUI()
          .. " nameplates with gradients.\n\n"
          .. "Class, NPC and State colors are shared with your UnitFrames, threat and classification colors can be changed below.\n\n"
          .. "Colors without a gradient (e.g. smooth health colors) stay the same as in "
          .. F.String.ElvUI()
          .. ".\n\n",
      }).args

      generalGroup.nameplates = {
        order = self:GetOrder(),
        type = "toggle",
        name = function()
          return self:GetEnableName(E.db.TXUI.themes.gradientMode.nameplates)
        end,
        desc = "Color the health of " .. F.String.ElvUI() .. " nameplates with gradients.",
        disabled = function()
          return not E.private.nameplates.enable
        end,
        get = function()
          return E.db.TXUI.themes.gradientMode.nameplates
        end,
        set = function(_, value)
          E.db.TXUI.themes.gradientMode.nameplates = value
          F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Nameplates")
        end,
      }

      generalGroup.fadeDirection = {
        order = self:GetOrder(),
        type = "select",
        name = "Fade Direction",
        desc = "Control the gradient fade direction for nameplates.",
        values = {
          [I.Enum.GradientMode.Direction.LEFT] = "Left",
          [I.Enum.GradientMode.Direction.RIGHT] = "Right",
        },
        disabled = function()
          return not E.private.nameplates.enable or not E.db.TXUI.themes.gradientMode.nameplates
        end,
        get = function()
          return E.db.TXUI.themes.gradientMode.fadeDirection.nameplate
        end,
        set = function(_, value)
          E.db.TXUI.themes.gradientMode.fadeDirection.nameplate = value
          F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Nameplates")
        end,
      }
    end

    self:AddSpacer(tab)

    -- Threat Colors
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "Threat Colors",
      }, {
        name = shiftsDesc("nameplate threat colors") .. "Used when " .. F.String.ElvUI() .. " nameplate threat coloring is enabled.\n\n",
      }).args

      local threatNormal = P.themes.gradientMode.threatColorMap[I.Enum.GradientMode.Color.NORMAL]
      local rows = {}
      for index, threat in ipairs {
        { key = "GOOD", label = "Good" },
        { key = "BAD", label = "Bad" },
        { key = "GOOD_TRANSITION", label = "Good Transition" },
        { key = "BAD_TRANSITION", label = "Bad Transition" },
        { key = "OFFTANK", label = "Off Tank" },
        { key = "OFFTANK_GOOD_TRANSITION", label = "Off Tank Good" },
        { key = "OFFTANK_BAD_TRANSITION", label = "Off Tank Bad" },
        { key = "SOLO", label = "Solo" },
      } do
        rows[#rows + 1] = { key = threat.key, label = F.String.RGB(threat.label, threatNormal[threat.key]), sort = index }
      end

      self:AddGradientColorRows(colorGroup, "threatColorMap", rows, "ThemesGradients.SettingsUpdate.Nameplates")
    end

    self:AddSpacer(tab)

    -- Classification Colors
    do
      local colorGroup = self:AddInlineDesc(tab, {
        name = "Classification Colors",
      }, {
        name = shiftsDesc("nameplate classification colors") .. "Used when " .. F.String.ElvUI() .. " nameplate classification coloring is enabled.\n\n",
      }).args

      local classificationNormal = P.themes.gradientMode.classificationColorMap[I.Enum.GradientMode.Color.NORMAL]
      local rows = {}
      for index, classification in ipairs {
        { key = "WORLDBOSS", label = "World Boss" },
        { key = "RAREELITE", label = "Rare Elite" },
        { key = "RARE", label = "Rare" },
        { key = "ELITE_BOSS", label = "Elite Boss" },
        { key = "ELITE_MINI", label = "Elite Mini" },
        { key = "CASTER", label = "Caster" },
      } do
        rows[#rows + 1] = { key = classification.key, label = F.String.RGB(classification.label, classificationNormal[classification.key]), sort = index }
      end

      self:AddGradientColorRows(colorGroup, "classificationColorMap", rows, "ThemesGradients.SettingsUpdate.Nameplates")
    end
  end

  -- Fade Direction
  do
    local name = "Fade Direction"

    -- Tab
    local tab = self:AddGroup(options, {
      name = name,
    }).args

    local directionValues = {
      [I.Enum.GradientMode.Direction.LEFT] = "Left",
      [I.Enum.GradientMode.Direction.RIGHT] = "Right",
    }

    local function directionGet(unitType)
      return function()
        return E.db.TXUI.themes.gradientMode.fadeDirection[unitType]
      end
    end

    local function directionSet(unitType)
      return function(_, value)
        if E.db.TXUI.themes.gradientMode.fadeDirection[unitType] == value then return end
        E.db.TXUI.themes.gradientMode.fadeDirection[unitType] = value
        F.Event.TriggerEvent("ThemesGradients.SettingsUpdate")
        F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Health")
        F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Power", true)
      end
    end

    -- Player & Target
    do
      local group = self:AddInlineDesc(tab, {
        name = "Player & Target",
      }, {
        name = "Control the gradient fade direction for player and target unitframes.\n\n",
      }).args

      group.player = {
        order = self:GetOrder(),
        type = "select",
        name = "Player",
        values = directionValues,
        get = directionGet("player"),
        set = directionSet("player"),
      }

      group.pet = {
        order = self:GetOrder(),
        type = "select",
        name = "Pet",
        values = directionValues,
        get = directionGet("pet"),
        set = directionSet("pet"),
      }

      group.target = {
        order = self:GetOrder(),
        type = "select",
        name = "Target",
        values = directionValues,
        get = directionGet("target"),
        set = directionSet("target"),
      }

      group.targettarget = {
        order = self:GetOrder(),
        type = "select",
        name = "Target of Target",
        values = directionValues,
        get = directionGet("targettarget"),
        set = directionSet("targettarget"),
      }

      group.focus = {
        order = self:GetOrder(),
        type = "select",
        name = "Focus",
        values = directionValues,
        get = directionGet("focus"),
        set = directionSet("focus"),
      }
    end

    -- Spacer
    self:AddSpacer(tab)

    -- Group Frames
    do
      local group = self:AddInlineDesc(tab, {
        name = "Group Frames",
      }, {
        name = "Control the gradient fade direction for party and raid unitframes.\n\n",
      }).args

      group.party = {
        order = self:GetOrder(),
        type = "select",
        name = "Party",
        values = directionValues,
        get = directionGet("party"),
        set = directionSet("party"),
      }

      group.raid1 = {
        order = self:GetOrder(),
        type = "select",
        name = "Raid 1",
        values = directionValues,
        get = directionGet("raid1"),
        set = directionSet("raid1"),
      }

      group.raid2 = {
        order = self:GetOrder(),
        type = "select",
        name = "Raid 2",
        values = directionValues,
        get = directionGet("raid2"),
        set = directionSet("raid2"),
      }

      group.raid3 = {
        order = self:GetOrder(),
        type = "select",
        name = "Raid 3",
        values = directionValues,
        get = directionGet("raid3"),
        set = directionSet("raid3"),
      }
    end

    -- Spacer
    self:AddSpacer(tab)

    -- Boss & Arena
    do
      local group = self:AddInlineDesc(tab, {
        name = "Boss & Arena",
      }, {
        name = "Control the gradient fade direction for boss and arena unitframes.\n\n",
      }).args

      group.boss = {
        order = self:GetOrder(),
        type = "select",
        name = "Boss",
        values = directionValues,
        get = directionGet("boss"),
        set = directionSet("boss"),
      }

      group.arena = {
        order = self:GetOrder(),
        type = "select",
        name = "Arena",
        values = directionValues,
        get = directionGet("arena"),
        set = directionSet("arena"),
      }
    end

    -- Spacer
    self:AddSpacer(tab)

    -- Role Frames
    do
      local group = self:AddInlineDesc(tab, {
        name = "Role Frames",
      }, {
        name = "Control the gradient fade direction for tank and assist unitframes.\n\n",
      }).args

      group.tank = {
        order = self:GetOrder(),
        type = "select",
        name = "Tank",
        values = directionValues,
        get = directionGet("tank"),
        set = directionSet("tank"),
      }

      group.tanktarget = {
        order = self:GetOrder(),
        type = "select",
        name = "Tank Target",
        values = directionValues,
        get = directionGet("tanktarget"),
        set = directionSet("tanktarget"),
      }

      group.assist = {
        order = self:GetOrder(),
        type = "select",
        name = "Assist",
        values = directionValues,
        get = directionGet("assist"),
        set = directionSet("assist"),
      }

      group.assisttarget = {
        order = self:GetOrder(),
        type = "select",
        name = "Assist Target",
        values = directionValues,
        get = directionGet("assisttarget"),
        set = directionSet("assisttarget"),
      }
    end
  end

  -- Settings
  do
    local name = "Settings"

    -- Tab
    local tab = self:AddGroup(options, {
      name = name,
    }).args

    -- Settings Group
    self:AddInlineDesc(tab, {
      name = name,
    }, {
      name = "Here you can change additional settings for the " .. gradientTitle .. " Mode|r.\n\n",
    })

    -- Spacer
    self:AddSpacer(tab)

    do
      local texturesGroup = self:AddInlineDesc(tab, {
        name = "UnitFrame Textures",
      }, {
        name = "Change the textures used for UnitFrame's Health, Power and Cast status bars.",
      }).args

      texturesGroup.health = ACH:SharedMediaStatusbar("Health Texture", "Health bar texture for UnitFrames", self:GetOrder(), 200, function()
        return E.db.TXUI.themes.gradientMode.textures.health
      end, function(_, value)
        E.db.TXUI.themes.gradientMode.textures.health = value
        F.Event.TriggerEvent("ThemesGradients.TexturesUpdate")
      end)

      texturesGroup.power = ACH:SharedMediaStatusbar("Power Texture", "Power bar texture for UnitFrames", self:GetOrder(), 200, function()
        return E.db.TXUI.themes.gradientMode.textures.power
      end, function(_, value)
        E.db.TXUI.themes.gradientMode.textures.power = value
        F.Event.TriggerEvent("ThemesGradients.TexturesUpdate")
      end)

      texturesGroup.cast = ACH:SharedMediaStatusbar("Castbar Texture", "Castbar texture for UnitFrames", self:GetOrder(), 200, function()
        return E.db.TXUI.themes.gradientMode.textures.cast
      end, function(_, value)
        E.db.TXUI.themes.gradientMode.textures.cast = value
        F.Event.TriggerEvent("ThemesGradients.TexturesUpdate")
      end)
    end

    -- Spacer
    self:AddSpacer(tab)

    do
      local brightnessGroup = self:AddInlineDesc(tab, {
        name = "Background Brightness",
        get = function(info)
          return E.db.TXUI.themes.gradientMode[info[#info]]
        end,
        set = function(info, value)
          if E.db.TXUI.themes.gradientMode[info[#info]] == value then return end

          E.db.TXUI.themes.gradientMode[info[#info]] = value
          F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Health")
          F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Power", true)
        end,
      }, {
        name = "This controls the strength of the background colors.\n\nLower value means a darker background, higher value means a lighter background.\n\n",
      }).args

      -- Background Multiplier Size
      brightnessGroup.backgroundMultiplier = {
        order = self:GetOrder(),
        type = "range",
        name = "",
        min = 0,
        max = 0.5,
        step = 0.01,
        isPercent = true,
        width = 2,
      }
    end

    -- Spacer
    self:AddSpacer(tab)

    -- Saturation Boost
    local saturationGroup = self:AddInlineDesc(tab, {
      name = "Saturation Boost",
      get = function(info)
        return E.db.TXUI.themes.gradientMode.saturationBoost[info[#info]]
      end,
      set = function(info, value)
        if E.db.TXUI.themes.gradientMode.saturationBoost[info[#info]] == value then return end

        E.db.TXUI.themes.gradientMode.saturationBoost[info[#info]] = value
        F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Health")
        F.Event.TriggerEvent("ThemesGradients.SettingsUpdate.Power", true)
      end,
    }, {
      name = "Boosts the saturation and darkens " .. gradientTitle .. " Colors|r\nFor people that like it a bit more extreme\n\n",
    }).args

    saturationGroup.enabled = {
      order = self:GetOrder(),
      type = "toggle",
      name = function()
        return self:GetEnableName(E.db.TXUI.themes.gradientMode.saturationBoost.enabled, saturationGroup)
      end,
    }

    saturationGroup.shiftLight = {
      order = self:GetOrder(),
      type = "range",
      name = "Shift Lightness",
      desc = "Control the Lightness value of HSL for the Shift color.",
      min = 0.1,
      max = 2,
      step = 0.01,
    }

    saturationGroup.shiftSat = {
      order = self:GetOrder(),
      type = "range",
      name = "Shift Saturation",
      desc = "Control the Saturation value of HSL for the Shift color.",
      min = 0.1,
      max = 1,
      step = 0.01,
    }

    saturationGroup.normalLight = {
      order = self:GetOrder(),
      type = "range",
      name = "Normal Lightness",
      desc = "Control the Lightness value of HSL for the Normal color.",
      min = 0.1,
      max = 2,
      step = 0.01,
    }

    saturationGroup.normalSat = {
      order = self:GetOrder(),
      type = "range",
      name = "Normal Saturation",
      desc = "Control the Saturation value of HSL for the Normal color.",
      min = 0.1,
      max = 1,
      step = 0.01,
    }

    -- Spacer
    self:AddSpacer(tab)
  end
end

O:AddCallback("ToxiUI_Themes_GradientMode")
