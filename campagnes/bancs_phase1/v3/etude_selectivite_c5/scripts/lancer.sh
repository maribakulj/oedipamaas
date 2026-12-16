#!/bin/bash
# Rejoue toute l'étude (aucun K, aucun codeur, aucune requête extérieure) : lit les fichiers existants, écrit dans le dossier de sortie.
#   usage : lancer.sh BROUILLON      (dossier de travail pour les intermédiaires : requetes.pkl, notations.txt, parents.tsv, concl.pkl)
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
B=$1
O=/home/user/donnees/bancs_phase1/v3/etude_selectivite_c5
S=$O/scripts
mkdir -p "$B"
python3 -I $S/requetes_lecture.py "$B/requetes.pkl"
python3 -I - "$B/notations.txt" <<'PY'
import json, sys
s = set()
for l in open('/home/user/donnees/bancs_phase1/v3/etude_hypotheses_kic/rejeu/codage_preuves.jsonl', encoding='utf-8'):
    d = json.loads(l)
    s.add(d['notation'])
    for k in d['conditionnels']:
        s.add(k['n'])
open(sys.argv[1], 'w', encoding='utf-8').write('\n'.join(sorted(s)) + '\n')
PY
( ulimit -v 6000000; swipl -q $S/arbre_parents.pl /home/user/donnees/base "$B/notations.txt" "$B/parents.tsv" )
python3 -I $S/construire_conclusions.py "$B/requetes.pkl" "$B/parents.tsv" "$B/concl.pkl"
python3 -I $S/analyser.py "$B/concl.pkl" "$B/parents.tsv" "$B/requetes.pkl" $O
python3 -I $S/controles.py "$B/concl.pkl" $O/controles.json "$B/requetes.pkl" > /dev/null
python3 -I $S/tableaux.py $O
