#!/usr/bin/env bash
# Télécharge et CONTRÔLE les sources de la base intégrale du job de nuit (.github/workflows/nuit.yml).
#
#   outils/ci/telecharger_sources_nuit.sh SOURCES EPHEMERE
#
#   SOURCES    dossier que le job garde en cache : Iconclass (commit épinglé), WordNet 3.0, WOLF, modèles de Stanza ;
#   EPHEMERE   dossier que le job ne garde JAMAIS (ni cache ni artefact), comme tests.yml : modèles d'UDPipe (CC BY-NC-SA) et liens
#              morphosémantiques de Princeton (licence non vérifiée ; tests/donnees_ci/LICENCES.md).
# Demande : bash, git, curl, jq, tar, unzip, sha256sum, et python3 avec stanza 1.10.1 (pour télécharger ses modèles).
#
# Épinglage : chaque fichier d'Iconclass et de WordNet compilé, et WOLF, ont l'empreinte que la CI déclare dans
# tests/donnees_ci/MANIFESTE.json (les sources dont ses extraits sont tirés) ; le commit d'Iconclass aussi ; UDPipe et les liens
# morphosémantiques, les valeurs de .github/workflows/tests.yml (lues là, jamais recopiées) ; les modèles de Stanza,
# outils/ci/stanza_modeles.sha256. Un fichier d'une autre empreinte arrête le script : aucun repli.
set -euo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SOURCES="${1:?usage : telecharger_sources_nuit.sh SOURCES EPHEMERE}"
EPHEMERE="${2:?usage : telecharger_sources_nuit.sh SOURCES EPHEMERE}"
mkdir -p "$SOURCES" "$EPHEMERE"
SOURCES="$(cd "$SOURCES" && pwd)"
EPHEMERE="$(cd "$EPHEMERE" && pwd)"
export LC_ALL=C.UTF-8

MANIFESTE="$RACINE/tests/donnees_ci/MANIFESTE.json"
PRINCETON=https://wordnetcode.princeton.edu/3.0
# empreintes des archives, contrôlées avant toute extraction (les fichiers extraits sont contrôlés ensuite d'après le manifeste)
SHA_WNPROLOG=54f2f03e5bdf8255529c3221ac94cfb5c2a5dc5f8693948b355dde054729b68f
SHA_WORDNET=640db279c949a88f61f851dd54ebbb22d003f8b90b85267042ef85a3781d3a52
# WOLF : le paquet « omw-1.4 » de nltk_data (format .tab, celui que lit compiler_ressources.py), à un commit fixé
OMW_URL=https://raw.githubusercontent.com/nltk/nltk_data/550b6625bcef1f2abff2ff770a5a0d272c9c6b2a/packages/corpora/omw-1.4.zip
SHA_OMW=3b941e664852f3297b6040236626065796a2aaf7d7f9eec8779a3beaa1096c2d

epingle() {   # NOM : une valeur du bloc env de tests.yml
  local v
  v="$(sed -n "s/^  $1: *\([^ #]*\).*/\1/p" "$RACINE/.github/workflows/tests.yml")"
  [ -n "$v" ] && [ "$(printf '%s\n' "$v" | wc -l)" = 1 ] || { echo "sources : $1 introuvable (ou répété) dans .github/workflows/tests.yml" >&2; exit 1; }
  printf '%s' "$v"
}

conforme() { [ -f "$1" ] && echo "$2  $1" | sha256sum -c --status -; }

telecharger() {   # URL FICHIER EMPREINTE : rien si le fichier est déjà conforme ; trois essais, puis échec
  conforme "$2" "$3" && return 0
  for _ in 1 2 3; do
    if curl -sSfL --retry 3 --retry-delay 5 -o "$2" "$1" && echo "$3  $2" | sha256sum -c -; then return 0; fi
    rm -f "$2"; sleep 15
  done
  echo "sources : $1 : téléchargement ou empreinte en échec" >&2; return 1
}

controler_manifeste() {   # PREFIXE DOSSIER : les fichiers du manifeste sous PREFIXE, relatifs à DOSSIER
  local liste
  liste="$(jq -r --arg p "$1" '.sources | to_entries[] | select(.key | startswith($p)) | "\(.value.sha256)  \(.key | ltrimstr($p))"' "$MANIFESTE")"
  [ -n "$liste" ] || { echo "sources : aucune empreinte sous « $1 » dans $MANIFESTE" >&2; return 1; }
  (cd "$2" && printf '%s\n' "$liste" | sha256sum -c --quiet -)
}

# --- Iconclass, au commit du manifeste ----------------------------------------------------------------------------------
COMMIT_ICONCLASS="$(jq -r '.comptes.iconclass.commit' "$MANIFESTE")"
ICONCLASS="$SOURCES/iconclass-data"
if [ "$(git -C "$ICONCLASS" rev-parse HEAD 2>/dev/null || true)" != "$COMMIT_ICONCLASS" ]; then
  rm -rf "$ICONCLASS"; git init -q "$ICONCLASS"
  git -C "$ICONCLASS" remote add origin https://github.com/iconclass/data
  GIT_LFS_SKIP_SMUDGE=1 git -C "$ICONCLASS" fetch -q --depth 1 origin "$COMMIT_ICONCLASS"
  GIT_LFS_SKIP_SMUDGE=1 git -C "$ICONCLASS" checkout -q FETCH_HEAD
fi
test "$(git -C "$ICONCLASS" rev-parse HEAD)" = "$COMMIT_ICONCLASS"
controler_manifeste iconclass-data/ "$ICONCLASS"
echo "sources : Iconclass $COMMIT_ICONCLASS conforme au manifeste"

# --- WordNet 3.0 (édition Prolog et dict) -------------------------------------------------------------------------------
telecharger "$PRINCETON/WNprolog-3.0.tar.gz" "$SOURCES/WNprolog-3.0.tar.gz" "$SHA_WNPROLOG"
telecharger "$PRINCETON/WordNet-3.0.tar.gz" "$SOURCES/WordNet-3.0.tar.gz" "$SHA_WORDNET"
rm -rf "$SOURCES/wordnet"; mkdir -p "$SOURCES/wordnet"
tar -xzf "$SOURCES/WNprolog-3.0.tar.gz" -C "$SOURCES/wordnet"
tar -xzf "$SOURCES/WordNet-3.0.tar.gz" -C "$SOURCES/wordnet"
controler_manifeste prolog/ "$SOURCES/wordnet/prolog"
controler_manifeste WordNet-3.0/ "$SOURCES/wordnet/WordNet-3.0"
echo "sources : WordNet 3.0 conforme au manifeste"

# --- WOLF (Open Multilingual Wordnet 1.4) : le seul fichier que lit compiler_ressources.py ------------------------------
WOLF_REL=ressources/omw/omw-1.4/fra/wn-data-fra.tab
SHA_WOLF="$(jq -r --arg k "$WOLF_REL" '.sources[$k].sha256' "$MANIFESTE")"
if ! conforme "$SOURCES/$WOLF_REL" "$SHA_WOLF"; then
  telecharger "$OMW_URL" "$EPHEMERE/omw-1.4.zip" "$SHA_OMW"
  mkdir -p "$(dirname "$SOURCES/$WOLF_REL")"
  # seul ce membre est extrait, sur la sortie standard : aucun autre chemin de l'archive n'est écrit
  unzip -p "$EPHEMERE/omw-1.4.zip" omw-1.4/fra/wn-data-fra.tab > "$SOURCES/$WOLF_REL"
  rm -f "$EPHEMERE/omw-1.4.zip"
fi
echo "$SHA_WOLF  $SOURCES/$WOLF_REL" | sha256sum -c -

# --- modèles de Stanza : ceux de la base de référence -------------------------------------------------------------------
STANZA="$SOURCES/stanza"
SOMMES="$RACINE/outils/ci/stanza_modeles.sha256"
if ! (cd "$STANZA" 2>/dev/null && sha256sum -c --status "$SOMMES"); then
  rm -rf "$STANZA"; mkdir -p "$STANZA"
  python3 -c 'import sys, stanza
stanza.download("fr", model_dir=sys.argv[1], processors="tokenize,mwt,pos,lemma,depparse", verbose=False)
stanza.download("en", model_dir=sys.argv[1], processors="tokenize,pos,lemma,depparse", verbose=False)' "$STANZA"
fi
(cd "$STANZA" && sha256sum -c "$SOMMES")

# --- non gardés d'une exécution à l'autre : liens morphosémantiques et modèles d'UDPipe ----------------------------------
# chaque valeur est lue par une affectation : une valeur introuvable arrête le script avant tout téléchargement
URL_MORPHOSEM="$(epingle MORPHOSEM_URL)"
SHA_MORPHOSEM="$(epingle SHA_MORPHOSEM)"
LINDAT="$(epingle LINDAT_UD25)"
SHA_FR="$(epingle SHA_MODELE_FR)"
SHA_EN="$(epingle SHA_MODELE_EN)"
telecharger "$URL_MORPHOSEM" "$EPHEMERE/morphosemantic-links.xls" "$SHA_MORPHOSEM"
mkdir -p "$EPHEMERE/udpipe-modeles"
telecharger "$LINDAT/french-gsd-ud-2.5-191206.udpipe" "$EPHEMERE/udpipe-modeles/french-gsd-ud-2.5-191206.udpipe" "$SHA_FR"
telecharger "$LINDAT/english-ewt-ud-2.5-191206.udpipe" "$EPHEMERE/udpipe-modeles/english-ewt-ud-2.5-191206.udpipe" "$SHA_EN"
echo "sources : toutes les empreintes sont conformes"
