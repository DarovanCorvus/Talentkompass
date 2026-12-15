# Anweisungen für die Pflege des Talentkompass

Dieses Repository enthält das WoW-Forever-Addon „Talentkompass“ (Lua) und die Werkzeuge,
die seine Daten erzeugen und prüfen. Besitzer: DarovanCorvus. Sprache für alles, was der
Besitzer liest (Pull Requests, Zusammenfassungen, Changelog): **Deutsch**.

## Aufbau
- `TalentKompass.toc`, `Core.lua`: das Addon. `Data.lua` wird **erzeugt**, nie von Hand ändern.
- `tools/data/fv_trees.py`: Talentbäume (EN|DE|Maxrang|Punkte nötig|Rohtext des Effekts).
- `tools/data/fv_ids.py`: Zauber-ID je Talent (Rang 1). Das Addon holt damit die Talentnamen aus dem Spiel. Jedes Talent in einem Build braucht eine ID; neue IDs auf https://www.wowhead.com/forever nachschlagen.
- `tools/data/fv_prereq.py`: Pfeil-Voraussetzungen (Talent braucht ein anderes Talent voll ausgebaut). Quelle: https://talentsforever.com/<klasse>/talents („Requires <Talent>“); bei neuen oder geänderten Talenten mitpflegen.
- `tools/data/fv_builds.py`: Standard-Build je Spezialisierung (31 Haupt- + 20 Zweitbaum).
- `tools/data/alt_builds.py`: unkonventionelle Builds (Abschnitt `"forever"`).
- `tools/data/fx_new.py`: die im Addon angezeigten Effekt-Texte auf Deutsch – **eigene Worte**, keine Kopien.
- `tools/data/fx_en.py`: dieselben Effekt-Texte auf Englisch. Jede Änderung an `fx_new.py` auch hier nachziehen.
- `tools/data/texts_en.py`: englische Texte für Klassen und Spezialisierungen (Gegenstück zu `appdata.json`).
- `tools/data/fx_fr.py`, `texts_fr.py`, `fx_es.py`, `texts_es.py`: dieselben Texte auf Französisch und Spanisch (gleiche Schlüssel und Struktur wie die englischen Dateien). `build.py` bricht ab, wenn ein Text fehlt.
- `Locales.lua`: Oberflächentexte auf Französisch und Spanisch (Deutsch und Englisch stehen in `Core.lua`).
- `tools/data/appdata.json`: Texte der Web-App (Spec-Infos, Fallen, Klassenlehrer, Wörterbuch).
- `tools/build.py`: prüft alle Builds (Reihen-Voraussetzungen, Maximalränge, 51 Punkte) und schreibt `Data.lua`.
- `tools/test_addon.py`: testet das Addon in einer nachgebauten WoW-Umgebung (Lua 5.1, `pip install lupa`).

## Ablauf einer Datenpflege
1. Quellen prüfen: Blizzards Forever-Patchnotes und Hotfixes, dann
   https://wowforevertalents.com/<klasse>/ (Bäume, Reihen, Ränge, Effekte, Datenstand).
2. Abweichungen zu `fv_trees.py` feststellen (neue, entfernte, verschobene Talente; geänderte Ränge oder Effekte).
3. Daten anpassen. Ist ein Talent eines Builds weggefallen oder verschoben, den Build so anpassen,
   dass er gültig bleibt und seinen Charakter behält. Neue Effekt-Texte in eigenen Worten in `fx_new.py`
   **und** auf Englisch in `fx_en.py`, Französisch in `fx_fr.py` und Spanisch in `fx_es.py`; geänderte Klassen-/Spec-Texte
   auch in `texts_en.py`, `texts_fr.py` und `texts_es.py`. Talentnamen, die es nur in Forever gibt, bleiben in den
   französischen und spanischen Texten englisch, solange der Name im Spiel nicht belegt ist.
4. `python3 tools/build.py` und `python3 tools/test_addon.py` müssen fehlerfrei durchlaufen.
5. Neuer Client-Patch (neue Interface-Nummer)? Dann `## Interface` in `TalentKompass.toc` anpassen.
6. `## Version` erhöhen (Patch-Stelle für Datenpflege, z. B. 0.2.0 → 0.2.1), `CHANGELOG.md` ergänzen,
   Datenstand in `appdata.json` (`"stand"`) aktualisieren.
7. Änderungen auf einem **neuen Zweig** `pflege/JJJJ-MM-TT` committen und einen **Pull Request** öffnen.
   Beschreibung auf Deutsch: was sich im Spiel geändert hat, welche Builds betroffen sind, Quellen mit Links.

## Regeln
- **Nie direkt auf `main` pushen.** Das Zusammenführen entscheidet der Besitzer; danach veröffentlicht
  GitHub automatisch auf CurseForge.
- Keine Daten erfinden. Ist eine Quelle nicht erreichbar oder unklar, nichts ändern und das im
  Bericht sagen.
- Gibt es keine Änderungen, keinen Pull Request öffnen.
- Keine Geheimnisse (API-Schlüssel) in Dateien schreiben.
- Das Addon darf keine Aktionen für den Spieler ausführen (Blizzard-Addon-Richtlinie): nur anzeigen.
