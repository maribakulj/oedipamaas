#!/usr/bin/env bash
# Régénère outils/ci/requirements-ci-build.txt, outils/ci/requirements-ci.txt et outils/ci/requirements-nuit.txt (versions exactes +
# empreintes SHA-256) à partir des fichiers .in du même nom.
#
#   outils/ci/regenerer_requirements_ci.sh            # écrit les fichiers .txt
#   outils/ci/regenerer_requirements_ci.sh --verifier # n'écrit rien : échoue si un fichier diffère de ce qui serait écrit
#
# Les empreintes viennent de l'API JSON de PyPI (https://pypi.org/pypi/PAQUET/VERSION/json, champ digests.sha256). On garde
# celles de ce que la CI peut installer : la distribution source (sdist), les roues « py3-none-any » et, pour les paquets
# compilés, les roues cp313 ou abi3 manylinux x86_64. Une plateforme qui n'est pas celle-là n'a donc pas de candidat : pip échoue
# (--require-hashes), il ne se rabat sur rien.
# Demande : bash, curl, jq. Aucun paquet n'est installé ni téléchargé : seules les métadonnées sont lues.
set -euo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
verifier=0
[ "${1:-}" = "--verifier" ] && verifier=1
ecart=0

# generer ENTREE SORTIE : écrit (ou, avec --verifier, compare) SORTIE à partir de ENTREE
generer() {
  local ENTREE="$1" SORTIE="$2" TMP
  TMP="$(mktemp)"
  {
    echo "# GÉNÉRÉ par outils/ci/regenerer_requirements_ci.sh à partir de $(basename "$ENTREE") : ne pas éditer à la main."
    echo "# Installation (la CI) : pip install --require-hashes --no-build-isolation -r outils/ci/$(basename "$SORTIE")"
    while IFS= read -r ligne; do
      ligne="${ligne%%#*}"; ligne="$(echo "$ligne" | xargs)"
      [ -z "$ligne" ] && continue
      nom="${ligne%%==*}"; version="${ligne##*==}"
      [ "$nom" != "$ligne" ] || { echo "ligne sans « == » : $ligne" >&2; exit 1; }
      json="$(curl -sSfL --retry 3 --retry-delay 3 "https://pypi.org/pypi/$nom/$version/json")"
      hachages="$(echo "$json" | jq -r '
        .urls[]
        | select(.yanked | not)
        | select( .packagetype == "sdist"
                  or (.filename | test("-py[23]?-none-any\\.whl$"))
                  or (.filename | test("-cp313-cp313-manylinux[^ ]*x86_64[^ ]*\\.whl$"))
                  or (.filename | test("-cp3[0-9]+-abi3-manylinux[^ ]*x86_64[^ ]*\\.whl$")) )
        | "\(.digests.sha256) \(.filename)"' | sort -k2)"
      [ -n "$hachages" ] || { echo "$nom==$version : aucun fichier utilisable par la CI" >&2; exit 1; }
      n=$(echo "$hachages" | wc -l)
      # un commentaire par ligne seule : un commentaire après la barre oblique inverse casserait la continuation de ligne
      echo "# $nom==$version : $(echo "$hachages" | cut -d' ' -f2 | paste -sd' ')"
      i=0
      while IFS=' ' read -r sha fichier; do
        i=$((i+1))
        if [ "$i" -eq 1 ]; then debut="$nom==$version"; else debut="    "; fi
        if [ "$i" -lt "$n" ]; then fin=" \\"; else fin=""; fi
        printf '%s --hash=sha256:%s%s\n' "$debut" "$sha" "$fin"
      done <<< "$hachages"
    done < "$ENTREE"
  } > "$TMP"
  if [ "$verifier" = 1 ]; then
    diff -u "$SORTIE" "$TMP" > /dev/null || { diff -u "$SORTIE" "$TMP" || true; ecart=1; }
  else
    cp "$TMP" "$SORTIE"; echo "écrit : $SORTIE"
  fi
  rm -f "$TMP"
}

generer "$ICI/requirements-ci-build.in" "$ICI/requirements-ci-build.txt"
generer "$ICI/requirements-ci.in" "$ICI/requirements-ci.txt"
generer "$ICI/requirements-nuit.in" "$ICI/requirements-nuit.txt"
if [ "$verifier" = 1 ]; then
  [ "$ecart" = 0 ] && echo "requirements-ci-build.txt, requirements-ci.txt et requirements-nuit.txt sont à jour." || { echo "ÉCART : régénérer (sans --verifier)" >&2; exit 1; }
fi
