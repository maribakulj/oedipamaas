#!/bin/bash
# relance seulement o2 (avec F3-P2) et f2 pour un fichier : usage relancer_o2_f2.sh NOM CHEMIN
export LC_ALL=C.UTF-8 LANG=C.UTF-8
NOM="$1"; IN="$2"; DEPOT="${DEPOT:-/tmp/wt-ca}"; B=/home/user/donnees/mesures/campagne_a_1712/brut; O=/home/user/donnees/mesures/campagne_a_1712/outils; J="$B/journaux_fichiers/$NOM"
python3 -I "$O/mesure_o2.py" --depot "$DEPOT" --instances "$IN" --obs "$B/obs/$NOM.jsonl" --o1 "$B/o1/$NOM.jsonl" --sortie "$B/o2/$NOM.jsonl" > "$J.o2.log" 2>&1 || { echo "ECHEC o2 $NOM"; exit 1; }
F2_DEPOT="$DEPOT" swipl -g main -t halt "$O/f2_run.pl" -- "$IN" "$B/f2/$NOM.jsonl" > "$J.f2.log" 2>&1 || { echo "ECHEC f2 $NOM"; exit 1; }
echo "ok $NOM"
