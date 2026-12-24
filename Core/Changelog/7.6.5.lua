local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))

TXUI.Changelog["7.6.5"] = {
  HOTFIX = true,
  RELEASE_DATE = "Dec 24, 2026",
  CHANGES = {
    "* New features",
    F.String.ToxiUI("Game Menu") .. ": Played time can now show in hours" .. F.String.Sublist(
      "Choose between years/months/days, hours or both in the " .. F.String.ToxiUI("Game Menu") .. " settings, both by default"
    ),
    F.String.GradientMode() .. ": Class color presets - ToxiUI, Blizzard, Pastel and Neon" .. F.String.Sublist(
      "Found above the class colors in " .. F.String.GradientMode() .. " settings, every color stays editable after applying"
    ),

    "* Enhancements",
    F.String.Modern() .. F.String.CDM() .. ": Less work after settings changes, group changes and buff updates",

    "* Bug fixes",
    F.String.Modern() .. "Blizzard Damage Meter: Fixed an error from hidden spec info. Your own bar keeps its spec icon, other players show their class icon",
    F.String.Modern() .. F.String.CDM() .. ": Fixed taint errors on Tracked Buffs when entering dungeons and Mythic+",
    F.String.Modern() .. F.String.CDM() .. ": Faded out icons no longer show tooltips",

    "* Documentation",
    F.String.MinElv("16.04"),
    "Update TOC for 12.1.7 and Classic Era 1.15.9",
  },
}
