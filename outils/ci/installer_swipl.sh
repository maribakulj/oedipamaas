#!/usr/bin/env bash
# Compile et installe la version de SWI-Prolog déclarée par outils/ci/versions.conf (SWIPL_VERSION) depuis l'ARCHIVE OFFICIELLE
# DES SOURCES, dont l'empreinte SHA-256 est contrôlée avant toute extraction. Le même script sert à la CI et au poste de
# développement : le PPA retire les anciennes versions, il ne permet donc pas de retrouver une version donnée.
#
#   outils/ci/installer_swipl.sh PREFIXE            # installe dans PREFIXE (bin/swipl, lib/swipl/...)
#   export PATH="PREFIXE/bin:$PATH"                 # puis swipl est la version déclarée
#
# Dépendances de compilation (paquets Ubuntu, non épinglés : voir docs/INSTALLATION.md) :
#   sudo apt-get install -y cmake ninja-build gcc g++ pkg-config m4 libgmp-dev libssl-dev libpcre2-dev zlib1g-dev \
#        libutf8proc-dev libncurses-dev libedit-dev libyaml-dev libdb-dev libarchive-dev
# Sans libutf8proc-dev, library(unicode) n'est PAS compilée (cmake continue sans le dire) : le script le détecte à la fin et
# échoue, il ne livre pas un SWI-Prolog amputé.
#
# Idempotent : si PREFIXE porte déjà la marque de cette version, de cette empreinte et de cette recette, il ne fait rien.
# Les paquets graphiques, Java, ODBC et l'interface Python de SWI-Prolog (library(janus), l'autre sens de Janus) ne sont pas
# compilés : le moteur n'utilise que le paquet Python janus-swi, qui appelle SWI-Prolog (voir requirements-ci.txt).
set -euo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=versions.conf
. "$ICI/versions.conf"
PREFIXE="${1:?usage : installer_swipl.sh PREFIXE}"
mkdir -p "$PREFIXE"
PREFIXE="$(cd "$PREFIXE" && pwd)"
MARQUE="$PREFIXE/.oedipamaas-swipl-source"
ATTENDU="version=$SWIPL_VERSION
sha256=$SWIPL_SHA256
recette=$SWIPL_RECETTE"

if [ -f "$MARQUE" ] && [ "$(cat "$MARQUE")" = "$ATTENDU" ] && [ -x "$PREFIXE/bin/swipl" ]; then
  echo "SWI-Prolog $SWIPL_VERSION déjà installé dans $PREFIXE (marque conforme)."
  exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
archive="$TMP/swipl-$SWIPL_VERSION.tar.gz"

for essai in 1 2 3; do
  if curl -sSfL --retry 3 --retry-delay 5 -o "$archive" "$SWIPL_URL" && echo "$SWIPL_SHA256  $archive" | sha256sum -c - >/dev/null; then
    break
  fi
  rm -f "$archive"
  if [ "$essai" = 3 ]; then
    echo "archive $SWIPL_URL : téléchargement ou empreinte en échec (jamais de source non contrôlée)" >&2; exit 1
  fi
  sleep 15
done

tar -xzf "$archive" -C "$TMP"
SRC="$TMP/swipl-$SWIPL_VERSION"
[ -d "$SRC" ] || { echo "l'archive ne contient pas swipl-$SWIPL_VERSION/" >&2; exit 1; }

# Jamais un mélange de deux installations, et jamais d'effacement dans un dossier qui n'est pas le nôtre (PREFIXE=/usr, par exemple).
if [ -f "$MARQUE" ]; then
  rm -rf "$PREFIXE/bin" "$PREFIXE/lib" "$PREFIXE/share" "$MARQUE"
elif [ -n "$(ls -A "$PREFIXE")" ]; then
  echo "$PREFIXE n'est pas vide et ne porte pas la marque de ce script : refus d'y installer (choisir un dossier neuf)." >&2; exit 1
fi
cmake -S "$SRC" -B "$TMP/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$PREFIXE" \
  -DSWIPL_PACKAGES_X=OFF -DSWIPL_PACKAGES_GUI=OFF -DSWIPL_PACKAGES_JAVA=OFF -DSWIPL_PACKAGES_ODBC=OFF \
  -DSWIPL_PACKAGES_PYTHON=OFF -DINSTALL_DOCUMENTATION=OFF > "$TMP/cmake.log" 2>&1 \
  || { tail -40 "$TMP/cmake.log" >&2; echo "cmake : échec" >&2; exit 1; }
cmake --build "$TMP/build" > "$TMP/ninja.log" 2>&1 || { tail -40 "$TMP/ninja.log" >&2; echo "compilation : échec" >&2; exit 1; }
cmake --install "$TMP/build" > "$TMP/install.log" 2>&1 || { tail -40 "$TMP/install.log" >&2; echo "installation : échec" >&2; exit 1; }

# Contrôles : la version, puis les bibliothèques que le moteur charge (aucun repli silencieux si un paquet n'a pas été compilé).
version="$("$PREFIXE/bin/swipl" -g "current_prolog_flag(version_data,swi(A,B,C,_)),format('~d.~d.~d',[A,B,C])" -t halt)"
[ "$version" = "$SWIPL_VERSION" ] || { echo "version installée $version, attendue $SWIPL_VERSION" >&2; exit 1; }
manquantes="$("$PREFIXE/bin/swipl" -g "forall(member(L,[plunit,json,process,filesex,crypto,pcre,sha,unicode,time,readutil,yall,random,semweb/turtle,semweb/rdf_ntriples,optparse,dcg/basics]), (catch(use_module(library(L)),_,fail) -> true ; format('~w ',[L]))), nl" -t halt 2>/dev/null | tr -d '\n')"
[ -z "$manquantes" ] || { echo "bibliothèques non compilées : $manquantes (dépendance de compilation absente ?)" >&2; grep -iE "not found|could not find" "$TMP/cmake.log" | grep -v "Looking for" >&2 || true; exit 1; }

printf '%s\n' "$ATTENDU" > "$MARQUE"
echo "SWI-Prolog $version installé dans $PREFIXE (source : $SWIPL_URL, SHA-256 contrôlé)."
