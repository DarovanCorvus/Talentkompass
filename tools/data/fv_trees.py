# WoW Forever Talentbäume: EN | DE | Max | Punkte nötig | Effekt (deutsch, kurz)
# Quelle Struktur/Effekte: wowforevertalents.com (Build 1.60.1.71619, Hotfixes bis 23.12.2026 nach Blizzards Hotfix-Liste)
# Deutsche Namen: wow.gg/de Forever-Rechner (Reihenfolge der Seite, per Sinn zugeordnet)
T = {}
def tree(cls, name, txt):
    rows=[]
    for l in txt.strip().splitlines():
        p=[x.strip() for x in l.split("|")]
        rows.append(dict(en=p[0],de=p[1],mx=int(p[2]),thr=int(p[3]),fx=p[4] if len(p)>4 else ""))
    T.setdefault(cls,[]).append((name,rows))

tree("warrior","Waffen","""
Improved Heroic Strike|Verbesserter heldenhafter Stoß|3|0|Heldenhafter Stoß kostet 1–3 Wut weniger
Deflection|Abwehr|5|0|+1 % Parierchance pro Rang
Improved Rend|Verbessertes Verwunden|3|0|Blutungsschaden von Verwunden +12 % bis +35 %
Improved Charge|Verbesserter Sturmangriff|2|5|Sturmangriff erzeugt 3/6 Wut zusätzlich
Improved Tactical Mastery|Verbesserter Taktiker|3|5|Beim Haltungswechsel bleiben 5–15 Wut mehr erhalten
Improved Overpower|Verbessertes Überwältigen|2|5|Kritische Trefferchance von Überwältigen +25 %/+50 %
Anger Management|Aggressionskontrolle|1|10|Erzeugt im Kampf alle 3 Sek. 1 Wut
Deep Wounds|Tiefe Wunden|3|10|Kritische Treffer lassen bluten (20–60 % Waffenschaden über 12 Sek.)
Spearing Strike|Aufspießender Stoß|1|15|Angriff mit 75 % Waffenschaden, erzeugt 15 Wut (15 Sek. Abklingzeit); extra Schaden gegen Riesen/Drachen und Ziele mit Schild gegen körperlichen Schaden, wirft Reiter vom Reittier
Two-Handed Weapon Specialization|Zweihandwaffen-Spezialisierung|3|15|+2 % bis +6 % Schaden mit Zweihandwaffen
Impale|Durchbohren|2|15|Kritischer Schaden deiner Fähigkeiten +10 %/+20 %
Bloodthrill|Rausch des Blutes|2|20|Treffer auf verwundete Ziele ermöglichen Überwältigen (10 %/20 %)
Sweeping Strikes|Weitreichende Stöße|1|20|Die nächsten 5 Angriffe treffen zusätzlich ein Ziel in der Nähe
Weaponmaster|Waffenmeister|5|20|Je nach Waffe: Axt/Stangenwaffe +1–5 % Crit, Streitkolben ignoriert Rüstung, Schwert Extra-Angriffe
Improved Slam|Verbessertes Zerschmettern|2|25|Zerschmettern: kürzere Abklingzeit und schnellerer Zauber
Improved Hamstring|Verbesserte Kniesehne|3|25|Kniesehne kann das Ziel 5 Sek. festhalten
Mortal Strike|Tödlicher Stoß|1|30|Schlag mit 150 % Waffenschaden, senkt erhaltene Heilung des Ziels um 50 %
""")
tree("warrior","Furor","""
Booming Voice|Donnernde Stimme|5|0|Größerer Wirkbereich und günstigere Rufe
Cruelty|Grausamkeit|5|0|+1 % kritische Trefferchance im Nahkampf pro Rang
Lingering Rage|Schwelende Wut|5|5|Wut verfällt nach dem Kampf später
Unbridled Wrath|Entfesselter Zorn|5|5|Chance auf 1 Extra-Wut bei Waffentreffern (bis 60 %)
Furious Precision|Zornige Präzision|3|10|Nebenhand-Trefferchance +4 % bis +10 %
Piercing Howl|Durchdringendes Heulen|1|10|Verlangsamt Gegner im Umkreis um 50 %
Blood Craze|Blutwahnsinn|3|10|Nach Crits oder großen Treffern heilst du 1–3 % Leben
Enrage|Wutanfall|5|10|Nach erlittenem Schaden 30 % Chance auf +2 % bis +10 % körperlichen Schaden, nach einem kritischen Treffer gegen dich immer +5 % bis +25 % (12 Sek.)
Dual Wield Specialization|Beidhändigkeits-Spezialisierung|5|15|Nebenhand-Schaden +5 % bis +25 %, mehr Wut aus der Nebenhand
Reckless Swings|Tollkühne Schwünge|1|15|Die nächsten 4 Angriffe erzeugen je 5 Extra-Wut
Improved Execute|Verbessertes Hinrichten|2|15|Hinrichten kostet 3/5 Wut weniger
Improved Berserker Rage|Verbesserte Berserkerwut|2|20|Berserkerwut gibt sofort Wut und löst Verlangsamungen
Death Wish|Todeswunsch|1|20|30 Sek. +20 % körperlicher Schaden und Furchtimmunität
Gore Drinker|Blutgier|2|20|Nach bestimmten Fähigkeiten heilen dich die nächsten Treffer
Improved Intercept|Verbessertes Abfangen|2|20|Abfangen 5/10 Sek. kürzere Abklingzeit
Improved Whirlwind|Verbesserter Wirbelwind|2|25|Wirbelwind öfter und stärker gegen das nächste Ziel
Flurry|Schlaghagel|3|25|Nach einem Crit 3 Schläge lang +10 % bis +30 % Angriffstempo
Bloodthirst|Blutdurst|1|30|Schlag mit Schaden nach Angriffskraft, +10 % Laufgeschwindigkeit
""")
tree("warrior","Schutz","""
Improved Bloodrage|Verbesserter Blutrausch|2|0|Blutrausch gibt 25 %/50 % mehr Wut
Shield Specialization|Schild-Spezialisierung|5|0|+1 % bis +5 % Blockchance, Wut beim Blocken
Iron Will|Eiserner Wille|3|0|Betäubungen und Furcht wirken 5/10/15 % kürzer
Anticipation|Vorahnung|5|5|+4 Verteidigung pro Rang
Improved Revenge|Verbesserte Rache|3|5|Rache +20 % bis +60 % Schaden
Improved Thunder Clap|Verbesserter Donnerknall|3|5|Donnerknall kostet bis zu 6 Wut weniger
Last Stand|Letztes Gefecht|1|10|20 Sek. lang +30 % Leben als Notfallpuffer
Master of Defense|Meister der Verteidigung|2|10|Ausweichen/Parieren mit Schild gibt 5 Wut
Improved Disarm|Verbessertes Entwaffnen|3|10|Entwaffnen kürzere Abklingzeit
Defiance|Trotz|3|10|Mehr Bedrohung in Verteidigungshaltung (+7 % bis +20 %)
Improved Sunder Armor|Verbessertes Rüstung zerreißen|3|15|Rüstung zerreißen kostet 1–3 Wut weniger
Vanguard|Frontkämpfer|1|15|Sturmangriff auch in Verteidigungshaltung
Improved Shield Bash|Verbesserter Schildhieb|2|15|Schildhieb schweigt das Ziel 3 Sek. (50 %/100 %)
Improved Shield Wall|Verbesserter Schildwall|2|20|Schildwall deutlich kürzere Abklingzeit
Concussion Blow|Erschütternder Schlag|1|20|Betäubt das Ziel 5 Sek.
Focused Rage|Fokussierte Wut|3|20|Angriffsfähigkeiten kosten 1–3 Wut weniger
Bastion|Bastion|5|25|Mit Schild +2 % bis +10 % körperlicher Schaden
Shield Slam|Schildschlag|1|30|Schildschlag mit hohem Schaden und sehr viel Bedrohung
""")

tree("paladin","Heilig","""
Spiritual Focus|Spiritueller Fokus|5|0|Heilzauber werden bei Treffern seltener verzögert
Divine Strength|Göttliche Stärke|5|0|+2 % bis +10 % Stärke
Healing Light|Heilendes Licht|3|5|Heiliges Licht, Lichtblitz, Heiliger Schock heilen +4 % bis +12 %
Reverence|Andacht|2|5|15 %/30 % Manaregeneration auch beim Zaubern
Improved Seals|Verbesserte Siegel|5|5|Siegel und Richturteile +3 % bis +15 % Schaden
Purifying Power|Reinigende Macht|2|5|Reinigen günstiger, Exorzismus/Heiliger Zorn öfter
Divine Favor|Göttliche Gunst|1|10|Nächste Heilung ist garantiert kritisch
Illumination|Illumination|5|10|Kritische Heilungen geben 70 % der Grundmanakosten zurück (Chance 20 % bis 100 %)
Holy Conduit|Heiliges Medium|2|10|Weihe, Heiliger Zorn, Exorzismus kosten 20–40 % weniger Mana
Divine Precision|Göttliche Präzision|2|15|+4 %/+8 % Trefferchance mit Heilig-Zaubern
Infusion of Light|Lichtinfusion|2|15|Crits von Heiliger Schock/Lichtblitz beschleunigen Heiliges Licht 15 Sek. lang (bis 1 Sek.), ohne Aufladungen
Oath of Light|Eid des Lichts|1|15|Ein Verbündeter unter deinem Eid bekommt deutlich stärkere Heilungen (Stufe 60: Heiliger Schock bis +600, Lichtblitz bis +350); kostet kein Mana
Consecrated Ground|Geweihter Boden|2|20|Weihe verstärkt Heiligschaden gegen die ersten Gegner
Holy Shock|Heiliger Schock|1|20|Sofortzauber: Heilt einen Verbündeten oder schadet einem Gegner
Boundless Light|Grenzenloses Licht|2|20|Heiliger Schock +15 %/+30 % Crit auf Ziele ohne Eid
Holy Power|Heilige Kraft|5|25|Kritische Heilungen heilen +10 % bis +50 % mehr
Light's Vigil|Lichtwacht|1|30|Nächster Heiliger Schock ohne Abklingzeit und heilt zusätzlich die Gruppe
""")
tree("paladin","Schutz","""
Divine Intellect|Göttliche Weisheit|5|0|+2 % bis +10 % Intelligenz
Redoubt|Verschanzen|5|0|Nach Treffern bis zu +30 % Blockchance
Precision|Präzision|3|5|+1 % bis +3 % Trefferchance
Guardian's Favor|Gunst des Hüters|2|5|Segen des Schutzes öfter, Segen der Freiheit länger
Sacred Duty|Heilige Pflicht|2|5|Gottesschild & Co. kürzere Abklingzeit
Templar's Bulwark|Bollwerk des Templers|1|10|Schild absorbiert 8 Sek. lang Schaden in Höhe deines maximalen Lebens
Improved Hammer of Justice|Verbesserter Hammer der Gerechtigkeit|3|10|Hammer der Gerechtigkeit 5–15 Sek. kürzere Abklingzeit
Shield Specialization|Schild-Spezialisierung|2|10|Schild absorbiert mehr; Blocks geben Mana
Toughness|Zähigkeit|5|10|+2 % bis +10 % Rüstung von Gegenständen
Swift Judgement|Schnelles Richturteil|1|15|Richturteil-Effekt nutzen, ohne das Siegel zu verbrauchen
Improved Righteous Fury|Verbesserter Zorn der Gerechtigkeit|3|15|Mit Zorn der Gerechtigkeit 4 % bis 12 % weniger Schaden
Anticipation|Vorahnung|5|15|+4 Verteidigung pro Rang
Stoicism|Stoizismus|2|20|Betäubungen und Bezauberungen wirken kürzer
Holy Shield|Heiliger Schild|1|20|+30 % Blockchance, Blocks verursachen Heiligschaden
Reckoning|Abrechnung|5|20|Nach Blocks/Crits gegen dich Extra-Angriffe speichern
Iron Creed|Eiserner Glaube|3|25|Holy Strike erzeugt mehr Bedrohung, weniger erlittener Schaden
Shieldsworn|Schildgeschworen|1|30|Holy Strike öfter; löst Heiliger Schild aus und lässt dich Zauber blocken
""")
tree("paladin","Vergeltung","""
Deflection|Abwehr|5|0|+1 % Parierchance pro Rang
Benediction|Segnung|5|0|Sofortzauber kosten 2 % bis 10 % weniger Mana
Improved Judgement|Verbessertes Richturteil|2|5|Richturteil 1/2 Sek. kürzere Abklingzeit
Conviction|Überzeugung|3|5|+2 % bis +6 % kritische Trefferchance
Sanctified Judgement|Gesegnetes Richturteil|3|5|Richturteil gibt einen Teil der Siegel-Manakosten zurück
Vindication|Rechtschaffene Schwächung|3|10|Treffer senken Stärke und Beweglichkeit des Ziels
Unyielding Faith|Unumstößlicher Glaube|2|10|Furcht und Desorientierung wirken kürzer
Seal of Command|Siegel des Befehls|1|10|Neues Siegel mit Heiligschaden, stark gegen betäubte Ziele
Pursuit of Justice|Streben nach Gerechtigkeit|2|10|+8 %/+15 % Laufgeschwindigkeit
Eye for an Eye|Auge um Auge|2|15|Crits gegen dich werfen 5–10 % Schaden zurück
Sacred Arbiter|Heiliger Richter|1|15|Holy Strike +20 % Schaden und frischt Richturteile auf
Two-Handed Weapon Specialization|Zweihandwaffen-Spezialisierung|3|15|+2 % bis +6 % Schaden mit Zweihandwaffen
Turn Evil|Böses vertreiben|2|20|Untote vertreiben schneller, wirkt auch auf Dämonen
Repentance|Buße|1|20|Setzt einen Humanoiden bis zu 6 Sek. außer Gefecht
Vengeance|Rache|3|20|Nach Crits bis zu 5× +1–3 % Schaden
Champion of the Light|Champion des Lichts|5|25|Zauberschaden steigt mit deiner Intelligenz
Unsealed Wrath|Entfesselter Zorn|1|30|Angriffe speichern dein Siegel; ein anderes Siegel entlädt die Ladungen
""")

tree("hunter","Tierherrschaft","""
Deadly Aspects|Tödliche Aspekte|5|0|Chance auf Angriffstempo-Schub bei automatischen Schüssen und Angriffen
Endurance Training|Belastbarkeit-Ausbildung|5|0|Tier +3 % bis +15 % Leben und Rüstung
Focused Fire|Konzentriertes Feuer|2|5|Du und dein Tier +1 %/+2 % Schaden
Improved Aspect of the Monkey|Verbesserter Aspekt des Affen|3|5|Aspekt des Affen mehr Ausweichen
Improved Revive Pet|Verbessertes Tier wiederbeleben|2|5|Tier schneller und günstiger wiederbeleben
Pathfinding|Orientierung|2|10|Aspekte des Geparden/Rudels schneller
Bestial Swiftness|Erhöhte Tiergeschwindigkeit|1|10|Tier läuft 30 % schneller
Unleashed Fury|Entfesselter Zorn|5|10|Tier und Falke +3 % bis +15 % Schaden
Improved Mend Pet|Verbessertes Tier heilen|2|15|Tier heilen kann Effekte entfernen, günstiger
Ferocity|Wildheit|5|15|Tier und Falke +2 % bis +10 % kritische Trefferchance
Summon Hawk|Falke beschwören|1|15|Ein Falke stößt auf Gegner herab (bis zu 2 Falken)
Spirit Bond|Geistbande|2|20|Du und dein Tier regeneriert ständig Leben
Intimidation|Einschüchterung|1|20|Das Tier betäubt das Ziel 3 Sek.
Bestial Discipline|Wildtierdisziplin|2|20|Tier mehr Fokus, du Mana-Regeneration beim Zaubern
Frenzy|Raserei|5|25|Crits des Tiers geben ihm +30 % Angriffstempo
Bestial Wrath|Zorn des Wildtiers|1|30|Tier verursacht 18 Sek. lang 50 % mehr Schaden
""")
tree("hunter","Treffsicherheit","""
Hawk Eye|Falkenauge|3|0|Fernkampfreichweite +2 bis +6 m
Improved Concussive Shot|Verbesserter erschütternder Schuss|5|0|Erschütternder Schuss kann betäuben
Lethal Attacks|Tödliche Angriffe|5|0|+1 % bis +5 % kritische Trefferchance
Improved Stings|Verbesserte Stiche und Bisse|3|5|Schlangenbiss stärker, andere Stiche besser
Efficiency|Effizienz|5|5|Schüsse und Stiche kosten 3 % bis 15 % weniger Mana
Careful Aim|Sorgfältiges Zielen|5|5|Angriffskraft +20 % bis +100 % deiner Intelligenz
Rapid Killing|Schneller Tod|2|10|Schnellfeuer öfter, nächster Schuss stärker
Improved Arcane Shot|Verbesserter arkaner Schuss|5|10|Arkaner Schuss bis 1,5 Sek. kürzere Abklingzeit
Lone Wolf|Einsamer Wolf|1|10|+15 % Schaden, solange kein Tier aktiv ist
Trueshot Aura|Aura des Volltreffers|1|15|Gruppe +15 Fernkampf-Angriffskraft
Mortal Shots|Todbringende Schüsse|5|15|Fernkampf-Crits +6 % bis +30 % Schaden
Rapid Recuperation|Rasche Erholung|2|20|Nach Schlangenbiss Mana-Regeneration beim Zaubern
Barrage|Sperrfeuer|3|20|Mehrfachschuss, Gezielter Schuss, Salve +5 % bis +15 %
Scatter Shot|Streuschuss|1|20|Desorientiert ein Ziel 4 Sek.
Ranged Weapon Specialization|Distanzwaffen-Spezialisierung|5|25|+1 % bis +5 % Fernkampfschaden
Sniper Shot|Heckenschützenschuss|1|30|Starker Schuss; die nächsten 3 Schüsse +10 m Reichweite
""")
tree("hunter","Überleben","""
Improved Tracking|Verbessertes Fährtenlesen|5|0|+1 % bis +5 % Schaden gegen die verfolgte Kreaturenart
Deflection|Abwehr|5|0|+1 % Parierchance pro Rang
Entrapment|Einfangen|5|5|Fallen halten Gegner 1–5 Sek. fest
Savage Strikes|Wilde Schläge|2|5|Nahkampf-Fähigkeiten +2 %/+4 % Crit
Survivalist|Überlebenskünstler|5|5|+2 % bis +10 % Leben
Improved Wing Clip|Verbessertes Zurechtstutzen|3|5|Zurechtstutzen kann festhalten
Clever Traps|Falleneffizienz|2|10|Fallen halten länger bzw. machen mehr Schaden
Surefooted|Sicherer Stand|3|10|+1 % bis +3 % Trefferchance, Verlangsamungen kürzer
Deterrence|Abschreckung|1|10|10 Sek. lang +25 % Ausweichen und Parieren
Survival Tactics|Überlebenstaktik|2|15|Fallen und Totstellen werden seltener widerstanden
Predator's Edge|Vorteil des Raubtiers|5|15|Nahkampf-Crits +6 % bis +30 %, Nebenhand +10 % bis +50 %
Counterattack|Gegenangriff|1|15|Konter mit Waffenschaden, hält das Ziel 5 Sek. fest
Resourcefulness|Einfallsreichtum|2|20|Fallen und Nahkampf günstiger, Mana bei Crits
Expose Prey|Beute aufspüren|2|20|Chance auf Mungobiss gegen markierte Ziele
Survivalist's Discipline|Disziplin des Überlebenskünstlers|2|20|Fallen und Abschreckung öfter
Strider Kick|Streichertritt|1|20|Tritt mit 100 % Waffenschaden, kurz +30 % Tempo
Lightning Reflexes|Blitzartige Reflexe|5|25|+3 % bis +15 % Beweglichkeit
Lacerating Strikes|Aufschlitzende Schläge|1|30|Mungobiss lässt zusätzlich bluten
""")

tree("rogue","Meucheln","""
Improved Gouge|Verbesserter Solarplexus|3|0|Solarplexus wirkt länger
Remorseless Attacks|Gnadenlose Angriffe|2|0|Nach einem Kill +20 %/+40 % Crit auf den nächsten Angriff
Malice|Tücke|5|0|+1 % bis +5 % kritische Trefferchance (auch Gifte)
Ruthlessness|Skrupellosigkeit|3|5|Finisher geben mit Chance einen Combo-Punkt zurück
Improved Expose Armor|Verbessertes Rüstung schwächen|2|5|Rüstung schwächen günstiger
Improved Slice and Dice|Verbessertes Zerhäckseln|3|5|Zerhäckseln hält 15–45 % länger
Vigor|Lebenskraft|2|10|+5/+10 maximale Energie
Blood Splatter|Blutspritzer|1|10|Blutung und Erdrosseln halten länger
Lethality|Tödlichkeit|2|10|Crits bestimmter Angriffe +10 %/+20 % Schaden
Vile Poisons|Üble Gifte|5|15|Giftschaden +4 % bis +20 %
Cold Blood|Kaltblütigkeit|1|15|Nächster Angriff ist garantiert kritisch
Improved Poisons|Verbesserte Gifte|5|15|Gifte wirken öfter und verbrauchen seltener Ladungen
Relentless Strikes|Unerbittliche Stöße|5|20|Finisher geben pro Combo-Punkt Chance auf 25 Energie
Venom|Toxin|1|20|Shank verstärkt deine Gifte für 6 Sek.
Improved Kidney Shot|Verbesserter Nierenhieb|2|20|Betäubte Gegner nehmen mehr Schaden von dir
Seal Fate|Schicksal besiegeln|3|25|Crits von Combo-Angriffen geben einen Extra-Combo-Punkt
Mutilate|Verstümmeln|1|30|Angriff mit beiden Waffen, 2 Combo-Punkte, +50 % gegen vergiftete Ziele
""")
tree("rogue","Kampf","""
Coup de Grace|Gnadenstoß|3|0|Ausweiden +7 % bis +20 % Schaden
Efficient Strikes|Effiziente Schläge|2|0|Finsterer Stoß und Blutsturz kosten weniger Energie
Lightning Reflexes|Blitzartige Reflexe|5|0|+1 % bis +5 % Ausweichen
Puncturing Wounds|Durchbohrende Wunden|3|5|Meucheln/Verstümmeln mehr Crit
Deflection|Abwehr|3|5|+2 % bis +6 % Parieren
Precision|Präzision|3|5|+1 % bis +3 % Trefferchance
Improved Sprint|Verbessertes Sprinten|2|5|Sprinten entfernt Verlangsamungen
Endurance|Durchhaltevermögen|2|10|Sprinten und Entrinnen öfter
Riposte|Riposte|1|10|Nach einer Parade: starker Schlag, entwaffnet
Composure|Gelassenheit|2|10|Poised senkt Energiekosten stärker
Improved Kick|Verbesserter Tritt|2|15|Tritt kann 2 Sek. schweigen
Flawless Execution|Perfekte Ausführung|1|15|Ausweiden kostet 15 Energie weniger
Weapon Expertise|Waffenexperte|2|15|Angriffe werden seltener pariert oder ausgewichen
Aggression|Aggression|3|15|Finsterer Stoß und Ausweiden +10 % bis +30 %
Dual Wield Specialization|Beidhändigkeitsspezialisierung|2|20|Nebenhand-Schaden +50 %/+100 %
Blade Flurry|Klingenwirbel|1|20|15 Sek. lang +20 % Tempo und ein zweites Ziel
Hack and Slash|Niedermetzeln|5|20|Je nach Waffe Extra-Angriffe, Crit oder Rüstungsdurchdringung
Flash of Steel|Blitzender Stahl|5|25|Shank gibt mehr Energie und ist öfter verfügbar
Adrenaline Rush|Adrenalinrausch|1|30|15 Sek. doppelte Energieregeneration
""")
tree("rogue","Täuschung","""
Setup|Reinlegen|3|0|Chance auf Combo-Punkt nach Ausweichen
Master of Deception|Meister der Täuschung|3|0|Schwerer im Schleichen zu entdecken
Opportunity|Günstige Gelegenheit|5|0|Meucheln, Erdrosseln, Hinterhalt, Verstümmeln +4 % bis +20 %
Dirty Deeds|Gemeinheiten|2|5|Fieser Trick und Erdrosseln günstiger, Erdrosseln von vorn
Camouflage|Tarnung|3|5|Schneller im Schleichen, Verstohlenheit öfter
Improved Ambush|Verbesserter Hinterhalt|3|5|Hinterhalt +15 % bis +45 % Crit
Dirty Tricks|Faule Tricks|2|5|Kopfnuss und Blenden kosten weniger Energie
Initiative|Initiative|3|10|Opener geben einen Extra-Combo-Punkt
Premeditation|Konzentration|1|10|2 Combo-Punkte auf ein Ziel aus der Ferne
Serrated Blades|Gezahnte Klingen|3|10|Ignoriert Rüstung, Blutung +10 % bis +30 %
Elusiveness|Flüchtigkeit|2|15|Verschwinden und Blenden öfter
Ghostly Strike|Geisterhafter Stoß|1|15|Schlag +15 % Ausweichen, nächster Hinterhalt ohne Verstohlenheit
Quick Getaway|Rasante Flucht|2|15|Kopfnuss trifft ein zweites Ziel, danach schneller
Heightened Senses|Geschärfte Sinne|2|20|Erkennt Schleicher besser
Preparation|Vorbereitung|1|20|Setzt deine anderen Abklingzeiten zurück
Hemorrhage|Blutsturz|1|20|Starker Schlag, verstärkt deine Blutungen
Boot Knife|Stiefelmesser|5|25|Shank gibt 2 Combo-Punkte (bis 100 %), Finisher günstiger
Death Mark|Todesmal|1|30|Finisher sammelt deinen Schaden und entlädt ihn nach 6 Sek.
""")

tree("priest","Disziplin","""
Power in Light|Macht im Licht|5|0|Göttliche Pein/Sühne +2 % bis +10 % gegen deine DoT-Ziele
Wand Specialization|Zauberstab-Spezialisierung|2|0|Zauberstab +13 %/+25 % Schaden
Twin Disciplines|Zwillingsdisziplinen|5|0|Sofortzauber +1 % bis +5 % Schaden und Heilung
Silent Resolve|Schweigsame Entschlossenheit|3|5|Weniger Bedrohung, Kontrolle kürzer
Holy Precision|Heilige Präzision|3|5|Heilig-Trefferchance +6 % bis +18 %
Mental Strength|Mentale Stärke|5|5|+2 % bis +10 % Intelligenz
Martyrdom|Märtyrertum|2|5|Nach einem Crit gegen dich kaum Unterbrechung
Mental Agility|Mentale Beweglichkeit|3|10|Sofortzauber und Göttliche Pein günstiger
Inner Focus|Innerer Fokus|1|10|Nächster Zauber kostet nichts, +25 % Crit
Improved Power Word: Shield|Verbesserter Machtwort: Schild|3|10|Schild absorbiert 7 % bis 20 % mehr
Meditation|Meditation|3|10|17 % bis 50 % Manaregeneration beim Zaubern
Improved Inner Fire|Verbessertes inneres Feuer|3|15|Inneres Feuer mehr Rüstung und Ladungen
Improved Mana Burn|Verbesserter Manabrand|2|15|Manabrand schneller
Soul Warding|Seelenwehr|1|15|Machtwort: Schild 4 Sek. kürzere Abklingzeit und 60 % günstiger
Penance|Sühne|1|20|Kanalisierter Zauber: heilt oder schadet
Renewed Hope|Erneuerte Hoffnung|5|20|Mehr Heil-Crit auf geschützte Ziele, Geschwächte Seele kürzer
Divine Aegis|Göttliche Aegis|3|25|Kritische Heilungen legen einen Schild
Power Infusion|Seele der Macht|1|30|Ziel und du selbst 15 Sek. +20 % Schaden und Heilung; wirkt auch auf Machtwort: Schild
""")
tree("priest","Heilig","""
Twilight Focus|Zwielichtfokus|3|0|Zauber werden bei Treffern seltener verzögert
Improved Renew|Verbesserte Erneuerung|3|0|Erneuerung +5 % bis +15 %
Holy Specialization|Heiligspezialisierung|5|0|Heilig-Crit +1 % bis +5 %
Spell Warding|Zauberschutz|5|5|2 % bis 10 % weniger Zauberschaden
Divine Fury|Göttlicher Furor|5|5|Göttliche Pein, Heiliges Feuer, Heilen, Große Heilung 0,5 Sek. schneller
Holy Nova|Heilige Nova|1|10|Schadet und heilt im Umkreis
Blessed Recovery|Gesegnete Erholung|3|10|Nach großen Treffern heilst du einen Teil zurück
Inspiration|Inspiration|3|10|Kritische Heilung gibt dem Ziel +25 % Rüstung
Holy Reach|Heilige Reichweite|2|15|Mehr Reichweite für Heilig-Zauber
Improved Healing|Verbesserte Heilung|3|15|Heilzauber kosten 5 % bis 15 % weniger
Searing Light|Sengendes Licht|2|15|Heiligschaden +2 %/+5 %
Holy Binding|Heilige Bindung|1|15|Blitzheilung auf andere heilt auch dich zur Hälfte
Litany of Light|Litanei des Lichts|2|20|Mana zurück, wenn du zwischen Heilzaubern wechselst
Spirit of Redemption|Geist der Erlösung|1|20|Nach dem Tod 15 Sek. weiterheilen
Spiritual Guidance|Geistige Führung|5|20|Heilung steigt mit deiner Willenskraft
Spiritual Healing|Spirituelle Heilung|3|25|+3 % bis +10 % Heilung
Prayer of Mending|Gebet der Besserung|1|30|Heilt bei Schaden und springt bis zu 5× weiter
""")
tree("priest","Schatten","""
Shadow Focus|Schattenfokus|5|0|Schatten-Trefferchance +1 % bis +5 %
Blackout|Blackout|5|0|Schattenzauber können betäuben
Spirit Tap|Willensentzug|5|0|Nach Kills doppelte Willenskraft (Mana-Regeneration)
Improved Mind Blast|Verbesserter Gedankenschlag|5|5|Gedankenschlag bis 2,5 Sek. kürzere Abklingzeit
Improved Shadow Word: Pain|Verbessertes Schattenwort: Schmerz|2|5|Schattenwort: Schmerz hält 3/6 Sek. länger
Shadow Reach|Schattenreichweite|2|5|Schattenzauber mehr Reichweite
Improved Psychic Scream|Verbesserter psychischer Schrei|2|10|Psychischer Schrei öfter
Mind Flay|Gedankenschinden|1|10|Kanalisierter Schattenschaden, verlangsamt um 50 %
Improved Mind Flay|Verbessertes Gedankenschinden|2|10|Jeder Tick von Gedankenschinden stärker als der vorige
Dark Inspiration|Dunkle Inspiration|5|15|Gedankenschlag/-schinden geben Willenskraft
Vampiric Embrace|Vampirumarmung|1|15|Deine Gruppe heilt sich an deinem Schattenschaden
Shadow Weaving|Schattenwirken|3|15|Ziel nimmt mehr Schattenschaden (bis 5 Stapel)
Silence|Stille|1|20|Bringt das Ziel 5 Sek. zum Schweigen
Devouring Contagion|Verschlingende Ansteckung|2|20|Verschlingende Seuche günstiger und springt bei Tod über
Early Demise|Vorzeitiges Ableben|2|25|Schattenwort: Tod mehr Crit gegen schwache Ziele
Darkness|Dunkelheit|5|25|+2 % bis +10 % Schattenschaden
Shadowform|Schattengestalt|1|30|+10 % Schattenschaden, halbe Kosten, 15 % weniger körperlicher Schaden
""")

tree("shaman","Elementar","""
Convection|Konvektion|5|0|Schocks und Blitze kosten 2 % bis 10 % weniger Mana
Concussion|Erschütterung|5|0|Blitzschlag, Kettenblitz, Erdschock +1 % bis +5 %
Elemental Devastation|Elementarverwüstung|3|5|Zauber-Crits geben Nahkampf-Crit
Reverberation|Nachklingen|5|5|Schocks bis 1 Sek. kürzere Abklingzeit
Elemental Alacrity|Elementare Geschwindigkeit|3|5|Blitzschlag und Kettenblitz bis 0,5 Sek. schneller
Call of Flame|Ruf der Flamme|3|5|Feuertotems und Flammenschock stärker
Elemental Focus|Elementarfokus|1|10|Chance, dass der nächste Zauber nichts kostet
Elemental Warding|Schutz der Elemente|3|10|Weniger Feuer-, Frost- und Naturschaden
Trial by Fire|Feuerprobe|2|15|Feuernova stärker und öfter
Eye of the Storm|Auge des Sturms|3|15|Blitze werden bei Treffern seltener verzögert
Earthbound|Erdgebunden|1|15|Totem der Erdbindung hält Gegner 5 Sek. fest
Elemental Reach|Elementare Reichweite|2|20|Blitze und Feuernova mehr Reichweite
Call of Thunder|Ruf des Donners|1|20|Blitzschlag und Kettenblitz +5 % Crit, 50 % weniger Manakosten
Lightning Overload|Blitzschlag-Überladung|3|20|Chance auf eine kostenlose zweite Blitz-Kopie
Elemental Fury|Elementarfuror|5|25|Kritischer Zauberschaden +20 % bis +100 %
Lightning Mastery|Blitzbeherrschung|1|30|15 Sek. schnellere Blitzschläge, Kettenblitz ohne Abklingzeit
""")
tree("shaman","Verstärkung","""
Earth's Grasp|Griff der Erde|2|0|Steinklauen- und Erdbindungstotem stärker
Thundering Strikes|Donnernde Stöße|5|0|+1 % bis +5 % kritische Trefferchance
Ancestral Knowledge|Wissen der Ahnen|5|0|+2 % bis +10 % Intelligenz
Guardian Totems|Wächtertotems|2|5|Schutztotems wirken stärker
Mental Dexterity|Geistige Gewandtheit|3|5|Angriffskraft bis 100 % deiner Intelligenz
Improved Lightning Shield|Verbesserter Blitzschlagschild|3|5|Blitzschlagschild +5 % bis +15 %
Elemental Weapons|Elementarwaffen|3|10|Waffenverzauberungen stärker
Shamanistic Focus|Schamanistischer Fokus|1|10|Schocks und Blitzschlagschild 45 % günstiger
Anticipation|Vorahnung|3|10|+2 % bis +6 % Ausweichen
Toughness|Zähigkeit|5|15|+2 % bis +10 % Ausdauer
Flurry|Schlaghagel|5|15|Nach einem Crit 3 Schläge lang bis +30 % Tempo
Stormstrike|Sturmschlag|1|15|Schlag mit 100 % Waffenschaden, nächster Blitz/Erdschock +20 %
Improved Ghost Wolf|Verbesserter Geisterwolf|2|15|Geisterwolf schneller, auch drinnen
Spirit Weapons|Waffen der Geister|1|20|Parieren, Bedrohung je nach Waffenverzauberung
Mental Quickness|Geistige Schnelligkeit|2|20|Zauberschaden und Heilung aus deiner Intelligenz
Improved Stormstrike|Verbesserter Sturmschlag|2|20|Sturmschlag gibt Mana-Regeneration und kann zurückgesetzt werden
Maelstrom Weapon|Waffe des Mahlstroms|5|25|Stapel machen Blitzschlag stärker, mehr Zauber-Treffer
Rage of the Farseer|Zorn des Scharfsehers|1|30|25 Sek. lang +30 % Angriffstempo
""")
tree("shaman","Wiederherstellung","""
Improved Healing Wave|Verbesserte Welle der Heilung|5|0|Welle der Heilung bis 0,5 Sek. schneller
Tidal Focus|Gezeitenfokus|5|0|Heilzauber 2 % bis 10 % günstiger, mehr Zauber-Treffer
Mindfulness|Achtsamkeit|3|5|17 % bis 50 % Manaregeneration beim Zaubern
Natural Grace|Natürliche Anmut|3|5|Weniger Bedrohung durch Zauber
Totemic Focus|Totemfokus|5|5|Totems 5 % bis 25 % günstiger
Improved Reincarnation|Verbesserte Reinkarnation|2|5|Reinkarnation öfter, mehr Leben
Ancestral Healing|Heilung der Ahnen|3|10|Kritische Heilung gibt dem Ziel mehr Rüstung
Healing Focus|Heilfokus|3|10|Heilzauber werden bei Treffern seltener verzögert
Water Shield|Wasserschild|1|10|Wasserkugeln geben bei Treffern Mana zurück
Tidal Mastery|Gezeitenbeherrschung|5|15|Heil-Crit +1 % bis +5 %
Restorative Totems|Regenerationstotems|5|15|Manaquelle- und Heilungsflut-Totem stärker
Mana Tide Totem|Totem der Manaflut|1|15|Gibt der Gruppe 12 Sek. lang Mana zurück (seit 15.12.2026 25 % mehr)
Healing Way|Pfad der Heilung|3|20|Welle der Heilung +8 % bis +25 %
Nature's Swiftness|Schnelligkeit der Natur|1|20|Nächster Naturzauber ist sofort
Purification|Läuterung|5|25|Heilzauber +2 % bis +10 %, Welle der Heilung und Kettenheilung 0,1 bis 0,5 Sek. schneller
Riptide|Springflut|1|30|Heilt sofort und über Zeit (8 Sek. Abklingzeit), Kettenheilung auf dem Ziel +50 %
""")

tree("mage","Arkan","""
Wand Specialization|Zauberstab-Spezialisierung|2|0|Zauberstab +13 %/+25 %
Improved Channeling|Verbesserte Kanalisierung|5|0|Arkane Geschosse/Arkanschlag werden seltener verzögert
Arcane Resilience|Arkane Widerstandsfähigkeit|3|0|Rüstung aus deiner Intelligenz
Arcane Subtlety|Arkanes Feingefühl|2|5|Ziel-Widerstände gesenkt, weniger Bedrohung
Magic Absorption|Magische Vereinnahmung|2|5|Mehr Widerstände, Mana bei widerstandenen Zaubern
Arcane Concentration|Arkane Konzentration|5|5|Chance, dass der nächste Zauber nichts kostet
Missile Barrage|Geschosssalve|2|5|Procs machen Arkane Geschosse schnell und kostenlos
Arcane Geometry|Arkane Geometrie|2|10|Arkanzauber mehr Reichweite
Arcane Impact|Arkaner Einschlag|3|10|Arkan-Crit +2 % bis +6 %
Arcane Blast|Arkanschlag|1|10|Stapelt Schaden, aber auch die Manakosten
Arcane Shielding|Arkane Schilde|2|15|Manaschild effizienter, Magierrüstung stärker
Improved Counterspell|Verbesserter Gegenzauber|2|15|Gegenzauber schweigt zusätzlich
Arcane Meditation|Arkane Meditation|3|15|Bis 50 % Manaregeneration beim Zaubern
Arcane Wrath|Arkaner Zorn|1|15|Arkanzauber, der mit deinem maximalen Mana skaliert
Presence of Mind|Geistesgegenwart|1|20|Nächster Zauber ist sofort
Arcane Mind|Arkaner Geist|5|20|+2 % bis +10 % Intelligenz, Arkan-Crits stärker
Arcane Instability|Arkane Instabilität|3|25|+1 % bis +3 % Zauberschaden und Crit
Arcane Power|Arkane Macht|1|30|15 Sek. +30 % Schaden (und +30 % Kosten)
""")
tree("mage","Feuer","""
Incineration|Verbrennung|5|0|Feuerschlag, Eislanze, Arkanschlag, Versengen +2 % bis +10 % Crit
Accelerant|Beschleuniger|5|0|Feuerball, Frostfeuerblitz, Arkaner Zorn bis 0,5 Sek. schneller
Ignite|Entzünden|5|5|Feuer-Crits lassen zusätzlich brennen (bis 40 %)
Flame Throwing|Flammenwerfen|2|5|Feuerzauber mehr Reichweite
Impact|Einschlag|3|5|Feuerzauber können betäuben
Burning Soul|Brennende Seele|3|10|Seltener verzögert, weniger Bedrohung
Improved Flamestrike|Verbesserter Flammenstoß|3|10|Flammenstoß mehr Crit
Pyroblast|Pyroschlag|1|10|Großer Feuerzauber mit Nachbrennen
Improved Fire Blast|Verbesserter Feuerschlag|2|10|Feuerschlag öfter und mit mehr Reichweite
Improved Scorch|Verbessertes Versengen|3|15|Versengen macht das Ziel anfälliger für Feuer
Improved Fire Ward|Verbesserter Feuerzauberschutz|2|15|Feuerzauberschutz reflektiert Zauber
Heating Up|Aufwärmen|1|15|Feuer-Crits verkürzen den nächsten Pyroschlag (bis 3 Stapel)
Master of Elements|Meister der Elemente|3|15|Feuer-/Frost-Crits geben bis 30 % Mana zurück
Critical Mass|Kritische Masse|3|20|Feuer-Crit +2 % bis +6 %
Blast Wave|Druckwelle|1|20|Feuerschaden um dich, verlangsamt
Fire Power|Feuermacht|3|25|Mehr Feuerschaden pro Feuereffekt auf dem Ziel
Combustion|Verbrennung|1|30|Steigert Feuer-Crit, bis 3 Crits gelandet sind
""")
tree("mage","Frost","""
Frost Warding|Schutz des Frostes|2|0|Frost-/Eisrüstung und Frostzauberschutz stärker
Improved Frostbolt|Verbesserter Frostblitz|5|0|Frostblitz bis 0,5 Sek. schneller
Precision|Präzision|3|0|+2 % bis +6 % Zauber-Trefferchance
Ice Shards|Eissplitter|5|5|Frost-Crits +20 % bis +100 % Schaden
Frostbite|Erfrierung|3|5|Kälteeffekte können einfrieren
Improved Frost Nova|Verbesserte Frostnova|2|5|Frostnova 2/4 Sek. kürzere Abklingzeit
Permafrost|Dauerfrost|3|5|Kälteeffekte länger und stärker
Frost Channeling|Frost-Kanalisierung|3|10|Frostzauber bis 15 % günstiger
Improved Blizzard|Verbesserter Blizzard|3|10|Blizzard verlangsamt
Ice Lance|Eislanze|1|10|Schneller Zauber, dreifacher Schaden gegen eingefrorene Ziele
Arctic Reach|Arktische Reichweite|2|15|Frostzauber mehr Reichweite
Ice Block|Eisblock|1|15|10 Sek. immun gegen alles
Shatter|Zertrümmern|3|15|Bis +50 % Crit gegen eingefrorene Ziele
Improved Cone of Cold|Verbesserter Kältekegel|3|20|Kältekegel mehr Schaden
Cold Snap|Kälteeinbruch|1|20|Setzt deine Frost-Abklingzeiten zurück
Fingers of Frost|Eisige Finger|2|20|Chance, dass Ziele als eingefroren gelten
Winter's Chill|Winterkälte|5|25|Frostblitz (und Eislanze mit Eisige Finger) stapelt bis 5×: nächster Kältekegel +20 % Schaden je Stapel; kurze Frostblitz-Zauberzeit senkt die Chance
Ice Barrier|Eisbarriere|1|30|Schild absorbiert Schaden, +15 % Frostschaden
""")

tree("warlock","Gebrechen","""
Improved Life Tap|Verbesserter Aderlass|2|0|Aderlass gibt 10 %/20 % mehr Mana
Suppression|Unterdrückung|5|0|+1 % bis +5 % Trefferchance
Improved Corruption|Verbesserte Verderbnis|5|0|Verderbnis wird sofort und 10 % stärker
Grim Reach|Grimmige Reichweite|2|5|Gebrechenszauber mehr Reichweite
Soul Harvest|Seelenernte|2|5|Nach Kills mit Seelendieb mehr Manaregeneration
Improved Drains|Verbessertes Entziehen|3|5|Entzugszauber +7 % bis +20 %
Improved Bane of Agony|Verbessertes Omen der Pein|2|10|Omen der Pein +5 %/+10 %
Fel Concentration|Teufelskonzentration|3|10|Entzugszauber werden seltener verzögert
Amplify Curse|Fluch verstärken|1|10|Nächster Fluch oder Omen deutlich stärker
Pandemic|Pandemie|3|10|DoTs und Entzug können kritisch stärker treffen
Malevolence|Böswilligkeit|5|15|Schatten-Crit +1 % bis +5 %
Nightfall|Einbruch der Nacht|2|15|Chance auf einen sofortigen Schattenblitz
Curse of Exhaustion|Fluch der Erschöpfung|1|15|Ziel 30 % langsamer
Siphon Life|Lebensentzug|1|20|Entzieht dem Ziel 30 Sek. lang Leben
Soul Siphon|Seelenentzug|3|20|Entzug stärker pro DoT auf dem Ziel
Shadow Mastery|Schattenbeherrschung|5|25|+2 % bis +10 % Schattenschaden
Wrack|Zermürben|1|30|Kanalisierter Zauber; deine DoTs ticken währenddessen doppelt so schnell
""")
tree("warlock","Dämonologie","""
Improved Health Funnel|Verbesserte Lebenslinie|2|0|Lebenslinie stärker und günstiger
Improved Imp|Verbesserter Wichtel|3|0|Wichtel stärker
Demonic Embrace|Dämonische Umarmung|5|0|+3 % bis +15 % Ausdauer
Unholy Power|Unheilige Macht|5|0|Dämonen +2 % bis +10 % Schaden
Demonic Aegis|Dämonische Ägide|2|5|Dämonenhaut/-rüstung stärker
Improved Voidwalker|Verbesserter Leerwandler|3|5|Leerwandler-Fähigkeiten stärker
Fel Vitality|Teuflische Vitalität|3|5|Dämon und du mehr Leben/Mana
Demonic Energies|Dämonische Energien|2|5|Dämon heilt sich an deinem Schaden, teilt Aderlass-Mana
Improved Sayaad|Verbesserte Sayaad|3|10|Sukkubus/Inkubus stärker
Demonic Sacrifice|Dämonische Opferung|1|10|Opfert den Dämon für einen 2-Stunden-Buff
Master Summoner|Meister der Beschwörung|2|10|Dämonen schneller und günstiger beschwören
Decimation|Dezimierung|2|15|Gegner unter 35 % nehmen mehr Schaden
Fel Domination|Teufelsbeherrschung|1|15|Nächste Beschwörung fast sofort
Demonic Brand|Dämonisches Brandmal|3|15|Dein Dämon brandmarkt und trifft dein Ziel
Improved Felhunter|Verbesserter Teufelsjäger|3|20|Teufelsjäger stärker
Soul Link|Seelenverbindung|1|20|30 % deines Schadens trägt der Dämon, beide +3 % Schaden
Demonic Knowledge|Dämonisches Wissen|3|20|Zauberschaden steigt, solange ein Dämon aktiv ist
Master Demonologist|Meister der Dämonologie|5|25|Bonus je nach Dämon
Demonic Pact|Dämonischer Pakt|1|30|Dämonische Opferung bleibt auch beim nächsten Dämon bestehen
""")
tree("warlock","Zerstörung","""
Destructive Reach|Zerstörerische Reichweite|2|0|Zerstörungszauber mehr Reichweite
Improved Shadow Bolt|Verbesserter Schattenblitz|5|0|Schattenblitz-Crits: Ziel nimmt mehr Schattenschaden
Bane|Dunkle Macht|5|0|Schattenblitz, Feuerbrand, Verbrennen bis 0,5 Sek. schneller
Molten Skin|Geschmolzene Haut|5|5|2 % bis 10 % weniger erlittener Schaden
Cataclysm|Katastrophe|3|5|Zerstörungszauber günstiger
Aftermath|Nachwirkung|5|5|Feuerbrand-Anfangsschaden +10 % bis +50 %
Ruin|Verderben|5|10|Kritischer Zerstörungsschaden +20 % bis +100 %
Shadowburn|Schattenbrand|1|10|Sofortiger Schattenschaden, Finisher
Intensity|Intensität|3|15|Zerstörungszauber seltener verzögert
Agonizing Flames|Peinigende Flammen|3|15|+3 % bis +10 % Zerstörungsschaden
Conflagrate|Feuersbrunst|1|15|Verbraucht Feuerbrand für sofortigen Feuerschaden
Pyroclasm|Feuerschwall|2|20|Feuerzauber können betäuben
Bane of Havoc|Omen der Verwüstung|1|20|15 % deines Schadens an anderen Zielen trifft auch das verfluchte Ziel
Fire and Brimstone|Feuer und Schwefel|3|20|Feuersbrunst mehr Crit
Shadow and Flame|Schatten und Flamme|5|25|Feuersbrunst/Schattenbrand geben Schadensbuffs
Incinerate|Verbrennen|1|30|Feuerzauber, +25 % gegen Ziele mit Feuerbrand
""")

tree("druid","Gleichgewicht","""
Starlight Wrath|Zorn des Sternenlichts|5|0|Zorn und Sternenfeuer schneller, Zorn günstiger
Genesis|Genesis|5|0|+2 % bis +10 % Schaden und Heilung über Zeit
Moonglow|Mondschein|3|5|Schadenszauber 8 % bis 25 % günstiger
Moon and Stars|Mond und Sterne|2|5|Mondfeuer stärker, Sternenfeuer seltener verzögert
Nature's Majesty|Erhabenheit der Natur|2|5|+2 %/+4 % Zauber- und Nahkampf-Crit
Nature's Reach|Reichweite der Natur|2|5|Mehr Reichweite und Trefferchance
Improved Entangling Roots|Verbesserte Wucherwurzeln|3|10|Wucherwurzeln stärker
Nature's Splendor|Pracht der Natur|1|10|Mondfeuer, Verjüngung, Nachwachsen, Insektenschwarm halten länger
Insect Swarm|Insektenschwarm|1|15|Naturschaden über Zeit, Ziel trifft schlechter
Vengeance|Rache|5|15|Kritischer Arkan-/Naturschaden +20 % bis +100 %
Improved Starfire|Verbessertes Sternenfeuer|2|15|Sternenfeuer kann betäuben
Overgrowth|Wildes Wachstum|2|20|Wucherwurzeln treffen mehr Ziele
Nature's Grace|Anmut der Natur|1|20|Nach Zauber-Crits schneller zaubern
Eclipse|Finsternis|3|20|Zorn-Crits beschleunigen deine nächsten Sternenfeuer
Dreamstate|Traumzustand|5|25|Anregen auf andere wirkt auch auf dich
Moonkin Form|Moonkingestalt|1|30|+10 % Arkan-/Naturschaden, viel Rüstung, Gruppe +3 % Crit
""")
tree("druid","Wilder Kampf","""
Ferocity|Wildheit|5|0|Zermalmen, Prankenhieb, Klaue usw. kosten 1–5 weniger
Furor|Ingrimm|5|0|Formwechsel gibt Wut bzw. Energie
Feral Swiftness|Schnelligkeit der Wildnis|2|5|Katzengestalt schneller, mehr Ausweichen
Feral Instinct|Instinkt der Wildnis|3|5|Prankenhieb stärker, besseres Schleichen
Brutal Impact|Brutaler Hieb|2|5|Hieb und Anspringen betäuben länger
Thick Hide|Dickes Fell|3|5|In Gestalten mehr Rüstung, auch aus Verteidigung
Shredding Attacks|Schreddernde Angriffe|3|10|Schreddern und Aufschlitzen günstiger
Savage Fury|Ungezähmte Wut|2|10|Katzen- und Bärenangriffe +5 %/+10 %
Feral Charge|Wilde Attacke|1|10|Bärenansturm: hält fest und unterbricht
Sharpened Claws|Geschärfte Klauen|2|10|+3 %/+6 % Crit in Gestalten
Predatory Strikes|Raubtierschläge|3|15|Mehr Angriffskraft in Gestalten
Lacerate|Aufschlitzen|1|15|Stapelbare Blutung für Bären
Predatory Discipline|Disziplin des Raubtiers|1|15|Wilder Biss verbraucht überschüssige Energie nicht mehr
Blood Frenzy|Blutraserei|2|15|Bär: Wut bei Crits; Katze: Extra-Combo-Punkte
Leader of the Pack|Rudelführer|1|20|Gruppe +3 % Crit
Natural Instinct|Instinkt der Natur|2|20|Nahkampf-Crits stärker, Heilung aus Intelligenz
Rend and Tear|Beißen und Reißen|5|25|+3 % bis +15 % Schaden gegen blutende Ziele
Natural Reaction|Natürliche Reaktion|5|25|Mehr Ausweichen, Wut beim Ausweichen
Primal Bite|Urtümlicher Biss|1|30|Bären-Biss mit viel Bedrohung
Shifting Power|Machtverschiebung|1|30|Katze: wandelt Mana in 40 Energie um
""")
tree("druid","Wiederherstellung","""
Nature's Focus|Naturfokus|5|0|Natur-/Arkanzauber werden seltener verzögert
Heart of the Wild|Herz der Wildnis|5|0|+2 % bis +10 % Intelligenz, Bär Ausdauer, Katze Stärke
Naturalist|Naturalist|5|5|Heilende Berührung/Wildwuchs schneller, +2 % bis +10 % Schaden
Reflection|Reflexion|3|5|Bis 50 % Manaregeneration beim Zaubern
Natural Shapeshifter|Schnellwandlung|3|5|Gestaltwandel bis 30 % günstiger
Subtlety|Feingefühl|3|10|Weniger Bedrohung durch Zauber
Gift of Nature|Geschenk der Natur|5|10|+2 % bis +10 % Heilung
Bloom|Blüte|1|10|Auslaufende Verjüngung/Nachwachsen heilt nochmal
Tranquil Spirit|Gelassener Geist|5|15|Heilende Berührung und Gelassenheit günstiger
Improved Rejuvenation|Verbesserte Verjüngung|3|15|Verjüngung +5 % bis +15 %
Swiftmend|Rasche Heilung|1|15|Sofortheilung aus deiner Verjüngung oder deinem Nachwachsen
Nature's Swiftness|Schnelligkeit der Natur|1|20|Nächster Naturzauber ist sofort
Living Spirit|Geist des Lebens|3|20|+5 % bis +15 % Willenskraft
Improved Tranquility|Verbesserte Gelassenheit|2|20|Gelassenheit öfter, weniger Bedrohung
Improved Regrowth|Verbessertes Nachwachsen|5|25|Nachwachsen bis +50 % Crit
Wild Growth|Wildwuchs|1|30|Heilt Ziel und Gruppe über Zeit
""")
