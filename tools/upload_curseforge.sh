#!/usr/bin/env bash
# Lädt das vom Packager gebaute Zip zu CurseForge hoch.
# Eigener Upload statt dem des Packagers: Dessen Upload scheiterte bei Forever mit
# "Missing field `metadata`". Hier wird die Metadaten-JSON mit jq gebaut und vor dem
# Senden geprüft; die gefundene Spielversion wird im Log angezeigt.
# Benötigt: CF_API_KEY (GitHub-Secret), curl, jq. Aufruf aus dem Repository-Ordner.
set -euo pipefail

TOC=TalentKompass.toc
PID=$(grep -m1 '^## X-Curse-Project-ID:' "$TOC" | awk '{print $3}' | tr -d '\r')
VER=$(grep -m1 '^## Version:' "$TOC" | awk '{print $3}' | tr -d '\r')
IFACE=$(grep -m1 '^## Interface:' "$TOC" | awk '{print $3}' | tr -d '\r' | cut -d, -f1)
GV="$((IFACE / 10000)).$(((IFACE / 100) % 100)).$((IFACE % 100))"   # 16001 -> 1.60.1
ZIP=$(ls .release/*.zip | head -n1)
FOREVER_TYPE=88568   # CurseForge-Spielversionstyp für WoW Forever (wie im Packager)

[ -n "${CF_API_KEY:-}" ] || { echo "CF_API_KEY fehlt (GitHub-Secret)."; exit 1; }
# Leerzeichen und Zeilenumbrüche aus dem Schlüssel entfernen. Ein beim Einfügen mitkopierter
# Zeilenumbruch beendet sonst die HTTP-Kopfzeilen zu früh: Abfragen klappen noch, der Upload
# kommt aber ohne Formularfelder an ("Missing field metadata").
RAW_LEN=${#CF_API_KEY}
CF_API_KEY=$(printf '%s' "$CF_API_KEY" | tr -d '[:space:]')
[ "$RAW_LEN" = "${#CF_API_KEY}" ] || echo "Hinweis: Im Secret CF_API_KEY standen Leerzeichen oder Zeilenumbrüche; sie wurden entfernt."
echo "Projekt $PID, Version $VER, Spielversion $GV, Datei $ZIP"

VERSIONS=$(curl -sSf -H "x-api-token: $CF_API_KEY" https://wow.curseforge.com/api/game/wow/versions)
echo "Passende Spielversionen bei CurseForge:"
jq -c --arg v "$GV" '[.[] | select(.name == $v) | {id, name, gameVersionTypeID}]' <<< "$VERSIONS"

ID=$(jq -r --arg v "$GV" --argjson t "$FOREVER_TYPE" \
  '[.[] | select(.name == $v and .gameVersionTypeID == $t)] | max_by(.id) | .id // empty' <<< "$VERSIONS")
if [ -z "$ID" ]; then
  ID=$(jq -r --argjson t "$FOREVER_TYPE" '[.[] | select(.gameVersionTypeID == $t)] | max_by(.id) | .id // empty' <<< "$VERSIONS")
  echo "Keine genaue Übereinstimmung für $GV, nehme neueste Forever-Version (ID ${ID:-keine})."
fi
[ -n "$ID" ] || { echo "Keine Forever-Spielversion bei CurseForge gefunden."; exit 1; }

# Komplettes Änderungsprotokoll (alle Versionen, neueste zuerst), ohne die Titelzeile "# Talentkompass"
CHANGES=$(sed '1{/^# /d}' "${CHANGELOG_FILE:-CHANGELOG.md}" | sed '/./,$!d')
[ -n "$CHANGES" ] || CHANGES="Version $VER"

# -a: Umlaute und Anführungszeichen als \\uXXXX, damit die Metadaten reines ASCII sind.
# Mit UTF-8-Zeichen antwortete CurseForge mit "Missing field metadata".
META=$(jq -acn --arg name "Talentkompass $VER" --argjson id "$ID" --arg log "$CHANGES" \
  '{displayName: $name, gameVersions: [$id], releaseType: "release", changelog: $log, changelogType: "markdown"}')
echo "Metadaten: $META"

HTTP=$(curl -sS -o /tmp/cf_result.json -w '%{http_code}' \
  -H "x-api-token: $CF_API_KEY" \
  --form-string "metadata=$META" \
  -F "file=@$ZIP" \
  "https://wow.curseforge.com/api/projects/$PID/upload-file")
echo "Antwort ($HTTP): $(cat /tmp/cf_result.json)"
[ "$HTTP" = "200" ] || exit 1
echo "Hochgeladen."
