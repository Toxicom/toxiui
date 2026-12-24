local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))
local CM = TXUI:GetModule("CooldownManager")

local InCombatLockdown = InCombatLockdown
local C_Timer_After = C_Timer.After
local hooksecurefunc = hooksecurefunc
local ceil = math.ceil
local max = math.max

-- The essential viewer only changes size inside its own Layout (end of RefreshLayout, icon
-- scale changes, OnShow), so a Layout post-hook replaces the old OnSizeChanged script hook, which
-- fired in the middle of Blizzard's code and tainted it (see Core.lua). Installed once, gated by flags.
local layoutHooked = false
local syncPending = false
local regenPending = false

local function GetSyncWidth(viewer, dw)
  local width = ceil(viewer:GetWidth())
  -- sometimes the width comes as fucking 1.003003002 etc. so make sure it's bigger than one button atleast
  if not width or width <= 30 then return end

  -- For when EssentialCooldownViewer is too small or no spells etc.
  if width <= 100 then width = F.Dpi(292) end -- default width

  -- Apply minimum width if set
  local minWidth = dw and dw.minWidth
  if minWidth and minWidth > 0 then width = max(width, minWidth) end

  return width
end

-- Writes the synced widths into the ElvUI DB and returns true when the player frame needs an update
function CM:ApplySyncedWidths()
  local viewer = self.essentialViewer
  local dw = self.db and self.db.dynamicWidth
  if not viewer or not dw or not dw.enabled then return false end

  local width = GetSyncWidth(viewer, dw)
  if not width then return false end

  local playerDB = E.db.unitframe.units.player
  if not playerDB then return false end

  local changed = false

  if dw.powerClassBars and self.cachedBarsWidth ~= width then
    self.cachedBarsWidth = width
    if playerDB.power and playerDB.power.enable then playerDB.power.detachedWidth = width end
    if playerDB.classbar and playerDB.classbar.enable then playerDB.classbar.detachedWidth = width end
    changed = true
  end

  if dw.castBar and self.cachedCastbarWidth ~= width and playerDB.castbar then
    self.cachedCastbarWidth = width
    playerDB.castbar.width = width
    changed = true
  end

  return changed
end

local function OnRegenEnabled()
  regenPending = false
  CM:OnDynamicWidthChanged()
end

function CM:OnDynamicWidthChanged()
  if not self.dynamicWidthActive or self.inEditMode then return end

  -- Resizing ElvUI's player frame isn't allowed in combat, catch up once combat ends
  if InCombatLockdown() then
    if not regenPending then
      regenPending = true
      F.Event.RegisterOnceFrameEventAndCallback("PLAYER_REGEN_ENABLED", OnRegenEnabled)
    end
    return
  end

  if self:ApplySyncedWidths() then
    local uf = E:GetModule("UnitFrames")
    if uf and uf.CreateAndUpdateUF then uf:CreateAndUpdateUF("player") end
  end
end

-- Layout can run several times in one frame (RefreshLayout + dirty OnUpdate), sync once afterwards
local function RunPendingSync()
  syncPending = false
  CM:OnDynamicWidthChanged()
end

local function OnEssentialLayout()
  if not CM.dynamicWidthActive or CM.inEditMode or syncPending then return end
  syncPending = true
  C_Timer_After(0, RunPendingSync)
end

function CM:EnableDynamicWidth()
  if not self.Initialized or not self.essentialViewer then return end

  self.dynamicWidthActive = true
  self.cachedBarsWidth = nil
  self.cachedCastbarWidth = nil

  if not layoutHooked then
    layoutHooked = true
    hooksecurefunc(self.essentialViewer, "Layout", OnEssentialLayout)
  end

  self:OnDynamicWidthChanged()
end

function CM:DisableDynamicWidth()
  self.dynamicWidthActive = false
  self.cachedBarsWidth = nil
  self.cachedCastbarWidth = nil
end

-- Pause syncing during Edit Mode (inEditMode gates every sync), clear caches so exit re-syncs
function CM:DisableDynamicWidthForEditMode()
  self.cachedBarsWidth = nil
  self.cachedCastbarWidth = nil
end

function CM:EnableDynamicWidthAfterEditMode()
  self:OnDynamicWidthChanged()
end
