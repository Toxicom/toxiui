local TXUI, F, E, I, V, P, G = unpack((select(2, ...)))
local CM = TXUI:GetModule("CooldownManager")
local ColorMod = TXUI:GetModule("ColorModifiers")

local _G = _G
local ipairs = ipairs
local GetActionInfo = GetActionInfo
local GetMacroSpell = GetMacroSpell
local GetBindingKey = GetBindingKey
local C_Spell = C_Spell
local C_CooldownViewer = C_CooldownViewer
local CreateFrame = CreateFrame
local hooksecurefunc = hooksecurefunc
local pairs = pairs

local NUM_ELVUI_BARS = 15

local keybindKeys = { "essential", "utility" }

-- Our overlay per item frame, kept here instead of on Blizzard's frames
local keybindOf = setmetatable({}, { __mode = "k" }) -- [itemFrame] = overlay frame
local keybindViewer = setmetatable({}, { __mode = "k" }) -- [itemFrame] = viewer the overlay belongs to
local hookedViewers = {} -- [viewer] = viewerKey, RefreshData post-hook installed (persists, gated by keybindsActive)

local function HideViewerKeybinds(viewer)
  if not viewer then return end
  for item, keybind in pairs(keybindOf) do
    if keybindViewer[item] == viewer then keybind:Hide() end
  end
end

function CM:ScanElvUIBindings()
  local result = {}

  for bar = 1, NUM_ELVUI_BARS do
    if bar ~= 11 and bar ~= 12 then
      for slot = 1, 12 do
        local btn = _G["ElvUI_Bar" .. bar .. "Button" .. slot]
        if btn and btn.action and btn.config then
          local binding = GetBindingKey(btn.config.keyBoundTarget)
          if binding then
            local actionType, id, subType = GetActionInfo(btn.action)
            local spellID

            if actionType == "spell" then
              spellID = id
            elseif actionType == "macro" then
              if subType == "spell" then
                spellID = id
              else
                spellID = GetMacroSpell(id)
              end
            end

            if spellID and not result[spellID] then result[spellID] = ColorMod:FormatKeybind(binding) end
          end
        end
      end
    end
  end

  return result
end

-- RefreshData fires often (combat, cooldown changes), so the action bar scan is cached
-- and only dropped when bindings or action bar contents change
function CM:GetBindingMap()
  if not self.bindingMap then self.bindingMap = self:ScanElvUIBindings() end
  return self.bindingMap
end

function CM:InvalidateBindingMap()
  self.bindingMap = nil
end

function CM:ResolveSpellBinding(spellID, bindingMap)
  if not spellID or spellID == 0 then return nil end

  if bindingMap[spellID] then return bindingMap[spellID] end

  -- Check override spell (e.g. talent-replaced abilities)
  local override = C_Spell.GetOverrideSpell(spellID)
  if override and bindingMap[override] then return bindingMap[override] end

  -- Check base spell
  local base = C_Spell.GetBaseSpell(spellID)
  if base and bindingMap[base] then return bindingMap[base] end

  return nil
end

local function GetKeybind(icon, viewer)
  local keybind = keybindOf[icon]
  if keybind then return keybind end

  keybind = CreateFrame("Frame", nil, icon)
  keybind:SetFrameStrata("MEDIUM")
  keybind:SetFrameLevel(icon:GetFrameLevel() + 1)
  keybind:SetAllPoints(icon)

  local text = keybind:CreateFontString(nil, "OVERLAY")
  text:SetTextColor(1, 1, 1, 1)

  keybind.text = text
  keybindOf[icon] = keybind
  keybindViewer[icon] = viewer

  return keybind
end

local function StyleKeybind(keybind, db, styleGeneration)
  -- Keep the overlay above the icon's own frame level
  local level = keybind:GetParent():GetFrameLevel() + 1
  if keybind:GetFrameLevel() ~= level then keybind:SetFrameLevel(level) end

  -- Font & position only change with settings, which re-enable the module and bump the generation
  if keybind.styleGeneration == styleGeneration then return end
  keybind.styleGeneration = styleGeneration

  local text = keybind.text
  text:ClearAllPoints()
  text:SetPoint(db.anchor, keybind:GetParent(), db.anchor, db.xOffset, db.yOffset)
  F.SetFontFromDB(db, "label", text, false)
end

function CM:RefreshViewerKeybinds(settingKey, bindingMap)
  local viewerName = self.frameNames[settingKey]
  local viewer = viewerName and _G[viewerName]
  if not viewer then return end

  local kdb = self.db.keybinds
  if not kdb or not kdb[settingKey] or not kdb[settingKey].enabled then
    HideViewerKeybinds(viewer)
    return
  end

  local viewerDB = kdb[settingKey]
  bindingMap = bindingMap or self:GetBindingMap()

  for child in viewer.itemFramePool:EnumerateActive() do
    if child.Icon and child.cooldownID then
      local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(child.cooldownID)
      local text

      if info then
        text = self:ResolveSpellBinding(info.spellID, bindingMap)
        if not text and info.overrideSpellID then text = self:ResolveSpellBinding(info.overrideSpellID, bindingMap) end
      end

      if text then
        local keybind = GetKeybind(child, viewer)
        StyleKeybind(keybind, viewerDB, self.keybindStyleGeneration)
        keybind.text:SetText(text)
        keybind:Show()
      elseif keybindOf[child] then
        keybindOf[child]:Hide()
      end
    end
  end
end

function CM:RefreshAllKeybinds()
  self:InvalidateBindingMap()
  local bindingMap = self:GetBindingMap()
  for _, key in ipairs(keybindKeys) do
    self:RefreshViewerKeybinds(key, bindingMap)
  end
end

do
  local delayCallback
  function CM:OnKeybindEvent()
    self:InvalidateBindingMap()

    if not delayCallback then delayCallback = function()
      if self.keybindsActive then self:RefreshAllKeybinds() end
    end end

    -- Small delay to let the game state settle after spec/binding changes
    E:Delay(0.1, delayCallback)
  end
end

-- Viewer RefreshData only runs on layout, data and shown state changes, not per cooldown tick
local function OnViewerRefreshData(viewer)
  if CM.keybindsActive then CM:RefreshViewerKeybinds(hookedViewers[viewer]) end
end

function CM:EnableKeybinds()
  if self.keybindsActive or not E.private.actionbar.enable then return end
  self.keybindsActive = true
  self.keybindStyleGeneration = (self.keybindStyleGeneration or 0) + 1
  self:InvalidateBindingMap()

  -- Slot/macro changes only drop the cache, the next RefreshData rescans
  F.Event.RegisterFrameEventAndCallback("ACTIONBAR_SLOT_CHANGED", self.InvalidateBindingMap, self)
  F.Event.RegisterFrameEventAndCallback("UPDATE_MACROS", self.InvalidateBindingMap, self)
  F.Event.RegisterFrameEventAndCallback("UPDATE_BINDINGS", self.OnKeybindEvent, self)
  F.Event.RegisterFrameEventAndCallback("PLAYER_SPECIALIZATION_CHANGED", self.OnKeybindEvent, self)
  F.Event.RegisterFrameEventAndCallback("PLAYER_TALENT_UPDATE", self.OnKeybindEvent, self)
  F.Event.RegisterFrameEventAndCallback("ACTIONBAR_HIDEGRID", self.OnKeybindEvent, self)
  F.Event.RegisterFrameEventAndCallback("ACTIONBAR_PAGE_CHANGED", self.OnKeybindEvent, self)
  F.Event.RegisterFrameEventAndCallback("UPDATE_BONUS_ACTIONBAR", self.OnKeybindEvent, self)
  F.Event.RegisterFrameEventAndCallback("UPDATE_SHAPESHIFT_FORM", self.OnKeybindEvent, self)

  for _, key in ipairs(keybindKeys) do
    local viewerName = self.frameNames[key]
    local viewer = viewerName and _G[viewerName]
    if viewer and not hookedViewers[viewer] then
      hookedViewers[viewer] = key
      hooksecurefunc(viewer, "RefreshData", OnViewerRefreshData)
    end
  end

  -- Initial refresh with retry — cooldownIDs may not be assigned yet on some characters
  local retries = 0
  local retryRefresh
  retryRefresh = function()
    if not self.keybindsActive then return end

    local ready = false
    for _, key in ipairs(keybindKeys) do
      local viewer = _G[self.frameNames[key]]
      if viewer then
        for child in viewer.itemFramePool:EnumerateActive() do
          if child.cooldownID then
            ready = true
            break
          end
        end
      end
      if ready then break end
    end

    if ready then
      self:RefreshAllKeybinds()
    elseif retries < 10 then
      retries = retries + 1
      E:Delay(0.5, retryRefresh)
    end
  end
  retryRefresh()
end

function CM:DisableKeybinds()
  if not self.keybindsActive then return end
  self.keybindsActive = false
  self:InvalidateBindingMap()

  F.Event.UnregisterFrameEventAndCallback("ACTIONBAR_SLOT_CHANGED", self)
  F.Event.UnregisterFrameEventAndCallback("UPDATE_MACROS", self)
  F.Event.UnregisterFrameEventAndCallback("UPDATE_BINDINGS", self)
  F.Event.UnregisterFrameEventAndCallback("PLAYER_SPECIALIZATION_CHANGED", self)
  F.Event.UnregisterFrameEventAndCallback("PLAYER_TALENT_UPDATE", self)
  F.Event.UnregisterFrameEventAndCallback("ACTIONBAR_HIDEGRID", self)
  F.Event.UnregisterFrameEventAndCallback("ACTIONBAR_PAGE_CHANGED", self)
  F.Event.UnregisterFrameEventAndCallback("UPDATE_BONUS_ACTIONBAR", self)
  F.Event.UnregisterFrameEventAndCallback("UPDATE_SHAPESHIFT_FORM", self)

  -- Hide all keybinds
  for _, key in ipairs(keybindKeys) do
    HideViewerKeybinds(_G[self.frameNames[key]])
  end
end
