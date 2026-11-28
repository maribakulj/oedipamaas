#!/bin/bash
# test_erreurs.sh : montre comment les lecteurs SWI signalent (ou non) une erreur de syntaxe
# et un octet UTF-8 invalide, sur de minuscules fichiers fabriqués dans un dossier temporaire.
set -eu
ICI="$(cd "$(dirname "$0")" && pwd)"
export LC_ALL=C.UTF-8
T="$(mktemp -d)"
{ printf '@prefix fra: <http://kaiko.getalp.org/dbnary/fra/> .\n@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .\n'
  printf 'fra:t1 rdfs:label "caf\xe9 invalide"@fr .\nfra:t2 rdfs:label "ok"@fr .\n'
  printf 'fra:t3 rdfs:label "sans point final"@fr\nfra:t4 rdfs:label "apres"@fr .\n'; } > "$T/t.ttl"
printf '<http://a/s> <http://a/p> "caf\xe9" .\nceci est invalide\n<http://a/s2> <http://a/p> "ok" .\n' > "$T/t.nt"
cat > "$T/t.pl" <<EOP
:- use_module(library(semweb/turtle)).
:- use_module(library(semweb/rdf_ntriples)).
:- use_module('$ICI/commun').
:- initialization(main,main).
main([F,Fmt]) :- ouvrir_source(fichier(F),In,Fe),
  ( Fmt == ttl -> rdf_process_turtle(In, cb, [base_uri('http://x/'), error_count(E)])
  ; rdf_process_ntriples(In, cb, [error_count(E)]) ),
  fermer_source(Fe), format("RES\terror_count\t~w~n",[E]), rapporter_messages.
cb(Ts,_) :- forall(member(rdf(_,_,O),Ts), (O=literal(_) -> (print(O),nl) ; true)).
EOP
echo "== Turtle"; swipl -q "$T/t.pl" -- "$T/t.ttl" ttl </dev/null 2>&1 | cut -c1-200
echo "== N-Triples"; swipl -q "$T/t.pl" -- "$T/t.nt" nt </dev/null 2>&1 | cut -c1-200
rm -r "$T"
