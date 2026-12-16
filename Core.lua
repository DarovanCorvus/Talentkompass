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
    spec = "Spezialisierung: %s", specUsage = "Bitte /tk spec 1 bis %d eingeben.",
    yourState = "Dein Stand: %d Punkte verteilt, %d frei.", nextTalent = "Als Nächstes: ",
    buildDone = "Dein Build ist komplett.", spendNow = "Für deine freien Punkte: ",
    offBuild = "%d Punkte außerhalb des Builds: %s", dropList = "Dafür fallen am Ende des Builds weg: %s",
    suggest = "Du hast %d Punkte in %s - dazu passt: %s (%s).",
    on = "an.", off = "aus.",
    announceToggle = "Chat-Hinweis beim Stufenaufstieg ", popupToggle = "Hinweisfenster beim Stufenaufstieg ",
    minimapToggle = "Knopf an der Minikarte ", trainerToggle = "Hinweis beim Klassenlehrer ",
    langSet = "Sprache: Deutsch.", langUsage = "Bitte /tk sprache de, en, fr oder es eingeben.",
    help = {
      "/tk - Fenster öffnen oder schließen",
      "/tk lehrer - Tipps für den Klassenlehrer",
      "/tk fallen - Schlüsseltalente und Fallen",
      "/tk alt - unkonventioneller Build",
      "/tk spec 1-4 - Spezialisierung wählen (Druide: 4 Builds)",
      "/tk fenster - Hinweisfenster beim Stufenaufstieg an/aus",
      "/tk test - Hinweisfenster zur Probe zeigen",
      "/tk ansage - Chat-Hinweis beim Stufenaufstieg an/aus",
      "/tk minimap - Knopf an der Minikarte an/aus",
      "/tk lehrertipp - Hinweis beim Klassenlehrer an/aus",
      "/tk sprache de/en/fr/es - Sprache wählen (Standard: wie der Spiel-Client)",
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
    spec = "Specialization: %s", specUsage = "Please enter /tk spec 1 to %d.",
    yourState = "Your talents: %d points spent, %d unspent.", nextTalent = "Next: ",
    buildDone = "Your build is complete.", spendNow = "For your unspent points: ",
    offBuild = "%d points outside the build: %s", dropList = "In exchange, these are left out at the end of the build: %s",
    suggest = "You have %d points in %s - this fits: %s (%s).",
    on = "on.", off = "off.",
    announceToggle = "Chat message on level-up ", popupToggle = "Popup on level-up ",
    minimapToggle = "Minimap button ", trainerToggle = "Class trainer hint ",
    langSet = "Language: English.", langUsage = "Please enter /tk lang de, en, fr or es.",
    help = {
      "/tk - open or close the window",
      "/tk trainer - class trainer tips",
      "/tk traps - key talents and traps",
      "/tk alt - unconventional build",
      "/tk spec 1-4 - choose specialization (Druid: 4 builds)",
      "/tk popup - level-up popup on/off",
      "/tk test - show the popup as a preview",
      "/tk announce - level-up chat message on/off",
      "/tk minimap - minimap button on/off",
      "/tk trainertip - class trainer hint on/off",
      "/tk lang de/en/fr/es - choose language (default: same as your game client)",
    },
  },
}

-- Weitere Sprachen stehen in Locales.lua (TalentKompassLocales) / more languages live in Locales.lua
for code, tbl in pairs(TalentKompassLocales or {}) do S[code] = tbl end

local CLIENT_LANG = { deDE = "de", enUS = "en", enGB = "en", frFR = "fr", esES = "es", esMX = "es" }
local SUFFIX = { en = "EN", fr = "FR", es = "ES" }

-- Sprache des Spiel-Clients (nil, wenn das Addon sie nicht kennt) / client language
local function ClientLang() return CLIENT_LANG[GetLocale()] end

-- Anzeigesprache: Einstellung, sonst Client, sonst Englisch / display language
local function Lang()
  if db and db.lang and S[db.lang] then return db.lang end
  local l = ClientLang()
  if l and S[l] then return l end
  return "en"
end

local function IsGerman() return Lang() == "de" end

local function T(key)
  local v = S[Lang()][key]
  if v == nil then v = S.en[key] end
  return v
end

-- Liefert das Feld in der aktiven Sprache (Feld, FeldEN, FeldFR, FeldES) / localized data field
local function X(obj, field)
  local suf = SUFFIX[Lang()]
  if not suf then return obj[field] end
  local v = obj[field .. suf]
  if v == nil then v = obj[field .. "EN"] end
  if v == nil then v = obj[field] end
  return v
end

-- ---------------------------------------------------------------- Hilfen

local function Say(msg)
  print(GOLD .. "Talentkompass:" .. R .. " " .. msg)
end

local ScanTalents -- weiter unten definiert

-- Client-Sprache passt zur Anzeigesprache? Dann nehmen wir die Talentnamen direkt aus dem Spiel.
local function ClientMatches() return ClientLang() == Lang() end

local function NameOf(row)
  if row.id and ClientMatches() and ScanTalents then
    local sc = ScanTalents()
    local n = sc and sc.nameById[row.id]
    if n and n ~= "" then return n end
  end
  return IsGerman() and row.de or row.en
end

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

-- ---------------------------------------------------------------- Talentstand auslesen (nur lesen, nie verteilen)
-- Liest die geskillten Talente über C_Traits. Klappt das nicht (anderer Client, andere API),
-- bleibt alles beim bisherigen Verhalten nach Stufe.

local READY = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t "
local function Norm(x) if not x then return nil end return (x:lower():gsub("[%s%p]", "")) end

local scanCache
local function InvalidateScan() scanCache = nil end

ScanTalents = function()
  if scanCache then return scanCache end
  if not (C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits and C_Traits.GetConfigInfo) then return nil end
  local ok, res = pcall(function()
    local configID = C_ClassTalents.GetActiveConfigID()
    if not configID then return nil end
    local info = C_Traits.GetConfigInfo(configID)
    local treeID = info and info.treeIDs and info.treeIDs[1]
    if not treeID then return nil end
    local groups = {}
    if C_Traits.GetGroupDisplayInfoByTreeID then
      for _, g in ipairs(C_Traits.GetGroupDisplayInfoByTreeID(treeID) or {}) do groups[g.groupID] = g.displayName end
    end
    local sc = { ranks = {}, names = {}, trees = {}, byId = {}, nameById = {}, list = {}, spent = 0, unspent = 0, count = 0 }
    for _, nodeID in ipairs(C_Traits.GetTreeNodes(treeID) or {}) do
      local node = C_Traits.GetNodeInfo(configID, nodeID)
      if node and node.ID and node.ID ~= 0 then
        local rank = node.ranksPurchased or node.currentRank or 0
        local active = node.activeEntry and node.activeEntry.entryID
        local tree
        for _, gid in ipairs(node.groupIDs or {}) do if groups[gid] then tree = groups[gid]; break end end
        for _, entryID in ipairs(node.entryIDs or {}) do
          local entry = C_Traits.GetEntryInfo(configID, entryID)
          local def = entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
          if def then
            local name = def.overrideName
            if not name and C_Spell and C_Spell.GetSpellName then name = C_Spell.GetSpellName(def.spellID) end
            if not name and GetSpellInfo then name = GetSpellInfo(def.spellID) end
            local key = Norm(name)
            local r = rank
            if #node.entryIDs > 1 and active ~= entryID then r = 0 end
            if key then
              sc.count = sc.count + 1
              if def.spellID then sc.nameById[def.spellID] = name end
              if r > 0 then
                sc.ranks[key] = (sc.ranks[key] or 0) + r
                sc.names[key] = name
                if def.spellID then sc.byId[def.spellID] = (sc.byId[def.spellID] or 0) + r end
                sc.list[#sc.list+1] = { key = key, id = def.spellID, name = name, rank = r }
                sc.spent = sc.spent + r
                if tree then sc.trees[tree] = (sc.trees[tree] or 0) + r end
              end
            end
          end
        end
      end
    end
    if C_Traits.GetTreeCurrencyInfo then
      local cur = C_Traits.GetTreeCurrencyInfo(configID, treeID, false)
      if cur and cur[1] then sc.unspent = cur[1].quantity or 0 end
    end
    if sc.count == 0 then return nil end
    return sc
  end)
  if ok and res then scanCache = res end
  return scanCache
end

local function KeysOf(row) return Norm(row.de), Norm(row.en) end
local function HaveOf(sc, row)
  if row.id and sc.byId[row.id] then return sc.byId[row.id] end
  local a, b = KeysOf(row)
  return math.max(sc.ranks[a] or 0, sc.ranks[b] or 0)
end

-- Fortschritt im Pfad: erledigte Zeilen, nächstes Talent (Zeile + Rang), Plan für freie Punkte, Abweichungen
local function Progress(path, sc)
  local p = { done = {}, plan = {} }
  local sim = {}
  local function SimKey(row) return row.id or KeysOf(row) end
  local function simHave(row)
    local a = SimKey(row)
    if sim[a] == nil then sim[a] = HaveOf(sc, row) end
    return sim[a]
  end
  local free = sc.unspent
  for i, row in ipairs(path) do
    local h = simHave(row)
    p.done[i] = HaveOf(sc, row) >= row.r
    if h < row.r then
      if not p.nextRow then p.nextRow, p.nextRank, p.nextIndex = row, h + 1, i end
      local take = math.min(row.r - h, free)
      if take > 0 then
        p.plan[#p.plan+1] = NameOf(row) .. (row.mx > 1 and (" " .. (h + take) .. "/" .. row.mx) or "")
        free = free - take
        sim[SimKey(row)] = h + take
      end
    end
  end
  -- Punkte außerhalb des Builds
  local maxById, maxByName = {}, {}
  for _, row in ipairs(path) do
    if row.id then maxById[row.id] = math.max(maxById[row.id] or 0, row.r) end
    local a, b = KeysOf(row)
    maxByName[a] = math.max(maxByName[a] or 0, row.r); maxByName[b] = math.max(maxByName[b] or 0, row.r)
  end
  p.extra, p.extraList = 0, {}
  for _, e in ipairs(sc.list) do
    local inBuild = (e.id and maxById[e.id]) or maxByName[e.key] or 0
    local over = e.rank - inBuild
    if over > 0 then
      p.extra = p.extra + over
      p.extraList[#p.extraList+1] = e.name .. " " .. over
    end
  end
  table.sort(p.extraList)
  -- was am Ende des Builds wegfällt, weil diese Punkte fehlen
  p.dropList = {}
  local left = p.extra
  for i = #path, 1, -1 do
    if left <= 0 then break end
    local row = path[i]
    local n = math.min(row.to - row.from + 1, left)
    p.dropList[#p.dropList+1] = NameOf(row) .. (row.mx > 1 and (" -" .. n) or "")
    left = left - n
  end
  return p
end

-- Gehört die Zeile zum Baum mit diesem Namen (Name aus dem Spiel, beliebige Sprache)?
local function TreeIs(row, name)
  local n = Norm(name)
  for _, f in ipairs({ "tree", "treeEN", "treeFR", "treeES" }) do
    if row[f] and Norm(row[f]) == n then return true end
  end
  return false
end

-- Vorschlag: passt eine andere Spezialisierung besser zu den verteilten Punkten?
local function SpecSuggestion(sc)
  local bestTree, bestPts
  for tree, pts in pairs(sc.trees) do
    if not bestPts or pts > bestPts then bestTree, bestPts = tree, pts end
  end
  if not bestTree or bestPts < 5 then return nil end
  local cur = CurrentSpec().path[1]
  if TreeIs(cur, bestTree) then return nil end
  local names, cmds = {}, {}
  for i, sp in ipairs(classData.specs) do
    local main = sp.path[1]
    if TreeIs(main, bestTree) then
      names[#names+1] = X(sp, "name"); cmds[#cmds+1] = "/tk spec " .. i
    end
  end
  if #names == 0 then return nil end
  return string.format(T("suggest"), bestPts, bestTree, table.concat(names, " / "), table.concat(cmds, ", "))
end

-- ---------------------------------------------------------------- Inhalte der Reiter

local function HeaderLines(spec, path, isAlt)
  local level = PlayerLevel()
  local t = {}
  t[#t+1] = GOLD .. X(spec, "name") .. R .. "  " .. GREY .. "(" .. X(spec, "role") .. ")" .. R
  if isAlt then t[#t+1] = GREEN .. string.format(T("followingAlt"), X(spec.alt, "title")) .. R end
  local sc = ScanTalents()
  if sc and (sc.spent > 0 or sc.unspent > 0) then
    local p = Progress(path, sc)
    t[#t+1] = string.format(T("yourState"), sc.spent, sc.unspent)
    if p.nextRow then
      t[#t+1] = T("nextTalent") .. GREEN .. NameOf(p.nextRow) .. (p.nextRow.mx > 1 and (" " .. p.nextRank .. "/" .. p.nextRow.mx) or "") .. R .. " " .. GREY .. "[" .. X(p.nextRow, "tree") .. "]" .. R
    else
      t[#t+1] = GREEN .. T("buildDone") .. R
    end
    if sc.unspent > 0 and #p.plan > 0 then t[#t+1] = T("spendNow") .. WHITE .. table.concat(p.plan, ", ") .. R end
    if p.extra > 0 then
      t[#t+1] = GOLD .. string.format(T("offBuild"), p.extra, table.concat(p.extraList, ", ")) .. R
      t[#t+1] = GREY .. string.format(T("dropList"), table.concat(p.dropList, ", ")) .. R
    end
    local sug = SpecSuggestion(sc)
    if sug then t[#t+1] = GOLD .. sug .. R end
  elseif level < 10 then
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

-- Zeilen, die mit diesem Zeichen beginnen, werden groß und hinterlegt dargestellt (nächstes Talent)
local BIG = "\001"

local function PathLines(path)
  local level = PlayerLevel()
  local sc = ScanTalents()
  local p = sc and (sc.spent > 0 or sc.unspent > 0) and Progress(path, sc)
  local t = {}
  for i, row in ipairs(path) do
    local color, mark, now = WHITE, "   ", false
    if p then
      if p.done[i] then color, mark = GREY, READY
      elseif i == p.nextIndex then now = true end
    elseif level >= row.from and level <= row.to then
      now = true
    elseif row.to < level then
      color = GREY
    end
    if now then color, mark = GREEN, GREEN .. ">> " .. R end
    local star = row.ms and (GOLD .. "  " .. T("keyTalent") .. R) or ""
    local big = (now and BIG or "") .. "\002" .. i .. "\003"
    t[#t+1] = big .. mark .. GOLD .. T("level") .. " " .. LevelText(row) .. R .. "   " .. color .. NameOf(row) .. RankText(row) .. R .. "  " .. GREY .. "(" .. X(row, "tree") .. ")" .. R .. star
    t[#t+1] = big .. "        " .. (now and GREEN or GREY) .. X(row, "fx") .. R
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

-- Zeilenanfänge: "\001" = nächstes Talent (groß, grün hinterlegt),
-- "\002<n>\003" = Zeile gehört zu Talent n (wird beim Darüberzeigen groß)
local function Bar(key, r, g, b, a)
  if not ui[key] then
    ui[key] = ui.child:CreateTexture(nil, "BACKGROUND")
    ui[key]:SetColorTexture(r, g, b, a)
  end
  return ui[key]
end

local function PlaceBar(bar, top, bottom)
  if top then
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", ui.child, "TOPLEFT", 0, top + 3)
    bar:SetPoint("BOTTOMRIGHT", ui.child, "TOPLEFT", 580, bottom - 3)
    bar:Show()
  else
    bar:Hide()
  end
end

local Layout

-- Unsichtbare Fläche über einem Talent: beim Darüberzeigen wird es groß dargestellt
local function Zone(n)
  ui.zones = ui.zones or {}
  local z = ui.zones[n]
  if not z then
    z = CreateFrame("Frame", nil, ui.child)
    z:EnableMouse(true)
    z:SetScript("OnEnter", function(self)
      if ui.hover ~= self.group then ui.hover = self.group; Layout() end
    end)
    z:SetScript("OnLeave", function(self)
      if ui.hover == self.group then ui.hover = nil; Layout() end
    end)
    ui.zones[n] = z
  end
  return z
end

Layout = function()
  local text = ui.text or ""
  local y, i = -4, 0
  local nextTop, nextBottom, hoverTop, hoverBottom
  local groups, order = {}, {}
  for line in (text .. "\n"):gmatch("(.-)\n") do
    local isNext = line:sub(1, 1) == "\001"
    if isNext then line = line:sub(2) end
    local group = line:match("^\002(%d+)\003")
    if group then line = line:gsub("^\002%d+\003", ""); group = tonumber(group) end
    local hovered = group ~= nil and group == ui.hover
    local big = isNext or hovered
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
    fs:SetFontObject(big and "GameFontHighlightLarge" or "GameFontHighlight")
    fs:ClearAllPoints()
    fs:SetWidth(572 - indent)
    fs:SetPoint("TOPLEFT", ui.child, "TOPLEFT", 4 + indent, y)
    fs:SetText(line == "" and " " or line)
    fs:Show()
    local h = fs:GetStringHeight()
    if not h or h < 12 then h = 12 end
    if isNext then nextTop = nextTop or y; nextBottom = y - h end
    if hovered and not isNext then hoverTop = hoverTop or y; hoverBottom = y - h end
    if group then
      if not groups[group] then groups[group] = { top = y }; order[#order+1] = group end
      groups[group].bottom = y - h
    end
    y = y - h - 3
  end
  for j = i + 1, #ui.lines do ui.lines[j]:Hide() end
  PlaceBar(Bar("highlight", 0.25, 1, 0.25, 0.12), nextTop, nextBottom)
  PlaceBar(Bar("hoverBar", 1, 1, 1, 0.06), hoverTop, hoverBottom)
  -- Flächen fürs Darüberzeigen (lückenlos, damit das Bild beim Wechsel nicht flackert)
  for k, n in ipairs(order) do
    local gr, z = groups[n], Zone(k)
    z.group = n
    z:ClearAllPoints()
    z:SetPoint("TOPLEFT", ui.child, "TOPLEFT", 0, gr.top + 2)
    z:SetPoint("BOTTOMRIGHT", ui.child, "TOPLEFT", 580, gr.bottom - 1)
    z:Show()
  end
  for k = #order + 1, #(ui.zones or {}) do ui.zones[k]:Hide() end
  ui.child:SetHeight(-y + 10)
end

local function SetContent(text)
  ui.text = text
  ui.hover = nil
  Layout()
end

local function Refresh()
  if not ui.frame or not ui.frame:IsShown() then return end
  local spec = CurrentSpec()
  ui.title:SetText(string.format(T("title"), X(classData, "name"), PlayerLevel()))
  for i, b in ipairs(ui.specButtons) do
    b:SetText(X(classData.specs[i], "btn") or X(classData.specs[i], "name"))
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
  local nSpecs = #classData.specs
  local bw = nSpecs > 3 and 101 or 130
  for i = 1, nSpecs do
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(bw, 24)
    b:SetPoint("TOPLEFT", 14 + (i - 1) * (bw + 6), -32)
    if nSpecs > 3 then
      b:SetNormalFontObject("GameFontNormalSmall"); b:SetHighlightFontObject("GameFontHighlightSmall")
    end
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

local function ShowPopup(level, row, rank, follow, followRank)
  if not popup then CreatePopup() end
  local spec = CurrentSpec()
  local path, isAlt = ActivePath(spec)
  popup.title:SetText(T("popupTitle"))
  popup.ok:SetText(T("ok"))
  popup.open:SetText(T("showBuild"))
  popup.mute:SetText(T("mute"))
  popup.level:SetText(T("level") .. " " .. level .. "  -  " .. X(spec, "name") .. (isAlt and ("  (" .. X(spec.alt, "title") .. ")") or ""))
  local rankText = row.mx > 1 and ("  " .. WHITE .. T("rank") .. " " .. (rank or RankAtLevel(row, level)) .. "/" .. row.mx .. R) or ""
  popup.name:SetText(GREEN .. NameOf(row) .. R .. rankText .. "  " .. GREY .. "[" .. X(row, "tree") .. "]" .. R)
  popup.fx:SetText(X(row, "fx"))
  if row.ms then
    popup.key:SetText(GOLD .. T("popupKey") .. R)
  else
    local nextRow, nr = follow, followRank
    if not nextRow then
      nextRow = RowForLevel(path, level + 1)
      nr = nextRow and RankAtLevel(nextRow, level + 1)
    end
    popup.key:SetText((nextRow and level < 60) and (GREY .. string.format(T("popupNext"), level + 1) .. NameOf(nextRow) .. ((nextRow.mx > 1 and nr) and (" " .. nr .. "/" .. nextRow.mx) or "") .. R) or "")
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

-- Nächstes Talent nach dem echten Stand (falls lesbar), sonst nach Stufe
local function NextPick(path, level)
  local sc = ScanTalents()
  if sc and (sc.spent > 0 or sc.unspent > 0) then
    local p = Progress(path, sc)
    if not p.nextRow then return nil end
    local follow, followRank
    if p.nextRank < p.nextRow.r then
      follow, followRank = p.nextRow, p.nextRank + 1
    else
      follow = path[p.nextIndex + 1]
      if follow then followRank = HaveOf(sc, follow) + 1 end
    end
    return p.nextRow, p.nextRank, follow, followRank
  end
  local row = RowForLevel(path, level)
  return row, row and RankAtLevel(row, level)
end

local function AnnounceLevel(level)
  if level < 10 then return end
  local path = ActivePath()
  local row, rank, follow, followRank = NextPick(path, level)
  if not row then return end
  if db.popup then ShowPopup(level, row, rank, follow, followRank) end
  if not db.announce then return end
  local rs = row.mx > 1 and (" (" .. T("rank") .. " " .. rank .. "/" .. row.mx .. ")") or ""
  Say(string.format(T("announce"), level) .. GREEN .. NameOf(row) .. rs .. R .. " " .. GREY .. "[" .. X(row, "tree") .. "]" .. R)
  Say(GREY .. X(row, "fx") .. R)
  if row.ms then Say(GOLD .. T("announceKey") .. R) end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_LEVEL_UP")
events:RegisterEvent("TRAINER_SHOW")
for _, ev in ipairs({ "TRAIT_CONFIG_UPDATED", "TRAIT_NODE_CHANGED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do
  pcall(events.RegisterEvent, events, ev)
end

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
    InvalidateScan()
    if classData then
      CreateMinimapButton()
      Say(string.format(T("loaded"), GOLD .. "/tk" .. R, GOLD .. (IsGerman() and "/tk hilfe" or "/tk help") .. R))
      local sc = ScanTalents()
      local sug = sc and SpecSuggestion(sc)
      if sug then Say(sug) end
    else
      Say(T("noClass"))
    end

  elseif event == "PLAYER_LEVEL_UP" then
    InvalidateScan()
    if classData then
      AnnounceLevel(arg1)
      if ui.frame and ui.frame:IsShown() then C_Timer.After(0.5, Refresh) end
    end

  elseif event == "TRAIT_CONFIG_UPDATED" or event == "TRAIT_NODE_CHANGED" or event == "PLAYER_TALENT_UPDATE" or event == "CHARACTER_POINTS_CHANGED" then
    InvalidateScan()
    if ui.frame and ui.frame:IsShown() then Refresh() end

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
      Say(string.format(T("specUsage"), classData and #classData.specs or 3))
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
    local row, rank, follow, followRank = NextPick(ActivePath(), level)
    if row then ShowPopup(level, row, rank, follow, followRank) end
  elseif cmd == "sprache" or cmd == "lang" or cmd == "language" then
    if S[arg] then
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
