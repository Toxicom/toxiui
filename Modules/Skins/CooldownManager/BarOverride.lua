local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))
local CM = TXUI:GetModule("CooldownManager")

local hooksecurefunc = hooksecurefunc

-- E:CheckRole fires on every PLAYER_ROLES_ASSIGNED (each group change in dungeons), so the player
-- frame is only rebuilt when an override actually flips a bar
local checkRoleHooked = false
local refreshPending = false

local function RefreshPlayerUF()
  refreshPending = false
  local uf = E:GetModule("UnitFrames")
  if uf and uf.CreateAndUpdateUF then uf:CreateAndUpdateUF("player") end
end

local function ApplyOverride(db, unitDB)
  if not db or not db.enabled or not unitDB then return false end

  local enable = not (db.specs and db.specs[E.myspecID])
  if unitDB.enable == enable then return false end

  unitDB.enable = enable
  return true
end

function CM:ApplyBarOverrides(force)
  if not self.barOverridesActive then return end

  local playerDB = E.db.unitframe and E.db.unitframe.units and E.db.unitframe.units.player
  if not playerDB then return end

  local classChanged = ApplyOverride(self.db.classBarOverride, playerDB.classbar)
  local powerChanged = ApplyOverride(self.db.powerBarOverride, playerDB.power)

  if (force or classChanged or powerChanged) and not refreshPending then
    refreshPending = true
    F.Event.ContinueOutOfCombat(RefreshPlayerUF)
  end
end

local function OnCheckRole()
  CM:ApplyBarOverrides()
end

function CM:EnableBarOverrides()
  self.barOverridesActive = true
  self:ApplyBarOverrides(true)

  if not checkRoleHooked then
    checkRoleHooked = true
    hooksecurefunc(E, "CheckRole", OnCheckRole)
  end
end

function CM:DisableBarOverrides()
  self.barOverridesActive = false
end
