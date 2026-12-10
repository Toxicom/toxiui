local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))

-- Defaults
P.installer = {
  layout = I.Enum.Layouts.VERTICAL,
}

-- Debug table
-- P.temp = {}

P.changelog = {
  seenVersion = 0,
  releaseVersion = 0,
  lastLayoutVersion = 0,
  lastDBConversion = 0,
}

P.landingPage = {
  seenFreshInstall = false,
  seenUpdateVersion = 0,
}

P.disabledAddOns = {}

P.performance = {
  enabled = false,
  savedSettings = {},
}

-- General
P.general = {
  overrideDevMode = true, -- force disable dev mode
  chatBadgeOverride = false,

  fontOverride = {
    [I.Fonts.Primary] = "DEFAULT",
    [I.Fonts.Title] = "DEFAULT",
    [I.Fonts.TitleBlack] = "DEFAULT",
    [I.Fonts.TitleBold] = "DEFAULT",
  },

  fontStyleOverride = {
    [I.Fonts.Primary] = "DEFAULT",
    [I.Fonts.Title] = "DEFAULT",
    [I.Fonts.TitleBlack] = "DEFAULT",
    [I.Fonts.TitleBold] = "DEFAULT",
  },

  fontShadowOverride = {
    [I.Fonts.Primary] = "DEFAULT",
    [I.Fonts.Title] = "DEFAULT",
    [I.Fonts.TitleBlack] = "DEFAULT",
    [I.Fonts.TitleBold] = "DEFAULT",
  },
}

-- Styles
P.styles = {
  actionBars = "cdm",
}

-- Themes
P.themes = {
  darkMode = {
    enabled = false, -- Disabled by default
    transparency = true, -- Enabled by default
    transparencyAlpha = 0.25, -- Alpha of Background
  },
  gradientMode = {
    enabled = true, -- Enabled by default
    classResources = true, -- Gradients on the player class bar
    nameplates = true, -- Gradients on ElvUI nameplate health

    textures = {
      health = I.Textures.Primary,
      power = I.Textures.Primary,
      cast = I.Textures.Primary,
    },

    backgroundMultiplier = 0.35,

    fadeDirection = {
      player = I.Enum.GradientMode.Direction.LEFT,
      pet = I.Enum.GradientMode.Direction.LEFT,
      party = I.Enum.GradientMode.Direction.LEFT,
      raid1 = I.Enum.GradientMode.Direction.LEFT,
      raid2 = I.Enum.GradientMode.Direction.LEFT,
      raid3 = I.Enum.GradientMode.Direction.LEFT,
      tank = I.Enum.GradientMode.Direction.LEFT,
      assist = I.Enum.GradientMode.Direction.LEFT,

      assisttarget = I.Enum.GradientMode.Direction.RIGHT,
      tanktarget = I.Enum.GradientMode.Direction.RIGHT,
      target = I.Enum.GradientMode.Direction.RIGHT,
      targettarget = I.Enum.GradientMode.Direction.RIGHT,
      arena = I.Enum.GradientMode.Direction.RIGHT,
      boss = I.Enum.GradientMode.Direction.RIGHT,
      focus = I.Enum.GradientMode.Direction.RIGHT,

      nameplate = I.Enum.GradientMode.Direction.RIGHT,
    },

    saturationBoost = {
      enabled = false,
      shiftLight = 0.7,
      shiftSat = 1,
      normalLight = 1.3,
      normalSat = 0.9,
    },

    reactionColorMap = {
      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        BAD = F.Table.HexToRGB("#d94040"), -- enemy
        NEUTRAL = F.Table.HexToRGB("#dec24a"), -- neutral
        GOOD = F.Table.HexToRGB("#85d92b"), -- friendly
      },
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        BAD = F.Table.HexToRGB("#c72121"), -- enemy
        NEUTRAL = F.Table.HexToRGB("#cf9145"), -- neutral
        GOOD = F.Table.HexToRGB("#2f9706"), -- friendly
      },
    },

    castColorMap = {
      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        DEFAULT = F.Table.HexToRGB("#ffbf00"), -- cast def.
        NOINTERRUPT = F.Table.HexToRGB("#8f8c8c"), -- cast non.
        INTERRUPTED = F.Table.HexToRGB("#d94040"), -- cast was stopped
      },
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        DEFAULT = F.Table.HexToRGB("#ffad00"), -- cast def.
        NOINTERRUPT = F.Table.HexToRGB("#737070"), -- cast non.
        INTERRUPTED = F.Table.HexToRGB("#991f1f"), -- cast was stopped
      },
    },

    powerColorMap = {
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        ALT_POWER = F.Table.HexToRGB("#264ad1"), -- swap alt
        MANA = F.Table.HexToRGB("#0040b3"), -- mana
        RAGE = F.Table.HexToRGB("#cf1717"), -- rage
        FOCUS = F.Table.HexToRGB("#cf591f"), -- focus
        ENERGY = F.Table.HexToRGB("#d9721a"), -- energy
        RUNIC_POWER = F.Table.HexToRGB("#009cff"), -- runic
        PAIN = F.Table.HexToRGB("#cccccc"), -- pain
        FURY = F.Table.HexToRGB("#c414b5"), -- fury
        LUNAR_POWER = F.Table.HexToRGB("#9e4fe8"), -- astral
        INSANITY = F.Table.HexToRGB("#850ab0"), -- insanity
        MAELSTROM = F.Table.HexToRGB("#0073ff"), -- maelstrom
      },

      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        ALT_POWER = F.Table.HexToRGB("#2175d4"), -- swap alt
        MANA = F.Table.HexToRGB("#35a4ff"), -- mana
        RAGE = F.Table.HexToRGB("#ed3333"), -- rage
        FOCUS = F.Table.HexToRGB("#db753b"), -- focus
        ENERGY = F.Table.HexToRGB("#ffe169"), -- energy
        RUNIC_POWER = F.Table.HexToRGB("#1cd6ff"), -- runic
        PAIN = F.Table.HexToRGB("#f5f5f5"), -- pain
        FURY = F.Table.HexToRGB("#e81ff5"), -- fury
        LUNAR_POWER = F.Table.HexToRGB("#9c54ff"), -- astral
        INSANITY = F.Table.HexToRGB("#9629bd"), -- insanity
        MAELSTROM = F.Table.HexToRGB("#0096ff"), -- maelstrom
      },
    },

    -- Player class bar pips, combo points follow ElvUI's default red to green progression
    classResourceMap = {
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        COMBO_POINT_1 = F.Table.HexToRGB("#863737"),
        COMBO_POINT_2 = F.Table.HexToRGB("#8b6437"),
        COMBO_POINT_3 = F.Table.HexToRGB("#919137"),
        COMBO_POINT_4 = F.Table.HexToRGB("#648b37"),
        COMBO_POINT_5 = F.Table.HexToRGB("#4d8837"),
        COMBO_POINT_6 = F.Table.HexToRGB("#378637"),
        COMBO_POINT_7 = F.Table.HexToRGB("#409161"),
        COMBO_POINT_CHARGED = F.Table.HexToRGB("#1d72b3"),
        HOLY_POWER = F.Table.HexToRGB("#d4a017"),
        CHI = F.Table.HexToRGB("#00a37a"),
        SOUL_SHARDS = F.Table.HexToRGB("#6a1fb8"),
        ARCANE_CHARGES = F.Table.HexToRGB("#2a5bd9"),
        ESSENCE = F.Table.HexToRGB("#12a19a"),
        SHADOW_ORBS = F.Table.HexToRGB("#5b0ab8"),
        SOUL_FRAGMENTS = F.Table.HexToRGB("#4b1fd6"),
        SPEAR_TIP = F.Table.HexToRGB("#008f8f"),
        FROST_ICICLES = F.Table.HexToRGB("#0077cc"),
        FIRE_BLAST = F.Table.HexToRGB("#c43b00"),
        RUNE_BLOOD = F.Table.HexToRGB("#8a0a26"),
        RUNE_FROST = F.Table.HexToRGB("#005f99"),
        RUNE_UNHOLY = F.Table.HexToRGB("#04733a"),
        RUNE_DEATH = F.Table.HexToRGB("#5a2a8f"),
      },

      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        COMBO_POINT_1 = F.Table.HexToRGB("#bf4f4f"),
        COMBO_POINT_2 = F.Table.HexToRGB("#c78f4f"),
        COMBO_POINT_3 = F.Table.HexToRGB("#cfcf4f"),
        COMBO_POINT_4 = F.Table.HexToRGB("#8fc74f"),
        COMBO_POINT_5 = F.Table.HexToRGB("#6ec24f"),
        COMBO_POINT_6 = F.Table.HexToRGB("#4fbf4f"),
        COMBO_POINT_7 = F.Table.HexToRGB("#5ccf8a"),
        COMBO_POINT_CHARGED = F.Table.HexToRGB("#29a3ff"),
        HOLY_POWER = F.Table.HexToRGB("#ffe36b"),
        CHI = F.Table.HexToRGB("#2dffb3"),
        SOUL_SHARDS = F.Table.HexToRGB("#b061ff"),
        ARCANE_CHARGES = F.Table.HexToRGB("#5fa3ff"),
        ESSENCE = F.Table.HexToRGB("#3cf2d8"),
        SHADOW_ORBS = F.Table.HexToRGB("#a050ff"),
        SOUL_FRAGMENTS = F.Table.HexToRGB("#8f5bff"),
        SPEAR_TIP = F.Table.HexToRGB("#2ee6e6"),
        FROST_ICICLES = F.Table.HexToRGB("#6fd6ff"),
        FIRE_BLAST = F.Table.HexToRGB("#ff8a2b"),
        RUNE_BLOOD = F.Table.HexToRGB("#e51a46"),
        RUNE_FROST = F.Table.HexToRGB("#00acff"),
        RUNE_UNHOLY = F.Table.HexToRGB("#09d858"),
        RUNE_DEATH = F.Table.HexToRGB("#a35bff"),
      },
    },

    specialColorMap = {
      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        DISCONNECTED = F.Table.HexToRGB("#ff6b59"), -- disconnect
        TAPPED = F.Table.HexToRGB("#a3a6b0"), -- tapped
        DEAD = F.Table.HexToRGB("#cd001c"), -- dead
      },
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        DISCONNECTED = F.Table.HexToRGB("#e85747"), -- disconnect
        TAPPED = F.Table.HexToRGB("#7d828f"), -- tapped
        DEAD = F.Table.HexToRGB("#61000e"), -- dead
      },
    },

    -- Nameplate threat colors, keys match ElvUI's nameplates.colors.threat
    threatColorMap = {
      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        GOOD = F.Table.HexToRGB("#4be04b"),
        BAD = F.Table.HexToRGB("#ff4545"),
        GOOD_TRANSITION = F.Table.HexToRGB("#ffe14d"),
        BAD_TRANSITION = F.Table.HexToRGB("#ffa04d"),
        OFFTANK = F.Table.HexToRGB("#d65cd6"),
        OFFTANK_GOOD_TRANSITION = F.Table.HexToRGB("#4d7fe0"),
        OFFTANK_BAD_TRANSITION = F.Table.HexToRGB("#7f4de0"),
        SOLO = F.Table.HexToRGB("#4be0a6"),
      },
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        GOOD = F.Table.HexToRGB("#1f9e1f"),
        BAD = F.Table.HexToRGB("#b31d1d"),
        GOOD_TRANSITION = F.Table.HexToRGB("#d9a300"),
        BAD_TRANSITION = F.Table.HexToRGB("#cc5c00"),
        OFFTANK = F.Table.HexToRGB("#8f1f8f"),
        OFFTANK_GOOD_TRANSITION = F.Table.HexToRGB("#1f3f8f"),
        OFFTANK_BAD_TRANSITION = F.Table.HexToRGB("#421f8f"),
        SOLO = F.Table.HexToRGB("#1f9e6b"),
      },
    },

    -- Nameplate classification colors, keys match ElvUI's nameplates.colors.classification
    classificationColorMap = {
      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        WORLDBOSS = F.Table.HexToRGB("#e6c400"),
        RAREELITE = F.Table.HexToRGB("#00d6b0"),
        RARE = F.Table.HexToRGB("#5cd11a"),
        ELITE_BOSS = F.Table.HexToRGB("#e65cbf"),
        ELITE_MINI = F.Table.HexToRGB("#8f5cd6"),
        CASTER = F.Table.HexToRGB("#1a9ae0"),
      },
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        WORLDBOSS = F.Table.HexToRGB("#a37a00"),
        RAREELITE = F.Table.HexToRGB("#008a6e"),
        RARE = F.Table.HexToRGB("#2e7d00"),
        ELITE_BOSS = F.Table.HexToRGB("#a1237a"),
        ELITE_MINI = F.Table.HexToRGB("#55248f"),
        CASTER = F.Table.HexToRGB("#005c8f"),
      },
    },

    classColorMap = {
      [I.Enum.GradientMode.Color.SHIFT] = { -- LEFT
        DEATHKNIGHT = F.Table.HexToRGB("#911622"),
        DEMONHUNTER = F.Table.HexToRGB("#8200a9"),
        DRUID = F.Table.HexToRGB("#e76200"),
        EVOKER = F.Table.HexToRGB("#33706f"),
        HUNTER = F.Table.HexToRGB("#4acc35"),
        MAGE = F.Table.HexToRGB("#0080d7"),
        MONK = F.Table.HexToRGB("#009463"),
        PALADIN = F.Table.HexToRGB("#d960a4"),
        PRIEST = F.Table.HexToRGB("#b9b9b9"),
        ROGUE = F.Table.HexToRGB("#ffb759"),
        SHAMAN = F.Table.HexToRGB("#0061bf"),
        WARLOCK = F.Table.HexToRGB("#562fbd"),
        WARRIOR = F.Table.HexToRGB("#946837"),
      },
      [I.Enum.GradientMode.Color.NORMAL] = { -- RIGHT
        DEATHKNIGHT = F.Table.HexToRGB("#ff2855"),
        DEMONHUNTER = F.Table.HexToRGB("#e500d1"),
        DRUID = F.Table.HexToRGB("#ffa900"),
        EVOKER = F.Table.HexToRGB("#32fedc"),
        HUNTER = F.Table.HexToRGB("#abed4f"),
        MAGE = F.Table.HexToRGB("#00d8ff"),
        MONK = F.Table.HexToRGB("#00ff8c"),
        PALADIN = F.Table.HexToRGB("#ff95d8"),
        PRIEST = F.Table.HexToRGB("#fcfcfc"),
        ROGUE = F.Table.HexToRGB("#fff368"),
        SHAMAN = F.Table.HexToRGB("#0a7ded"),
        WARLOCK = F.Table.HexToRGB("#9946ff"),
        WARRIOR = F.Table.HexToRGB("#dfaa73"),
      },
    },
  },
}

-- AddOn Skinning
P.addons = {
  -- ElvUI Theme
  elvUITheme = {
    enabled = false,

    shadowEnabled = true,
    shadowAlpha = 0.6,
    shadowSize = 4,
  },

  -- Color Modifier Keys
  colorModifiers = {
    enabled = true,
  },

  -- ElvUI Fonts
  fontScale = 0,

  -- AFK Mode
  afkMode = {
    enabled = true, -- Enabled by default
    turnCamera = true,
    playEmotes = true,
    showChangelog = true,
    showTips = true,

    specIconSize = 20,
  },

  -- Deconstruct
  deconstruct = {
    enabled = true, -- Enabled by default
    highlightMode = "DARK", -- DARK by default, possible "NONE", "DARK", "ALPHA"

    animations = true,
    animationsMult = 1, -- Animation speed, higher than 1 => slower, lower than 1 => faster
    -- This applies to bar combat fadeIn/fadeOut and "normal" font color changes (not clock/txui button etc)

    glowEnabled = true, -- Enabled by default
    glowAlpha = 1,

    labelEnabled = true, -- Enabled by default
    labelFont = I.Fonts.Primary,
    labelFontSize = 16,
    labelFontShadow = false,
    labelFontOutline = "OUTLINE",
  },

  -- Game Menu Button
  gameMenuSkin = {
    enabled = true, -- Enabled by default

    bgColor = F.Table.HexToRGB("#00000080"),

    classColor = {
      enabled = false,
    },

    showInfo = true,
    showTips = true,
    showPlayed = true,
    playedFormat = "BOTH", -- Total played: BOTH, DATE (years/months/days) or HOURS
    showCollections = TXUI.IsRetail,

    showMythic = TXUI.IsRetail,
    showMythicScore = TXUI.IsRetail,
    mythicHistoryLimit = 4,

    specIconSize = 20,
  },

  -- Fade Persist
  fadePersist = {
    enabled = true, -- Enabled by default
    mode = "MOUSEOVER", -- MOUSEOVER, NO_COMBAT, IN_COMBAT, ELVUI, ALWAYS
    showInVehicles = true,
  },

  -- Cooldown Manager
  cooldownManager = {
    enabled = false,
    fading = true,
    buffBarGradient = true,

    dynamicWidth = {
      enabled = true,
      powerClassBars = true,
      castBar = false,
      minWidth = F.Dpi(292),
    },

    -- Anchoring
    anchors = {
      essential = {
        enabled = true,
        yOffset = -4,
      },
      utility = {
        enabled = true,
        yOffset = -4,
      },
      buff = {
        enabled = true,
        yOffset = 20,
      },
      buffBar = {
        enabled = true,
        yOffset = 80,
      },
    },

    -- Centering
    centering = {
      essential = true,
      utility = true,
      buff = true,
      buffBar = true,
    },

    -- Class Bar Override: disable ElvUI class bar for selected specs
    classBarOverride = {
      enabled = true,
      showAllSpecs = false,
      specs = { -- [specId] = true
        [I.Specs.Priest.Shadow] = true,
        [I.Specs.Shaman.Elemental] = true,
      },
    },

    -- Power Bar Override: disable ElvUI power bar for selected specs
    powerBarOverride = {
      enabled = true,
      showAllSpecs = false,
      specs = { -- [specId] = true
        [I.Specs.Paladin.Retribution] = true,
        [I.Specs.Paladin.Protection] = true,
        [I.Specs.Warlock.Affliction] = true,
        [I.Specs.Warlock.Demonology] = true,
        [I.Specs.Warlock.Destruction] = true,
        [I.Specs.Shaman.Enhancement] = true,
        [I.Specs.Evoker.Devastation] = true,
        [I.Specs.Evoker.Augmentation] = true,
        [I.Specs.Mage.Frost] = true,
      },
    },

    -- Keybind overlays
    keybinds = {
      essential = {
        enabled = true,
        labelFont = I.Fonts.Primary,
        labelFontSize = 16,
        labelFontOutline = "OUTLINE",
        labelFontShadow = false,
        anchor = "TOPRIGHT",
        xOffset = -2,
        yOffset = -2,
      },
      utility = {
        enabled = true,
        labelFont = I.Fonts.Primary,
        labelFontSize = 12,
        labelFontOutline = "OUTLINE",
        labelFontShadow = false,
        anchor = "TOPRIGHT",
        xOffset = -1,
        yOffset = -1,
      },
    },
  },

  -- Damage Meter (Blizzard)
  damageMeter = {
    enabled = true, -- Enabled by default
    icons = true, -- Enabled by default
    gradients = true, -- Enabled by default (works with any theme)
    hideLocalPlayerEntry = true, -- Enabled by default
    resetOnNewInstance = false, -- Auto-reset meter on new instance
  },
}

P.misc = {
  scaling = {
    enabled = false,

    characterFrame = {
      scale = 1,
    },

    dressingRoom = {
      scale = 1,
    },

    syncInspect = {
      enabled = false,
    },

    inspectFrame = {
      scale = 1,
    },

    map = {
      scale = 1,
    },

    itemUpgrade = {
      scale = 1,
    },

    equipmentFlyout = {
      scale = 2,
    },

    groupFinder = {
      scale = 1,
    },

    collections = {
      scale = 1,
    },

    talents = {
      scale = 1,
    },

    spellbook = {
      scale = 1,
    },

    vendor = {
      scale = 1,
    },

    gossip = {
      scale = 1,
    },

    quest = {
      scale = 1,
    },

    mailbox = {
      scale = 1,
    },

    profession = {
      scale = 1,
    },

    classTrainer = {
      scale = 1,
    },

    taxi = {
      scale = 1,
    },

    auctionHouse = {
      scale = 1,
    },

    retailTransmog = {
      enabled = true,
    },

    friends = {
      scale = 1,
    },
  },

  hide = {
    enabled = false,
    lootFrame = false,
  },

  raidInfo = {
    enabled = true,
    position = "TOP,ElvUIParent,TOP,0,0",
    size = 16,
    spacing = 4,
    padding = 6,
    backdropColor = { r = 0, g = 0, b = 0, a = 0.5 },
    showDifficulty = true,
    showTotal = true,
  },
}

-- Max width for unit frame Custom Texts & nameplate Name text, 0 = no limit (Modules/Misc/TextWidth.lua)
-- Cuts off secret names that tags can't abbreviate. Set in ElvUI's own options (Custom Texts / Nameplates > Name)
P.textWidth = {
  -- [unit] = { [customTextName] = width }
  unitframes = {
    target = { ["toxiui:name"] = 225 },
    targettarget = { ["toxiui:name"] = 120 },
    focus = { ["toxiui:name"] = 225 },
    boss = { ["toxiui:name"] = 160 },
    arena = { ["toxiui:name"] = 160 },
  },

  -- [nameplate frameType] = width. Only enemy plates are limited (see Modules/Misc/TextWidth.lua)
  nameplates = {
    ENEMY_PLAYER = 125,
    ENEMY_NPC = 125,
  },
}

-- ElvUI Icons
P.elvUIIcons = {
  roleIcons = {
    enabled = true, -- Enabled by default
    theme = "TXUI_MATERIAL",
  },

  raidIcons = {
    leader = {
      enabled = true, -- Enabled by default
      theme = "TXUI_MATERIAL",
    },

    assist = {
      enabled = true, -- Enabled by default
      theme = "TXUI_MATERIAL",
    },

    looter = {
      enabled = true, -- Enabled by default
      theme = "TXUI_MATERIAL",
    },

    mainAssist = {
      enabled = true, -- Enabled by default
      theme = "TXUI_MATERIAL",
    },

    mainTank = {
      enabled = true, -- Enabled by default
      theme = "TXUI_MATERIAL",
    },
  },

  classIcons = {
    theme = TXUI.IsRetail and "ToxiSpecStylized" or "ToxiClasses",
  },

  deadIcons = {
    enabled = true, -- Enabled by default
    theme = "TXUI_STYLIZED",
    size = 28, -- 36 for material/original
    xOffset = 0,
    yOffset = 5,
  },

  offlineIcons = {
    enabled = true, -- Enabled by default
    theme = "TXUI_STYLIZED",
    size = 28, -- 36 for material/original
    xOffset = 0,
    yOffset = 5,
  },
}

-- VehicleBar
P.vehicleBar = {
  enabled = false,
  buttonWidth = 48,
  animations = true,
  animationsMult = 1, -- Animation speed, higher than 1 => slower, lower than 1 => faster

  showKeybinds = true,
  showMacro = true,

  hideWhileSkyriding = false,

  position = "BOTTOM,ElvUIParent,BOTTOM,0,210",

  vigorBar = {
    enabled = true,
    height = 10,
    normalTexture = I.Textures.Primary,
    darkTexture = "- Tx Half",
    useCustomColor = false,
    customColorLeft = { r = 0.208, g = 0.424, b = 1 },
    customColorRight = { r = 0, g = 0.835, b = 1 },
    thrillColor = F.Table.HexToRGB("#00caff"),
    showSpeedText = true,
    speedTextFont = I.Fonts.Primary,
    speedTextFontSize = 20,
    speedTextOffsetY = -5,
    speedTextUpdateRate = 0.1,
  },
}

-- MiniMapCoords
P.miniMapCoords = {
  enabled = true,
  xOffset = 0,
  yOffset = -138,
  format = "%.0f",

  coordFont = I.Fonts.TitleBlack,
  coordFontSize = 22,
  coordFontShadow = false,
  coordFontOutline = "OUTLINE",
  coordFontColor = "CUSTOM", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM
  coordFontCustomColor = F.Table.HexToRGB("#ffffffff"),
}

-- Armory
P.armory = {
  enabled = true, -- Enabled by default

  animations = true,
  animationsMult = 3.3333, -- Animation speed, higher than 1 => slower, lower than 1 => faster
  -- This applies to bar combat fadeIn/fadeOut and "normal" font color changes (not clock/txui button etc)

  background = {
    enabled = true, -- Enabled by default
    alpha = 0.5,
    style = 2,
    class = true,
    hideControls = true,
  },

  lines = {
    enabled = true,
    alpha = 0.6,
    height = 1,
    color = "GRADIENT",
  },

  stats = {
    showAvgItemLevel = true, -- Enabled by default
    itemLevelFormat = "%.1f",

    itemLevelFont = TXUI.IsRetail and I.Fonts.TitleBlack or I.Fonts.Primary,
    itemLevelFontSize = TXUI.IsRetail and 20 or 12,
    itemLevelFontShadow = true,
    itemLevelFontOutline = "OUTLINE",
    itemLevelFontColor = "GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, GRADIENT
    itemLevelFontCustomColor = F.Table.HexToRGB("#ffffffff"),

    showIcons = true,
    iconFont = I.Fonts.Icons,
    iconFontSize = 14,
    iconFontShadow = false,
    iconFontOutline = "OUTLINE",
    iconFontColor = "TXUI",
    iconFontCustomColor = F.Table.HexToRGB("#ffffffff"),

    headerFont = I.Fonts.TitleBold,
    headerFontSize = 14,
    headerFontShadow = false,
    headerFontOutline = "OUTLINE",
    headerFontColor = "CLASS_GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, CLASS_GRADIENT
    headerFontCustomColor = F.Table.HexToRGB("#ffffffff"),

    labelFont = I.Fonts.Primary,
    labelFontSize = 12,
    labelFontShadow = false,
    labelFontOutline = "OUTLINE",
    labelFontColor = "GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, GRADIENT
    labelFontCustomColor = F.Table.HexToRGB("#ffffffff"),
    abbreviateLabels = true,

    valueFont = I.Fonts.Primary,
    valueFontSize = 15,
    valueFontShadow = false,
    valueFontOutline = "OUTLINE",
    valueFontColor = "GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, GRADIENT
    valueFontCustomColor = F.Table.HexToRGB("#ffffffff"),

    alternatingBackgroundEnabled = true, -- Enabled by default
    alternatingBackgroundAlpha = 0.5,

    -- Sets the mode for stats
    -- 0 (Hide), 1 (Smart/Blizzard), 2 (Always Show if not 0), 3 (Always Show)
    -- Forever can't filter Blizzard's stats ScrollBox without tainting it, only the icons are used there
    mode = TXUI.IsForever and {
      -- General
      HEALTH = { icon = F.String.ConvertGlyph(59731) },
      POWER = { icon = F.String.ConvertGlyph(59648) },
      MOVESPEED = { icon = F.String.ConvertGlyph(59732) },

      -- Primary Attributes
      STRENGTH = { icon = F.String.ConvertGlyph(59728) },
      AGILITY = { icon = F.String.ConvertGlyph(59729) },
      STAMINA = { icon = F.String.ConvertGlyph(59731) },
      INTELLECT = { icon = F.String.ConvertGlyph(59730) },
      SPIRIT = { icon = F.String.ConvertGlyph(59739) },

      -- Weapons
      MAINHAND_DAMAGE = { icon = F.String.ConvertGlyph(59699) },
      OFFHAND_DAMAGE = { icon = F.String.ConvertGlyph(59699) },
      RANGED_DAMAGE = { icon = F.String.ConvertGlyph(59658) },
      ATTACK_AP = { icon = F.String.ConvertGlyph(59712) },
      RANGED_ATTACK_AP = { icon = F.String.ConvertGlyph(59658) },

      -- Modifiers
      HITCHANCE = { icon = F.String.ConvertGlyph(59707) },
      CRITCHANCE = { icon = F.String.ConvertGlyph(59733) },
      HASTE = { icon = F.String.ConvertGlyph(59734) },
      EXPERTISE = { icon = F.String.ConvertGlyph(59702) },
      ARMORPEN = { icon = F.String.ConvertGlyph(59727) },
      SPELLPOWER = { icon = F.String.ConvertGlyph(59730) },
      SPELLHEALING = { icon = F.String.ConvertGlyph(59694) },
      SPELLPENETRATION = { icon = F.String.ConvertGlyph(59670) },

      -- Defense
      DEFENSE = { icon = F.String.ConvertGlyph(59701) },
      DODGE = { icon = F.String.ConvertGlyph(59740) },
      BLOCK = { icon = F.String.ConvertGlyph(59683) },
      PARRY = { icon = F.String.ConvertGlyph(59712) },
      ARMOR = { icon = F.String.ConvertGlyph(59737) },
    } or {
      -- Attributes Category
      STRENGTH = {
        mode = 1,
        icon = F.String.ConvertGlyph(59728),
      },
      AGILITY = {
        mode = 1,
        icon = F.String.ConvertGlyph(59729),
      },
      INTELLECT = {
        mode = 1,
        icon = F.String.ConvertGlyph(59730),
      },
      STAMINA = {
        mode = 1,
        icon = F.String.ConvertGlyph(59731),
      },
      HEALTH = {
        mode = 0,
        icon = F.String.ConvertGlyph(59731),
      },
      POWER = {
        mode = 0,
      },
      ARMOR = {
        mode = 0,
        icon = F.String.ConvertGlyph(59737),
      },
      STAGGER = {
        mode = 0,
      },
      MANAREGEN = {
        mode = 0,
        icon = F.String.ConvertGlyph(59739),
      },
      ENERGY_REGEN = {
        mode = 0,
        icon = F.String.ConvertGlyph(59739),
      },
      RUNE_REGEN = {
        mode = 0,
        icon = F.String.ConvertGlyph(59739),
      },
      FOCUS_REGEN = {
        mode = 0,
        icon = F.String.ConvertGlyph(59739),
      },
      MOVESPEED = {
        mode = 1,
        icon = F.String.ConvertGlyph(59732),
      },

      -- Enhancements Category
      ATTACK_DAMAGE = {
        mode = 0,
      },
      ATTACK_AP = {
        mode = 0,
      },
      ATTACK_ATTACKSPEED = {
        mode = 0,
      },
      SPELLPOWER = {
        mode = 0,
        icon = F.String.ConvertGlyph(59730),
      },
      CRITCHANCE = {
        mode = 1,
        icon = F.String.ConvertGlyph(59733),
      },
      HASTE = {
        mode = 1,
        icon = F.String.ConvertGlyph(59734),
      },
      MASTERY = {
        mode = 1,
        icon = F.String.ConvertGlyph(59735),
      },
      VERSATILITY = {
        mode = 1,
        icon = F.String.ConvertGlyph(59736),
      },
      LIFESTEAL = {
        mode = 0,
        icon = F.String.ConvertGlyph(59738),
      },
      AVOIDANCE = {
        mode = 0,
        icon = F.String.ConvertGlyph(59740),
      },
      SPEED = {
        mode = 0,
        icon = F.String.ConvertGlyph(59732),
      },
      DODGE = {
        mode = 0,
        icon = F.String.ConvertGlyph(59740),
      },
      PARRY = {
        mode = 0,
        icon = F.String.ConvertGlyph(59712),
      },
      BLOCK = {
        mode = 0,
        icon = F.String.ConvertGlyph(59683),
      },
    },
  },

  pageInfo = {
    itemLevelTextEnabled = true,
    iconsEnabled = true,

    moveSockets = false,

    enchantTextEnabled = true,
    abbreviateEnchantText = true,
    useEnchantClassColor = true,
    missingEnchantText = true,
    missingSocketText = true,

    itemQualityGradientEnabled = true,
    itemQualityGradientWidth = 65,
    itemQualityGradientHeight = 3,
    itemQualityGradientStartAlpha = 1,
    itemQualityGradientEndAlpha = 0,

    iLvLFont = I.Fonts.Primary,
    iLvLFontSize = 12,
    iLvLFontShadow = false,
    iLvLFontOutline = "OUTLINE",

    enchantFont = I.Fonts.Primary,
    enchantFontSize = 9,
    enchantFontShadow = false,
    enchantFontOutline = "OUTLINE",
  },

  nameTextOffsetX = 0,
  nameTextOffsetY = 0,
  nameTextFont = I.Fonts.TitleBold,
  nameTextFontSize = 18,
  nameTextFontShadow = false,
  nameTextFontOutline = "OUTLINE",
  nameTextFontColor = "CLASS_GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, GRADIENT, CLASS_GRADIENT
  nameTextFontCustomColor = F.Table.HexToRGB("#d6ba00ff"),

  titleTextOffsetX = 5,
  titleTextOffsetY = -2,
  titleTextFont = I.Fonts.TitleBold,
  titleTextFontSize = 10,
  titleTextFontShadow = false,
  titleTextFontOutline = "OUTLINE",
  titleTextFontColor = "CLASS_GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, GRADIENT, CLASS_GRADIENT
  titleTextFontCustomColor = F.Table.HexToRGB("#d6ba00ff"),

  levelTitleTextOffsetX = 0,
  levelTitleTextOffsetY = -1,
  levelTitleTextShort = true,
  levelTitleTextFont = I.Fonts.Primary,
  levelTitleTextFontSize = 14,
  levelTitleTextFontShadow = false,
  levelTitleTextFontOutline = "OUTLINE",
  levelTitleTextFontColor = "CUSTOM", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM
  levelTitleTextFontCustomColor = F.Table.HexToRGB("#ffffffff"),

  levelTextOffsetX = 0,
  levelTextOffsetY = -1,
  levelTextFont = I.Fonts.Primary,
  levelTextFontSize = 16,
  levelTextFontShadow = false,
  levelTextFontOutline = "OUTLINE",
  levelTextFontColor = "CUSTOM", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM
  levelTextFontCustomColor = F.Table.HexToRGB("#ffffffff"),

  specIconFont = I.Fonts.Icons,
  specIconFontSize = 18,
  specIconFontShadow = false,
  specIconFontOutline = "OUTLINE",
  specIconFontColor = "GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, GRADIENT
  specIconFontCustomColor = F.Table.HexToRGB("#d6ba00ff"),

  classTextOffsetX = 0,
  classTextOffsetY = -2,
  classTextFont = I.Fonts.Primary,
  classTextFontSize = 14,
  classTextFontShadow = false,
  classTextFontOutline = "OUTLINE",
  classTextFontColor = "GRADIENT", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM, GRADIENT
  classTextFontCustomColor = F.Table.HexToRGB("#d6ba00ff"),
}

-- Animations (Retail-only)
P.animations = {
  enabled = true, -- Enabled by default

  animationsMult = 1, -- Animation speed multiplier, higher than 1 => slower, lower than 1 => faster

  -- Default frame settings
  frames = {
    characterFrame = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    dressingRoom = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    inspectFrame = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    friendsFrame = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    groupFinder = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    collectionsJournal = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    encounterJournal = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    map = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    spellbook = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    professionsBook = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    professions = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    auctionHouse = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    mailbox = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    merchant = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    gossip = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    quest = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    questLog = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    achievementFrame = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    weeklyRewards = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
    talents = {
      enabled = true,
      duration = 0.3,
      easing = "out-cubic",
    },
  },
}

-- Wunderbar
P.wunderbar = {
  general = {
    enabled = true,

    position = "BOTTOM",

    experimentalDynamicSize = true,

    animations = true,
    animationsEvents = false,
    animationsMult = 1, -- Animation speed, higher than 1 => slower, lower than 1 => faster
    -- This applies to bar combat fadeIn/fadeOut and "normal" font color changes (not clock/txui button etc)

    barWidth = E.physicalWidth,
    barHeight = 30,
    barSpacing = 20, -- spacing from the screen edges, reduces the size of the 3 panels
    barVisibility = "NO_COMBAT", -- ALWAYS, NO_COMBAT, RESTING
    barMouseOverOnly = false,

    noCombatClick = true,
    noCombatHover = false,
    noHover = false,

    backgroundTexture = "TX WorldState Score",
    backgroundColor = "CLASS", -- NONE, CLASS, VALUE (ElvUI), CUSTOM
    backgroundCustomColor = F.Table.HexToRGB("#ffffff00"),
    backgroundGradient = true,
    backgroundGradientAlpha = 1,

    flyoutBackdrop = {
      enabled = true,
      alpha = 0.8,
      classColor = false,
      borderSize = 2,
      width = 48,
      spacing = 4,
      groupSpacing = 16,
      padding = 16,

      labelFont = I.Fonts.Primary,
      labelFontSize = 14,
    },

    accentFontColor = "CLASS", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM
    accentFontCustomColor = F.Table.HexToRGB("#ffffffff"),

    iconFont = I.Fonts.Icons,
    iconFontColor = "NONE", -- CLASS, TXUI, VALUE (ElvUI), CUSTOM
    iconFontCustomColor = F.Table.HexToRGB("#ffffffff"),

    normalFont = I.Fonts.Primary,
    normalFontSize = 14,
    normalFontShadow = true,
    normalFontOutline = "NONE",
    normalFontColor = "NONE", -- NONE, CLASS, TXUI, VALUE (ElvUI), CUSTOM
    normalFontCustomColor = F.Table.HexToRGB("#ffffffff"),
  },
  modules = {
    LeftPanel = { "MicroMenu", "", "DataBar" },
    MiddlePanel = { "SpecSwitch", "Time", "Profession" },
    RightPanel = { "Currency", "System", "Hearthstone" },
  },
  subModules = {
    Time = {
      localTime = true, -- this should be in sync with ElvUI profile for better tooltips
      twentyFour = GetCurrentRegion() ~= 1, -- sets 24h for everyone, except US
      timeFormat = "HH:MM", -- valid are HH:MM, H:MM, H:M

      showRestingAnimation = true,
      experimentalDynamicSize = false,

      textOffset = 1,
      mainFontSize = 32,
      useAccent = true,

      flashColon = true,
      flashOnInvite = true,

      infoEnabled = true,
      infoFont = I.Fonts.Primary,
      infoFontSize = 16,
      infoOffset = 24,
      infoUseAccent = true,
      infoTextDisplayed = {
        mail = true,
        date = true,
        ampm = false,
      },
    },
    System = {
      iconLatency = F.String.ConvertGlyph(59718),
      iconFramerate = F.String.ConvertGlyph(59704),
      iconColor = true,
      iconFontSize = 18,

      textColor = true,
      textColorFadeFromNormal = true,
      textColorLatencyThreshold = 60, -- or above
      textColorFramerateThreshold = 60, -- or under

      showIcons = true,
      fastUpdate = true,

      useWorldLatency = false,
    },
    DataBar = {
      mode = "auto",

      icon = F.String.ConvertGlyph(59706),
      iconFontSize = 18,

      infoEnabled = true,
      infoFont = I.Fonts.Primary,
      infoFontSize = 17,
      infoOffset = 13,
      infoUseAccent = true,

      showCompletedXP = false,
      showIcon = true,
      barHeight = 10,
      barOffset = 0,
    },
    Profession = {
      general = {
        useUppercase = true,

        selectedProf1 = 1, -- 0 = Disabled, 1 = Prof1, anything else = override
        selectedProf2 = 1, -- 0 = Disabled, 1 = Prof2, anything else = override

        iconFontSize = 18,

        abbreviate = false,
        limitChar = 16,

        showIcons = true,
        showBars = true,

        barHeight = 2,
        barOffset = -4,
        barSpacing = 4,
      },
      icons = {
        [164] = F.String.ConvertGlyph(59689), -- Blacksmithing
        [165] = F.String.ConvertGlyph(59697), -- Leatherworking
        [171] = F.String.ConvertGlyph(59686), -- Alchemy
        [182] = F.String.ConvertGlyph(59694), -- Herbalism
        [185] = F.String.ConvertGlyph(59690), -- Cooking
        [186] = F.String.ConvertGlyph(59698), -- Mining
        [197] = F.String.ConvertGlyph(59700), -- Tailoring
        [202] = F.String.ConvertGlyph(59692), -- Engineering
        [333] = F.String.ConvertGlyph(59691), -- Enchanting
        [356] = F.String.ConvertGlyph(59693), -- Fishing
        [393] = F.String.ConvertGlyph(59699), -- Skinning
        [755] = F.String.ConvertGlyph(59696), -- Jewelcrafting
        [773] = F.String.ConvertGlyph(59695), -- Inscription
        [794] = F.String.ConvertGlyph(59688), -- Archaeology
      },
      abbreviations = {
        [164] = "BS",
        [165] = "LW",
        [171] = "Alch",
        [182] = "Herb",
        [185] = "Cook",
        [186] = "Min",
        [197] = "Tail",
        [202] = "Engi",
        [333] = "Ench",
        [356] = "Fish",
        [393] = "Skin",
        [755] = "JC",
        [773] = "Insc",
        [794] = "Arch",
      },
    },
    Currency = {
      icon = F.String.ConvertGlyph(59705),
      iconFontSize = 18,

      displayedCurrency = "GOLD", -- NEEDS to be GOLD
      enabledCurrencies = {
        [3442] = true, -- Adventurer
        [3446] = true, -- Myth
        [3445] = true, -- Hero
        [3444] = true, -- Champion
        [3443] = true, -- Veteran
        [3316] = true, -- Voidlight Marl
        [3028] = true, -- Restored Coffer Key
      }, -- Format: [currencyID] = true,

      showIcon = true,
      showSmall = true,
      showBagSpace = true,
      useGoldColors = true,
    },
    Volume = {
      showIcon = true,
      useUppercase = true,
      textColor = "GREEN", -- NONE, GREEN, ACCENT

      icon = F.String.ConvertGlyph(59724),
      iconColor = false,
      iconFontSize = 18,
    },
    Weekly = {
      showIcon = true,
      useUppercase = true,
      textMode = "KEY", -- KEY, RATING, VAULT
      showDungeonScores = true,

      icon = F.String.ConvertGlyph(59715),
      iconColor = false,
      iconFontSize = 18,
    },
    Hearthstone = {
      showIcon = true,

      icon = F.String.ConvertGlyph(59717),
      iconColor = false,
      iconFontSize = 18,

      seasonMythics = false,
      seasonRaids = false,
      showLabels = true,
      showMageLabels = true,

      cooldownEnabled = true,
      cooldownFont = I.Fonts.Primary,
      cooldownFontSize = 18,
      cooldownOffset = 16,
      cooldownUseAccent = true,

      useUppercase = true,

      textColor = true,
      textColorFadeToNormal = true,

      randomPrimaryHs = false,
      randomPrimaryHsPool = {},
      primaryHS = 6948,
      additionalHS = {},
    },
    Durability = {
      icon = F.String.ConvertGlyph(59721),
      iconColor = false,
      iconFontSize = 18,

      auctionMount = 460,
      repairMount = 460,

      textColor = true,
      textColorFadeFromNormal = true,

      showIcon = true,
      showPerc = true,
      showItemLevel = true,
      itemLevelShort = true, -- hides decimal places

      animateLow = true,
      animateThreshold = 20,
    },
    SpecSwitch = {
      general = {
        useUppercase = true,

        showIcons = true,
        showSpec1 = true, -- active spec
        showSpec2 = false, -- loot spec

        showLoadout = true, -- Retail only, show current selected talent loadout
        loadoutMaxLength = 20, -- Retail only, truncate the loadout name to this many characters

        iconFontSize = 18,

        infoEnabled = true,
        infoShowIcon = false,
        infoFont = I.Fonts.Primary,
        infoIcon = F.String.ConvertGlyph(59722),
        infoFontSize = 12,
        infoOffset = 18,
        infoUseAccent = true,
      },
      icons = {
        -- Retail
        [0] = F.String.ConvertGlyph(59712), -- Unknown

        [I.Specs.DeathKnight.Blood] = F.String.ConvertGlyph(59648),
        [I.Specs.DeathKnight.Frost] = F.String.ConvertGlyph(59649),
        [I.Specs.DeathKnight.Unholy] = F.String.ConvertGlyph(59650),

        [I.Specs.DemonHunter.Havoc] = F.String.ConvertGlyph(59651),
        [I.Specs.DemonHunter.Vengeance] = F.String.ConvertGlyph(59652),
        [I.Specs.DemonHunter.Devourer] = F.String.ConvertGlyph(59742),

        [I.Specs.Druid.Balance] = F.String.ConvertGlyph(59653),
        [I.Specs.Druid.Feral] = F.String.ConvertGlyph(59654),
        [I.Specs.Druid.Guardian] = F.String.ConvertGlyph(59655),
        [I.Specs.Druid.Restoration] = F.String.ConvertGlyph(59656),

        [I.Specs.Evoker.Devastation] = F.String.ConvertGlyph(59725),
        [I.Specs.Evoker.Preservation] = F.String.ConvertGlyph(59726),
        [I.Specs.Evoker.Augmentation] = F.String.ConvertGlyph(59727),

        [I.Specs.Hunter.BeastMastery] = F.String.ConvertGlyph(59657),
        [I.Specs.Hunter.Marksmanship] = F.String.ConvertGlyph(59658),
        [I.Specs.Hunter.Survival] = F.String.ConvertGlyph(59659),

        [I.Specs.Mage.Arcane] = F.String.ConvertGlyph(59660),
        [I.Specs.Mage.Fire] = F.String.ConvertGlyph(59661),
        [I.Specs.Mage.Frost] = F.String.ConvertGlyph(59662),

        [I.Specs.Monk.Brewmaster] = F.String.ConvertGlyph(59663),
        [I.Specs.Monk.Mistweaver] = F.String.ConvertGlyph(59664),
        [I.Specs.Monk.Windwalker] = F.String.ConvertGlyph(59665),

        [I.Specs.Paladin.Holy] = F.String.ConvertGlyph(59666),
        [I.Specs.Paladin.Protection] = F.String.ConvertGlyph(59667),
        [I.Specs.Paladin.Retribution] = F.String.ConvertGlyph(59668),

        [I.Specs.Priest.Discipline] = F.String.ConvertGlyph(59669),
        [I.Specs.Priest.Holy] = F.String.ConvertGlyph(59670),
        [I.Specs.Priest.Shadow] = F.String.ConvertGlyph(59671),

        [I.Specs.Rogue.Assassination] = F.String.ConvertGlyph(59672),
        [I.Specs.Rogue.Outlaw] = F.String.ConvertGlyph(59673),
        [I.Specs.Rogue.Subtlety] = F.String.ConvertGlyph(59674),

        [I.Specs.Shaman.Elemental] = F.String.ConvertGlyph(59675),
        [I.Specs.Shaman.Enhancement] = F.String.ConvertGlyph(59676),
        [I.Specs.Shaman.Restoration] = F.String.ConvertGlyph(59677),

        [I.Specs.Warlock.Affliction] = F.String.ConvertGlyph(59678),
        [I.Specs.Warlock.Demonology] = F.String.ConvertGlyph(59679),
        [I.Specs.Warlock.Destruction] = F.String.ConvertGlyph(59680),

        [I.Specs.Warrior.Arms] = F.String.ConvertGlyph(59681),
        [I.Specs.Warrior.Fury] = F.String.ConvertGlyph(59682),
        [I.Specs.Warrior.Protection] = F.String.ConvertGlyph(59683),

        -- Wrath
        ["MageArcane"] = F.String.ConvertGlyph(59660),
        ["MageFire"] = F.String.ConvertGlyph(59661),
        ["MageFrost"] = F.String.ConvertGlyph(59662),

        ["PaladinHoly"] = F.String.ConvertGlyph(59666),
        ["PaladinProtection"] = F.String.ConvertGlyph(59667),
        ["PaladinCombat"] = F.String.ConvertGlyph(59668),
        -- Cata??
        ["PALADINCOMBAT"] = F.String.ConvertGlyph(59668),
        ["PALADINPROTECTION"] = F.String.ConvertGlyph(59667),
        ["PALADINHOLY"] = F.String.ConvertGlyph(59666),

        ["WarriorArms"] = F.String.ConvertGlyph(59681),
        ["WarriorFury"] = F.String.ConvertGlyph(59682),
        ["WarriorProtection"] = F.String.ConvertGlyph(59683),

        ["DruidBalance"] = F.String.ConvertGlyph(59653),
        ["DruidFeralCombat"] = F.String.ConvertGlyph(59654),
        ["DruidRestoration"] = F.String.ConvertGlyph(59656),

        ["DeathKnightBlood"] = F.String.ConvertGlyph(59648),
        ["DeathKnightFrost"] = F.String.ConvertGlyph(59649),
        ["DeathKnightUnholy"] = F.String.ConvertGlyph(59650),

        ["HunterBeastMastery"] = F.String.ConvertGlyph(59657),
        ["HunterMarksmanship"] = F.String.ConvertGlyph(59658),
        ["HunterSurvival"] = F.String.ConvertGlyph(59659),

        ["PriestDiscipline"] = F.String.ConvertGlyph(59669),
        ["PriestHoly"] = F.String.ConvertGlyph(59670),
        ["PriestShadow"] = F.String.ConvertGlyph(59671),

        ["RogueAssassination"] = F.String.ConvertGlyph(59672),
        ["RogueCombat"] = F.String.ConvertGlyph(59673),
        ["RogueSubtlety"] = F.String.ConvertGlyph(59674),

        ["ShamanElementalCombat"] = F.String.ConvertGlyph(59675),
        ["ShamanEnhancement"] = F.String.ConvertGlyph(59676),
        ["ShamanRestoration"] = F.String.ConvertGlyph(59677),

        ["WarlockCurses"] = F.String.ConvertGlyph(59678),
        ["WarlockSummoning"] = F.String.ConvertGlyph(59679),
        ["WarlockDestruction"] = F.String.ConvertGlyph(59680),
      },
    },
    MicroMenu = {
      general = {
        infoEnabled = true,
        infoFont = I.Fonts.Primary,
        infoFontSize = 18,
        infoOffset = 15,
        infoUseAccent = true,

        iconFontSize = 20,
        iconSpacing = 4,

        additionalTooltips = true,
        newbieToolips = true,
        characterStats = true,
        onlyFriendsWoW = false,
        onlyFriendsWoWRetail = false,
      },
      icons = {
        menu = {
          enabled = true,
          icon = F.String.ConvertGlyph(59714),
        },
        chat = {
          enabled = true,
          icon = F.String.ConvertGlyph(59703),
        },
        guild = {
          enabled = true,
          icon = F.String.ConvertGlyph(59720),
        },
        social = {
          enabled = true,
          icon = F.String.ConvertGlyph(59709),
        },
        char = {
          enabled = true,
          icon = F.String.ConvertGlyph(59702),
        },
        spell = {
          enabled = true,
          icon = F.String.ConvertGlyph(59708),
        },
        talent = {
          enabled = true,
          icon = F.String.ConvertGlyph(59707),
        },
        ach = {
          enabled = true,
          icon = F.String.ConvertGlyph(59701),
        },
        quest = {
          enabled = true,
          icon = F.String.ConvertGlyph(59711),
        },
        lfg = {
          enabled = true,
          icon = F.String.ConvertGlyph(59715),
        },
        journal = {
          enabled = true,
          icon = F.String.ConvertGlyph(59716),
        },
        pvp = {
          enabled = true,
          icon = F.String.ConvertGlyph(59712),
          icon_a = F.String.ConvertGlyph(59684),
          icon_h = F.String.ConvertGlyph(59685),
        },
        pet = {
          enabled = true,
          icon = F.String.ConvertGlyph(59713),
        },
        shop = {
          enabled = true,
          icon = F.String.ConvertGlyph(59710),
        },
        help = {
          enabled = false,
          icon = F.String.ConvertGlyph(59719),
        },
        housing = {
          enabled = true,
          icon = F.String.ConvertGlyph(59741),
        },
        txui = {
          enabled = true,
          icon = F.String.ConvertGlyph(59687),
        },
      },
    },
    ElvUILDB = {
      useUppercase = true,
      textColor = false,
    },
  },
}
