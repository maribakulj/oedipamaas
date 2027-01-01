#!/usr/bin/env bash
# La CAMPAGNE INTÉGRALE : toute la suite de tests sur les ressources intégrales, sans aucune variable de saut ni de réduction.
# Obligatoire avant toute publication (docs/INSTALLATION.md, « Avant publication : campagne intégrale obligatoire »).
# La CI (.github/workflows/tests.yml) ne remplace pas cette campagne : elle n'a que les extraits de tests/donnees_ci/.
#
#   outils/campagne_integrale.sh [DOSSIER_DES_JOURNAUX]       (par défaut /home/user/donnees/campagnes)
#
# Ce qu'elle fait, dans l'ordre :
#   1. retire de l'environnement les variables qui sautent ou réduisent des tests (liste ci-dessous), et le dit dans le journal ;
#   2. refuse de commencer si une ressource intégrale, UDPipe, un modèle ou le fichier des liens morphosémantiques de Princeton
#      (morphosemantic-links.xls, d'empreinte conforme) manque (code 2) : jamais une campagne à moitié sautée ;
#   3. contrôle que les extraits redistribuables se reproduisent à l'octet près depuis les ressources intégrales
#      (outils/ci/extraire_donnees_ci.py --verifier ; code 4 sinon) ;
#   4. lance `python -m pytest -q -rs` sur TOUTE la suite (les tests plunit, dont la tranche verticale de K, y sont inclus) ;
#   5. compte les tests sautés : un test sauté n'est pas un test réussi, la campagne est alors INCOMPLÈTE (code 3) ;
#   6. écrit le journal daté `campagne_AAAAMMJJ_HHMMSSZ_COMMIT.log` (et son `.junit.xml`) dans le dossier des journaux, et une ligne
#      dans `INDEX.tsv` de ce dossier : date, commit, arbre propre ou modifié, réussis, échoués, sautés, code, durée.
# Code de sortie : 0 tout réussi, aucun test sauté ; 1 des tests échouent ; 2 prérequis manquants ; 3 des tests sautés ;
# 4 les extraits ne se reproduisent pas.
# Pour publier : le dernier journal de INDEX.tsv doit porter le commit publié, un arbre propre, et le code 0.
set -uo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DONNEES="${OEDIPAMAAS_DONNEES:-/home/user/donnees}"
JOURNAUX="${1:-$DONNEES/campagnes}"
cd "$RACINE"

# --- 1. aucune variable de saut ni de réduction -----------------------------------------------------------------------------
# OEDIPAMAAS_K_SAUTER saute la tranche verticale de K ; les autres réduisent le nombre de cas tirés ou changent la graine ;
# OEDIPAMAAS_CI_BASE ferait lire à la chaîne sur extraits une base toute faite ; OEDIPAMAAS_K_CONSERVER garde les sorties de K.
RETIREES=()
for v in OEDIPAMAAS_K_SAUTER OEDIPAMAAS_CAS_GENERATIFS OEDIPAMAAS_PAIRES_INCLUSION OEDIPAMAAS_K_CAS OEDIPAMAAS_NOMS_CHAINES \
         OEDIPAMAAS_GRAINE_PROTOCOLE OEDIPAMAAS_GRAINE_K OEDIPAMAAS_GRAINE_NOMS OEDIPAMAAS_K_CONSERVER OEDIPAMAAS_CI_BASE \
         SEMREF_N SEMREF_GRAINE; do
  if [ -n "${!v+x}" ]; then RETIREES+=("$v"); unset "$v"; fi
done
# toute autre variable qui dit sauter ou réduire est un refus, non un retrait silencieux
AUTRES="$(env | grep -E '^(OEDIPAMAAS|SEMREF)_[A-Z_]*(SAUTER|SKIP|SAUT)' || true)"
if [ -n "$AUTRES" ]; then echo "campagne : variable de saut inconnue dans l'environnement : $AUTRES" >&2; exit 2; fi

# --- l'environnement des tests sur les ressources intégrales (docs/INSTALLATION.md, « Tests ») ----------------------------------
export ICONCLASS_DATA="${ICONCLASS_DATA:-$DONNEES/iconclass-data}"
export WORDNET_PROLOG="${WORDNET_PROLOG:-$DONNEES/prolog}"
export WORDNET_DICT="${WORDNET_DICT:-$DONNEES/WordNet-3.0/dict}"
export OEDIPAMAAS_BASE="${OEDIPAMAAS_BASE:-$DONNEES/base}"
export OEDIPAMAAS_UDPIPE="${OEDIPAMAAS_UDPIPE:-$DONNEES/udpipe-src/src/udpipe}"
export OEDIPAMAAS_MODELES="${OEDIPAMAAS_MODELES:-$DONNEES/udpipe-modeles}"
export OEDIPAMAAS_CI_CHAINE=1          # la chaîne sur extraits est incluse, et un prérequis absent y est un échec
# Les liens morphosémantiques de Princeton : la chaîne sur extraits construit la base de la CI (outils/ci/construire_base_ci.sh), qui les EXIGE,
# sans repli vers --sans-morphosemantique (docs/INSTALLATION.md, « La CI et les extraits redistribuables »). Le fichier n'est pas dans le dépôt
# (licence non vérifiée) : la copie locale des ressources, ou celle que l'environnement désigne. L'empreinte attendue a UNE source, le workflow
# de la CI (.github/workflows/tests.yml, SHA_MORPHOSEM) : elle est lue là, jamais recopiée ici, et ne se surcharge pas par l'environnement.
export OEDIPAMAAS_MORPHOSEM_XLS="${OEDIPAMAAS_MORPHOSEM_XLS:-$DONNEES/ressources/morphosemantic-links.xls}"
SHA_MORPHOSEM="$(sed -n 's/^  SHA_MORPHOSEM: *\([0-9a-f]\{64\}\)\( .*\)\{0,1\}$/\1/p' "$RACINE/.github/workflows/tests.yml")"
export SHA_MORPHOSEM
export LC_ALL=C.UTF-8 LANG=C.UTF-8

# --- 2. les prérequis -------------------------------------------------------------------------------------------------------
MANQUES=()
exige_fichier() { [ -e "$1" ] || MANQUES+=("$1"); }
for f in "$ICONCLASS_DATA/notations.txt" "$WORDNET_PROLOG/wn_s.pl" "$WORDNET_DICT/data.noun" \
         "$OEDIPAMAAS_BASE/iconclass.qlf" "$OEDIPAMAAS_BASE/wordnet.qlf" "$OEDIPAMAAS_BASE/ressources.qlf" \
         "$OEDIPAMAAS_BASE/requetes_index.pl" \
         "$DONNEES/ressources/aat/explicit_getty202612.zip" "$DONNEES/ressources/dbnary/fr_dbnary_ontolex.ttl.bz2" \
         "$DONNEES/ressources/dbnary/fr_dbnary_enhancement.ttl.bz2" "$DONNEES/ressources/dbnary/fr_dbnary_lime.ttl.bz2" \
         "$DONNEES/ressources/omw/omw-1.4/fra/wn-data-fra.tab" "$DONNEES/WordNet-3.0/LICENSE" \
         "$OEDIPAMAAS_MODELES/french-gsd-ud-2.5-191206.udpipe" "$OEDIPAMAAS_MODELES/english-ewt-ud-2.5-191206.udpipe"; do
  exige_fichier "$f"
done
if [ -z "$SHA_MORPHOSEM" ]; then
  MANQUES+=(".github/workflows/tests.yml : SHA_MORPHOSEM introuvable (l'empreinte attendue de morphosemantic-links.xls)")
elif [ ! -f "$OEDIPAMAAS_MORPHOSEM_XLS" ]; then
  MANQUES+=("$OEDIPAMAAS_MORPHOSEM_XLS (les liens morphosémantiques de Princeton, morphosemantic-links.xls : OEDIPAMAAS_MORPHOSEM_XLS ; pas de repli)")
elif [ "$(sha256sum "$OEDIPAMAAS_MORPHOSEM_XLS" | cut -d' ' -f1)" != "$SHA_MORPHOSEM" ]; then
  MANQUES+=("$OEDIPAMAAS_MORPHOSEM_XLS : empreinte SHA-256 différente de celle du workflow ($SHA_MORPHOSEM)")
fi
# AAT et DBnary : l'empreinte doit être déclarée (outils/ci/empreintes_ressources.conf) ET le fichier doit la porter ; sinon échec explicite
. "$RACINE/outils/ci/empreintes_ressources.conf"
for couple in "aat/explicit_getty202612.zip:SHA_AAT_EXPLICIT:$DONNEES/ressources/aat/explicit_getty202612.zip" \
  "dbnary/fr_dbnary_ontolex.ttl.bz2:SHA_DBNARY_FR_ONTOLEX:$DONNEES/ressources/dbnary/fr_dbnary_ontolex.ttl.bz2" \
  "dbnary/fr_dbnary_enhancement.ttl.bz2:SHA_DBNARY_FR_ENHANCEMENT:$DONNEES/ressources/dbnary/fr_dbnary_enhancement.ttl.bz2" \
  "dbnary/fr_dbnary_lime.ttl.bz2:SHA_DBNARY_FR_LIME:$DONNEES/ressources/dbnary/fr_dbnary_lime.ttl.bz2"; do
  nom="${couple%%:*}"; reste="${couple#*:}"; var="${reste%%:*}"; fichier="${reste#*:}"
  valeur="${!var:-}"
  if [ -z "$valeur" ]; then
    if [ -f "$fichier" ]; then trouvee=" ; empreinte du fichier présent : $(sha256sum "$fichier" | cut -d' ' -f1), à déclarer avec sa provenance"; else trouvee=""; fi
    MANQUES+=("$var non déclarée (outils/ci/empreintes_ressources.conf) pour $nom : échec explicite, pas de repli$trouvee")
  elif [ -f "$fichier" ] && [ "$(sha256sum "$fichier" | cut -d' ' -f1)" != "$valeur" ]; then MANQUES+=("$fichier : empreinte SHA-256 différente de $var")
  fi
done
[ -x "$OEDIPAMAAS_UDPIPE" ] || MANQUES+=("$OEDIPAMAAS_UDPIPE (exécutable)")
command -v swipl >/dev/null 2>&1 || MANQUES+=("swipl")
python3 -c "import pytest, janus_swi" 2>/dev/null || MANQUES+=("python3 avec pytest et janus_swi")
if [ "${#MANQUES[@]}" -gt 0 ]; then
  echo "campagne intégrale : prérequis manquants (aucun test n'est lancé) :" >&2
  printf '  - %s\n' "${MANQUES[@]}" >&2
  exit 2
fi

mkdir -p "$JOURNAUX"
DATE="$(date -u +%Y%m%d_%H%M%SZ)"
COMMIT="$(git rev-parse --short=12 HEAD 2>/dev/null || echo inconnu)"
if [ -z "$(git status --porcelain 2>/dev/null)" ]; then ARBRE="propre"; else ARBRE="modifie"; fi
JOURNAL="$JOURNAUX/campagne_${DATE}_${COMMIT}.log"
JUNIT="$JOURNAUX/campagne_${DATE}_${COMMIT}.junit.xml"
T0="$(date +%s)"

{
  echo "# Campagne intégrale (outils/campagne_integrale.sh)"
  echo "date (UTC)        : $DATE"
  echo "commit            : $(git rev-parse HEAD 2>/dev/null || echo inconnu)  (arbre $ARBRE)"
  echo "branche           : $(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo inconnue)"
  echo "swipl             : $(swipl --version 2>&1 | head -1)"
  echo "python            : $(python3 --version 2>&1)"
  echo "ressources        : $DONNEES"
  echo "base              : $OEDIPAMAAS_BASE"
  echo "udpipe            : $OEDIPAMAAS_UDPIPE ; modèles : $OEDIPAMAAS_MODELES"
  echo "liens morphosém.  : $OEDIPAMAAS_MORPHOSEM_XLS (sha256 $SHA_MORPHOSEM, celui du workflow, contrôlé)"
  echo "variables retirées de l'environnement (saut ou réduction) : ${RETIREES[*]:-aucune}"
  if [ "$ARBRE" = "modifie" ]; then
    echo "ATTENTION : l'arbre de travail est modifié ; une campagne qui porte une publication se lance sur un arbre propre."
    git status --porcelain | sed 's/^/  /'
  fi
  echo
} > "$JOURNAL"

CODE=0
# --- 3. les extraits redistribuables se reproduisent --------------------------------------------------------------------------
{
  echo "## 1. extraits de tests/donnees_ci/ reproduits depuis les ressources intégrales (--verifier)"
  if python3 outils/ci/extraire_donnees_ci.py --verifier --donnees "$DONNEES"; then echo "-> identique"; else echo "-> DIFFÉRENT"; fi
  echo
} >> "$JOURNAL" 2>&1
grep -q -- "-> identique" "$JOURNAL" || CODE=4

# --- 4. toute la suite --------------------------------------------------------------------------------------------------------
{
  echo "## 2. python -m pytest -q -rs (toute la suite, sans variable de saut)"
  python3 -m pytest -q -rs -p no:cacheprovider --junitxml="$JUNIT"
  echo "-> code pytest : $?"
  echo
} >> "$JOURNAL" 2>&1
CODE_PYTEST="$(grep -E '^-> code pytest : ' "$JOURNAL" | tail -1 | sed 's/.*: //')"

# --- 5. le décompte : les tests sautés ne comptent pas comme réussis --------------------------------------------------------------
read -r REUSSIS ECHOUES SAUTES < <(python3 - "$JUNIT" <<'PY'
import sys, xml.etree.ElementTree as ET
try:
    r = ET.parse(sys.argv[1]).getroot()
    s = r if r.tag == "testsuite" else r.find("testsuite")
    t, e, f, k = (int(s.get(a, 0)) for a in ("tests", "errors", "failures", "skipped"))
    print(t - e - f - k, e + f, k)
except Exception:
    print(0, -1, -1)
PY
)
if [ "$CODE" -eq 0 ]; then
  if [ "$CODE_PYTEST" != "0" ] || [ "$ECHOUES" != "0" ]; then CODE=1
  elif [ "$SAUTES" != "0" ]; then CODE=3
  fi
fi
DUREE=$(( $(date +%s) - T0 ))
{
  echo "## 3. résultat"
  echo "réussis : $REUSSIS ; échoués : $ECHOUES ; sautés : $SAUTES ; durée : ${DUREE} s"
  case "$CODE" in
    0) echo "CAMPAGNE RÉUSSIE (aucun test sauté, aucun échec, extraits reproduits)" ;;
    1) echo "CAMPAGNE EN ÉCHEC : des tests échouent" ;;
    3) echo "CAMPAGNE INCOMPLÈTE : $SAUTES test(s) sauté(s) (voir les lignes SKIPPED ci-dessus) ; un test sauté n'est pas un test réussi" ;;
    4) echo "CAMPAGNE EN ÉCHEC : les extraits de tests/donnees_ci/ ne se reproduisent pas depuis les ressources intégrales" ;;
  esac
  echo "code de sortie : $CODE"
} >> "$JOURNAL"
[ -e "$JOURNAUX/INDEX.tsv" ] || printf '# date_utc\tcommit\tarbre\treussis\techoues\tsautes\tcode\tduree\n' > "$JOURNAUX/INDEX.tsv"
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$DATE" "$COMMIT" "$ARBRE" "$REUSSIS" "$ECHOUES" "$SAUTES" "$CODE" "${DUREE}s" >> "$JOURNAUX/INDEX.tsv"
echo "journal : $JOURNAL"
tail -4 "$JOURNAL"
exit "$CODE"
