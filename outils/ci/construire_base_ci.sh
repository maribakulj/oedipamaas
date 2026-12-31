#!/usr/bin/env bash
# Construit la base compilée de la CI (iconclass.qlf, wordnet.qlf, ressources.qlf, requetes_index.pl, ...) à partir des
# EXTRAITS REDISTRIBUABLES de tests/donnees_ci/ (outils/ci/extraire_donnees_ci.py), jamais des ressources intégrales.
#
#   OEDIPAMAAS_MORPHOSEM_XLS=/chemin/morphosemantic-links.xls SHA_MORPHOSEM=<sha256> outils/ci/construire_base_ci.sh DOSSIER_DE_LA_BASE
#
# Ce sont les étapes de docs/INSTALLATION.md (« Base compilée »), puis celles que les outils décrivent en tête de leurs
# fichiers (lecture des libellés, définitions, requêtes compilées), sur les extraits. Écarts avec la base intégrale, tous
# déclarés :
#   - les liens morphosémantiques de Princeton (morphosemantic-links.xls) ne sont PAS dans le dépôt (leur licence n'est pas vérifiée :
#     le README de Princeton n'en mentionne aucune ; tests/donnees_ci/LICENCES.md). Comme les modèles d'UDPipe, la CI les TÉLÉCHARGE
#     à chaque exécution (.github/workflows/tests.yml : MORPHOSEM_URL, SHA_MORPHOSEM) et ce script les exige : le chemin du fichier
#     (OEDIPAMAAS_MORPHOSEM_XLS) et son empreinte SHA-256 attendue (SHA_MORPHOSEM) sont des variables explicites ; si le fichier manque
#     ou si son empreinte diffère, le script ÉCHOUE, sans repli vers --sans-morphosemantique. ressources.pl est compilé AVEC les liens
#     (morphosem/5 non vide ; demande xlrd, dépendance de compilation, épinglée dans outils/ci/requirements-ci.in) ;
#   - les libellés d'Iconclass sont lus par UDPipe 1 (OEDIPAMAAS_LIBELLES_UDPIPE=1) et non par Stanza, le lecteur de la base
#     intégrale (D18) : la CI n'a pas les modèles de Stanza ;
#   - les trois maillons dérivés du code (libelles_lus.pl, definitions_index.pl, requetes_index.pl), et avant eux le lexique des
#     noms joints (noms_joints_index.pl), sont produits par
#     outils/base/reconstruire_chaine.pl (avec --udpipe --base-ci : une base lue par UDPipe n'est pas une base de référence) puis contrôlés (--controle : « chaîne à jour ») ; chacun porte donc son
#     PRODUIT.code.empreinte, sans quoi la commande refuserait la base (`index_perime`, code 2) ;
#   - la correction C14 (défaut de la ressource ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8) est DÉCLARÉE absente
#     (--sans-registre : le paramètre sans_registre de requetes_index.code.empreinte). Le registre des défauts de la ressource est
#     redistribuable (CC0 1.0, comme Iconclass), mais son extrait restreint aux notations des extraits d'Iconclass de la CI est VIDE :
#     aucune des 157 entrées de la version 1.1.0 ne porte sur une notation de tests/donnees_ci/iconclass (notations.txt, libellés en et fr ; mesuré le
#     15/12 pour les 139 de la 1.0.1, le 26/12 pour les 18 ajoutées). Un registre de CI non vide demanderait d'y inscrire des défauts inventés ; un registre vide est refusé par
#     outils/requetes/defauts_ressource.pl (aucun repli). Si un extrait redevient non vide (extraits d'Iconclass étendus), la CI
#     passera au registre extrait (même procédure que les autres extraits : outils/ci/extraire_donnees_ci.py). Le chemin avec
#     registre (defauts_ressource.pl, C14) est couvert par des tests sur un registre synthétique ;
#   - tout vient d'extraits : peu de notations, un WordNet restreint. Les extraits sont CLOS pour WOLF (§ 12.1, contrôlé
#     ci-dessous) ; les synsets ajoutés pour cela n'ont que leur mot de tête et leur chaîne d'hyperonymes (ni les autres
#     relations, ni les autres mots, ni toujours un lexfile).
# Demande : swipl, python3 avec janus-swi et xlrd, UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) pour la lecture des libellés, et le
# fichier des liens morphosémantiques (OEDIPAMAAS_MORPHOSEM_XLS, SHA_MORPHOSEM).
set -euo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BASE="${1:?usage : OEDIPAMAAS_MORPHOSEM_XLS=FICHIER SHA_MORPHOSEM=EMPREINTE construire_base_ci.sh DOSSIER_DE_LA_BASE}"
D="$RACINE/tests/donnees_ci"
: "${OEDIPAMAAS_UDPIPE:?OEDIPAMAAS_UDPIPE (le binaire d'UDPipe) est requis pour lire les libellés}"
: "${OEDIPAMAAS_MODELES:?OEDIPAMAAS_MODELES (le dossier des modèles d'UDPipe) est requis}"
: "${OEDIPAMAAS_MORPHOSEM_XLS:?OEDIPAMAAS_MORPHOSEM_XLS (le fichier morphosemantic-links.xls de Princeton, téléchargé ; jamais dans le dépôt) est requis : la base de la CI est compilée avec les liens morphosémantiques, sans repli}"
: "${SHA_MORPHOSEM:?SHA_MORPHOSEM (empreinte SHA-256 attendue de morphosemantic-links.xls) est requise}"
test -f "$OEDIPAMAAS_MORPHOSEM_XLS" || { echo "base de la CI : le fichier des liens morphosémantiques est absent : $OEDIPAMAAS_MORPHOSEM_XLS (pas de repli vers --sans-morphosemantique)" >&2; exit 1; }

mkdir -p "$BASE"
BASE="$(cd "$BASE" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$RACINE"
export LC_ALL=C.UTF-8

# WOLF dans la disposition que lit compiler_ressources.py (omw/omw-1.4/fra/wn-data-fra.tab)
mkdir -p "$TMP/ressources/omw/omw-1.4/fra"
cp "$D/wolf/wn-data-fra.tab" "$TMP/ressources/omw/omw-1.4/fra/"
# les liens morphosémantiques : COPIÉS puis contrôlés (l'empreinte est celle du fichier que le compilateur lira), jamais lus sans contrôle
cp "$OEDIPAMAAS_MORPHOSEM_XLS" "$TMP/ressources/morphosemantic-links.xls"
SHA_EFFECTIF="$(sha256sum "$TMP/ressources/morphosemantic-links.xls" | cut -d' ' -f1)"
if [ "$SHA_EFFECTIF" != "$SHA_MORPHOSEM" ]; then
  echo "base de la CI : morphosemantic-links.xls : empreinte SHA-256 différente de celle attendue (pas de repli vers --sans-morphosemantique)" >&2
  echo "  attendue : $SHA_MORPHOSEM" >&2
  echo "  effective : $SHA_EFFECTIF  ($OEDIPAMAAS_MORPHOSEM_XLS)" >&2
  exit 1
fi

python3 -m oedipamaas.socle.compiler_iconclass "$D/iconclass" "$BASE"
python3 -m oedipamaas.socle.compiler_wordnet "$D/wordnet/prolog" "$D/wordnet/dict" "$BASE"
python3 -m oedipamaas.socle.compiler_ressources "$TMP/ressources" "$BASE"      # SANS --sans-morphosemantique : le fichier est exigé, sans repli
(cd "$BASE" && swipl -g "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')" -t halt)
# les extraits doivent être CLOS (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 12.1) : tout synset de WOLF compilé et toute sa
# chaîne d'hyperonymes ont leur mot de tête dans le WordNet compilé ; sinon le moteur lèverait
# existence_error(mot_de_tete_wordnet, _) à l'exécution, ou ne reconnaîtrait plus une personne, sans erreur. Une chaîne nominale
# ne s'arrête que sur une instance ou sur un bout déclaré au manifeste des extraits. Échec, sans repli.
# Comme pour la chaîne plus bas, le code de retour ne suffit pas (un script illisible ouvre l'interpréteur, qui sort avec 0 sur une
# entrée fermée) : la phrase de succès est exigée.
CLOTURE="$(swipl outils/ci/controler_cloture.pl "$BASE" "$D/MANIFESTE.json" </dev/null 2>&1)" || { echo "base de la CI : extraits non clos pour WOLF et WordNet (§ 12.1) : $CLOTURE" >&2; exit 1; }
case "$CLOTURE" in *"extraits clos (§ 12.1)"*) echo "$CLOTURE";; *) echo "base de la CI : le contrôle de clôture n'a pas dit « extraits clos » : $CLOTURE" >&2; exit 1;; esac
python3 -m oedipamaas.socle.construire_base "$BASE"
# la chaîne des trois maillons (libelles_lus, definitions_index, requetes_index), refaite en entier par le script de la base, avec UDPipe 1
# pour les libellés ; chaque maillon écrit son PRODUIT.code.empreinte (docs/INSTALLATION.md, « La chaîne de la base »), que la commande contrôle
swipl outils/base/reconstruire_chaine.pl "$BASE" --tout --udpipe --base-ci --sans-registre
# le contrôle, séparément : la commande refuserait une chaîne périmée (`index_perime`, code 2) ; ici, un maillon périmé arrête la construction
CONTROLE="$(swipl outils/base/reconstruire_chaine.pl "$BASE" --controle 2>&1)" || { echo "base de la CI : chaîne périmée : $CONTROLE" >&2; exit 1; }
case "$CONTROLE" in *"chaîne à jour"*) ;; *) echo "base de la CI : le contrôle n'a pas dit « chaîne à jour » : $CONTROLE" >&2; exit 1;; esac

# l'absence du registre est déclarée dans l'empreinte de l'index, et aucun fichier de défauts n'est dans la base de la CI
grep -q 'sans_registre' "$BASE/requetes_index.code.empreinte" || { echo "base de la CI : requetes_index.code.empreinte ne déclare pas sans_registre" >&2; exit 1; }
test ! -e "$BASE/defauts_ressource.pl" || { echo "base de la CI : defauts_ressource.pl ne doit pas figurer dans la base de la CI (la CI déclare l'absence du registre)" >&2; exit 1; }

# les liens sont bien compilés : le manifeste le dit, le compte est non nul, ressources.pl porte des faits morphosem/5
python3 -c 'import json, sys; m = json.load(open(sys.argv[1], encoding="utf-8")); assert m["morphosem_compile"] is True and m["comptes"]["morphosem"] > 0, m' \
  "$BASE/manifeste-ressources.json" || { echo "base de la CI : ressources compilées sans liens morphosémantiques" >&2; exit 1; }
grep -q '^morphosem(' "$BASE/ressources.pl" || { echo "base de la CI : ressources.pl ne porte aucun fait morphosem/5" >&2; exit 1; }

for f in iconclass.qlf wordnet.qlf ressources.qlf noms_joints_index.pl noms_joints_index.code.empreinte libelles_lus.pl libelles_lus.code.empreinte definitions_index.pl definitions_index.code.empreinte \
         requetes_index.pl requetes_index.code.empreinte; do
  test -s "$BASE/$f" || { echo "base de la CI : $f manquant" >&2; exit 1; }
done
echo "base de la CI construite : $BASE"
