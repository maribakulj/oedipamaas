#!/usr/bin/env bash
# Contrôle que l'environnement EFFECTIF est celui que déclarent outils/ci/versions.conf et outils/ci/requirements-ci.txt.
# Sort en erreur (code 1) à la première différence ; ne corrige rien, ne se replie sur rien.
#
#   outils/ci/verifier_versions.sh                 # mode référence (le défaut) : SWI-Prolog doit être EXACTEMENT SWIPL_VERSION
#   outils/ci/verifier_versions.sh --reference     # idem
#   outils/ci/verifier_versions.sh --compat        # job de compatibilité : SWI-Prolog est libre (c'est ce qu'on mesure) et
#                                                  # est seulement relevé ; Python, les paquets pip et la cohérence
#                                                  # janus_swi / swipl restent contrôlés strictement
#   options : --provenance  exige la marque laissée par outils/ci/installer_swipl.sh (mode référence seulement)
#             --installation  « installation de développement » : les paquets pip épinglés ne sont pas exigés
#                               (poste local qui n'a pas installé requirements-ci.txt) ; SWI-Prolog et Python le sont
#
# Ce qui est contrôlé :
#   1. la version de SWI-Prolog (drapeau version_data) = SWIPL_VERSION            (mode référence seulement) ;
#   2. la provenance : la marque d'installer_swipl.sh porte l'empreinte SHA-256 de SWIPL_SHA256 (--provenance) ;
#   3. la version de Python = PYTHON_VERSION ;
#   4. chaque paquet de  à la version exacte ;  pip check ne signale rien ;
#   5. janus_swi s'importe (sans quoi les tests qui l'exigent seraient SAUTÉS par pytest.importorskip, sans erreur) et il charge
#      le MÊME SWI-Prolog que `swipl` (même version, même dossier d'installation) ;
#   6. les bibliothèques de SWI-Prolog que le moteur charge se chargent (une dépendance de compilation absente les fait
#      disparaître en silence à la compilation).
# Demande : bash, swipl et python dans le PATH. Rien n'est installé ni modifié.
set -euo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mode=reference; provenance=0; installation=0
for a in "$@"; do
  case "$a" in
    --reference) mode=reference ;;
    --compat) mode=compat ;;
    --provenance) provenance=1 ;;
    --installation) installation=1 ;;
    *) echo "option inconnue : $a" >&2; exit 2 ;;
  esac
done

# shellcheck source=versions.conf
. "$ICI/versions.conf"
PYTHON="${PYTHON:-python}"
echec=0
rapport=""
ligne() { rapport+="| $1 | $2 | $3 | $4 |"$'\n'; printf '%-26s attendu=%-14s effectif=%-14s %s\n' "$1" "$2" "$3" "$4"; }
ko() { echec=1; }

# 1. SWI-Prolog
swipl_effectif="$(swipl -g "current_prolog_flag(version_data,swi(A,B,C,_)),format('~d.~d.~d',[A,B,C])" -t halt)"
swipl_home="$(swipl -g "current_prolog_flag(home,H),format('~w',[H])" -t halt)"
if [ "$mode" = reference ]; then
  if [ "$swipl_effectif" = "$SWIPL_VERSION" ]; then ligne "SWI-Prolog" "$SWIPL_VERSION" "$swipl_effectif" "ok"
  else ligne "SWI-Prolog" "$SWIPL_VERSION" "$swipl_effectif" "DIFFÈRE"; ko; fi
else
  ligne "SWI-Prolog (compat)" "libre" "$swipl_effectif" "relevé, non contrôlé"
fi

# 2. Provenance
if [ "$provenance" = 1 ] && [ "$mode" = reference ]; then
  marque="$swipl_home/../../.oedipamaas-swipl-source"
  if [ -f "$marque" ] && [ "$(sed -n 's/^sha256=//p' "$marque")" = "$SWIPL_SHA256" ] \
     && [ "$(sed -n 's/^version=//p' "$marque")" = "$SWIPL_VERSION" ]; then
    ligne "provenance SWI-Prolog" "${SWIPL_SHA256:0:12}…" "${SWIPL_SHA256:0:12}…" "ok (compilé depuis l'archive contrôlée)"
  else
    ligne "provenance SWI-Prolog" "${SWIPL_SHA256:0:12}…" "absente ou autre" "DIFFÈRE (marque : $marque)"; ko
  fi
fi

# 3. Python
python_effectif="$("$PYTHON" -c 'import platform; print(platform.python_version())')"
if [ "$python_effectif" = "$PYTHON_VERSION" ]; then ligne "Python" "$PYTHON_VERSION" "$python_effectif" "ok"
else ligne "Python" "$PYTHON_VERSION" "$python_effectif" "DIFFÈRE"; ko; fi

# 4. Paquets pip
if [ "$installation" = 0 ]; then
  while IFS= read -r l; do
    nom="${l%%==*}"; version="$(echo "${l##*==}" | cut -d' ' -f1)"
    effectif="$("$PYTHON" -I -c 'import sys; from importlib.metadata import version, PackageNotFoundError
try: print(version(sys.argv[1]))
except PackageNotFoundError: print("ABSENT")' "$nom")"
    if [ "$effectif" = "$version" ]; then ligne "pip $nom" "$version" "$effectif" "ok"
    else ligne "pip $nom" "$version" "$effectif" "DIFFÈRE"; ko; fi
  done < <(grep -hE '^[A-Za-z0-9_.-]+==' "$ICI/requirements-ci-build.txt" "$ICI/requirements-ci.txt")
  if pip_check="$("$PYTHON" -m pip check 2>&1)"; then ligne "pip check" "aucun conflit" "aucun conflit" "ok"
  else ligne "pip check" "aucun conflit" "conflit" "DIFFÈRE : $pip_check"; ko; fi
fi

# 5. janus_swi charge le même SWI-Prolog que swipl (la version ET la bibliothèque libswipl effectivement chargée : janus_swi
#    est compilé contre un SWI-Prolog donné ; à l'exécution il prend le dossier d'installation de `swipl` du PATH, mais la
#    bibliothèque libswipl.so de celui contre lequel il a été compilé)
janus="$("$PYTHON" -I -c '
import sys, os
try:
    import janus_swi as j
except Exception as e:
    print("IMPORT-ECHEC", type(e).__name__, e); sys.exit(0)
r = j.query_once("current_prolog_flag(version_data, swi(A,B,C,_)), current_prolog_flag(home, H), format(atom(V), \"~d.~d.~d\", [A,B,C])")
lib = ""
for l in open("/proc/self/maps"):
    if "libswipl.so" in l:
        lib = os.path.realpath(l.split()[-1]); break
print("OK", r["V"], r["H"], lib)
' 2>&1 | tail -1)"
case "$janus" in
  "OK "*)
    jv="$(echo "$janus" | cut -d' ' -f2)"; jh="$(echo "$janus" | cut -d' ' -f3)"; jl="$(echo "$janus" | cut -d' ' -f4-)"
    home_reel="$(readlink -f "$swipl_home")"
    if [ "$jv" = "$swipl_effectif" ] && [ "$(readlink -f "$jh")" = "$home_reel" ] && [ "${jl#"$home_reel"/}" != "$jl" ]; then
      ligne "janus_swi ↔ swipl" "$swipl_effectif" "$jv" "ok (même installation : $home_reel)"
    else
      ligne "janus_swi ↔ swipl" "$swipl_effectif ($home_reel)" "$jv ($jh ; lib $jl)" "DIFFÈRE : janus_swi charge un autre SWI-Prolog"; ko
    fi ;;
  *) ligne "janus_swi ↔ swipl" "importable" "$janus" "DIFFÈRE"; ko ;;
esac

# 6. Bibliothèques que le moteur charge
manquantes="$(swipl -g "forall(member(L,[plunit,json,process,filesex,crypto,pcre,sha,unicode,time,readutil,yall,random,semweb/turtle,semweb/rdf_ntriples,optparse,dcg/basics]), (catch(use_module(library(L)),_,fail) -> true ; format('~w ',[L]))), nl" -t halt 2>/dev/null | tr -d '\n')"
if [ -z "$manquantes" ]; then ligne "bibliothèques de swipl" "toutes" "toutes" "ok"
else ligne "bibliothèques de swipl" "toutes" "manquent : $manquantes" "DIFFÈRE"; ko; fi

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### Versions effectives (mode $mode)"
    echo
    echo "| Élément | Attendu | Effectif | Verdict |"
    echo "|---|---|---|---|"
    printf '%s' "$rapport"
  } >> "$GITHUB_STEP_SUMMARY"
fi

if [ "$echec" -ne 0 ]; then
  echo "ÉCHEC : l'environnement effectif diffère de celui que déclarent versions.conf et requirements-ci.txt." >&2
  exit 1
fi
echo "Versions conformes (mode $mode)."
