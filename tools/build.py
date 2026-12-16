#!/usr/bin/env python3
"""Talentkompass: prüft alle Forever-Builds und erzeugt Data.lua.

Aufruf:
  python3 tools/build.py          # prüfen und Data.lua neu schreiben
  python3 tools/build.py --check  # nur prüfen; Fehler, wenn Data.lua veraltet ist

Datenquellen (tools/data/):
  fv_trees.py    Talentbäume: Name EN|DE|Maxrang|Punkte nötig|Effekt (Rohtext)
  fv_prereq.py   Pfeil-Voraussetzungen (Talent braucht ein anderes Talent voll ausgebaut)
  fv_builds.py   Standard-Build je Spezialisierung (Haupt- und Zweitbaum)
  alt_builds.py  Unkonventionelle Builds (Teil "forever")
  fx_new.py      Effekt-Texte, die im Addon angezeigt werden (eigene Worte, deutsch)
  fx_en.py       dieselben Effekt-Texte auf Englisch
  texts_en.py    englische Texte für Klassen und Spezialisierungen
  fx_fr.py, texts_fr.py   dasselbe auf Französisch (NFX_FR, FR, TREE_FR, CLASS_FR, TIPS_FR, NOTE_FR)
  fx_es.py, texts_es.py   dasselbe auf Spanisch (NFX_ES, ES, TREE_ES, CLASS_ES, TIPS_ES, NOTE_ES)
  appdata.json   Texte aus der Web-App (Spec-Infos, Fallen, Klassenlehrer, Wörterbuch)
"""
import json, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "tools", "data")
ns = {}
for f in ("fv_trees.py", "fv_ids.py", "fv_prereq.py", "fv_builds.py", "alt_builds.py", "fx_new.py", "fx_en.py", "texts_en.py",
          "fx_fr.py", "texts_fr.py", "fx_es.py", "texts_es.py"):
    exec(open(os.path.join(DATA, f), encoding="utf-8").read(), ns)
T, B, A, NFX = ns["T"], ns["B"], ns["A"]["forever"], ns["NFX"]
NFX_EN, EN, TREE_EN, CLASS_EN, TIPS_EN = ns["NFX_EN"], ns["EN"], ns["TREE_EN"], ns["CLASS_EN"], ns["TIPS_EN"]
NOTE_EN = {"oder Primal Bite, wenn du vor allem tankst": "or Primal Bite if you mainly tank"}
# Übersetzungen: Suffix der Felder in Data.lua -> Texte dieser Sprache
LX = {"EN": {"NFX": NFX_EN, "TX": EN, "TREE": TREE_EN, "CLASS": CLASS_EN, "TIPS": TIPS_EN, "NOTE": NOTE_EN}}
for S in ("FR", "ES"):
    LX[S] = {"NFX": ns["NFX_" + S], "TX": ns[S], "TREE": ns["TREE_" + S], "CLASS": ns["CLASS_" + S],
             "TIPS": ns["TIPS_" + S], "NOTE": ns["NOTE_" + S]}
LNAME = {"EN": "englisch", "FR": "französisch", "ES": "spanisch"}
app = json.load(open(os.path.join(DATA, "appdata.json"), encoding="utf-8"))
VERSION = re.search(r"## Version: (\S+)", open(os.path.join(ROOT, "TalentKompass.toc"), encoding="utf-8").read()).group(1)
STAND = app.get("stand", "Client 1.60.1, Hotfixes bis 5.12.2026")

errors = []
PREREQ = ns["PREREQ"]
TREES = {c: {r["en"]: dict(r, tree=tn) for tn, rows in v for r in rows} for c, v in T.items()}
TREENAMES = {c: [tn for tn, _ in v] for c, v in T.items()}

for c, m in PREREQ.items():
    for a, b in m.items():
        for n in (a, b):
            if n not in TREES[c]:
                errors.append(f"fv_prereq.py: '{n}' ({c}) gibt es nicht in fv_trees.py")

# Deutsche Namen, die im Spiel wirklich gleich lauten wie die englischen (geprüft mit
# https://wowforever.gg/de/talente/<klasse>/, 12.12.2026). Jedes andere Talent in einem Build braucht
# einen eigenen deutschen Namen in fv_trees.py, sonst steht im deutschen Client ein englischer Name.
SAME_OK_EXTRA = set()
DE_GLEICH = {"Bastion", "Illumination", "Aggression", "Initiative", "Meditation", "Inspiration", "Genesis", "Naturalist"}

# ---------------------------------------------------------------- Prüfung
def validate(tag, c, picks):
    spent, have = {}, {}
    for tree, en, k in picks:
        r = TREES[c].get(en)
        if not r or r["tree"] != tree:
            errors.append(f"{tag}: '{en}' gibt es nicht im Baum {tree}"); continue
        if spent.get(tree, 0) < r["thr"]:
            errors.append(f"{tag}: '{en}' braucht {r['thr']} Punkte in {tree}, vorhanden {spent.get(tree, 0)}")
        pre = PREREQ.get(c, {}).get(en)
        if pre and not have.get(en):
            pr = TREES[c].get(pre)
            if pr and have.get(pre, 0) < pr["mx"]:
                errors.append(f"{tag}: '{en}' braucht '{pre}' voll ausgebaut ({have.get(pre, 0)}/{pr['mx']})")
        if not IDS.get(c, {}).get(en):
            errors.append(f"{tag}: '{en}' hat keine Zauber-ID in fv_ids.py")
        if r["de"] == r["en"] and en not in DE_GLEICH and en not in SAME_OK_EXTRA:
            errors.append(f"{tag}: '{en}' hat keinen deutschen Namen in fv_trees.py")
        have[en] = have.get(en, 0) + k
        if have[en] > r["mx"]:
            errors.append(f"{tag}: '{en}' hat {have[en]} von maximal {r['mx']} Rängen")
        if en not in NFX.get(c, {}):
            errors.append(f"{tag}: Effekt-Text für '{en}' fehlt in fx_new.py")
        for S, L in LX.items():
            if en not in L["NFX"].get(c, {}):
                errors.append(f"{tag}: {LNAME[S]}er Effekt-Text für '{en}' fehlt in fx_{S.lower()}.py")
        spent[tree] = spent.get(tree, 0) + k
    total = sum(spent.values())
    if total != 51:
        errors.append(f"{tag}: {total} statt 51 Punkte")
    return have

def std_picks(c, sk):
    (t1, p1), (t2, p2) = B[c][sk]
    out = [(t1, p[0], p[1]) for p in p1] + [(t2, p[0], p[1]) for p in p2]
    if sum(p[1] for p in p1) != 31:
        errors.append(f"{c}/{sk}: Hauptbaum hat nicht 31 Punkte")
    return out

def alt_picks(c, sk):
    spec = A[c][sk]
    if not spec: return None
    std = std_picks(c, sk); out = []
    for tree, txt in spec:
        if txt == "STD":
            out += [p for p in std if p[0] == tree]
        else:
            for x in txt.split(";"):
                n, k = x.rsplit(":", 1); out.append((tree, n, int(k)))
    return out

# ---------------------------------------------------------------- Texte
DE = dict(app["DE"]); DE.update(app["DEF"])
for c in T.values():
    for _, rows in c:
        for r in rows: DE.setdefault(r["en"], r["de"])
SAME = {r["en"] for c in T.values() for _, rows in c for r in rows if r["en"] == r["de"]} | {"Seal of Fury", "Holy Strike", "Call of the Elements"}
RX = re.compile(r"(?<![A-Za-z])(" + "|".join(re.escape(k) for k in sorted(set(DE) | SAME, key=len, reverse=True)) + r")(?![A-Za-z])")
def de(s, c=None):
    s = RX.sub(lambda m: DE.get(m.group(1), m.group(1)), s)
    if c == "druid": s = re.sub(r"(?<![A-Za-zä])Furor(?![A-Za-z])", "Ingrimm", s)
    return s
def name(c, en): return TREES[c][en]["de"] if en in TREES[c] else DE.get(en, en)
IDS = ns["IDS"]
def sid(c, en): return IDS.get(c, {}).get(en)

def path_rows(c, picks, notes=None):
    rows, lvl, have = [], 10, {}
    for tree, en, k in picks:
        r = TREES[c][en]; have[en] = have.get(en, 0) + k
        note = (notes or {}).get(en, "")
        rows.append({"from": lvl, "to": lvl + k - 1, "en": en, "de": name(c, en), "id": sid(c, en), "r": have[en], "mx": r["mx"],
                     "tree": tree, "ms": r["mx"] == 1 and r["thr"] >= 10,
                     "fx": NFX[c].get(en, r["fx"]) + (" - " + note if note else "")})
        for S, L in LX.items():
            rows[-1]["tree" + S] = L["TREE"][tree]
            rows[-1]["fx" + S] = L["NFX"][c].get(en, "") + (" - " + L["NOTE"].get(note, note) if note else "")
        lvl += k
    return rows

def dist(c, picks):
    d = [0, 0, 0]
    for tree, _, k in picks: d[TREENAMES[c].index(tree)] += k
    return "/".join(map(str, d))

# ---------------------------------------------------------------- Lua-Ausgabe
def asc(s):
    for a, b in (("–", "-"), ("−", "-"), ("×", "x"), ("…", "..."), ("→", "->"), ("„", '"'), ("“", '"'), ("”", '"'), ("’", "'"), ("‘", "'"), ("\u00a0", " ")):
        s = s.replace(a, b)
    return s
def LS(s): return '"' + asc(s).replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'
def lua(v, ind=""):
    if isinstance(v, str): return LS(v)
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, float)): return str(v)
    if v is None: return "nil"
    if isinstance(v, list):
        if all(not isinstance(x, (dict, list)) for x in v): return "{" + ",".join(lua(x) for x in v) + "}"
        return "{\n" + "".join(ind + "  " + lua(x, ind + "  ") + ",\n" for x in v) + ind + "}"
    return "{\n" + "".join(f"{ind}  {k}={lua(x, ind + '  ')},\n" for k, x in v.items()) + ind + "}"

TOK = {"warrior": "WARRIOR", "paladin": "PALADIN", "hunter": "HUNTER", "rogue": "ROGUE", "priest": "PRIEST",
       "shaman": "SHAMAN", "mage": "MAGE", "warlock": "WARLOCK", "druid": "DRUID"}
CNAME = {"warrior": "Krieger", "paladin": "Paladin", "hunter": "Jäger", "rogue": "Schurke", "priest": "Priester",
         "shaman": "Schamane", "mage": "Magier", "warlock": "Hexenmeister", "druid": "Druide"}

data = {"classes": {}, "tips": [de(t) for t in app["FVTRAIN"]], "version": VERSION, "stand": STAND}
for S, L in LX.items(): data["tips" + S] = L["TIPS"]
for c, fvc in app["FV"].items():
    cl = {"name": CNAME[c], "changes": [de(x, c) for x in fvc["ch"]],
          "learn": [de(x, c) for x in app["CLASSIC"][c]["learn"]], "skip": [de(x, c) for x in app["CLASSIC"][c]["skip"]],
          "specs": []}
    for S, L in LX.items():
        tx = L["TX"][c]
        cl.update({"name" + S: L["CLASS"][c], "changes" + S: tx["ch"], "learn" + S: tx["learn"], "skip" + S: tx["skip"]})
    for sk, sp in fvc["specs"].items():
        sp_picks = std_picks(c, sk)
        std_have = validate(f"Standard {c}/{sk}", c, sp_picks)
        notes = {p[0]: p[2] for t in B[c][sk] for p in t[1] if len(p) > 2}
        x = app["FVEXTRA"][f"{c}.{sk}"]
        s = {"key": sk, "name": sp["n"], "role": sp["role"], "cap": de(sp["cap"], c), "m16": de(sp["m16"], c),
             "fun": de(sp["fun"], c), "dist": dist(c, sp_picks), "trap": [de(x["t"][0], c), de(x["t"][1], c)],
             "path": path_rows(c, sp_picks, notes)}
        alt = {"title": de(x["a"][0], c), "desc": de(x["a"][1], c)}
        if "btn" in sp: s["btn"] = sp["btn"]
        for S, L in LX.items():
            e = L["TX"][c]["specs"][sk]
            if "btn" in sp: s["btn" + S] = e["btn"]
            s.update({"name" + S: e["n"], "role" + S: e["role"], "cap" + S: e["cap"], "m16" + S: e["m16"], "fun" + S: e["fun"], "trap" + S: e["t"]})
            alt.update({"title" + S: e["a"][0], "desc" + S: e["a"][1]})
        ap = alt_picks(c, sk)
        if ap:
            have = validate(f"Unkonventionell {c}/{sk}", c, ap)
            alt["path"] = path_rows(c, ap)
            alt["dist"] = dist(c, ap)
            def entry(n, d, t, fx):
                tr = TREES[c][n]["tree"]
                e = {"en": n, "de": name(c, n), "id": sid(c, n), "d": d, "t": t, "tree": tr}
                if fx: e["fx"] = NFX[c].get(n, "")
                for S, L in LX.items():
                    e["tree" + S] = L["TREE"][tr]
                    if fx: e["fx" + S] = L["NFX"][c].get(n, "")
                return e
            alt["plus"] = [entry(n, v - std_have.get(n, 0), v, True) for n, v in have.items() if v > std_have.get(n, 0)]
            alt["minus"] = [entry(n, v - have.get(n, 0), have.get(n, 0), False) for n, v in std_have.items() if v > have.get(n, 0)]
        s["alt"] = alt
        cl["specs"].append(s)
    data["classes"][TOK[c]] = cl

if errors:
    print("FEHLER:"); [print("  - " + e) for e in errors]; sys.exit(1)

out = "-- Talentkompass: Daten (automatisch erzeugt mit tools/build.py - nicht von Hand bearbeiten)\n-- Stand: " + STAND + "\nTalentKompassData = " + lua(data) + "\n"
target = os.path.join(ROOT, "Data.lua")
if "--check" in sys.argv:
    cur = open(target, encoding="utf-8").read() if os.path.exists(target) else ""
    if cur != out:
        print("Data.lua ist nicht aktuell: bitte 'python3 tools/build.py' ausführen."); sys.exit(1)
    print("Alle Builds gültig, Data.lua ist aktuell.")
else:
    open(target, "w", encoding="utf-8").write(out)
    print(f"Alle {sum(len(c['specs']) for c in data['classes'].values())} Standard-Builds und alle unkonventionellen Builds gültig. Data.lua geschrieben.")
