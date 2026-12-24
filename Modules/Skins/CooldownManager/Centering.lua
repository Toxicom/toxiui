local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))
local CM = TXUI:GetModule("CooldownManager")

local _G = _G
local ipairs = ipairs
local sort = table.sort
local floor = math.floor
local ceil = math.ceil
local min = math.min
local max = math.max
local wipe = wipe
local tonumber = tonumber
local hooksecurefunc = hooksecurefunc

local centeringKeys = { "essential", "utility", "buff" }

-- Reusable table to avoid garbage per CenterViewer call
local shownBuffer = {}

-- Hooks are plain hooksecurefunc post-hooks that stay for the session and are gated by
-- CM.centeringActive + the per-viewer setting. hooksecurefunc restores Blizzard's taint after our
-- code runs, OnShow/OnHide script hooks on the item frames did not and tainted Blizzard's aura
-- processing (see Core.lua). State lives in local tables, never on Blizzard's frames.
local viewerKeyOf = {} -- [viewer] = viewerKey, Layout post-hook installed
local itemViewerKey = setmetatable({}, { __mode = "k" }) -- [itemFrame] = viewerKey, UpdateShownState post-hook installed
local itemShown = setmetatable({}, { __mode = "k" }) -- [itemFrame] = shown state we last centered for

local function sortByLayoutIndex(a, b)
  return (a.layoutIndex or 0) < (b.layoutIndex or 0)
end

local function IsCenteringEnabled(viewerKey)
  return CM.centeringActive and CM.db.centering[viewerKey]
end

function CM:CenterViewer(viewerKey)
  if self._centeringIcons then return end

  local viewer = _G[self.frameNames[viewerKey]]
  if not viewer or viewer:IsEditing() then return end
  if not viewer:IsHorizontal() then return end -- skip vertical viewers

  wipe(shownBuffer)
  for child in viewer.itemFramePool:EnumerateActive() do
    if child:IsShown() then shownBuffer[#shownBuffer + 1] = child end
  end

  local count = #shownBuffer
  if count == 0 then return end

  if count > 1 then sort(shownBuffer, sortByLayoutIndex) end

  local iconWidth = floor(shownBuffer[1]:GetWidth() + 0.5)
  local iconHeight = floor(shownBuffer[1]:GetHeight() + 0.5)
  if iconWidth <= 0 or iconHeight <= 0 then return end

  local xSpacing = viewer.childXPadding or 4
  local ySpacing = viewer.childYPadding or 4

  local step = iconWidth + xSpacing
  -- Ensure stride is sane; fall back to calculated value and clamp to at least 1
  local stride = tonumber(viewer.stride)
  if not stride or stride < 1 then stride = floor((floor(viewer:GetWidth() + 0.5) + xSpacing) / step) end
  local maxPerRow = max(1, stride)
  local rows = ceil(count / maxPerRow)

  self._centeringIcons = true

  for row = 1, rows do
    local startIndex = (row - 1) * maxPerRow + 1
    local endIndex = min(row * maxPerRow, count)
    local rowCount = endIndex - startIndex + 1

    local rowWidth = rowCount * iconWidth + (rowCount - 1) * xSpacing
    local startX = -(rowWidth - iconWidth) / 2
    local yPos = -((row - 1) * (iconHeight + ySpacing))

    for i = 0, rowCount - 1 do
      local icon = shownBuffer[startIndex + i]
      if icon.DebuffBorder then icon.DebuffBorder:SetAlpha(0) end

      icon:ClearAllPoints()
      icon:SetPoint("TOP", viewer, "TOP", startX + i * step, yPos)
    end
  end

  self._centeringIcons = false
end

function CM:AlignBuffBarViewer()
  if self._centeringIcons then return end

  local viewer = _G[self.frameNames.buffBar]
  if not viewer or viewer:IsEditing() then return end

  wipe(shownBuffer)
  for child in viewer.itemFramePool:EnumerateActive() do
    if child:IsShown() and child:GetHeight() > 1 then shownBuffer[#shownBuffer + 1] = child end
  end

  local count = #shownBuffer
  if count == 0 then return end

  if count > 1 then sort(shownBuffer, sortByLayoutIndex) end

  local barHeight = floor(shownBuffer[1]:GetHeight() + 0.5)
  if barHeight <= 0 then return end

  local ySpacing = viewer.childYPadding or 4

  -- The viewer auto-sizes to its content. Using two-point (BOTTOMLEFT+BOTTOMRIGHT) anchors on bars
  -- creates a circular dependency: bars stretch to viewer width → viewer shrinks to bar width → 1px loop.
  -- Fix: snapshot viewer width once and use a single anchor + explicit SetWidth on each bar.
  -- Guard: if viewer is in its transient collapsed state (w<=1), bail and wait for the next layout.
  local barWidth = floor(viewer:GetWidth() + 0.5)
  if barWidth <= 1 then return end

  self._centeringIcons = true

  for i = 1, count do
    local bar = shownBuffer[i]
    bar:ClearAllPoints()
    bar:SetWidth(barWidth)
    bar:SetHeight(barHeight)
    bar:SetPoint("BOTTOMLEFT", viewer, "BOTTOMLEFT", 0, (i - 1) * (barHeight + ySpacing))
  end

  self._centeringIcons = false
end

function CM:UpdateViewerCentering(viewerKey)
  if viewerKey == "buffBar" then
    self:AlignBuffBarViewer()
  else
    self:CenterViewer(viewerKey)
  end
end

function CM:CenterAllViewers()
  if not self.centeringActive then return end

  for _, key in ipairs(centeringKeys) do
    if self.db.centering[key] then self:CenterViewer(key) end
  end
  if self.db.centering.buffBar then self:AlignBuffBarViewer() end
end

-- Blizzard only changes an item's visibility through UpdateShownState (buff gained/lost with
-- "hide when inactive", settings panel, edit mode). It is called far more often than the state
-- changes, so only re-center on an actual change.
local function OnItemShownState(item)
  local shown = item:IsShown()
  if itemShown[item] == shown then return end
  itemShown[item] = shown

  local viewerKey = itemViewerKey[item]
  if IsCenteringEnabled(viewerKey) then CM:UpdateViewerCentering(viewerKey) end
end

-- New pool frames are only created inside RefreshLayout, which ends with Layout, so hooking the
-- active frames from the Layout hook catches every frame the viewer ever uses
local function HookNewItems(viewer, viewerKey)
  for item in viewer.itemFramePool:EnumerateActive() do
    if not itemViewerKey[item] then
      itemViewerKey[item] = viewerKey
      hooksecurefunc(item, "UpdateShownState", OnItemShownState)
    end
    itemShown[item] = item:IsShown()
  end
end

-- GridLayoutFrameMixin:Layout positions every item, it runs at the end of RefreshLayout, on show
-- and whenever the layout is marked dirty
local function OnViewerLayout(viewer)
  local viewerKey = viewerKeyOf[viewer]
  if not IsCenteringEnabled(viewerKey) then return end

  HookNewItems(viewer, viewerKey)
  CM:UpdateViewerCentering(viewerKey)
end

function CM:SetupViewerCentering(viewerKey)
  local viewer = _G[self.frameNames[viewerKey]]
  if not viewer or not viewer.itemFramePool then return end

  if not viewerKeyOf[viewer] then
    viewerKeyOf[viewer] = viewerKey
    hooksecurefunc(viewer, "Layout", OnViewerLayout)
  end

  HookNewItems(viewer, viewerKey)
  self:UpdateViewerCentering(viewerKey)
end

function CM:EnableCentering()
  if not self.Initialized then return end
  self.centeringActive = true

  for _, key in ipairs(self.frameOrder) do
    if self.db.centering[key] then self:SetupViewerCentering(key) end
  end
end

function CM:DisableCentering()
  self.centeringActive = false
  -- Hooks stay installed and are gated by centeringActive, Blizzard's next Layout restores its positions
end
