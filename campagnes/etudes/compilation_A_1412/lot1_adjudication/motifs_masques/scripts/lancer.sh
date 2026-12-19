#!/bin/sh
# Rejoue le lot : libellés propres (Prolog), motifs (Prolog), listes et comptes (Python -I).
# Usage : sh lancer.sh BRUT_LIBELLES BASE_INDEX SORTIE_DIR
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
HERE=$(dirname "$0")
TMP=$(mktemp -d)
swipl -q -f none -t halt "$HERE/dump_libelles.pl" -- "$1" "$TMP/libelles_propres.tsv"
swipl -q -f none -t halt "$HERE/motifs.pl" -- "$2" "$TMP/libelles_propres.tsv" "$TMP/motifs_brut.tsv"
python3 -I "$HERE/finalise.py" "$TMP/motifs_brut.tsv" "$3"
