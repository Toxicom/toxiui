local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))

TXUI.Changelog["7.6.5"] = {
  HOTFIX = true,
  RELEASE_DATE = "",
  CHANGES = {
    "* Breaking changes",

    "* New features",
    F.String.GradientMode() .. ": Class color presets - ToxiUI, Blizzard, Pastel and Neon" .. F.String.Sublist(
      "Found above the class colors in " .. F.String.GradientMode() .. " settings, every color stays editable after applying"
    ),

    "* Enhancements",

    "* Bug fixes",

    "* Profile updates",

    "* Documentation",
    F.String.MinElv("16.04"),
    "Update TOC for 12.1.7 and Classic Era 1.15.9",

    "* Settings refactoring",

    "* Development improvements",
  },
}
