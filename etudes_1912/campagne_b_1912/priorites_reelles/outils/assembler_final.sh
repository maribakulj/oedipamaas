#!/bin/sh
# Étape finale rejouable seule : tableaux Markdown (générés depuis les TSV), RESULTATS.md (gabarit + fragments de prose rédigés par l'agent),
# contrôle que les entrées n'ont pas changé, MANIFESTE.sha256. Usage : assembler_final.sh SORTIE
set -eu
ICI="$(cd "$(dirname "$0")" && pwd)"; RACINE="$(dirname "$ICI")"; OUT="${1:?usage: assembler_final.sh SORTIE}"
export LC_ALL=C.UTF-8
sha256sum "$RACINE"/RESULTATS.gabarit.md "$RACINE"/prose/*.md > "$OUT/prose.sha256"   # la prose est un jugement de l'agent, hachée à l'assemblage
python3 -I "$ICI/generer_tableaux.py" "$OUT" > /dev/null
python3 -I "$ICI/assembler_resultats.py" "$RACINE/RESULTATS.gabarit.md" "$OUT/tableaux" "$OUT/RESULTATS.md" "$RACINE/prose"
( cd / && sha256sum -c "$OUT/entrees_avant.sha256" > "$OUT/entrees_apres_controle.txt" ) || { echo "UNE ENTRÉE A CHANGÉ" >&2; exit 4; }
( cd "$OUT" && find . -type f ! -path './MANIFESTE.sha256' ! -path './lecture/fragments/*' ! -path './hyp/brut/e*' | sort | xargs sha256sum ) > "$OUT/MANIFESTE.sha256"
echo "assemblage terminé : $OUT"
