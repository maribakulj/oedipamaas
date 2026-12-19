#!/bin/sh
# Rejoue TOUTE la mesure des priorités sur le corpus réel (campagne B, 19/12/2026). Usage : rejouer_tout.sh SORTIE [--sans-hyp]
# SORTIE reçoit lecture/, poids/, freq/, classement/, defauts/, hyp/ et MANIFESTE.sha256. Les jugements de l'agent (typologie_provisoire.tsv,
# audit_rares.tsv) et les copies du 17/12 sont lus dans entrees_jugement/ et entrees_17_12/ du dossier des outils (..), jamais écrits.
# Python en mode isolé (-I) ; aucun fichier d'entrée n'est modifié (empreintes avant/après dans MANIFESTE.sha256).
# Durée : ~25 min de lecture (4 processus UDPipe + noyau) + ~20 min de commande complète pour hyp.
set -eu
ICI="$(cd "$(dirname "$0")" && pwd)"; RACINE="$(dirname "$ICI")"; OUT="${1:?usage: rejouer_tout.sh SORTIE [--sans-hyp]}"; mkdir -p "$OUT"
HYP=oui; [ "${2:-}" = "--sans-hyp" ] && HYP=non
D=/home/user/donnees; CORPUS=$D/campagne_b_1912/corpus; BASE=$D/base_main_1912; DIAG=$D/campagne_b_1912/diagnostic_noms
export LC_ALL=C.UTF-8
# 0. empreintes des entrées (avant)
( cd / && sha256sum $CORPUS/textes_fr.jsonl $CORPUS/textes_en.jsonl $CORPUS/manifeste.json $CORPUS/intermediaires/tirage.json \
  $BASE/* $DIAG/sorties/lignes_requetes.tsv $DIAG/scripts/lire_noms.pl \
  $D/udpipe-modeles/*.udpipe $D/ressources/aic_api_20261219/artworks.jsonl $D/ressources/cleveland_oa_20261219/artworks.jsonl ) > "$OUT/entrees_avant.sha256"
sha256sum "$RACINE"/entrees_17_12/* "$RACINE"/entrees_jugement/* "$RACINE"/typologie_provisoire.tsv >> "$OUT/entrees_avant.sha256"
# empreintes du MANIFESTE du 17/12 (sources/MANIFESTE.md) : les copies lues ici doivent leur être identiques
grep -q "^b67d8a69981cfc7a1f78a4d623b8ccba2bbaf0d7596d1eb9fa0674310627bf97  .*entrees_17_12/cles_prioritaires.tsv" "$OUT/entrees_avant.sha256" || { echo "cles_prioritaires du 17/12 modifié" >&2; exit 2; }
grep -q "^88cd2d9d7e99c527f3a3553b934cd510b522a8ccaced1c08cb724a2e525fe770  .*entrees_17_12/typologie_cles.tsv" "$OUT/entrees_avant.sha256" || { echo "typologie du 17/12 modifiée" >&2; exit 2; }
# 1. lecture des noms par le moteur (4 000 textes) ; code 3 si un fragment plante ou un texte n'a pas de statut
tolere3() { "$@" && return 0; rc=$?; [ $rc -eq 3 ] || exit $rc; echo "AVERTISSEMENT : $1 $2 code 3 (textes sans statut / fragment en échec : voir les journaux)" >&2; }
tolere3 python3 -I "$ICI/lire_corpus.py" $CORPUS $BASE "$OUT/lecture"
# 2. poids de tirage (lit joconde.csv, 1,2 Go : quelques minutes)
python3 -I "$ICI/poids_tirage.py" $CORPUS $D/ressources "$OUT/poids"
# 3. atomes nom de la base main : S, N (script de la chaîne du 17/12, copié tel quel)
python3 -I "$ICI/extraire_nom_cles.py" $BASE/requetes_index.pl "$OUT/nom_cles.tsv"
# 4. fréquences réelles, agrégation
python3 -I "$ICI/freq_reel.py" $CORPUS "$OUT/lecture" "$OUT/poids" "$OUT/nom_cles.tsv" "$OUT/freq"
# 4b. échantillon d'audit : le tirage doit être celui qui a été jugé (même lecture, même tirage) ; sinon arrêt
python3 -I "$ICI/echantillon_audit.py" $CORPUS "$OUT/lecture" "$OUT/freq" "$OUT/audit_a_juger.tsv" --n 120
cmp "$OUT/audit_a_juger.tsv" "$RACINE/entrees_jugement/audit_a_juger.tsv" || { echo "L'ÉCHANTILLON D'AUDIT DIFFÈRE de celui qui a été jugé : la lecture a changé" >&2; exit 5; }
# 5. clés pour la commande complète : les 48 du 17/12 + les clés A du classement de personnes/groupes (si hyp demandé)
HYPDIR=-
if [ "$HYP" = oui ]; then
  python3 -I "$ICI/classer_cles.py" $CORPUS "$OUT/lecture" "$OUT/freq" "$RACINE/typologie_provisoire.tsv" "$RACINE/entrees_17_12" "$RACINE/entrees_jugement/audit_rares.tsv" - "$OUT/classement_sans_hyp" > /dev/null
  python3 -I "$ICI/cles_pour_hyp.py" "$OUT/classement_sans_hyp/classement_personnes_groupes.tsv" "$RACINE/entrees_17_12/cles_prioritaires.tsv" 100 "$OUT/hyp_cles.tsv"
  tolere3 python3 -I "$ICI/hyp_noyau.py" $CORPUS $BASE "$OUT/hyp_cles.tsv" "$OUT/lecture" "$OUT/hyp"
  HYPDIR="$OUT/hyp"
fi
# 6. classement, comparaison, couverture, parts
python3 -I "$ICI/classer_cles.py" $CORPUS "$OUT/lecture" "$OUT/freq" "$RACINE/typologie_provisoire.tsv" "$RACINE/entrees_17_12" "$RACINE/entrees_jugement/audit_rares.tsv" "$HYPDIR" "$OUT/classement"
# 7. défauts D1 à D4, appariements manqués, saintes 11HH
python3 -I "$ICI/defauts_d1_d4.py" $CORPUS "$OUT/lecture" "$OUT/freq" "$RACINE/typologie_provisoire.tsv" $BASE $DIAG/sorties "$OUT/defauts"
# 7b et 8. tableaux, assemblage de RESULTATS.md, contrôle des entrées, MANIFESTE (voir assembler_final.sh : rejouable seul, sans relire le corpus)
sh "$ICI/assembler_final.sh" "$OUT"
