#!/bin/bash
# Mesures computationnelles du moteur (§ 4.8 du protocole du banc comparatif ; notice : MESURER_PERFORMANCES.md).
# Chronométrage : GNU time (/usr/bin/time -v) s'il existe, sinon le builtin « times » de bash (voir chrono).
# Le script lance la commande du moteur (OEDIPAMAAS_MESURE_ETAPES=1) et les outils de mesure, range tout sous --sortie, puis
# appelle agreger_mesures.pl (rapport.json, tableau.md). Il ne modifie ni la base, ni K, ni le moteur (la variante « qlf absent »
# travaille sur une copie de la base). Un seul processus lourd à la fois, sauf dans le bloc « parallele », dont c'est l'objet.
set -euo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RACINE="$(cd "$ICI/../.." && pwd)"
COMMANDE="$RACINE/oedipamaas/socle/commande.pl"

usage() {
  cat <<U
usage : mesurer_performances.sh --base BASE --k DOSSIER_K --textes TEXTES.jsonl --sortie DOSSIER [options]
  TEXTES.jsonl : un document par ligne ({"id", "texte", "langue", "genre"?}), le format de l'entrée de la commande
  --repetitions N        répétitions de chaque mesure (3 ; le protocole demande trois, la médiane est rapportée avec l'étendue)
  --blocs "B1 B2 ..."    parmi : serie parallele qlf variantes construction (défaut : "serie parallele")
  --processus "1 2 4"    nombres de processus du bloc parallele (défaut : "1 2 4")
  --max-variantes N      documents des variantes d'indexation et de cache (défaut : 3 ; le mode exhaustif est lent)
  --delai-variante S     limite de mur par document des variantes, en secondes (défaut : 600)
  --construction-base 'CMD'   la commande qui construit la base (chronométrée ; bloc construction)
  --construction-k 'CMD'      la commande qui construit K (idem)
  --tarif T --devise EUR --date-tarif AAAA-MM-JJ   le tarif d'une heure CPU de la machine de référence (paramètre ; sans lui, aucun coût)
  --precision P          la précision (§ 4.1) de la vue, pour le coût par millier de justes estimées
  --agreger-seulement DOSSIER   ne relance que l'agrégation (agreger_mesures.pl) sur un dossier de mesures existant : ni moteur, ni mesure ;
                         écrit DOSSIER/rapport.json et DOSSIER/tableau.md (les autres options sont ignorées)
  --essai                un essai court : les 3 premiers textes, une répétition
  --tolerer-charge       ne pas refuser de démarrer quand la machine est chargée (la mesure est alors marquée « machine chargée »)
  Variables transmises telles quelles à la commande (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES, OEDIPAMAAS_INDEX_PERIME, ...).
U
}

REP=3; BLOCS="serie parallele"; PROC="1 2 4"; MAXV=3; DELAIV=600; ESSAI=0; TOLERER=0
AGREGER=""
BASE=""; K=""; TEXTES=""; SORTIE=""; CBASE=""; CK=""; TARIF=""; DEVISE=""; DATE_TARIF=""; PRECISION=""
while [ $# -gt 0 ]; do
  case "$1" in
    --base) BASE="$2"; shift 2;;  --k) K="$2"; shift 2;;  --textes) TEXTES="$2"; shift 2;;  --sortie) SORTIE="$2"; shift 2;;
    --repetitions) REP="$2"; shift 2;;  --blocs) BLOCS="$2"; shift 2;;  --processus) PROC="$2"; shift 2;;
    --max-variantes) MAXV="$2"; shift 2;;  --delai-variante) DELAIV="$2"; shift 2;;
    --construction-base) CBASE="$2"; shift 2;;  --construction-k) CK="$2"; shift 2;;
    --tarif) TARIF="$2"; shift 2;;  --devise) DEVISE="$2"; shift 2;;  --date-tarif) DATE_TARIF="$2"; shift 2;;
    --precision) PRECISION="$2"; shift 2;;  --essai) ESSAI=1; shift;;  --tolerer-charge) TOLERER=1; shift;;
    --agreger-seulement) AGREGER="$2"; shift 2;;
    -h|--aide) usage; exit 0;;
    *) echo "option inconnue : $1" >&2; usage >&2; exit 2;;
  esac
done
if [ -n "$AGREGER" ]; then
  # seulement l'agrégation : le dossier doit déjà porter une série ; aucune mesure, aucun chargement du moteur
  command -v swipl >/dev/null || { echo "swipl absent" >&2; exit 2; }
  [ -d "$AGREGER/serie_r1" ] || { echo "pas de serie_r1 sous $AGREGER : rien à agréger" >&2; exit 2; }
  export LANG=C.UTF-8
  exec swipl "$ICI/agreger_mesures.pl" "$AGREGER"
fi
for v in BASE K TEXTES SORTIE; do [ -n "${!v}" ] || { echo "--${v,,} est requis" >&2; usage >&2; exit 2; }; done
[ -d "$BASE" ] || { echo "base introuvable : $BASE" >&2; exit 2; }
[ -d "$K" ] || { echo "K introuvable : $K" >&2; exit 2; }
[ -f "$TEXTES" ] || { echo "textes introuvables : $TEXTES" >&2; exit 2; }
[ ! -e "$SORTIE" ] || { echo "la sortie existe déjà (jamais écrasée) : $SORTIE" >&2; exit 2; }
command -v swipl >/dev/null || { echo "swipl absent" >&2; exit 2; }
for b in $BLOCS; do case "$b" in serie|parallele|qlf|variantes|construction) ;; *) echo "bloc inconnu : $b" >&2; exit 2;; esac; done
[ "$ESSAI" = 1 ] && REP=1
export LANG=C.UTF-8

# la charge de la machine : la mesure demande une machine sans autre charge (§ 4.8)
CHARGE="$(cut -d' ' -f1 /proc/loadavg)"
CHARGEE=0
if awk -v c="$CHARGE" 'BEGIN{exit !(c > 0.5)}'; then
  if [ "$TOLERER" = 1 ]; then CHARGEE=1; echo "attention : charge $CHARGE : la mesure sera marquée « machine chargée »" >&2
  else echo "la machine est chargée (charge à 1 minute : $CHARGE) ; --tolerer-charge pour mesurer quand même" >&2; exit 3; fi
fi

mkdir -p "$SORTIE"
if [ "$ESSAI" = 1 ]; then head -n 3 "$TEXTES" > "$SORTIE/entree.jsonl"; else cp "$TEXTES" "$SORTIE/entree.jsonl"; fi
NDOC=$(grep -c . "$SORTIE/entree.jsonl")

# la machine et les paramètres
json_str() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
MODELE="$(awk -F: '/model name/{sub(/^ /,"",$2); print $2; exit}' /proc/cpuinfo)"
MEMKB="$(awk '/MemTotal/{print $2}' /proc/meminfo)"
CONTENEUR=false; { [ -f /.dockerenv ] || grep -qE 'docker|kubepods|containerd' /proc/1/cgroup 2>/dev/null; } && CONTENEUR=true
{
  printf '{"entree": "%s", "repetitions": %s, "documents": %s, "blocs": "%s", "processus": "%s",\n' \
         "$(json_str "$SORTIE/entree.jsonl")" "$REP" "$NDOC" "$BLOCS" "$PROC"
  printf ' "machine": {"processeur": "%s", "coeurs": %s, "memoire_kb": %s, "noyau": "%s", "swipl": "%s", "conteneur_partage_possible": %s, "charge_au_depart": %s, "machine_chargee": %s, "date": "%s"}' \
         "$(json_str "$MODELE")" "$(nproc)" "$MEMKB" "$(uname -sr)" "$(swipl --version | head -1)" "$CONTENEUR" "$CHARGE" \
         "$([ $CHARGEE = 1 ] && echo true || echo false)" "$(date -u +%FT%TZ)"
  [ -n "$TARIF" ] && printf ',\n "tarif": %s, "devise": "%s", "date_tarif": "%s"' "$TARIF" "$(json_str "$DEVISE")" "$(json_str "$DATE_TARIF")"
  [ -n "$PRECISION" ] && printf ',\n "precision": %s' "$PRECISION"
  printf '}\n'
} > "$SORTIE/parametres.json"

# chrono FICHIER commande... : exécute la commande et écrit dans FICHIER le temps CPU (utilisateur, système), le temps de mur et, avec
# GNU time, le pic de mémoire résidente, au format de « /usr/bin/time -v » (lu par agreger_mesures.pl). Sans GNU time (absent de
# certains conteneurs), le CPU vient du builtin « times » du sous-shell (les processus enfants attendus) et le pic de mémoire n'est
# pas écrit : l'agrégateur le lit alors dans l'enregistrement lot_fin de la mesure par étape (VmHWM de /proc/self/status), et le dit.
chrono() {
  local f="$1"; shift
  if [ -x /usr/bin/time ]; then
    /usr/bin/time -v -o "$f" "$@"
  else
    local t0 t1 rc=0
    t0=$(date +%s.%N)
    ( "$@"; r=$?; times > "$f.times"; exit $r ) || rc=$?
    t1=$(date +%s.%N)
    awk -v a="$t0" -v b="$t1" 'function sec(x,   m, s) { split(x, p, "m"); m = p[1]; s = p[2]; sub(/s$/, "", s); return m * 60 + s }
         NR == 2 { u = sec($1); sy = sec($2) }
         END { e = b - a; h = int(e / 3600); m = int((e - 3600 * h) / 60); s = e - 3600 * h - 60 * m
               printf "\tUser time (seconds): %.3f\n\tSystem time (seconds): %.3f\n", u, sy
               printf "\tElapsed (wall clock) time (h:mm:ss or m:ss): %d:%02d:%06.3f\n", h, m, s
               printf "\tSource: builtin times de bash ; GNU time absent (pas de pic de memoire ici)\n" }' "$f.times" > "$f"
    rm -f "$f.times"
    return $rc
  fi
}

# une exécution de la commande : lancer DOSSIER ENTREE [VARIABLE=VALEUR...]
lancer() {
  local d="$1" e="$2"; shift 2
  mkdir -p "$d"
  ( export "$@"; chrono "$d/time.txt" swipl "$COMMANDE" --base "$BASE" --k "$K" --entree "$e" --sortie "$d/s.jsonl" ) \
    > "$d/stdout.txt" 2> "$d/stderr.txt"
}

for b in $BLOCS; do
  case "$b" in
    construction)
      mkdir -p "$SORTIE/construction"
      if [ -n "$CBASE" ]; then
        chrono "$SORTIE/construction/base.time.txt" bash -c "$CBASE" > "$SORTIE/construction/base.stdout.txt" 2>&1
        find "$BASE" -type f -printf '%s %p\n' > "$SORTIE/construction/base.tailles.txt"
      fi
      if [ -n "$CK" ]; then
        chrono "$SORTIE/construction/k.time.txt" bash -c "$CK" > "$SORTIE/construction/k.stdout.txt" 2>&1
        find "$K" -type f -printf '%s %p\n' > "$SORTIE/construction/k.tailles.txt"
      fi
      ;;
    serie)
      for r in $(seq 1 "$REP"); do
        echo "série, répétition $r/$REP" >&2
        lancer "$SORTIE/serie_r$r" "$SORTIE/entree.jsonl" OEDIPAMAAS_MESURE_ETAPES=1
      done
      ;;
    parallele)
      for p in $PROC; do
        [ "$p" -le "$(nproc)" ] || echo "attention : $p processus > $(nproc) coeurs" >&2
        for r in $(seq 1 "$REP"); do
          echo "parallèle : $p processus, répétition $r/$REP" >&2
          d="$SORTIE/par_$p/r$r"; mkdir -p "$d"
          for i in $(seq 0 $((p - 1))); do
            awk -v p="$p" -v i="$i" 'NF && (n++ % p) == i' "$SORTIE/entree.jsonl" > "$d/entree_$i.jsonl"
          done
          t0=$(date +%s.%N); pids=()
          for i in $(seq 0 $((p - 1))); do
            lancer "$d/proc_$i" "$d/entree_$i.jsonl" OEDIPAMAAS_MESURE_ETAPES=1 & pids+=($!)
          done
          for pid in "${pids[@]}"; do wait "$pid"; done
          t1=$(date +%s.%N)
          awk -v a="$t0" -v b="$t1" 'BEGIN{printf "%.3f\n", b - a}' > "$d/mur.txt"
        done
      done
      ;;
    qlf)
      echo "qlf absent : copie de la base sans requetes_index.qlf" >&2
      cp -a --reflink=auto "$BASE" "$SORTIE/base_sans_qlf"
      rm -f "$SORTIE/base_sans_qlf/requetes_index.qlf" "$SORTIE/base_sans_qlf/requetes_index.qlf.empreinte"
      d="$SORTIE/qlf_absent"; mkdir -p "$d"
      ( export OEDIPAMAAS_MESURE_ETAPES=1
        chrono "$d/time.txt" swipl "$COMMANDE" --base "$SORTIE/base_sans_qlf" --k "$K" --entree "$SORTIE/entree.jsonl" --sortie "$d/s.jsonl" ) \
        > "$d/stdout.txt" 2> "$d/stderr.txt"
      ;;
    variantes)
      mkdir -p "$SORTIE/variantes"
      for r in $(seq 1 "$REP"); do
        for v in "indexe:indexe:oui" "exhaustif:exhaustif:oui" "memo_non:indexe:non"; do
          nom="${v%%:*}"; reste="${v#*:}"; mode="${reste%%:*}"; memo="${reste#*:}"
          echo "variante $nom, répétition $r/$REP" >&2
          chrono "$SORTIE/variantes/${nom}_r$r.time.txt" \
            swipl "$ICI/mesurer_variantes_codage.pl" --base="$BASE" --k="$K" --entree="$SORTIE/entree.jsonl" \
                  --sortie="$SORTIE/variantes/${nom}_r$r.jsonl" --mode="$mode" --memo="$memo" --max="$MAXV" --delai-s="$DELAIV" \
            > /dev/null 2> "$SORTIE/variantes/${nom}_r$r.stderr.txt"
        done
      done
      ;;
  esac
done

# l'agrégation : seulement si la série existe (sinon rien à agréger : dit, non masqué)
if [ -d "$SORTIE/serie_r1" ]; then
  swipl "$ICI/agreger_mesures.pl" "$SORTIE"
else
  echo "pas de bloc « serie » : rien à agréger (les fichiers bruts sont dans $SORTIE)" >&2
fi
