local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))

TXUI.Changelog["7.6.5"] = {
  HOTFIX = true,
  RELEASE_DATE = "",
  CHANGES = {
    "* Breaking changes",

    "* New features",
    F.String.ToxiUI("Game Menu") .. ": Played time can now show in hours" .. F.String.Sublist(
      "Choose between years/months/days, hours or both in the " .. F.String.ToxiUI("Game Menu") .. " settings, both by default"
    ),
    F.String.GradientMode() .. ": Class color presets - ToxiUI, Blizzard, Pastel and Neon" .. F.String.Sublist(
      "Found above the class colors in " .. F.String.GradientMode() .. " settings, every color stays editable after applying"
    ),

    "* Enhancements",

    "* Bug fixes",
    F.String.Retail() .. "Blizzard Damage Meter: Fixed an error from hidden spec info. Your own bar keeps its spec icon, other players show their class icon",

    "* Profile updates",

    "* Documentation",
    F.String.MinElv("16.04"),
    "Update TOC for 12.1.7 and Classic Era 1.15.9",

    "* Settings refactoring",

    "* Development improvements",
  },
}
