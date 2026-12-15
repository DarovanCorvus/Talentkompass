#!/usr/bin/env python3
"""Talentkompass: testet Data.lua und Core.lua in einer nachgebauten WoW-Umgebung (Lua 5.1).

Benötigt: pip install lupa
Prüft: beide Dateien kompilieren unter Lua 5.1; alle Klassen, Spezialisierungen und Reiter
erzeugen Text; Stufenaufstiege 2-60 laufen ohne Fehler; Hinweisfenster, Minikarten-Knopf und Befehle.
"""
import os, sys
import lupa.lua51 as lupa
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
lua = lupa.LuaRuntime(unpack_returned_tuples=True)
for f in ("Data.lua", "Locales.lua", "Core.lua"):
    err = lua.eval('function(s,n) local f,e=loadstring(s,n); return e end')(open(os.path.join(ROOT, f), encoding="utf-8").read(), f)
    if err: print("Lua-Fehler:", err); sys.exit(1)

lua.execute(r'''
LOG={} TEXTS={} FRAMES={}
local function obj(kind)
  local o={_scripts={},_shown=true,_kind=kind}
  return setmetatable(o,{__index=function(t,k)
    return function(self,...)
      if k=="SetScript" then local n,f=...; self._scripts[n]=f
      elseif k=="Show" then self._shown=true; if self._scripts.OnShow then self._scripts.OnShow(self) end
      elseif k=="Hide" then self._shown=false
      elseif k=="IsShown" then return self._shown
      elseif k=="SetText" then self._text=...; if rawget(self,"_isText") then TEXTS[#TEXTS+1]=... end
      elseif k=="GetStringHeight" then return 14
      elseif k=="CreateFontString" then local f=obj("fs"); f._isText=true; return f
      elseif k=="CreateTexture" then return obj("tex")
      elseif k=="GetPoint" then return "CENTER",nil,"CENTER",0,0
      end
    end end})
end
function CreateFrame(kind,name) local o=obj(kind); FRAMES[#FRAMES+1]=o; if name then _G[name]=o end; o._shown=false; return o end
UIParent=obj("ui") UISpecialFrames={} tinsert=table.insert
Minimap=obj("mm") Minimap.GetWidth=function() return 140 end Minimap.GetCenter=function() return 100,100 end
Minimap.GetEffectiveScale=function() return 1 end GameTooltip=obj("tt")
function GetCursorPosition() return 150,60 end
LOCALE="deDE"
function GetLocale() return LOCALE end
CLASS="WARRIOR" LEVEL=1
function UnitClass() return "x",CLASS end
function UnitLevel() return LEVEL end
function UnitExists() return true end
function print(...) LOG[#LOG+1]=table.concat({...}," ") end
C_Timer={After=function(t,f) f() end}
function strtrim(s) return (s:gsub("^%s+",""):gsub("%s+$","")) end
SlashCmdList={}
-- Nachgebaute Talent-Schnittstelle (C_Traits); TALENTS leer = nicht lesbar
TALENTS={} GROUPS={} UNSPENT=0
C_ClassTalents={GetActiveConfigID=function() return 1 end}
C_Traits={GetConfigInfo=function() return {treeIDs={1}} end,
  GetGroupDisplayInfoByTreeID=function() return GROUPS end,
  GetTreeNodes=function() local t={} for i=1,#TALENTS do t[i]=i end return t end,
  GetNodeInfo=function(c,id) local x=TALENTS[id]; return {ID=id,ranksPurchased=x.rank,entryIDs={id},activeEntry={entryID=id},groupIDs={x.g}} end,
  GetEntryInfo=function(c,id) return {definitionID=id} end,
  GetDefinitionInfo=function(id) return {spellID=TALENTS[id].sid or id,overrideName=TALENTS[id].name} end,
  GetTreeCurrencyInfo=function() return {{quantity=UNSPENT}} end}
''')
lua.execute(open(os.path.join(ROOT, "Data.lua"), encoding="utf-8").read())
lua.eval('function(s) return loadstring(s,"Locales.lua") end')(open(os.path.join(ROOT, "Locales.lua"), encoding="utf-8").read())()
lua.eval('function(s) return loadstring(s,"Core.lua") end')(open(os.path.join(ROOT, "Core.lua"), encoding="utf-8").read())("TalentKompass")
g = lua.globals()
events = g.FRAMES[1]; fire = events._scripts.OnEvent
fire(events, "ADDON_LOADED", "TalentKompass")
errs = []
GERMAN_WORDS = ["Stufe", "Rang ", "Schlüsseltalent", "Verteilung", "Zusätzlich", "Unbedingt", "Spezialisierung", " und ", " der ", " die ", " das "]
FOREIGN = {"enUS": GERMAN_WORDS,
           "frFR": ["Stufe", "Verteilung", "Level ", "Next (", "Your talents", "Distribution at", "Key talent"],
           "esES": ["Stufe", "Verteilung", "Level ", "Next (", "Your talents", "Distribution at", "Key talent", "Niveau "]}
for loc in ("deDE", "enUS", "frFR", "esES"):
  g.LOCALE = loc
  for cls in ["WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID"]:
    g.CLASS = cls; g.LEVEL = 25
    fire(events, "PLAYER_LOGIN", None)
    for spec in range(1, (4 if cls == "DRUID" else 3) + 1):
        g.SlashCmdList.TALENTKOMPASS(f"spec {spec}")
        for tab in ["pfad", "fallen", "lehrer", "alt"]:
            n = len(g.TEXTS)
            g.SlashCmdList.TALENTKOMPASS(tab)
            text = "\n".join(g.TEXTS[k] for k in range(n + 1, len(g.TEXTS) + 1))
            if len(text) < 150 or "nil" in text: errs.append(f"{loc} {cls} {spec} {tab}: zu wenig Text")
            for w in FOREIGN.get(loc, []):
                if w in text: errs.append(f"{loc} {cls} {spec} {tab}: fremdes Wort '{w.strip()}'")
        n = len(g.LOG)
        for lv in range(2, 61):
            g.LEVEL = lv; fire(events, "PLAYER_LEVEL_UP", lv)
        chat = "\n".join(g.LOG[k] for k in range(n + 1, len(g.LOG) + 1))
        for w in FOREIGN.get(loc, []):
            if w in chat: errs.append(f"{loc} {cls} {spec} Chat: fremdes Wort '{w.strip()}'")
        g.LEVEL = 25
fire(events, "TRAINER_SHOW", None)
for cmd in ["sprache en", "sprache de", "lang fr", "lang es", "sprache de", "lang xx", "trainer", "traps", "popup", "popup", "test", "fenster", "fenster", "minimap", "minimap", "ansage", "ansage", "lehrertipp", "lehrertipp", "hilfe"]:
    g.SlashCmdList.TALENTKOMPASS(cmd)
mb = g.TalentKompassMinimapButton
for k in ("OnEnter",): mb._scripts[k](mb)
mb._scripts.OnClick(mb, "LeftButton"); mb._scripts.OnClick(mb, "RightButton")
mb._scripts.OnDragStart(mb); mb._scripts.OnUpdate(); mb._scripts.OnDragStop(mb)
pop = g.TalentKompassPopup
pop.open._scripts.OnClick(); pop.mute._scripts.OnClick()
# ---- Darüberzeigen im Build-Pfad: Talent wird groß, beim Verlassen wieder normal
g.LOCALE = "deDE"; g.CLASS = "MAGE"; g.LEVEL = 30; g.TalentKompassDB.lang = None
fire(events, "PLAYER_LOGIN", None); g.SlashCmdList.TALENTKOMPASS("pfad")
lua.execute('''
HOVERTEST = {}
local zones = {}
for _, f in ipairs(FRAMES) do if f._scripts.OnEnter and f._scripts.OnLeave and f.group then zones[#zones+1] = f end end
HOVERTEST.zones = #zones
local z = zones[3]
if z then
  local n = #TEXTS
  z._scripts.OnEnter(z); HOVERTEST.enter = #TEXTS - n
  z._scripts.OnLeave(z); HOVERTEST.leave = #TEXTS - n
end
''')
ht = g.HOVERTEST
if not ht.zones or ht.zones < 10: errs.append(f"Darüberzeigen: zu wenige Flächen ({ht.zones})")
if not ht.enter: errs.append("Darüberzeigen: kein Neuaufbau beim Darüberzeigen")
# ---- Talentstand auslesen: Wiederherstellungs-Druide mit eigener Reihenfolge und Fremdpunkten
import re
clean = lambda t: re.sub(r"\|c[0-9a-f]{8}|\|r|\|T[^|]*\|t", "", t)
def scenario(loc, spec, talents, unspent, ids=None):
    g.LOCALE = loc; g.CLASS = "DRUID"; g.LEVEL = 25
    g.TalentKompassDB.lang = None
    lua.execute('TALENTS={} GROUPS={{groupID=1,displayName="Wiederherstellung"},{groupID=2,displayName="Wilder Kampf"},{groupID=3,displayName="Gleichgewicht"}}')
    for i, (name, rank, grp) in enumerate(talents):
        sid = (ids or {}).get(i)
        lua.execute(f'TALENTS[#TALENTS+1]={{name="{name}",rank={rank},g={grp}' + (f',sid={sid}' if sid else '') + '}')
    g.UNSPENT = unspent
    fire(events, "PLAYER_LOGIN", None)
    fire(events, "TRAIT_CONFIG_UPDATED", None)
    g.SlashCmdList.TALENTKOMPASS(f"spec {spec}")
    n = len(g.TEXTS); g.SlashCmdList.TALENTKOMPASS("pfad")
    return clean("\n".join(g.TEXTS[k] for k in range(n + 1, len(g.TEXTS) + 1)))
tal = [("Herz der Wildnis", 5, 1), ("Reflexion", 3, 1), ("Naturalist", 2, 1), ("Rasche Heilung", 1, 1), ("Ingrimm", 2, 2)]
txt = scenario("deDE", 3, tal, 1)
for want in ["Dein Stand: 13 Punkte verteilt, 1 frei.", "Als Nächstes: Naturalist 3/5", "Für deine freien Punkte: Naturalist 3/5",
             "2 Punkte außerhalb des Builds: Ingrimm 2", "Dafür fallen am Ende des Builds weg:"]:
    if want not in txt: errs.append(f"Talentstand: '{want}' fehlt")
if "dazu passt" in txt: errs.append("Talentstand: unnötiger Spezialisierungs-Vorschlag")
txt = scenario("deDE", 1, tal, 1)
if "11 Punkte in Wiederherstellung - dazu passt: Wiederherstellung (/tk spec 3)" not in txt:
    errs.append("Talentstand: Spezialisierungs-Vorschlag fehlt")
n = len(g.LOG); g.SlashCmdList.TALENTKOMPASS("spec 3"); fire(events, "PLAYER_LEVEL_UP", 26)
if not any("Naturalist (Rang 3/5)" in clean(g.LOG[k]) for k in range(n + 1, len(g.LOG) + 1)):
    errs.append("Talentstand: Chat-Hinweis nennt nicht das nächste fehlende Talent")
txt = scenario("enUS", 3, [("Heart of the Wild", 5, 1), ("Reflection", 3, 1), ("Naturalist", 5, 1)], 0)
for want in ["Your talents: 13 points spent, 0 unspent.", "Next: Bloom"]:
    if want not in txt: errs.append(f"Talentstand EN: '{want}' fehlt")
# Erkennung über Zauber-ID und Name aus dem Spiel (Gleichgewicht: Zorn des Sternenlichts = 16814)
txt = scenario("deDE", 1, [("Spielname Sternenlicht", 3, 3), ("Mondschein", 0, 3)], 0, ids={0: 16814})
for want in ["Spielname Sternenlicht 5/5", "Als Nächstes: Spielname Sternenlicht 4/5"]:
    if want not in txt: errs.append(f"Zauber-ID: '{want}' fehlt")
# Französischer und spanischer Client: Name aus dem Spiel, Texte in der Sprache des Clients
txt = scenario("frFR", 1, [("Colère de lumière stellaire", 3, 3), ("Éclat lunaire", 0, 3)], 0, ids={0: 16814})
for want in ["Colère de lumière stellaire 5/5", "Ensuite : Colère de lumière stellaire 4/5", "Vos talents : 3 points dépensés"]:
    if want not in txt: errs.append(f"frFR: '{want}' fehlt")
txt = scenario("esES", 1, [("Cólera de luz estelar", 3, 3)], 0, ids={0: 16814})
for want in ["Cólera de luz estelar 5/5", "Después: Cólera de luz estelar 4/5", "Tus talentos: 3 puntos gastados"]:
    if want not in txt: errs.append(f"esES: '{want}' fehlt")
lua.execute("TALENTS={}"); g.UNSPENT = 0; fire(events, "TRAIT_CONFIG_UPDATED", None)

if errs:
    print("FEHLER:"); [print("  - " + e) for e in errs]; sys.exit(1)
print(f"Addon-Test bestanden: Deutsch, Englisch, Französisch, Spanisch, 9 Klassen, 28 Builds, Talentstand, 4 Reiter, Stufen 2-60, {len(g.LOG)} Chatzeilen.")
