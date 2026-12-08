-- Talentkompass 0.2.0 - Talent-Builds für WoW Forever
-- Zeigt den Build-Pfad deiner Klasse, meldet beim Stufenaufstieg das nächste Talent
-- und gibt Tipps für den Klassenlehrer. Das Addon verteilt keine Punkte selbst.

local ADDON_NAME = ...
local D = TalentKompassData
local GERMAN = (GetLocale() == "deDE")

local GOLD, GREEN, GREY, RED, WHITE = "|cffffd100", "|cff40ff40", "|cffa0a0a0", "|cffff6060", "|cffffffff"
local R = "|r"

local db, cdb            -- gespeicherte Einstellungen (Account / Charakter)
local classToken, classData
local ui = {}            -- Fensterelemente
local currentTab = "path"

-- ---------------------------------------------------------------- Hilfen

local function Say(msg)
  print(GOLD .. "Talentkompass:" .. R .. " " .. msg)
end

local function NameOf(row)
  return GERMAN and row.de or row.en
end

local function RankText(row)
  if row.mx == 1 then return "" end
  return " " .. row.r .. "/" .. row.mx
end

local function LevelText(row)
  if row.from == row.to then return tostring(row.from) end
  return row.from .. "-" .. row.to
end

local function PlayerLevel()
  return UnitLevel("player") or 1
end

local function CurrentSpecIndex()
  local i = cdb and cdb.spec or 1
  if not classData or not classData.specs[i] then i = 1 end
  return i
end

local function CurrentSpec()
  return classData and classData.specs[CurrentSpecIndex()]
end

-- Liefert den Pfad, dem der Spieler gerade folgt (Standard oder unkonventionell)
local function ActivePath(spec)
  spec = spec or CurrentSpec()
  if not spec then return nil, false end
  local useAlt = cdb and cdb.alt and cdb.alt[spec.key]
  if useAlt and spec.alt and spec.alt.path then
    return spec.alt.path, true
  end
  return spec.path, false
end

-- Zeilen des Pfads, die zu einer Stufe gehören
local function RowForLevel(path, level)
  for _, row in ipairs(path) do
    if level >= row.from and level <= row.to then return row end
  end
end

-- Welcher Rang wird auf dieser Stufe gelernt?
local function RankAtLevel(row, level)
  local first = row.r - (row.to - row.from)
  return first + (level - row.from)
end

-- ---------------------------------------------------------------- Inhalte der Reiter

local function HeaderLines(spec, path, isAlt)
  local level = PlayerLevel()
  local t = {}
  t[#t+1] = GOLD .. spec.name .. R .. "  " .. GREY .. "(" .. spec.role .. ")" .. R
  if isAlt then
    t[#t+1] = GREEN .. "Du folgst dem unkonventionellen Build: " .. spec.alt.title .. R
  end
  if level < 10 then
    t[#t+1] = "Talentpunkte gibt es ab Stufe 10. Bis dahin: einfach leveln."
  else
    local row = RowForLevel(path, level)
    local nextRow = RowForLevel(path, level + 1)
    if row then
      local rank = row.mx > 1 and (" (Rang " .. RankAtLevel(row, level) .. "/" .. row.mx .. ")") or ""
      t[#t+1] = "Stufe " .. level .. ": " .. GREEN .. NameOf(row) .. rank .. R .. " " .. GREY .. "[" .. row.tree .. "]" .. R
    end
    if nextRow and level < 60 then
      t[#t+1] = "Als Nächstes (Stufe " .. (level + 1) .. "): " .. WHITE .. NameOf(nextRow) .. R
    end
  end
  t[#t+1] = GREY .. "Verteilung auf Stufe 60: " .. (isAlt and spec.alt.dist or spec.dist) .. R
  t[#t+1] = ""
  return t
end

local function PathLines(path)
  local level = PlayerLevel()
  local t = {}
  for _, row in ipairs(path) do
    local color, mark = WHITE, "   "
    if level >= row.from and level <= row.to then
      color, mark = GREEN, GREEN .. ">> " .. R
    elseif row.to < level then
      color = GREY
    end
    local star = row.ms and (GOLD .. "  [Schlüsseltalent]" .. R) or ""
    t[#t+1] = mark .. GOLD .. "Stufe " .. LevelText(row) .. R .. "   " .. color .. NameOf(row) .. RankText(row) .. R .. "  " .. GREY .. "(" .. row.tree .. ")" .. R .. star
    t[#t+1] = "        " .. GREY .. row.fx .. R
  end
  return t
end

local function BuildPathTab()
  local spec = CurrentSpec()
  local path, isAlt = ActivePath(spec)
  local t = HeaderLines(spec, path, isAlt)
  t[#t+1] = spec.fun
  t[#t+1] = ""
  for _, line in ipairs(PathLines(path)) do t[#t+1] = line end
  return table.concat(t, "\n")
end

local function BuildTrapsTab()
  local spec = CurrentSpec()
  local t = {}
  t[#t+1] = GOLD .. "Darauf kommt es an" .. R
  for _, row in ipairs(spec.path) do
    if row.ms then
      t[#t+1] = "  " .. GREEN .. NameOf(row) .. R .. "  " .. GREY .. "Stufe " .. LevelText(row) .. R
      t[#t+1] = "      " .. GREY .. row.fx .. R
    end
  end
  t[#t+1] = ""
  t[#t+1] = GOLD .. "Klingt gut, ist aber eine Falle" .. R
  t[#t+1] = "  " .. RED .. spec.trap[1] .. R
  t[#t+1] = "      " .. spec.trap[2]
  t[#t+1] = "  " .. RED .. "Alte Classic-Guides verwenden" .. R
  t[#t+1] = "      Fast alle Bäume wurden für Forever umgeschrieben. Ein Classic-Build passt fast nie."
  t[#t+1] = "  " .. RED .. "Raid-Buff-Talente suchen" .. R
  t[#t+1] = "      Göttlicher Willen, Segen der Könige, Verbessertes Mal der Wildnis und Verbesserter Schlachtruf sind jetzt grundlegend."
  t[#t+1] = ""
  t[#t+1] = GOLD .. "Was sich bei " .. classData.name .. " geändert hat" .. R
  for _, c in ipairs(classData.changes) do t[#t+1] = "  - " .. c end
  return table.concat(t, "\n")
end

local function BuildTrainerTab()
  local t = {}
  t[#t+1] = GOLD .. "Unbedingt lernen" .. R
  for _, x in ipairs(classData.learn) do t[#t+1] = "  " .. GREEN .. "+" .. R .. " " .. x end
  t[#t+1] = ""
  t[#t+1] = GOLD .. "Getrost übergehen" .. R
  for _, x in ipairs(classData.skip) do t[#t+1] = "  " .. RED .. "-" .. R .. " " .. x end
  t[#t+1] = ""
  t[#t+1] = GOLD .. "Gut zu wissen" .. R
  for _, x in ipairs(D.tips) do t[#t+1] = "  - " .. x end
  t[#t+1] = ""
  t[#t+1] = GREY .. "Die Listen stammen aus Classic und wurden für Forever ergänzt. Einzelne Zauber können in Forever anders heißen oder grundlegend sein." .. R
  return table.concat(t, "\n")
end

local function BuildAltTab()
  local spec = CurrentSpec()
  local a = spec.alt
  local t = {}
  t[#t+1] = GOLD .. a.title .. R
  t[#t+1] = a.desc
  t[#t+1] = ""
  if not a.path then
    t[#t+1] = GREY .. "Gleiche Talente wie der Standard-Build - der Unterschied liegt in Ausrüstung oder Spielweise." .. R
    return table.concat(t, "\n")
  end
  t[#t+1] = GOLD .. "Zusätzlich" .. R
  for _, p in ipairs(a.plus) do
    t[#t+1] = "  " .. GREEN .. "+" .. p.d .. "  " .. (GERMAN and p.de or p.en) .. R .. "  " .. GREY .. "(" .. p.tree .. ")" .. R
    if p.fx ~= "" then t[#t+1] = "      " .. GREY .. p.fx .. R end
  end
  t[#t+1] = ""
  t[#t+1] = GOLD .. "Dafür weg" .. R
  for _, m in ipairs(a.minus) do
    local rest = (m.t > 0) and ("bleibt " .. m.t) or "entfällt"
    t[#t+1] = "  " .. RED .. "-" .. m.d .. "  " .. (GERMAN and m.de or m.en) .. R .. "  " .. GREY .. "(" .. m.tree .. ", " .. rest .. ")" .. R
  end
  t[#t+1] = ""
  t[#t+1] = GOLD .. "Kompletter Pfad (Verteilung " .. a.dist .. ")" .. R
  for _, line in ipairs(PathLines(a.path)) do t[#t+1] = line end
  return table.concat(t, "\n")
end

-- ---------------------------------------------------------------- Fenster

local TABS = {
  { key = "path",    label = "Build-Pfad" },
  { key = "traps",   label = "Fallen & Schlüssel" },
  { key = "trainer", label = "Klassenlehrer" },
  { key = "alt",     label = "Unkonventionell" },
}

-- Jede Zeile bekommt einen eigenen FontString (robuster als ein riesiger Textblock)
local function SetContent(text)
  local y, i = -4, 0
  for line in (text .. "\n"):gmatch("(.-)\n") do
    i = i + 1
    local fs = ui.lines[i]
    if not fs then
      fs = ui.child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      fs:SetWidth(572)
      fs:SetJustifyH("LEFT")
      fs:SetJustifyV("TOP")
      ui.lines[i] = fs
    end
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", ui.child, "TOPLEFT", 4, y)
    fs:SetText(line == "" and " " or line)
    fs:Show()
    local h = fs:GetStringHeight()
    if not h or h < 12 then h = 12 end
    y = y - h - 3
  end
  for j = i + 1, #ui.lines do ui.lines[j]:Hide() end
  ui.child:SetHeight(-y + 10)
end

local function Refresh()
  if not ui.frame or not ui.frame:IsShown() then return end
  local spec = CurrentSpec()
  ui.title:SetText("Talentkompass - " .. classData.name .. " (Stufe " .. PlayerLevel() .. ")")
  for i, b in ipairs(ui.specButtons) do
    local s = classData.specs[i]
    b:SetText(s.name)
    if i == CurrentSpecIndex() then b:LockHighlight() else b:UnlockHighlight() end
  end
  for _, b in ipairs(ui.tabButtons) do
    if b.key == currentTab then b:LockHighlight() else b:UnlockHighlight() end
  end
  local text
  if currentTab == "path" then text = BuildPathTab()
  elseif currentTab == "traps" then text = BuildTrapsTab()
  elseif currentTab == "trainer" then text = BuildTrainerTab()
  else text = BuildAltTab() end
  SetContent(text)
  ui.scroll:SetVerticalScroll(0)

  -- Knopf zum Umschalten zwischen Standard- und unkonventionellem Build
  local hasAlt = spec.alt and spec.alt.path
  if currentTab == "alt" and hasAlt then
    local _, isAlt = ActivePath(spec)
    ui.followButton:SetText(isAlt and "Zurück zum Standard-Build" or "Diesem Build folgen")
    ui.followButton:Show()
  else
    ui.followButton:Hide()
  end
end

local function CreateMainFrame()
  local f = CreateFrame("Frame", "TalentKompassFrame", UIParent, "BasicFrameTemplateWithInset")
  f:SetSize(640, 580)
  f:SetFrameStrata("DIALOG")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    db.pos = { point, relPoint, x, y }
  end)
  if db.pos then
    f:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
  else
    f:SetPoint("CENTER")
  end
  f:Hide()
  f:SetScript("OnShow", Refresh)
  tinsert(UISpecialFrames, "TalentKompassFrame") -- ESC schließt das Fenster

  ui.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  ui.title:SetPoint("TOP", 0, -5)

  -- Spezialisierungen
  ui.specButtons = {}
  for i = 1, 3 do
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(130, 24)
    b:SetPoint("TOPLEFT", 14 + (i - 1) * 136, -32)
    b:SetScript("OnClick", function()
      cdb.spec = i
      Refresh()
    end)
    ui.specButtons[i] = b
  end

  -- Reiter
  ui.tabButtons = {}
  for i, tab in ipairs(TABS) do
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(148, 22)
    b:SetPoint("TOPLEFT", 14 + (i - 1) * 152, -62)
    b:SetText(tab.label)
    b.key = tab.key
    b:SetScript("OnClick", function()
      currentTab = tab.key
      Refresh()
    end)
    ui.tabButtons[i] = b
  end

  -- Folgen-Knopf (nur im Reiter "Unkonventionell")
  ui.followButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  ui.followButton:SetSize(190, 24)
  ui.followButton:SetPoint("TOPRIGHT", -16, -32)
  ui.followButton:SetScript("OnClick", function()
    local spec = CurrentSpec()
    cdb.alt = cdb.alt or {}
    cdb.alt[spec.key] = not cdb.alt[spec.key]
    Say(cdb.alt[spec.key] and ("Du folgst jetzt dem Build \"" .. spec.alt.title .. "\".") or "Du folgst wieder dem Standard-Build.")
    Refresh()
  end)
  ui.followButton:Hide()

  -- Text mit Bildlaufleiste
  local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 14, -94)
  sf:SetPoint("BOTTOMRIGHT", -34, 12)
  local child = CreateFrame("Frame", nil, sf)
  child:SetSize(580, 10)
  sf:SetScrollChild(child)
  ui.lines = {}
  ui.frame, ui.scroll, ui.child = f, sf, child
end

local function Toggle(tab)
  if not classData then
    Say("Für deine Klasse gibt es noch keine Daten.")
    return
  end
  if not ui.frame then CreateMainFrame() end
  if tab then
    currentTab = tab
    ui.frame:Show()
    Refresh()
  elseif ui.frame:IsShown() then
    ui.frame:Hide()
  else
    ui.frame:Show()
  end
end

-- Klick im Addon-Menü (Addon-Fach neben der Minikarte)
function TalentKompass_OnAddonCompartmentClick()
  Toggle()
end

-- ---------------------------------------------------------------- Hinweisfenster beim Stufenaufstieg

local popup

local function CreatePopup()
  local p = CreateFrame("Frame", "TalentKompassPopup", UIParent, "BasicFrameTemplateWithInset")
  p:SetSize(400, 190)
  p:SetFrameStrata("DIALOG")
  p:SetClampedToScreen(true)
  p:SetMovable(true)
  p:EnableMouse(true)
  p:RegisterForDrag("LeftButton")
  p:SetScript("OnDragStart", p.StartMoving)
  p:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    db.popupPos = { point, relPoint, x, y }
  end)
  if db.popupPos then
    p:SetPoint(db.popupPos[1], UIParent, db.popupPos[2], db.popupPos[3], db.popupPos[4])
  else
    p:SetPoint("TOP", UIParent, "TOP", 0, -140)
  end
  p:Hide()

  p.title = p:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  p.title:SetPoint("TOP", 0, -5)

  p.level = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  p.level:SetPoint("TOPLEFT", 16, -34)
  p.level:SetPoint("RIGHT", -16, 0)
  p.level:SetJustifyH("LEFT")

  p.name = p:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  p.name:SetPoint("TOPLEFT", p.level, "BOTTOMLEFT", 0, -6)
  p.name:SetPoint("RIGHT", -16, 0)
  p.name:SetJustifyH("LEFT")

  p.fx = p:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  p.fx:SetPoint("TOPLEFT", p.name, "BOTTOMLEFT", 0, -6)
  p.fx:SetPoint("RIGHT", -16, 0)
  p.fx:SetJustifyH("LEFT")
  p.fx:SetJustifyV("TOP")

  p.key = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  p.key:SetPoint("TOPLEFT", p.fx, "BOTTOMLEFT", 0, -6)
  p.key:SetPoint("RIGHT", -16, 0)
  p.key:SetJustifyH("LEFT")

  p.ok = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  p.ok:SetSize(90, 24)
  p.ok:SetPoint("BOTTOMRIGHT", -14, 12)
  p.ok:SetText("OK")
  p.ok:SetScript("OnClick", function() p:Hide() end)

  p.open = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  p.open:SetSize(140, 24)
  p.open:SetPoint("RIGHT", p.ok, "LEFT", -8, 0)
  p.open:SetText("Build anzeigen")

  p.mute = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  p.mute:SetSize(120, 24)
  p.mute:SetPoint("BOTTOMLEFT", 14, 12)
  p.mute:SetText("Nicht mehr zeigen")
  p.mute:SetScript("OnClick", function()
    db.popup = false
    p:Hide()
    Say("Hinweisfenster aus. Mit " .. GOLD .. "/tk fenster" .. R .. " schaltest du es wieder ein.")
  end)

  tinsert(UISpecialFrames, "TalentKompassPopup") -- ESC schließt auch dieses Fenster
  popup = p
end

local function ShowPopup(level, row)
  if not popup then CreatePopup() end
  local spec = CurrentSpec()
  local _, isAlt = ActivePath(spec)
  popup.title:SetText("Talentkompass - neuer Talentpunkt")
  popup.level:SetText("Stufe " .. level .. "  -  " .. spec.name .. (isAlt and ("  (" .. spec.alt.title .. ")") or ""))
  local rank = row.mx > 1 and ("  " .. WHITE .. "Rang " .. RankAtLevel(row, level) .. "/" .. row.mx .. R) or ""
  popup.name:SetText(GREEN .. NameOf(row) .. R .. rank .. "  " .. GREY .. "[" .. row.tree .. "]" .. R)
  popup.fx:SetText(row.fx)
  if row.ms then
    popup.key:SetText(GOLD .. "Schlüsseltalent deines Builds" .. R)
  else
    local nextRow = RowForLevel(ActivePath(spec), level + 1)
    popup.key:SetText(nextRow and level < 60 and (GREY .. "Danach (Stufe " .. (level + 1) .. "): " .. NameOf(nextRow) .. R) or "")
  end
  popup.open:SetScript("OnClick", function()
    popup:Hide()
    Toggle("path")
  end)
  -- Höhe an den Text anpassen
  local h = 34 + (popup.level:GetStringHeight() or 14) + (popup.name:GetStringHeight() or 18)
          + (popup.fx:GetStringHeight() or 14) + (popup.key:GetStringHeight() or 12) + 70
  popup:SetHeight(math.max(170, h))
  popup:Show()
  if PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LOG_OPEN then
    pcall(PlaySound, SOUNDKIT.IG_QUEST_LOG_OPEN)
  end
end

-- ---------------------------------------------------------------- Knopf an der Minikarte

local minimapButton

local function PlaceMinimapButton()
  local angle = math.rad(db.minimapAngle or 210)
  local radius = (Minimap:GetWidth() / 2) + 10
  minimapButton:ClearAllPoints()
  minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function CreateMinimapButton()
  if not Minimap then return end
  local b = CreateFrame("Button", "TalentKompassMinimapButton", Minimap)
  b:SetSize(31, 31)
  b:SetFrameStrata("MEDIUM")
  b:SetFrameLevel(8)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:RegisterForDrag("LeftButton")
  b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local bg = b:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(20, 20)
  bg:SetPoint("TOPLEFT", 7, -5)

  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
  icon:SetSize(17, 17)
  icon:SetPoint("TOPLEFT", 7, -6)

  local border = b:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")

  b:SetScript("OnClick", function(_, button)
    if button == "RightButton" then Toggle("trainer") else Toggle() end
  end)
  b:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local cx, cy = GetCursorPosition()
      local scale = Minimap:GetEffectiveScale()
      cx, cy = cx / scale, cy / scale
      db.minimapAngle = math.deg(math.atan2(cy - my, cx - mx))
      PlaceMinimapButton()
    end)
  end)
  b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Talentkompass")
    GameTooltip:AddLine("Linksklick: Fenster öffnen", 1, 1, 1)
    GameTooltip:AddLine("Rechtsklick: Klassenlehrer-Tipps", 1, 1, 1)
    GameTooltip:AddLine("Ziehen: Knopf verschieben", 0.7, 0.7, 0.7)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)

  minimapButton = b
  PlaceMinimapButton()
  if db.minimap == false then b:Hide() end
end

-- ---------------------------------------------------------------- Ereignisse

local function AnnounceLevel(level)
  if level < 10 then return end
  local spec = CurrentSpec()
  local path = ActivePath(spec)
  local row = RowForLevel(path, level)
  if not row then return end
  if db.popup then ShowPopup(level, row) end
  if not db.announce then return end
  local rank = row.mx > 1 and (" (Rang " .. RankAtLevel(row, level) .. "/" .. row.mx .. ")") or ""
  Say("Stufe " .. level .. " - neuer Talentpunkt: " .. GREEN .. NameOf(row) .. rank .. R .. " " .. GREY .. "[" .. row.tree .. "]" .. R)
  Say(GREY .. row.fx .. R)
  if row.ms then Say(GOLD .. "Das ist ein Schlüsseltalent deines Builds." .. R) end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_LEVEL_UP")
events:RegisterEvent("TRAINER_SHOW")

events:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
    TalentKompassDB = TalentKompassDB or {}
    TalentKompassCharDB = TalentKompassCharDB or {}
    db, cdb = TalentKompassDB, TalentKompassCharDB
    if db.announce == nil then db.announce = true end
    if db.trainerHint == nil then db.trainerHint = true end
    if db.popup == nil then db.popup = true end
    if db.minimap == nil then db.minimap = true end

  elseif event == "PLAYER_LOGIN" then
    local _, token = UnitClass("player")
    classToken = token
    classData = D.classes[token]
    if classData then
      CreateMinimapButton()
      Say("geladen. " .. GOLD .. "/tk" .. R .. " öffnet das Fenster, " .. GOLD .. "/tk hilfe" .. R .. " zeigt alle Befehle.")
    else
      Say("Für deine Klasse gibt es noch keine Daten.")
    end

  elseif event == "PLAYER_LEVEL_UP" then
    if classData then
      AnnounceLevel(arg1)
      if ui.frame and ui.frame:IsShown() then
        C_Timer.After(0.5, Refresh) -- UnitLevel liefert den neuen Wert erst kurz danach
      end
    end

  elseif event == "TRAINER_SHOW" then
    if classData and db.trainerHint then
      Say("Beim Klassenlehrer? " .. GOLD .. "/tk lehrer" .. R .. " zeigt, was du lernen und was du auslassen kannst.")
    end
  end
end)

-- ---------------------------------------------------------------- Befehle

local HELP = {
  GOLD .. "/tk" .. R .. " - Fenster öffnen oder schließen",
  GOLD .. "/tk lehrer" .. R .. " - Tipps für den Klassenlehrer",
  GOLD .. "/tk fallen" .. R .. " - Schlüsseltalente und Fallen",
  GOLD .. "/tk alt" .. R .. " - unkonventioneller Build",
  GOLD .. "/tk spec 1|2|3" .. R .. " - Spezialisierung wählen",
  GOLD .. "/tk fenster" .. R .. " - Hinweisfenster beim Stufenaufstieg an/aus",
  GOLD .. "/tk ansage" .. R .. " - Chat-Hinweis beim Stufenaufstieg an/aus",
  GOLD .. "/tk minimap" .. R .. " - Knopf an der Minikarte an/aus",
  GOLD .. "/tk test" .. R .. " - Hinweisfenster zur Probe zeigen",
  GOLD .. "/tk lehrertipp" .. R .. " - Hinweis beim Klassenlehrer an/aus",
}

SLASH_TALENTKOMPASS1 = "/tk"
SLASH_TALENTKOMPASS2 = "/talentkompass"
SlashCmdList.TALENTKOMPASS = function(msg)
  msg = strtrim((msg or ""):lower())
  local cmd, arg = msg:match("^(%S*)%s*(.-)$")
  if cmd == "" then
    Toggle()
  elseif cmd == "lehrer" then
    Toggle("trainer")
  elseif cmd == "fallen" then
    Toggle("traps")
  elseif cmd == "alt" then
    Toggle("alt")
  elseif cmd == "pfad" then
    Toggle("path")
  elseif cmd == "spec" then
    local n = tonumber(arg)
    if classData and n and classData.specs[n] then
      cdb.spec = n
      Say("Spezialisierung: " .. classData.specs[n].name)
      if ui.frame then Refresh() end
    else
      Say("Bitte /tk spec 1, 2 oder 3 eingeben.")
    end
  elseif cmd == "ansage" then
    db.announce = not db.announce
    Say("Chat-Hinweis beim Stufenaufstieg " .. (db.announce and "an." or "aus."))
  elseif cmd == "fenster" then
    db.popup = not db.popup
    Say("Hinweisfenster beim Stufenaufstieg " .. (db.popup and "an." or "aus."))
  elseif cmd == "minimap" then
    db.minimap = not db.minimap
    if minimapButton then
      if db.minimap then minimapButton:Show() else minimapButton:Hide() end
    end
    Say("Knopf an der Minikarte " .. (db.minimap and "an." or "aus."))
  elseif cmd == "test" then
    if not classData then return end
    local level = math.max(10, math.min(60, PlayerLevel()))
    local row = RowForLevel(ActivePath(), level)
    if row then ShowPopup(level, row) end
  elseif cmd == "lehrertipp" then
    db.trainerHint = not db.trainerHint
    Say("Hinweis beim Klassenlehrer " .. (db.trainerHint and "an." or "aus."))
  else
    for _, line in ipairs(HELP) do print(line) end
  end
end
