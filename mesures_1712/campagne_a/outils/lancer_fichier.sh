#!/bin/bash
# Campagne A, lot A7 : toutes les mesures sur UN fichier d'instances exportées.  usage : lancer_fichier.sh NOM CHEMIN_INSTANCES
# variables : DEPOT (défaut /tmp/wt-ca), SORTIE (défaut /home/user/donnees/mesures/campagne_a_1712/brut)
set -u
export LC_ALL=C.UTF-8 LANG=C.UTF-8
NOM="$1"; IN="$2"
DEPOT="${DEPOT:-/tmp/wt-ca}"; B="${SORTIE:-/home/user/donnees/mesures/campagne_a_1712/brut}"
O=/home/user/donnees/mesures/campagne_a_1712/outils
mkdir -p "$B/obs" "$B/o1" "$B/o2" "$B/hook" "$B/f2" "$B/journaux_fichiers"
J="$B/journaux_fichiers/$NOM"
KSA_DEPOT="$DEPOT" swipl -g main -t halt "$O/obs_noyau.pl" -- "$IN" "$B/obs/$NOM.jsonl" > "$J.obs.log" 2>&1 || { echo "ECHEC obs $NOM"; exit 1; }
python3 -I "$O/mesure_o1.py" --depot "$DEPOT" --instances "$IN" --obs "$B/obs/$NOM.jsonl" --sortie "$B/o1/$NOM.jsonl" > "$J.o1.log" 2>&1 || { echo "ECHEC o1 $NOM"; exit 1; }
python3 -I "$O/mesure_o2.py" --depot "$DEPOT" --instances "$IN" --obs "$B/obs/$NOM.jsonl" --o1 "$B/o1/$NOM.jsonl" --sortie "$B/o2/$NOM.jsonl" > "$J.o2.log" 2>&1 || { echo "ECHEC o2 $NOM"; exit 1; }
F26_DEPOT="$DEPOT" F26_SORTIE="$B/hook/$NOM.jsonl" F26_COMPTES="$B/hook/$NOM.comptes.json" swipl -g main -t halt "$O/hook_run.pl" -- "$IN" > "$J.hook.log" 2>&1 || { echo "ECHEC hook $NOM"; exit 1; }
F2_DEPOT="$DEPOT" swipl -g main -t halt "$O/f2_run.pl" -- "$IN" "$B/f2/$NOM.jsonl" > "$J.f2.log" 2>&1 || { echo "ECHEC f2 $NOM"; exit 1; }
echo "ok $NOM"
