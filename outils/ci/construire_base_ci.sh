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
#   - les trois maillons dérivés du code (libelles_lus.pl, definitions_index.pl, requetes_index.pl) sont produits par
#     outils/base/reconstruire_chaine.pl (avec --udpipe) puis contrôlés (--controle : « chaîne à jour ») ; chacun porte donc son
#     PRODUIT.code.empreinte, sans quoi la commande refuserait la base (`index_perime`, code 2) ;
#   - la correction C14 (défaut de la ressource ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8) est DÉCLARÉE absente
#     (--sans-registre : le paramètre sans_registre de requetes_index.code.empreinte). Le registre des défauts de la ressource est
#     redistribuable (CC0 1.0, comme Iconclass), mais son extrait restreint aux notations des extraits d'Iconclass de la CI est VIDE :
#     aucune des 139 entrées de la version 1.0.1 ne porte sur une notation de tests/donnees_ci/iconclass (notations.txt, libellés en et fr ; mesuré le
#     15/12). Un registre de CI non vide demanderait d'y inscrire des défauts inventés ; un registre vide est refusé par
#     outils/requetes/defauts_ressource.pl (aucun repli). Si un extrait redevient non vide (extraits d'Iconclass étendus), la CI
#     passera au registre extrait (même procédure que les autres extraits : outils/ci/extraire_donnees_ci.py). Le chemin avec
#     registre (defauts_ressource.pl, C14) est couvert par des tests sur un registre synthétique ;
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
# la chaîne des trois maillons (libelles_lus, definitions_index, requetes_index), refaite en entier par le script de la base, avec UDPipe 1
# pour les libellés ; chaque maillon écrit son PRODUIT.code.empreinte (docs/INSTALLATION.md, « La chaîne de la base »), que la commande contrôle
swipl outils/base/reconstruire_chaine.pl "$BASE" --tout --udpipe --sans-registre
# le contrôle, séparément : la commande refuserait une chaîne périmée (`index_perime`, code 2) ; ici, un maillon périmé arrête la construction
CONTROLE="$(swipl outils/base/reconstruire_chaine.pl "$BASE" --controle 2>&1)" || { echo "base de la CI : chaîne périmée : $CONTROLE" >&2; exit 1; }
case "$CONTROLE" in *"chaîne à jour"*) ;; *) echo "base de la CI : le contrôle n'a pas dit « chaîne à jour » : $CONTROLE" >&2; exit 1;; esac

# l'absence du registre est déclarée dans l'empreinte de l'index, et aucun fichier de défauts n'est dans la base de la CI
grep -q 'sans_registre' "$BASE/requetes_index.code.empreinte" || { echo "base de la CI : requetes_index.code.empreinte ne déclare pas sans_registre" >&2; exit 1; }
test ! -e "$BASE/defauts_ressource.pl" || { echo "base de la CI : defauts_ressource.pl ne doit pas figurer dans la base de la CI (la CI déclare l'absence du registre)" >&2; exit 1; }

for f in iconclass.qlf wordnet.qlf ressources.qlf libelles_lus.pl libelles_lus.code.empreinte definitions_index.pl definitions_index.code.empreinte \
         requetes_index.pl requetes_index.code.empreinte; do
  test -s "$BASE/$f" || { echo "base de la CI : $f manquant" >&2; exit 1; }
done
echo "base de la CI construite : $BASE"
