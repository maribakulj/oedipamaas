#!/usr/bin/env bash
# Construit la base INTÉGRALE comme une base de référence, à partir des sources contrôlées par telecharger_sources_nuit.sh :
# Iconclass et WordNet entiers, liens morphosémantiques, WOLF, registre des défauts de la ressource (correction C14), et les libellés
# lus par STANZA 1.10.1 (D18 bis) : ni --udpipe ni analyses réemployées.
#
#   outils/ci/construire_base_integrale.sh SOURCES EPHEMERE REGISTRE.jsonl BASE
#
#   REGISTRE.jsonl  le registre des défauts (branche donnees/banc-graphes, registre_ressources/ ; son fichier VERSION à côté).
# Demande : swipl ; python3 avec xlrd, stanza 1.10.1 et torch 2.15.0. Environ une heure sur 4 cœurs, 6 Go de mémoire.
# Étapes : docs/INSTALLATION.md (« Base compilée »), puis outils/base/reconstruire_chaine.pl.
set -euo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
usage='usage : construire_base_integrale.sh SOURCES EPHEMERE REGISTRE.jsonl BASE'
SOURCES="$(cd "${1:?$usage}" && pwd)"
EPHEMERE="$(cd "${2:?$usage}" && pwd)"
REGISTRE="$(realpath -e "${3:?$usage}")"
BASE="${4:?$usage}"
mkdir -p "$BASE"
BASE="$(cd "$BASE" && pwd)"
# version 1.1.0 du registre, celle de la base de référence du 27/12 (version_registre/2 de son defauts_ressource.pl)
SHA_REGISTRE=90d8fe9580cbc257f2a225c562bcb7bb1e39b6253e70cefe287623702fd4e1ce
echo "$SHA_REGISTRE  $REGISTRE" | sha256sum -c -

cd "$RACINE"
export LC_ALL=C.UTF-8 LANG=C.UTF-8 OEDIPAMAAS_STANZA="$SOURCES/stanza"
unset OEDIPAMAAS_BASE OEDIPAMAAS_LIBELLES_UDPIPE OEDIPAMAAS_LIBELLES_BASE_CI OEDIPAMAAS_LIBELLES_ANALYSES
etape() { echo "== $(date -u +%FT%TZ) $*"; }

# les ressources dans la disposition que lit compiler_ressources.py
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/ressources/omw/omw-1.4/fra"
cp "$SOURCES/ressources/omw/omw-1.4/fra/wn-data-fra.tab" "$TMP/ressources/omw/omw-1.4/fra/"
cp "$EPHEMERE/morphosemantic-links.xls" "$TMP/ressources/"

etape iconclass;   python3 -m oedipamaas.socle.compiler_iconclass "$SOURCES/iconclass-data" "$BASE"
etape wordnet;     python3 -m oedipamaas.socle.compiler_wordnet "$SOURCES/wordnet/prolog" "$SOURCES/wordnet/WordNet-3.0/dict" "$BASE"
etape ressources;  python3 -m oedipamaas.socle.compiler_ressources "$TMP/ressources" "$BASE"
etape qlf;         (cd "$BASE" && swipl -g "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')" -t halt)
etape base;        python3 -m oedipamaas.socle.construire_base "$BASE"
etape registre;    swipl outils/requetes/defauts_ressource.pl "$REGISTRE" "$BASE"
etape chaine;      swipl outils/base/reconstruire_chaine.pl "$BASE" --tout
etape controle
CONTROLE="$(swipl outils/base/reconstruire_chaine.pl "$BASE" --controle 2>&1)" || { echo "base intégrale : chaîne périmée : $CONTROLE" >&2; exit 1; }
case "$CONTROLE" in *"chaîne à jour"*) ;; *) echo "base intégrale : le contrôle n'a pas dit « chaîne à jour » : $CONTROLE" >&2; exit 1;; esac
jq -e '.. | objects | select(.nom? == "stanza" and .version? == "1.10.1")' "$BASE/manifeste-libelles.json" > /dev/null \
  || { echo "base intégrale : manifeste-libelles.json ne dit pas Stanza 1.10.1" >&2; exit 1; }
test -s "$BASE/defauts_ressource.pl"
etape "base intégrale construite : $BASE"
