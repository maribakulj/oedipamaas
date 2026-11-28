#!/usr/bin/env bash
# Rejoue les neuf reproductions de robustesse. Lecture seule sur le pilote ; écrit seulement SORTIE_DIR (neuf) et un dossier temporaire.
#   ./rejouer_robustesse.sh SORTIE_DIR      (PILOTE=... pour viser une copie du pilote)
set -uo pipefail
ICI=$(cd "$(dirname "$0")" && pwd); OUT=$1
mkdir -p "$OUT"; [ -z "$(ls -A "$OUT")" ] || { echo "dossier non vide : $OUT" >&2; exit 2; }
for p in p1_inv7_versions p2_inv8_exhaustivite p3_empreintes p4_separateurs p5_provenance p6_arite p7_mal_formees p8_dedoublonnage p9_m01; do
  W=$(mktemp -d); WORK=$W timeout 300 bash "$ICI/$p.sh" > "$OUT/$p.txt" 2>&1 < /dev/null
  sed -i "s#$W#\$WORK#g" "$OUT/$p.txt"
  # les traces Python (lignes « ^^^^ » et « ~~~~ ») ne portent aucune information : retirées de la sortie archivée
  sed -i '/^    ! *[\^~]\+$/d' "$OUT/$p.txt"
  rm -rf "$W"; echo "$p -> $OUT/$p.txt ($(wc -l < "$OUT/$p.txt") lignes)"
done
