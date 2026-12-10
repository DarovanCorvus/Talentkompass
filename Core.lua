-- Talentkompass - Talent-Builds für WoW Forever / talent builds for WoW Forever
-- Zeigt den Build-Pfad deiner Klasse, meldet beim Stufenaufstieg das nächste Talent
-- und gibt Tipps für den Klassenlehrer. Das Addon verteilt keine Punkte selbst.
-- Shows your class's build path, announces the next talent on level-up and gives
-- class trainer tips. The addon never spends points itself.

local ADDON_NAME = ...
local D = TalentKompassData

local GOLD, GREEN, GREY, RED, WHITE = "|cffffd100", "|cff40ff40", "|cffa0a0a0", "|cffff6060", "|cffffffff"
local R = "|r"

local db, cdb            -- gespeicherte Einstellungen (Account / Charakter)
local classData
local ui = {}
local currentTab = "path"

-- ---------------------------------------------------------------- Sprache / language

local S = {
  de = {
    loaded = "geladen. %s öffnet das Fenster, %s zeigt alle Befehle.",
    noClass = "Für deine Klasse gibt es noch keine Daten.",
    title = "Talentkompass - %s (Stufe %d)",
    tabPath = "Build-Pfad", tabTraps = "Fallen & Schlüssel", tabTrainer = "Klassenlehrer", tabAlt = "Unkonventionell",
    follow = "Diesem Build folgen", unfollow = "Zurück zum Standard-Build",
    nowFollowing = "Du folgst jetzt dem Build \"%s\".", backToStd = "Du folgst wieder dem Standard-Build.",
    followingAlt = "Du folgst dem unkonventionellen Build: %s",
    noTalentsYet = "Talentpunkte gibt es ab Stufe 10. Bis dahin: einfach leveln.",
    levelNow = "Stufe %d: ", nextUp = "Als Nächstes (Stufe %d): ", dist = "Verteilung auf Stufe 60: %s",
    level = "Stufe", rank = "Rang", keyTalent = "[Schlüsseltalent]",
    whatMatters = "Darauf kommt es an", trapsHead = "Klingt gut, ist aber eine Falle",
    trapOldGuides = "Alte Classic-Guides verwenden",
    trapOldGuidesTxt = "Fast alle Bäume wurden für Forever umgeschrieben. Ein Classic-Build passt fast nie.",
    trapBuffs = "Raid-Buff-Talente suchen",
    trapBuffsTxt = "Göttlicher Willen, Segen der Könige, Verbessertes Mal der Wildnis und Verbesserter Schlachtruf sind jetzt grundlegend.",
    changedFor = "Was sich geändert hat: %s",
    learnHead = "Unbedingt lernen", skipHead = "Getrost übergehen", tipsHead = "Gut zu wissen",
    trainerNote = "Die Listen stammen aus Classic und wurden für Forever ergänzt. Einzelne Zauber können in Forever anders heißen oder grundlegend sein.",
    sameTalents = "Gleiche Talente wie der Standard-Build - der Unterschied liegt in Ausrüstung oder Spielweise.",
    plusHead = "Zusätzlich", minusHead = "Dafür weg", keeps = "bleibt %d", dropped = "entfällt",
    fullPath = "Kompletter Pfad (Verteilung %s)",
    announce = "Stufe %d - neuer Talentpunkt: ", announceKey = "Das ist ein Schlüsseltalent deines Builds.",
    popupTitle = "Talentkompass - neuer Talentpunkt", popupKey = "Schlüsseltalent deines Builds",
    popupNext = "Danach (Stufe %d): ", ok = "OK", showBuild = "Build anzeigen", mute = "Nicht mehr zeigen",
    muted = "Hinweisfenster aus. Mit %s schaltest du es wieder ein.",
    trainerHint = "Beim Klassenlehrer? %s zeigt, was du lernen und was du auslassen kannst.",
    mmLeft = "Linksklick: Fenster öffnen", mmRight = "Rechtsklick: Klassenlehrer-Tipps", mmDrag = "Ziehen: Knopf verschieben",
    spec = "Spezialisierung: %s", specUsage = "Bitte /tk spec 1, 2 oder 3 eingeben.",
    on = "an.", off = "aus.",
    announceToggle = "Chat-Hinweis beim Stufenaufstieg ", popupToggle = "Hinweisfenster beim Stufenaufstieg ",
    minimapToggle = "Knopf an der Minikarte ", trainerToggle = "Hinweis beim Klassenlehrer ",
    langSet = "Sprache: Deutsch.", langUsage = "Bitte /tk sprache de oder /tk sprache en eingeben.",
    help = {
      "/tk - Fenster öffnen oder schließen",
      "/tk lehrer - Tipps für den Klassenlehrer",
      "/tk fallen - Schlüsseltalente und Fallen",
      "/tk alt - unkonventioneller Build",
      "/tk spec 1-3 - Spezialisierung wählen",
      "/tk fenster - Hinweisfenster beim Stufenaufstieg an/aus",
      "/tk test - Hinweisfenster zur Probe zeigen",
      "/tk ansage - Chat-Hinweis beim Stufenaufstieg an/aus",
      "/tk minimap - Knopf an der Minikarte an/aus",
      "/tk lehrertipp - Hinweis beim Klassenlehrer an/aus",
      "/tk sprache de/en - Sprache wählen (Standard: wie der Spiel-Client)",
    },
  },
  en = {
    loaded = "loaded. %s opens the window, %s lists all commands.",
    noClass = "There is no data for your class yet.",
    title = "Talentkompass - %s (level %d)",
    tabPath = "Build path", tabTraps = "Traps & key talents", tabTrainer = "Class trainer", tabAlt = "Unconventional",
    follow = "Follow this build", unfollow = "Back to standard build",
    nowFollowing = "You are now following the build \"%s\".", backToStd = "You are following the standard build again.",
    followingAlt = "You are following the unconventional build: %s",
    noTalentsYet = "Talent points start at level 10. Until then: just level up.",
    levelNow = "Level %d: ", nextUp = "Next (level %d): ", dist = "Distribution at level 60: %s",
    level = "Level", rank = "Rank", keyTalent = "[key talent]",
    whatMatters = "What really matters", trapsHead = "Sounds good, but it's a trap",
    trapOldGuides = "Using old Classic guides",
    trapOldGuidesTxt = "Almost every tree was rewritten for Forever. A Classic build almost never fits.",
    trapBuffs = "Looking for raid buff talents",
    trapBuffsTxt = "Divine Spirit, Blessing of Kings, Improved Mark of the Wild and Improved Battle Shout are baseline now.",
    changedFor = "What changed for the %s",
    learnHead = "Definitely learn", skipHead = "Safe to skip", tipsHead = "Good to know",
    trainerNote = "These lists come from Classic and were extended for Forever. Some spells may have different names or be baseline in Forever.",
    sameTalents = "Same talents as the standard build - the difference lies in gear or playstyle.",
    plusHead = "Added", minusHead = "Removed in exchange", keeps = "keeps %d", dropped = "dropped",
    fullPath = "Full path (distribution %s)",
    announce = "Level %d - new talent point: ", announceKey = "This is a key talent of your build.",
    popupTitle = "Talentkompass - new talent point", popupKey = "Key talent of your build",
    popupNext = "Next (level %d): ", ok = "OK", showBuild = "Show build", mute = "Don't show again",
    muted = "Popup turned off. Use %s to turn it back on.",
    trainerHint = "At your class trainer? %s shows what to learn and what to skip.",
    mmLeft = "Left-click: open window", mmRight = "Right-click: class trainer tips", mmDrag = "Drag: move button",
    spec = "Specialization: %s", specUsage = "Please enter /tk spec 1, 2 or 3.",
    on = "on.", off = "off.",
    announceToggle = "Chat message on level-up ", popupToggle = "Popup on level-up ",
    minimapToggle = "Minimap button ", trainerToggle = "Class trainer hint ",
    langSet = "Language: English.", langUsage = "Please enter /tk lang de or /tk lang en.",
    help = {
      "/tk - open or close the window",
      "/tk trainer - class trainer tips",
      "/tk traps - key talents and traps",
      "/tk alt - unconventional build",
      "/tk spec 1-3 - choose specialization",
      "/tk popup - level-up popup on/off",
      "/tk test - show the popup as a preview",
      "/tk announce - level-up chat message on/off",
      "/tk minimap - minimap button on/off",
      "/tk trainertip - class trainer hint on/off",
      "/tk lang de/en - choose language (default: same as your game client)",
    },
  },
}

local function IsGerman()
  if db and db.lang then return db.lang == "de" end
  return GetLocale() == "deDE"
end

local function T(key) return (IsGerman() and S.de or S.en)[key] end

-- Liefert das Feld in der aktiven Sprache (Feld oder FeldEN) / localized data field
local function X(obj, field)
  if not IsGerman() and obj[field .. "EN"] ~= nil then return obj[field .. "EN"] end
  return obj[field]
end

-- ---------------------------------------------------------------- Hilfen

local function Say(msg)
  print(GOLD .. "Talentkompass:" .. R .. " " .. msg)
end

local function NameOf(row) return IsGerman() and row.de or row.en end

local function RankText(row)
  if row.mx == 1 then return "" end
  return " " .. row.r .. "/" .. row.mx
end

local function LevelText(row)
  if row.from == row.to then return tostring(row.from) end
  return row.from .. "-" .. row.to
end

local function PlayerLevel() return UnitLevel("player") or 1 end

local function CurrentSpecIndex()
  local i = cdb and cdb.spec or 1
  if not classData or not classData.specs[i] then i = 1 end
  return i
end

local function CurrentSpec() return classData and classData.specs[CurrentSpecIndex()] end

local function ActivePath(spec)
  spec = spec or CurrentSpec()
  if not spec then return nil, false end
  if cdb and cdb.alt and cdb.alt[spec.key] and spec.alt and spec.alt.path then
    return spec.alt.path, true
  end
  return spec.path, false
end

local function RowForLevel(path, level)
  for _, row in ipairs(path) do
    if level >= row.from and level <= row.to then return row end
  end
end

local function RankAtLevel(row, level)
  return row.r - (row.to - row.from) + (level - row.from)
end

local function RankSuffix(row, level)
  if row.mx <= 1 then return "" end
  return " (" .. T("rank") .. " " .. RankAtLevel(row, level) .. "/" .. row.mx .. ")"
end

-- Rang hinter dem nächsten Talent, z. B. " 2/5" / rank after the next talent
local function NextRank(row, level)
  if row.mx <= 1 then return "" end
  return " " .. RankAtLevel(row, level) .. "/" .. row.mx
end

-- ---------------------------------------------------------------- Inhalte der Reiter

local function HeaderLines(spec, path, isAlt)
  local level = PlayerLevel()
  local t = {}
  t[#t+1] = GOLD .. X(spec, "name") .. R .. "  " .. GREY .. "(" .. X(spec, "role") .. ")" .. R
  if isAlt then t[#t+1] = GREEN .. string.format(T("followingAlt"), X(spec.alt, "title")) .. R end
  if level < 10 then
    t[#t+1] = T("noTalentsYet")
  else
    local row = RowForLevel(path, level)
    if row then
      t[#t+1] = string.format(T("levelNow"), level) .. GREEN .. NameOf(row) .. RankSuffix(row, level) .. R .. " " .. GREY .. "[" .. X(row, "tree") .. "]" .. R
    end
    local nextRow = RowForLevel(path, level + 1)
    if nextRow and level < 60 then
      t[#t+1] = string.format(T("nextUp"), level + 1) .. WHITE .. NameOf(nextRow) .. NextRank(nextRow, level + 1) .. R
    end
  end
  t[#t+1] = GREY .. string.format(T("dist"), isAlt and spec.alt.dist or spec.dist) .. R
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
    local star = row.ms and (GOLD .. "  " .. T("keyTalent") .. R) or ""
    t[#t+1] = mark .. GOLD .. T("level") .. " " .. LevelText(row) .. R .. "   " .. color .. NameOf(row) .. RankText(row) .. R .. "  " .. GREY .. "(" .. X(row, "tree") .. ")" .. R .. star
    t[#t+1] = "        " .. GREY .. X(row, "fx") .. R
  end
  return t
end

local function BuildPathTab()
  local spec = CurrentSpec()
  local path, isAlt = ActivePath(spec)
  local t = HeaderLines(spec, path, isAlt)
  t[#t+1] = X(spec, "fun")
  t[#t+1] = ""
  for _, line in ipairs(PathLines(path)) do t[#t+1] = line end
  return table.concat(t, "\n")
end

local function BuildTrapsTab()
  local spec = CurrentSpec()
  local trap = X(spec, "trap")
  local t = {}
  t[#t+1] = GOLD .. T("whatMatters") .. R
  for _, row in ipairs(spec.path) do
    if row.ms then
      t[#t+1] = "  " .. GREEN .. NameOf(row) .. R .. "  " .. GREY .. T("level") .. " " .. LevelText(row) .. R
      t[#t+1] = "      " .. GREY .. X(row, "fx") .. R
    end
  end
  t[#t+1] = ""
  t[#t+1] = GOLD .. T("trapsHead") .. R
  t[#t+1] = "  " .. RED .. trap[1] .. R
  t[#t+1] = "      " .. trap[2]
  t[#t+1] = "  " .. RED .. T("trapOldGuides") .. R
  t[#t+1] = "      " .. T("trapOldGuidesTxt")
  t[#t+1] = "  " .. RED .. T("trapBuffs") .. R
  t[#t+1] = "      " .. T("trapBuffsTxt")
  t[#t+1] = ""
  t[#t+1] = GOLD .. string.format(T("changedFor"), X(classData, "name")) .. R
  for _, c in ipairs(X(classData, "changes")) do t[#t+1] = "  - " .. c end
  return table.concat(t, "\n")
end

local function BuildTrainerTab()
  local t = {}
  t[#t+1] = GOLD .. T("learnHead") .. R
  for _, x in ipairs(X(classData, "learn")) do t[#t+1] = "  " .. GREEN .. "+" .. R .. " " .. x end
  t[#t+1] = ""
  t[#t+1] = GOLD .. T("skipHead") .. R
  for _, x in ipairs(X(classData, "skip")) do t[#t+1] = "  " .. RED .. "-" .. R .. " " .. x end
  t[#t+1] = ""
  t[#t+1] = GOLD .. T("tipsHead") .. R
  for _, x in ipairs(X(D, "tips")) do t[#t+1] = "  - " .. x end
  t[#t+1] = ""
  t[#t+1] = GREY .. T("trainerNote") .. R
  return table.concat(t, "\n")
end

local function BuildAltTab()
  local a = CurrentSpec().alt
  local t = {}
  t[#t+1] = GOLD .. X(a, "title") .. R
  t[#t+1] = X(a, "desc")
  t[#t+1] = ""
  if not a.path then
    t[#t+1] = GREY .. T("sameTalents") .. R
    return table.concat(t, "\n")
  end
  t[#t+1] = GOLD .. T("plusHead") .. R
  for _, p in ipairs(a.plus) do
    t[#t+1] = "  " .. GREEN .. "+" .. p.d .. "  " .. NameOf(p) .. R .. "  " .. GREY .. "(" .. X(p, "tree") .. ")" .. R
    local fx = X(p, "fx")
    if fx and fx ~= "" then t[#t+1] = "      " .. GREY .. fx .. R end
  end
  t[#t+1] = ""
  t[#t+1] = GOLD .. T("minusHead") .. R
  for _, m in ipairs(a.minus) do
    local rest = (m.t > 0) and string.format(T("keeps"), m.t) or T("dropped")
    t[#t+1] = "  " .. RED .. "-" .. m.d .. "  " .. NameOf(m) .. R .. "  " .. GREY .. "(" .. X(m, "tree") .. ", " .. rest .. ")" .. R
  end
  t[#t+1] = ""
  t[#t+1] = GOLD .. string.format(T("fullPath"), a.dist) .. R
  for _, line in ipairs(PathLines(a.path)) do t[#t+1] = line end
  return table.concat(t, "\n")
end

-- ---------------------------------------------------------------- Hauptfenster

local TABS = { { key = "path", label = "tabPath" }, { key = "traps", label = "tabTraps" },
               { key = "trainer", label = "tabTrainer" }, { key = "alt", label = "tabAlt" } }

-- Jede Zeile bekommt einen eigenen FontString
local spaceWidth
local function SpaceWidth()
  if not spaceWidth then
    spaceWidth = 4
    local probe = ui.child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    local ok, w1 = pcall(function() probe:SetText("a          a"); return probe:GetStringWidth() end)
    local ok2, w2 = pcall(function() probe:SetText("aa"); return probe:GetStringWidth() end)
    if ok and ok2 and type(w1) == "number" and type(w2) == "number" and w1 > w2 then spaceWidth = (w1 - w2) / 10 end
    probe:Hide()
  end
  return spaceWidth
end

local function SetContent(text)
  local y, i = -4, 0
  for line in (text .. "\n"):gmatch("(.-)\n") do
    local lead = #line:match("^( *)")
    local indent = lead * SpaceWidth()
    line = line:sub(lead + 1)
    i = i + 1
    local fs = ui.lines[i]
    if not fs then
      fs = ui.child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      fs:SetJustifyH("LEFT")
      fs:SetJustifyV("TOP")
      ui.lines[i] = fs
    end
    fs:ClearAllPoints()
    fs:SetWidth(572 - indent)
    fs:SetPoint("TOPLEFT", ui.child, "TOPLEFT", 4 + indent, y)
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
  ui.title:SetText(string.format(T("title"), X(classData, "name"), PlayerLevel()))
  for i, b in ipairs(ui.specButtons) do
    b:SetText(X(classData.specs[i], "name"))
    if i == CurrentSpecIndex() then b:LockHighlight() else b:UnlockHighlight() end
  end
  for _, b in ipairs(ui.tabButtons) do
    b:SetText(T(b.label))
    if b.key == currentTab then b:LockHighlight() else b:UnlockHighlight() end
  end
  local text
  if currentTab == "path" then text = BuildPathTab()
  elseif currentTab == "traps" then text = BuildTrapsTab()
  elseif currentTab == "trainer" then text = BuildTrainerTab()
  else text = BuildAltTab() end
  SetContent(text)
  ui.scroll:SetVerticalScroll(0)
  if currentTab == "alt" and spec.alt and spec.alt.path then
    local _, isAlt = ActivePath(spec)
    ui.followButton:SetText(isAlt and T("unfollow") or T("follow"))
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
  if db.pos then f:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4]) else f:SetPoint("CENTER") end
  f:Hide()
  f:SetScript("OnShow", Refresh)
  tinsert(UISpecialFrames, "TalentKompassFrame")

  ui.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  ui.title:SetPoint("TOP", 0, -5)

  ui.specButtons = {}
  for i = 1, 3 do
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(130, 24)
    b:SetPoint("TOPLEFT", 14 + (i - 1) * 136, -32)
    b:SetScript("OnClick", function() cdb.spec = i; Refresh() end)
    ui.specButtons[i] = b
  end

  ui.tabButtons = {}
  for i, tab in ipairs(TABS) do
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(148, 22)
    b:SetPoint("TOPLEFT", 14 + (i - 1) * 152, -62)
    b.key, b.label = tab.key, tab.label
    b:SetScript("OnClick", function() currentTab = tab.key; Refresh() end)
    ui.tabButtons[i] = b
  end

  ui.followButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  ui.followButton:SetSize(190, 24)
  ui.followButton:SetPoint("TOPRIGHT", -16, -32)
  ui.followButton:SetScript("OnClick", function()
    local spec = CurrentSpec()
    cdb.alt = cdb.alt or {}
    cdb.alt[spec.key] = not cdb.alt[spec.key]
    Say(cdb.alt[spec.key] and string.format(T("nowFollowing"), X(spec.alt, "title")) or T("backToStd"))
    Refresh()
  end)
  ui.followButton:Hide()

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
  if not classData then Say(T("noClass")); return end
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

function TalentKompass_OnAddonCompartmentClick() Toggle() end

-- ---------------------------------------------------------------- Hinweisfenster beim Stufenaufstieg

local popup

local function CreatePopup()
  local p = CreateFrame("Frame", "TalentKompassPopup", UIParent, "BasicFrameTemplateWithInset")
  p:SetSize(460, 190)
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

  local function Text(font, anchor, gap)
    local fs = p:CreateFontString(nil, "OVERLAY", font)
    if anchor then fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -gap) else fs:SetPoint("TOPLEFT", 16, -34) end
    fs:SetPoint("RIGHT", -16, 0)
    fs:SetJustifyH("LEFT")
    return fs
  end
  p.title = p:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  p.title:SetPoint("TOP", 0, -5)
  p.level = Text("GameFontNormal")
  p.name = Text("GameFontNormalLarge", p.level, 6)
  p.fx = Text("GameFontHighlight", p.name, 6)
  p.key = Text("GameFontNormalSmall", p.fx, 6)

  p.ok = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  p.ok:SetSize(90, 24)
  p.ok:SetPoint("BOTTOMRIGHT", -14, 12)
  p.ok:SetScript("OnClick", function() p:Hide() end)

  p.open = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  p.open:SetSize(140, 24)
  p.open:SetPoint("RIGHT", p.ok, "LEFT", -8, 0)
  p.open:SetScript("OnClick", function() p:Hide(); Toggle("path") end)

  p.mute = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  p.mute:SetSize(130, 24)
  p.mute:SetPoint("BOTTOMLEFT", 14, 12)
  p.mute:SetScript("OnClick", function()
    db.popup = false
    p:Hide()
    Say(string.format(T("muted"), GOLD .. (IsGerman() and "/tk fenster" or "/tk popup") .. R))
  end)

  tinsert(UISpecialFrames, "TalentKompassPopup")
  popup = p
end

local function ShowPopup(level, row)
  if not popup then CreatePopup() end
  local spec = CurrentSpec()
  local path, isAlt = ActivePath(spec)
  popup.title:SetText(T("popupTitle"))
  popup.ok:SetText(T("ok"))
  popup.open:SetText(T("showBuild"))
  popup.mute:SetText(T("mute"))
  popup.level:SetText(T("level") .. " " .. level .. "  -  " .. X(spec, "name") .. (isAlt and ("  (" .. X(spec.alt, "title") .. ")") or ""))
  local rank = row.mx > 1 and ("  " .. WHITE .. T("rank") .. " " .. RankAtLevel(row, level) .. "/" .. row.mx .. R) or ""
  popup.name:SetText(GREEN .. NameOf(row) .. R .. rank .. "  " .. GREY .. "[" .. X(row, "tree") .. "]" .. R)
  popup.fx:SetText(X(row, "fx"))
  if row.ms then
    popup.key:SetText(GOLD .. T("popupKey") .. R)
  else
    local nextRow = RowForLevel(path, level + 1)
    popup.key:SetText((nextRow and level < 60) and (GREY .. string.format(T("popupNext"), level + 1) .. NameOf(nextRow) .. NextRank(nextRow, level + 1) .. R) or "")
  end
  local h = 34 + (popup.level:GetStringHeight() or 14) + (popup.name:GetStringHeight() or 18)
          + (popup.fx:GetStringHeight() or 14) + (popup.key:GetStringHeight() or 12) + 70
  popup:SetHeight(math.max(170, h))
  popup:Show()
  if PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LOG_OPEN then pcall(PlaySound, SOUNDKIT.IG_QUEST_LOG_OPEN) end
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
  if not Minimap or minimapButton then return end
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
      db.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
      PlaceMinimapButton()
    end)
  end)
  b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Talentkompass")
    GameTooltip:AddLine(T("mmLeft"), 1, 1, 1)
    GameTooltip:AddLine(T("mmRight"), 1, 1, 1)
    GameTooltip:AddLine(T("mmDrag"), 0.7, 0.7, 0.7)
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
  local path = ActivePath()
  local row = RowForLevel(path, level)
  if not row then return end
  if db.popup then ShowPopup(level, row) end
  if not db.announce then return end
  Say(string.format(T("announce"), level) .. GREEN .. NameOf(row) .. RankSuffix(row, level) .. R .. " " .. GREY .. "[" .. X(row, "tree") .. "]" .. R)
  Say(GREY .. X(row, "fx") .. R)
  if row.ms then Say(GOLD .. T("announceKey") .. R) end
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
    classData = D.classes[token]
    if classData then
      CreateMinimapButton()
      Say(string.format(T("loaded"), GOLD .. "/tk" .. R, GOLD .. (IsGerman() and "/tk hilfe" or "/tk help") .. R))
    else
      Say(T("noClass"))
    end

  elseif event == "PLAYER_LEVEL_UP" then
    if classData then
      AnnounceLevel(arg1)
      if ui.frame and ui.frame:IsShown() then C_Timer.After(0.5, Refresh) end
    end

  elseif event == "TRAINER_SHOW" then
    if classData and db.trainerHint then
      Say(string.format(T("trainerHint"), GOLD .. (IsGerman() and "/tk lehrer" or "/tk trainer") .. R))
    end
  end
end)

-- ---------------------------------------------------------------- Befehle (deutsch und englisch)

local function Toggled(prefixKey, value) Say(T(prefixKey) .. (value and T("on") or T("off"))) end

SLASH_TALENTKOMPASS1 = "/tk"
SLASH_TALENTKOMPASS2 = "/talentkompass"
SlashCmdList.TALENTKOMPASS = function(msg)
  msg = strtrim((msg or ""):lower())
  local cmd, arg = msg:match("^(%S*)%s*(.-)$")
  if cmd == "" then
    Toggle()
  elseif cmd == "lehrer" or cmd == "trainer" then
    Toggle("trainer")
  elseif cmd == "fallen" or cmd == "traps" then
    Toggle("traps")
  elseif cmd == "alt" then
    Toggle("alt")
  elseif cmd == "pfad" or cmd == "path" then
    Toggle("path")
  elseif cmd == "spec" then
    local n = tonumber(arg)
    if classData and n and classData.specs[n] then
      cdb.spec = n
      Say(string.format(T("spec"), X(classData.specs[n], "name")))
      if ui.frame then Refresh() end
    else
      Say(T("specUsage"))
    end
  elseif cmd == "ansage" or cmd == "announce" then
    db.announce = not db.announce; Toggled("announceToggle", db.announce)
  elseif cmd == "fenster" or cmd == "popup" then
    db.popup = not db.popup; Toggled("popupToggle", db.popup)
  elseif cmd == "lehrertipp" or cmd == "trainertip" then
    db.trainerHint = not db.trainerHint; Toggled("trainerToggle", db.trainerHint)
  elseif cmd == "minimap" then
    db.minimap = not db.minimap
    if minimapButton then if db.minimap then minimapButton:Show() else minimapButton:Hide() end end
    Toggled("minimapToggle", db.minimap)
  elseif cmd == "test" then
    if not classData then return end
    local level = math.max(10, math.min(60, PlayerLevel()))
    local row = RowForLevel(ActivePath(), level)
    if row then ShowPopup(level, row) end
  elseif cmd == "sprache" or cmd == "lang" or cmd == "language" then
    if arg == "de" or arg == "en" then
      db.lang = arg
      Say(T("langSet"))
      if ui.frame then Refresh() end
    else
      Say(T("langUsage"))
    end
  else
    for _, line in ipairs(T("help")) do print(GOLD .. line:match("^(%S+.-) %- ") .. R .. " - " .. line:match(" %- (.*)$")) end
  end
end
