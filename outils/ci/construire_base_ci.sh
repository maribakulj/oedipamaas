#!/usr/bin/env bash
# Construit la base compilée de la CI (iconclass.qlf, wordnet.qlf, ressources.qlf, requetes_index.pl, ...) à partir des
# EXTRAITS REDISTRIBUABLES de tests/donnees_ci/ (outils/ci/extraire_donnees_ci.py), jamais des ressources intégrales.
#
#   outils/ci/construire_base_ci.sh DOSSIER_DE_LA_BASE
#
# Ce sont les étapes de docs/INSTALLATION.md (« Base compilée »), puis celles que les outils décrivent en tête de leurs
# fichiers (lecture des libellés, définitions, requêtes compilées), sur les extraits. Écarts avec la base intégrale, tous
# déclarés :
#   - les liens morphosémantiques de Princeton ne sont pas redistribués : ressources.pl est compilé SANS eux
#     (compiler_ressources.py --sans-morphosemantique ; morphosem/5 échoue) ;
#   - les libellés d'Iconclass sont lus par UDPipe 1 (OEDIPAMAAS_LIBELLES_UDPIPE=1) et non par Stanza, le lecteur de la base
#     intégrale (D18) : la CI n'a pas les modèles de Stanza ;
#   - tout vient d'extraits : peu de notations, un WordNet restreint.
# Demande : swipl, python3 avec janus-swi, et UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) pour la lecture des libellés.
set -euo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BASE="${1:?usage : construire_base_ci.sh DOSSIER_DE_LA_BASE}"
D="$RACINE/tests/donnees_ci"
: "${OEDIPAMAAS_UDPIPE:?OEDIPAMAAS_UDPIPE (le binaire d'UDPipe) est requis pour lire les libellés}"
: "${OEDIPAMAAS_MODELES:?OEDIPAMAAS_MODELES (le dossier des modèles d'UDPipe) est requis}"

mkdir -p "$BASE"
BASE="$(cd "$BASE" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$RACINE"
export LC_ALL=C.UTF-8

# WOLF dans la disposition que lit compiler_ressources.py (omw/omw-1.4/fra/wn-data-fra.tab)
mkdir -p "$TMP/ressources/omw/omw-1.4/fra"
cp "$D/wolf/wn-data-fra.tab" "$TMP/ressources/omw/omw-1.4/fra/"

python3 -m oedipamaas.socle.compiler_iconclass "$D/iconclass" "$BASE"
python3 -m oedipamaas.socle.compiler_wordnet "$D/wordnet/prolog" "$D/wordnet/dict" "$BASE"
python3 -m oedipamaas.socle.compiler_ressources "$TMP/ressources" "$BASE" --sans-morphosemantique
(cd "$BASE" && swipl -g "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')" -t halt)
python3 -m oedipamaas.socle.construire_base "$BASE"
OEDIPAMAAS_LIBELLES_UDPIPE=1 swipl outils/definitions/lire_libelles.pl "$BASE"
swipl outils/definitions/compiler_definitions.pl "$BASE"
swipl outils/requetes/compiler_tout.pl "$BASE"

for f in iconclass.qlf wordnet.qlf ressources.qlf requetes_index.pl; do
  test -s "$BASE/$f" || { echo "base de la CI : $f manquant" >&2; exit 1; }
done
echo "base de la CI construite : $BASE"
