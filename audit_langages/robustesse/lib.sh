# Bibliothèque commune des reproductions de robustesse (lecture seule sur le pilote ; tout est écrit sous $WORK).
#   PILOTE : dossier du pilote (par défaut l'original, lu seulement) ; WORK : dossier de travail (par défaut un dossier neuf).
export LANG=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
ICI=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
PILOTE=${PILOTE:-/home/user/donnees/audit_langages/experience}
WORK=${WORK:-$(mktemp -d)}; mkdir -p "$WORK"
PY="python3 -I $PILOTE/py/construire_k.py"
PL="swipl $PILOTE/pl/construire_k.pl"
SAIN_K=$PILOTE/mutants/s400/M00_sain.tsv
PIVOT_S400=$PILOTE/echantillon/s400/wn30_ids.txt

# exec_ : lance une commande, affiche code de sortie, stdout (12 lignes max), stderr (4 lignes max)
exec_() {
  local out err rc; out=$(mktemp -p "$WORK"); err=$(mktemp -p "$WORK")
  "$@" >"$out" 2>"$err"; rc=$?
  echo "    rc=$rc  stdout=$(wc -l <"$out") lignes"
  head -12 "$out" | sed 's/^/    | /'
  [ -s "$err" ] && { echo "    stderr ($(wc -l <"$err") lignes ; dernière(s) :"; tail -2 "$err" | cut -c1-230 | sed "s|$PILOTE|\$PILOTE|g; s/^/    ! /"; }
  return 0
}
# les deux langages sur une même commande : both construire DIR OUT ; both controler K PIVOT ; both compiler K PIVOT OUT
both() {
  local cmd=$1; shift
  echo "  [Python] $cmd"; exec_ $PY "$cmd" "$@"
  echo "  [Prolog] $cmd"; exec_ $PL "$cmd" "$@"
}
# construire avec sorties dans des fichiers distincts par langage
construire_deux() {  # DIR PREFIXE
  echo "  [Python] construire"; rm -f "$2.py.tsv"; exec_ $PY construire "$1" "$2.py.tsv"
  echo "  [Prolog] construire"; rm -f "$2.pl.tsv"; exec_ $PL construire "$1" "$2.pl.tsv"
  for l in py pl; do
    if [ -f "$2.$l.tsv" ]; then echo "  K($l): $(wc -l <"$2.$l.tsv") lignes, sha256=$(sha256sum <"$2.$l.tsv" | cut -c1-12)"; else echo "  K($l): aucun fichier écrit"; fi
  done
  [ -f "$2.py.tsv" ] && [ -f "$2.pl.tsv" ] && { cmp -s "$2.py.tsv" "$2.pl.tsv" && echo "  K identiques" || echo "  K DIFFERENTS"; }
  return 0
}
controler_deux() {  # K [PIVOT]
  local piv=${2:-$ECH/wn30_ids.txt}
  echo "  [Python] controler"; exec_ $PY controler "$1" "$piv"
  echo "  [Prolog] controler"; exec_ $PL controler "$1" "$piv"
}
# mini-échantillon synthétique (4 lignes WOLF, 2 SYNSET WoNeF, pivot de 4 identifiants) : $ECH
mini_echantillon() {  # DIR
  ECH=$1; mkdir -p "$ECH"
  printf '00001740-n\tfra:lemma\tchose\n00001740-n\tfra:lemma\tentité\n00001930-n\tfra:lemma\tobjet\n' > "$ECH/wolf.tab"
  cat > "$ECH/wonef.xml" <<'X'
<?xml version="1.0" encoding="UTF-8"?>
<WN>
<SYNSET><ID>eng-30-00001740-n</ID><SYNONYM><LITERAL lnote="wonef-uniq(1)">chose</LITERAL><LITERAL lnote="wonef-uniq(1)">être</LITERAL></SYNONYM><POS>n</POS></SYNSET>
<SYNSET><ID>eng-30-00001930-n</ID><SYNONYM><LITERAL lnote="wonef-monosemous(1)">_EMPTY_</LITERAL></SYNONYM><POS>n</POS></SYNSET>
</WN>
X
  printf '00001740-n\n00001930-n\n00002137-n\n00003553-n\n' > "$ECH/wn30_ids.txt"
  cat > "$ECH/MANIFESTE.json" <<'X'
{"entrees": {"wolf_sha256": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
 "wonef_sha256": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
 "wordnet_sha256_noun_verb_adj_adv_concatenes": "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"}}
X
}
titre() { echo; echo "=== $* ==="; }
