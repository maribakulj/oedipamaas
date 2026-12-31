#!/usr/bin/env bash
# Une passe plunit du job de nuit (.github/workflows/nuit.yml), et le constat qu'elle a tourné JUSQU'AU BOUT.
#
#   outils/ci/passe_plunit.sh JOURNAL.log [options de pytest...]
#
# Écrit « terminee=oui » dans GITHUB_OUTPUT seulement si pytest a rendu 0 (tout passe) ou 1 (des tests échouent) ET que le journal
# porte son bilan. Interruption (2), erreur interne (3), usage (4), rien de collecté (5), processus tué : rien n'est écrit, et le
# workflow ne pose pas le marqueur du commit, qui sera rejoué. Rend le code de pytest (1 si pytest rend 0 sans bilan).
set -euo pipefail

journal="${1:?usage : passe_plunit.sh JOURNAL.log [options de pytest...]}"
shift
set +e
python -m pytest tests/test_plunit.py -v -rfEw "$@" 2>&1 | tee "$journal"
statuts=("${PIPESTATUS[@]}")
set -e
[ "${statuts[1]}" = 0 ] || { echo "passe plunit : journal $journal non écrit" >&2; exit 1; }
rc="${statuts[0]}"

if { [ "$rc" = 0 ] || [ "$rc" = 1 ]; } && grep -qE '^=+ .*[0-9]+ (passed|failed).* in [0-9.]+s.*=+$' "$journal"; then
  echo "terminee=oui" >> "${GITHUB_OUTPUT:?}"
else
  echo "passe plunit : les tests n'ont pas tourné jusqu'au bout (code $rc) : ce commit sera rejoué" >&2
  [ "$rc" != 0 ] || rc=1
fi
exit "$rc"
