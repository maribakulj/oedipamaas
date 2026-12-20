#!/bin/bash
# La chaîne complète d'un état : base (chaîne refaite par le code de l'état), K, rejeu de la phase B, normalisation, passe.json.
# usage : pipeline_etat.sh Ei [--depuis=base|k|coder|normaliser]
# Un pas qui échoue arrête l'état : ERREUR.txt nomme le pas et le code ; rien n'est corrigé ni repris en silence.
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
E=$1; DEPUIS=${2:---depuis=base}; DEPUIS=${DEPUIS#--depuis=}
R=/home/user/donnees/campagnes_1912/c5_ablations/etats; S=$R/scripts_communs
mkdir -p "${R:?}/${E:?}/logs"
ordre="base k coder normaliser"; actif=0
rm -f "${R:?}/${E:?}/ERREUR.txt"
for pas in $ordre; do
  [ "$pas" = "$DEPUIS" ] && actif=1
  [ $actif -eq 1 ] || continue
  case $pas in
    base) $S/preparer_base.sh $E ;;
    k) $S/construire_k.sh $E ;;
    coder) if [ "${CODEUR:-morceaux}" = "entier" ]; then $S/coder_etat.sh $E; else $S/coder_etat_morceaux.sh $E; fi ;;
    normaliser) python3 -I $S/normaliser_couples.py $R/$E > $R/$E/logs/normaliser.out 2> $R/$E/logs/normaliser.err ;;
  esac
  c=$?
  if [ $c -ne 0 ]; then echo "etat=$E pas=$pas code=$c date=$(date -u +%FT%TZ)" > $R/$E/ERREUR.txt; python3 -I $S/faire_passe.py $E > /dev/null 2>&1; exit $c; fi
done
python3 -I $S/faire_passe.py $E > $R/$E/logs/passe.out 2>&1
exit 0
