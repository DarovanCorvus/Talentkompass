# Talentkompass

**Download:** [CurseForge – Talentkompass](https://www.curseforge.com/wow/addons/talentkompass-talent-compass)

*English below.*

Ein Addon für **WoW Forever**, das dir Stufe für Stufe zeigt, welches Talent dran ist –
mit kurzer Erklärung, was es bewirkt, Fallen-Talenten, Klassenlehrer-Tipps und
unkonventionellen Builds für mehr Spaß mit deiner Klasse.

Das Addon verteilt keine Talentpunkte selbst. Es zeigt nur an.

## Funktionen
- **Build-Pfad** für alle 9 Klassen und 27 Spezialisierungen (Wilder Kampf als Katze und Bär), Stufe 10 bis 60
- **Setzt an deinem Stand an:** liest deine verteilten Talente aus und zeigt, was als Nächstes fehlt
- **Hinweisfenster beim Stufenaufstieg** mit dem nächsten Talent
- **Fallen & Schlüsseltalente**: was gut klingt, aber wenig bringt
- **Klassenlehrer**: was du lernen solltest und was du auslassen kannst
- **Unkonventionelle Builds** mit Abweichungen zum Standard und eigenem Pfad
- Deutsch, Englisch, Französisch und Spanisch: folgt dem Spiel-Client, umstellbar mit `/tk sprache de|en|fr|es`

## Befehle
| Befehl | Wirkung |
|---|---|
| `/tk` | Fenster öffnen oder schließen |
| `/tk lehrer` | Tipps für den Klassenlehrer |
| `/tk fallen` | Schlüsseltalente und Fallen |
| `/tk alt` | unkonventioneller Build |
| `/tk spec 1\|2\|3` | Spezialisierung wählen |
| `/tk fenster` | Hinweisfenster beim Stufenaufstieg an/aus |
| `/tk test` | Hinweisfenster zur Probe zeigen |
| `/tk ansage` | Chat-Hinweis beim Stufenaufstieg an/aus |
| `/tk minimap` | Knopf an der Minikarte an/aus |
| `/tk sprache de\|en` | Sprache wählen |

## Installation
Den Ordner `TalentKompass` nach `Interface/AddOns` deiner WoW-Forever-Installation kopieren
und im Charakterauswahl-Bildschirm unter „AddOns“ aktivieren.

## Daten und Quellen
Talentbäume, Reihen, Ränge und Effekte stammen aus öffentlich zugänglichen Forever-Talentrechnern
([wowforevertalents.com](https://wowforevertalents.com/)), deutsche Talentnamen aus dem deutschen
Talentrechner von [wow.gg](https://wow.gg/de/talent-calculator/forever). Die Effekt-Texte und
Empfehlungen sind eigene Formulierungen.

## English

**Talentkompass** shows you, level by level, which talent to take in **WoW Forever** – with a short
explanation of what it does, talent traps, class trainer tips and unconventional builds for more fun
with your class. The addon never spends points itself; it only shows them.

Features: build paths for all 9 classes and 27 specializations (Feral as Cat and Bear, level 10-60), reads your current talents and continues from there, a popup on level-up with
your next talent, traps & key talents, class trainer tips, unconventional builds with their own path,
German and English (follows your game client).

Commands: `/tk` (window), `/tk trainer`, `/tk traps`, `/tk alt`, `/tk spec 1-3`, `/tk popup`,
`/tk test`, `/tk announce`, `/tk minimap`, `/tk lang de|en`.

Installation: copy the `TalentKompass` folder into `Interface/AddOns` of your WoW Forever installation
and enable it under "AddOns" on the character selection screen.

## Für Entwickler
```
pip install lupa
python3 tools/build.py          # Builds prüfen und Data.lua erzeugen
python3 tools/test_addon.py     # Addon in nachgebauter WoW-Umgebung testen
```
`Data.lua` wird erzeugt – Änderungen gehören in `tools/data/`.
Neue Version: `## Version` in `TalentKompass.toc` erhöhen und `CHANGELOG.md` ergänzen.
Nach dem Zusammenführen auf `main` packt und veröffentlicht GitHub das Addon automatisch.

## Danksagung
Die Zauber-IDs der Talente (`tools/data/fv_ids.py`) stammen aus dem Datensatz des Addons
[Talent Compass](https://github.com/mekedron/TalentCompass) (MIT-Lizenz, Copyright (c) 2026 mekedron),
ausgelesen aus der Wowhead-Forever-Datenbank.
