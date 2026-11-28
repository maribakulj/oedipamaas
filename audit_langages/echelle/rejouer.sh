#!/bin/bash
# rejouer.sh SORTIE_DIR : rejoue toutes les mesures d'échelle (DBnary fr et AAT).
# SORTIE_DIR : dossier neuf (résultats .out/.err/.time et enregistrements retenus).
# Durée totale : environ 2 h sur 4 cœurs / 15 Go. Garde-fous : ulimit -v 12 Go + délai.
# Les mesures sont séquentielles (ne rien lancer d'autre en parallèle : le temps y est sensible).
set -eu
ICI="$(cd "$(dirname "$0")" && pwd)"
SORTIE="$1"
[ ! -e "$SORTIE" ] || { echo "SORTIE_DIR doit être un dossier neuf : $SORTIE" >&2; exit 2; }
mkdir -p "$SORTIE/res" "$SORTIE/enr"
export RESULTATS="$SORTIE/res"
export LC_ALL=C.UTF-8
DB=/home/user/donnees/ressources/dbnary
AAT=/home/user/donnees/ressources/aat/explicit.zip
cd "$ICI"

# --- empreintes (fichiers lus) et version de SWI-Prolog
{ swipl --version; sha256sum "$DB"/*.bz2 "$AAT"; unzip -Z -T "$AAT"; } > "$SORTIE/res/empreintes_bz2_zip.txt"
for f in fr_dbnary_ontolex fr_dbnary_lime fr_dbnary_enhancement fr_dbnary_statistics; do
  echo "$f.ttl (décompressé) $(bzcat "$DB/$f.ttl.bz2" | sha256sum)"
done > "$SORTIE/res/empreintes_decompresse_dbnary.txt"

# --- DBnary fr : flux (référence parse seule, puis extraction), chargement intégral
./mesure.sh dbnary_flux_parse    1800 swipl -q "$ICI/dbnary_flux.pl" -- --mode=parse --sortie=/dev/null
./mesure.sh dbnary_flux_extraire 1800 swipl -q "$ICI/dbnary_flux.pl" -- --mode=extraire --sortie="$SORTIE/enr/dbnary_flux.tsv"
./mesure.sh dbnary_charge_fr     3600 swipl -q "$ICI/dbnary_charge.pl" -- --sortie="$SORTIE/enr/dbnary_store.tsv"
./mesure.sh dbnary_flux_parse_ontolex_seul 1800 swipl -q "$ICI/dbnary_flux.pl" -- --mode=parse --sortie=/dev/null --fichiers=fr_dbnary_ontolex.ttl.bz2
./mesure.sh dbnary_flux_parse_lime_seul     600 swipl -q "$ICI/dbnary_flux.pl" -- --mode=parse --sortie=/dev/null --fichiers=fr_dbnary_lime.ttl.bz2
./mesure.sh dbnary_flux_parse_en           1800 swipl -q "$ICI/dbnary_flux.pl" -- --mode=parse --sortie=/dev/null --fichiers=en_dbnary_enhancement.ttl.bz2,en_dbnary_ontolex.ttl.bz2
# --- DBnary : tentative de chargement des 6 fichiers (fr + en) : s'arrête sur ulimit ou délai
./mesure.sh dbnary_charge_6fichiers 5400 swipl -q "$ICI/dbnary_charge.pl" -- --fichiers=fr_dbnary_ontolex.ttl.bz2,fr_dbnary_lime.ttl.bz2,fr_dbnary_enhancement.ttl.bz2,fr_dbnary_statistics.ttl.bz2,en_dbnary_enhancement.ttl.bz2,en_dbnary_ontolex.ttl.bz2 || true

# --- AAT : flux (3 membres ciblés, puis les 19 en parse seule), chargement (3 membres, puis 19)
MEM=$(unzip -Z1 "$AAT" | paste -sd,)
./mesure.sh aat_flux_parse         1800 swipl -q "$ICI/aat_flux.pl" -- --mode=parse --sortie=/dev/null
./mesure.sh aat_flux_extraire      1800 swipl -q "$ICI/aat_flux.pl" -- --mode=extraire --sortie="$SORTIE/enr/aat_flux.tsv"
./mesure.sh aat_flux_parse_tous    3600 swipl -q "$ICI/aat_flux.pl" -- --mode=parse --sortie=/dev/null --membres="$MEM"
./mesure.sh aat_charge_cible       3600 swipl -q "$ICI/aat_charge.pl" -- --sortie="$SORTIE/enr/aat_store.tsv"
./mesure.sh aat_charge_tous        7200 swipl -q "$ICI/aat_charge.pl" -- --membres=tous

# --- exactitude : vérificateurs Python indépendants, puis comparaison des enregistrements triés
python3 -I verif_dbnary.py "$DB" "$SORTIE/enr/dbnary_py.tsv" "$SORTIE/res/dbnary_verif_python.txt"
python3 -I verif_aat.py "$AAT" "$SORTIE/enr/aat_py.tsv" "$SORTIE/res/aat_verif_python.txt"
python3 -I verif_aat.py "$AAT" /dev/null "$SORTIE/res/aat_verif_python_tous19.txt" $(unzip -Z1 "$AAT" | tr '\n' ' ')
./test_erreurs.sh > "$SORTIE/res/test_erreurs.out" 2>&1
cd "$SORTIE/enr"
for f in dbnary_flux dbnary_store dbnary_py aat_flux aat_store aat_py; do LC_ALL=C sort -S 2G -T . "$f.tsv" > "$f.sorted"; done
{
  for p in dbnary aat; do
    for a in store py; do
      if cmp -s ${p}_flux.sorted ${p}_$a.sorted; then echo "$p flux == $a : IDENTIQUE ($(wc -l < ${p}_flux.sorted) enregistrements)"; else echo "$p flux != $a : DIFFERENT"; fi
    done
  done
  sha256sum *.sorted
} > "$SORTIE/res/comparaisons.txt"
cat "$SORTIE/res/comparaisons.txt"
