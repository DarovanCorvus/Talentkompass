# Pfeil-Voraussetzungen der Forever-Talentbäume: Talent -> Talent, das vorher voll ausgebaut sein muss.
# Im Spiel braucht ein Talent mit Pfeil das Talent darüber auf vollem Rang.
# Quelle: talentsforever.com/<klasse>/talents ("Requires <Talent>"), Stand 8.-10.12.2026;
# Druide Schnelligkeit der Natur zusätzlich bestätigt durch wowforever.wiki.fextralife.com
# ("Requires 5 points in Naturalist") und eine Rückmeldung aus dem Spiel.
# Nicht übernommen: Paladin Holy Shield -> "Shields" (kein Talent).
PREREQ = {
 "warrior": {"Anger Management": "Improved Tactical Mastery", "Deep Wounds": "Improved Rend",
             "Impale": "Deep Wounds", "Mortal Strike": "Sweeping Strikes", "Gore Drinker": "Blood Craze",
             "Bloodthirst": "Death Wish", "Master of Defense": "Shield Specialization",
             "Shield Slam": "Concussion Blow"},
 "paladin": {"Illumination": "Reverence", "Boundless Light": "Holy Shock", "Light's Vigil": "Holy Shock",
             "Shield Specialization": "Redoubt", "Swift Judgement": "Templar's Bulwark",
             "Shieldsworn": "Holy Shield", "Vengeance": "Seal of Command", "Unsealed Wrath": "Repentance"},
 "hunter": {"Intimidation": "Bestial Swiftness", "Frenzy": "Ferocity", "Bestial Wrath": "Intimidation",
            "Mortal Shots": "Careful Aim", "Rapid Recuperation": "Rapid Killing",
            "Sniper Shot": "Trueshot Aura", "Counterattack": "Deterrence", "Lacerating Strikes": "Expose Prey"},
 "rogue": {"Lethality": "Malice", "Mutilate": "Venom", "Riposte": "Deflection", "Weapon Expertise": "Precision",
           "Adrenaline Rush": "Blade Flurry", "Hemorrhage": "Serrated Blades", "Quick Getaway": "Dirty Tricks",
           "Death Mark": "Preparation"},
 "priest": {"Soul Warding": "Improved Power Word: Shield", "Renewed Hope": "Soul Warding",
            "Power Infusion": "Penance", "Searing Light": "Divine Fury",
            "Prayer of Mending": "Spirit of Redemption", "Improved Psychic Scream": "Blackout",
            "Improved Mind Flay": "Mind Flay", "Shadowform": "Vampiric Embrace"},
 "shaman": {"Lightning Overload": "Elemental Alacrity", "Elemental Fury": "Lightning Overload",
            "Lightning Mastery": "Call of Thunder", "Flurry": "Mental Dexterity",
            "Improved Stormstrike": "Stormstrike", "Rage of the Farseer": "Mental Quickness",
            "Riptide": "Healing Way"},
 "mage": {"Arcane Meditation": "Arcane Concentration", "Arcane Wrath": "Arcane Blast",
          "Arcane Power": "Presence of Mind", "Heating Up": "Pyroblast", "Combustion": "Critical Mass",
          "Fingers of Frost": "Ice Lance", "Ice Barrier": "Cold Snap"},
 "warlock": {"Wrack": "Siphon Life", "Curse of Exhaustion": "Amplify Curse", "Soul Link": "Demonic Sacrifice",
             "Fel Domination": "Master Summoner", "Demonic Pact": "Soul Link", "Pyroclasm": "Intensity",
             "Fire and Brimstone": "Conflagrate", "Incinerate": "Bane of Havoc"},
 "druid": {"Nature's Splendor": "Nature's Majesty", "Vengeance": "Moon and Stars", "Lacerate": "Savage Fury",
           "Blood Frenzy": "Sharpened Claws", "Primal Bite": "Leader of the Pack",
           "Shifting Power": "Predatory Discipline", "Rend and Tear": "Predatory Strikes",
           "Nature's Swiftness": "Naturalist", "Wild Growth": "Living Spirit",
           "Improved Regrowth": "Improved Rejuvenation"},
}
