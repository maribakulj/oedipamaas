% Q1/Q2 : un cas mixte (un atome lexical, deux atomes nom) ; historique est incomplet (sous hypothèses alors qu'une
% combinaison de L = 0 partout existe) ; rang_traduction_cumule change le témoin lexical mais pas la classe ; une politique
% qui varie sur les candidats de nom rend etablie ; le parcours « L = 0 d'abord » (simulé) rend etablie.
% Usage : swipl ce_incompletude.pl RACINE
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- initialization(main, main).
:- dynamic rangs_sens:rang_sens/6.

main :-
    current_prolog_flag(argv, [Racine|_]),
    atom_concat(Racine, '/tests/plunit/donnees_noyau04/t_harnais', H), use_module(H),
    atom_concat(Racine, '/oedipamaas/socle/preference', Pr), use_module(Pr, []),
    atom_concat(Racine, '/oedipamaas/k/cles', Cl), use_module(Cl, []),
    Fs = [att(sens(en, n, w, sa)), att(sens(en, n, w, sb)), att(exhaustif(sens(en, n, w))),
          att(sous(sa, t1)), att(sous(sb, t1)),
          att(designe(en, 'AAA', i1)), att(exhaustif(designe(en, 'AAA'))),
          att(designe(en, 'BBB', i2)), att(exhaustif(designe(en, 'BBB'))),
          att(designe(en, 'CCC', i2)), att(exhaustif(designe(en, 'CCC')))],
    t_harnais:reconstruire_k(kce, kce, complet, Fs),
    t_harnais:graphe_de(en, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3), nom(n3, e1, ccc, p_4),
                             nom(n4, e1, ddd, p_5)], G),
    F = et([type(v(x), t1), nom(v(x), ['AAA', 'BBB']), nom(v(x), ['CCC', 'DDD'])]),
    % l'index simulé : sb avant sa
    k_cles:cles_du_lemme(w, Cles),
    forall(member(C, Cles), ( assertz(rangs_sens:rang_sens(en, n, C, sb, 1, b)), assertz(rangs_sens:rang_sens(en, n, C, sa, 2, b)) )),
    assertz(preference:index_pret(rang_traduction_cumule, simule)),
    assertz(preference:politique(prefere_n2, 1, aucune)),
    assertz((preference:cle_candidat(prefere_n2, _, candidat(_, appui(O, _, _, _), _, _), K) :- ( O == n2 -> K = 0 ; K = 1 ))),
    forall(member(P, [historique, rang_traduction_cumule, prefere_n2]), lancer(kce, G, F, P)),
    t_harnais:vue_optimisee(kce, G, requete(q, F), en, V1), t_harnais:vue_de_reference(kce, G, requete(q, F), en, V2),
    ( V1 == V2 -> format("vue du moteur (historique) == vue de la référence : oui~n") ; format("vue du moteur /= référence :~n  ~q~n  ~q~n", [V1, V2]) ),
    V2 = vue(CertR, _, _, _), format("référence : ~q~n", [CertR]),
    zero_d_abord(kce, G, F).

lancer(K, G, F, Pol) :-
    satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(en), preference(Pol), budget(inf)], resultat(St, Els, Cpl)),
    format("~w : ~w (~w)~n", [Pol, St, Cpl]),
    forall(( member(P, Els), P = preuve(_, _, _, _, Js, Hs) ),
           ( verificateur:verifier(K, G, requete(q, F), en, P, V),
             findall(At-O-L, ( member(j(_, At, appui(O, _, _, L)), Js) ), Ap),
             format("   appuis ~q~n   hypotheses ~q~n   verificateur ~q~n", [Ap, Hs, V]) )).

% le critère « L = 0 d'abord » : la première combinaison, dans l'ordre historique, parmi celles de L = 0 partout
zero_d_abord(K, G, F) :-
    Opts = [langue_requete(en), preference(historique)],
    satisfaction:avec_session(K, Opts, user:in_temporary_module(M, satisfaction:charger(M, G), user:zda(K, M, F, Opts))).
zda(K, M, F, Opts) :-
    satisfaction:poser_langues(M, Opts), satisfaction:poser_preference(M, Opts),
    satisfaction:vue(K, M, F, [budget(inf)], vue(Cert, _, _, _)),
    forall(member(cert(Cl, S, Sel), Cert),
           ( findall(A, ( member(_-A, Sel), requetes:atome(A) ), As),
             satisfaction:hyps_contraintes(K, M, S, Sel, Hc), satisfaction:entites_citees(K, M, S, Sel, Es),
             satisfaction:classes_distinctes(K, M, S, Sel, Ds),
             maplist(satisfaction:candidats_d_atome(K, M, S), As, Css),
             maplist([Ai-Cs, Ai-Cs0]>>include([(L-_)-_]>>( L =:= 0 ), Cs, Cs0), Css, Css0),
             (   Hc == [], once(( satisfaction:choix_conjoint(K, M, Css0, [], Hc, Es, Ch), \+ satisfaction:inc6_violee(K, M, Ch, Hc, Ds) ))
             ->  findall(O, member(r(_, appui(O, _, _, _), _), Ch), Os),
                 format("L = 0 d'abord (simulé) : classe vraie, occurrences ~q ; classe historique ~q~n", [Os, Cl])
             ;   format("L = 0 d'abord (simulé) : aucune combinaison de L = 0 ; classe historique ~q~n", [Cl])
             ) )).
