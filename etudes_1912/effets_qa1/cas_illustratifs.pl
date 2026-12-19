:- encoding(utf8).
% Cas illustratifs des effets de Q-A1 (a) : detail du resultat du noyau (APRES, complet), de la preuve, de C_E et de K moins.
%   LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g main -t halt cas_illustratifs.pl -- RACINE DOSSIER_K > sorties/cas_illustratifs.txt
:- consult(mesure_requetes).
:- use_module(critere_b5).

cas(b, fr, fr, ['GONTRAN', 'IVON']).
cas(b, en, en, ['HILDEGARDE', 'IVON']).
cas(c, fr, fr, ['CADOC', 'DAGOBERT']).
cas(c, en, en, ['HILDEGARDE', 'IVON']).
cas(d, fr, fr, ['CADOC', 'DAGOBERT']).
cas(e, fr, fr, ['CADOC', 'DAGOBERT']).
cas(e, en, en, ['HILDEGARDE', 'IVON']).
cas(c, fr, fr, ['ALDOVRAND', 'BERENGUER']).

detail(Forme, LT, LQ, Cles) :-
    forme(Forme, Cles, G0, F), graphe(LT, G0, G), Q = requete(q, F),
    format("=== forme ~w ~w-~w ~w~n  graphe : ~q~n  requete : ~q~n", [Forme, LT, LQ, Cles, G0, F]),
    forall(member(K, [connaissances_k, kmoins]),
       (   satisfaction:oublier_tables,
           satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(St, Els, Cpl)),
           format("  [~w] statut ~w (~w)~n", [K, St, Cpl]),
           forall(member(E, Els),
                  (   E = preuve(_, _, _, S, Js, Hs)
                  ->  format("    preuve : sigma ~q~n      hypotheses ~q~n", [S, Hs]),
                      forall(member(j(_, At, Ap), Js), ( Ap = appui(O, _, _, Lien) -> format("      appui ~q (~q) lien ~q~n", [At, O, Lien]) ; format("      ~q ~q~n", [At, Ap]) )),
                      ( K == connaissances_k -> critere_b5:critere_b5(connaissances_k, E, Cr), format("      critere_b5 : ~q~n", [Cr]) ; true )
                  ;   format("    element : ~q~n", [E]) ))
       )).

main :-
    current_prolog_flag(argv, [Racine, DossierK]),
    charger_noyau(Racine), connaissances_k:charger(DossierK), installer_kmoins,
    forall(cas(F, LT, LQ, C), detail(F, LT, LQ, C)).
