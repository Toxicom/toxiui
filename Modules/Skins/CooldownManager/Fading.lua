local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))
local CM = TXUI:GetModule("CooldownManager")

local _G = _G
local ipairs = ipairs
local hooksecurefunc = hooksecurefunc
local wipe = wipe

-- Fading multiplies the viewers' alpha by the ElvUI player frame's alpha.
--
-- The viewers used to be reparented to ElvUF_Player. That frame is shown and hidden by its secure
-- unit watch, and every ElvUI unitframe update started from our code (Width, Bar Overrides,
-- profile installs) re-registers that unit watch in our taint. The next time the unit watch showed
-- ElvUF_Player (zoning into a dungeon), the viewers' OnShow -> RefreshLayout -> RefreshData ran
-- tainted and Blizzard's DisallowTaintedAccess aura map threw (issue #260).
-- Never reparent the viewers and never Show/Hide them. SetAlpha is a plain widget call, safe from anywhere.

local viewers = {} -- array of viewer frames that are faded
local baseAlpha = {} -- [viewer] = alpha Blizzard last set (Edit Mode opacity, vehicle override)
local hookedViewers = {} -- [viewer] = true, SetAlpha post-hook installed (persists for the session)
local playerHooked = false
local applying = false
local currentFade = 1

-- Faded viewers must not show tooltips. Blizzard enables mouse motion in item SetTooltipsShown
-- (on acquire and when the setting changes), we switch it off on top while faded.
local tooltipsBlocked = false
local hookedItems = setmetatable({}, { __mode = "k" }) -- [itemFrame] = true, SetTooltipsShown post-hook installed
local hookedLayouts = {} -- [viewer] = true, RefreshLayout post-hook installed

local function UpdateItemMouse(item, viewer)
  local enabled = viewer.tooltipsShown and not tooltipsBlocked
  item:SetMouseMotionEnabled(enabled)
  if not enabled and GameTooltip:IsOwned(item) then GameTooltip:Hide() end
end

local function OnItemSetTooltipsShown(item)
  if tooltipsBlocked then item:SetMouseMotionEnabled(false) end
end

-- New pool frames are only created inside RefreshLayout
local function HookViewerItems(viewer)
  for item in viewer.itemFramePool:EnumerateActive() do
    if not hookedItems[item] then
      hookedItems[item] = true
      hooksecurefunc(item, "SetTooltipsShown", OnItemSetTooltipsShown)
    end
    if tooltipsBlocked then item:SetMouseMotionEnabled(false) end
  end
end

local function OnViewerRefreshLayout(viewer)
  if CM.fadingActive then HookViewerItems(viewer) end
end

local function SetTooltipsBlocked(blocked)
  if tooltipsBlocked == blocked then return end
  tooltipsBlocked = blocked

  for _, viewer in ipairs(viewers) do
    for item in viewer.itemFramePool:EnumerateActive() do
      UpdateItemMouse(item, viewer)
    end
  end
end

local function GetFadeAlpha()
  if not CM.fadingActive or CM.inEditMode then return 1 end

  local playerFrame = _G.ElvUF_Player
  if not playerFrame then return 1 end
  if not playerFrame:IsVisible() then return 0 end

  return playerFrame:GetAlpha()
end

local function ApplyAlpha(force)
  local fade = GetFadeAlpha()
  if not force and fade == currentFade then return end
  currentFade = fade

  applying = true
  for _, viewer in ipairs(viewers) do
    viewer:SetAlpha((baseAlpha[viewer] or 1) * fade)
  end
  applying = false

  -- Anything short of fully faded in counts as faded (ElvUI fader minAlpha can be above 0)
  SetTooltipsBlocked(fade < 1)
end

-- Blizzard sets the viewer alpha itself (opacity setting, hidden while the override bar is shown),
-- remember it as the base and re-apply our multiplier on top
local function OnViewerSetAlpha(viewer, alpha)
  if applying or not CM.fadingActive then return end

  baseAlpha[viewer] = alpha
  if currentFade ~= 1 then
    applying = true
    viewer:SetAlpha(alpha * currentFade)
    applying = false
  end
end

local function OnPlayerAlphaChanged()
  if CM.fadingActive then ApplyAlpha() end
end

function CM:UpdateFadeAlpha()
  if self.fadingActive then ApplyAlpha() end
end

function CM:EnableFading()
  if not self.Initialized or self.fadingActive then return end

  local playerFrame = _G.ElvUF_Player
  if not playerFrame then return end

  self.fadingActive = true
  currentFade = 1

  for _, frameName in ipairs(self.frameOrder) do
    local viewer = _G[self.frameNames[frameName]]
    if viewer then
      viewers[#viewers + 1] = viewer
      baseAlpha[viewer] = viewer:GetAlpha()

      if not hookedViewers[viewer] then
        hookedViewers[viewer] = true
        hooksecurefunc(viewer, "SetAlpha", OnViewerSetAlpha)
      end

      if not hookedLayouts[viewer] then
        hookedLayouts[viewer] = true
        hooksecurefunc(viewer, "RefreshLayout", OnViewerRefreshLayout)
      end
      HookViewerItems(viewer)
    end
  end

  -- ElvUI's fader animates the player frame through SetAlpha, a hidden parent (pet battles) fires OnHide
  if not playerHooked then
    playerHooked = true
    hooksecurefunc(playerFrame, "SetAlpha", OnPlayerAlphaChanged)
    playerFrame:HookScript("OnShow", OnPlayerAlphaChanged)
    playerFrame:HookScript("OnHide", OnPlayerAlphaChanged)
  end

  ApplyAlpha(true)
end

function CM:DisableFading()
  if not self.fadingActive then return end
  self.fadingActive = false

  -- Hand mouse motion and alpha back to Blizzard
  SetTooltipsBlocked(false)

  applying = true
  for i, viewer in ipairs(viewers) do
    viewer:SetAlpha(baseAlpha[viewer] or 1)
    viewers[i] = nil
  end
  applying = false

  wipe(baseAlpha)
  currentFade = 1
end

function CM:EnableFadingAfterUnitsLoaded()
  local uf = E:GetModule("UnitFrames")

  -- Enable after units are loaded
  if uf.unitstoload ~= nil then
    self:SecureHook(uf, "LoadUnits", "EnableFading")
  else
    self:EnableFading()
  end
end
