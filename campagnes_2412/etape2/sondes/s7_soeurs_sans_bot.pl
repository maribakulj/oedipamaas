% Variante de S7 : sans ⊥ (un mot sans sens a un domaine vide) et sans INV-S2 ; la première exécution de la sonde.
% S7 : simulation, en lecture, de la propagation par l'en-tête partagé des sœurs (spécification § 4.4, règle C-soeurs) sur
% les gabarits anglais. Les sœurs P(CLÉ) dont le libellé est « <libellé de P> : clé » partagent les points de l'en-tête
% (les classifieurs G du libellé de P). Contrainte de chaque sœur c : il existe un classifieur G_j tel que
% non Disj(q_c, q_Gj). Filtrage par consistance d'arc jusqu'au point fixe, puis témoin (une affectation complète).
:- consult(charger).
:- use_module(library(random)).
:- B = '/home/user/donnees/campagnes_2012/c5_suivante/etats/E11/base', atom_concat(B, '/requetes_index.qlf', Q), load_files(Q, [silent(true)]).
:- ensure_loaded(sortes_communes).
sens_n(W, Ss) :- findall(S, wordnet:s(S, _, W, n, _, _), S0), sort(S0, Ss).
gabarit(N, K, Gs) :-
    requetes_index:requete_compilee(N, en, gabarit, requete(N, et([type(v(x), K), G|_])), _, _, _, _),
    ( G = type(v(x), G1) -> Gs = [G1] ; G = ou(Alts), findall(Gi, member(type(v(x), Gi), Alts), Gs) ).
parent_gab(N, P) :- sub_atom(N, B, _, _, '('), !, sub_atom(N, 0, B, _, P).
herite(N, P) :- iconclass:libelle(P, en, LP), iconclass:libelle(N, en, LN), atom_concat(LP, ': ', Pre), sub_atom(LN, 0, _, _, Pre).
famille(P, Gs, Cs) :-
    setof(N-K, Gs0^( gabarit(N, K, Gs0), parent_gab(N, P), herite(N, P), Gs0 = Gs ), Cs).
compatible(bot, _) :- !.
compatible(_, bot) :- !.
compatible(S, H) :- \+ disjoints(S, H).
% un mot sans sens nominal dans WordNet : son domaine est {⊥} (INTERPRETATIONS § 3.2), compatible avec tout
dom(W, D) :- sens_n(W, D0), ( D = D0 ).
ac(Hs0, Cs0, Hs, Cs) :-
    maplist([N-D0, N-D]>>include([S]>>( member(_-DH, Hs0), member(H, DH), compatible(S, H) ), D0, D), Cs0, Cs1),
    maplist([G-DH0, G-DH]>>include([H]>>forall(member(_-DC, Cs1), ( member(S, DC), ( compatible(S, H) ; member(G2-DH2, Hs0), G2 \== G, member(H2, DH2), compatible(S, H2) ) )), DH0, DH), Hs0, Hs1),
    (   Hs1 == Hs0, Cs1 == Cs0 -> Hs = Hs1, Cs = Cs1 ; ac(Hs1, Cs1, Hs, Cs) ).
temoin(Hs, Cs) :- maplist([_-DH, H]>>member(H, DH), Hs, Aff), forall(member(_-DC, Cs), ( member(S, DC), member(H, Aff), compatible(S, H) )), !.
main :-
    preparer_sortes,
    findall(P-Gs-Cs, famille(P, Gs, Cs), Fs), length(Fs, NF),
    aggregate_all(count, ( member(_-_-Cs, Fs), member(_, Cs) ), NC),
    format("familles de gabarits à en-tête hérité : ~d ; sœurs : ~d~n", [NF, NC]),
    findall(R, ( member(P-Gs-Cs, Fs),
                 maplist([G, G-D]>>dom(G, D), Gs, Hs0),
                 maplist([N-K, N-D]>>dom(K, D), Cs, Cs0),
                 ac(Hs0, Cs0, Hs, Csf),
                 ( temoin(Hs, Csf) -> T = oui ; T = non ),
                 member(N-D0, Cs0), memberchk(N-D, Csf), length(D0, A), length(D, B), A >= 2,
                 R = r(P, N, A, B, D, T) ), Rs),
    length(Rs, NR), format("clés à au moins deux sens nominaux : ~d~n", [NR]),
    aggregate_all(count, member(r(_, _, _, 1, _, oui), Rs), F),
    aggregate_all(count, ( member(r(_, _, A, B, _, oui), Rs), B >= 2, B < A ), Rd),
    aggregate_all(count, ( member(r(_, _, A, A, _, oui), Rs) ), O),
    aggregate_all(count, member(r(_, _, _, _, _, non), Rs), Z),
    format("   fixées ~d ; réduites, ouvertes ~d ; rien d'exclu ~d ; famille sans témoin (contradiction) ~d~n", [F, Rd, O, Z]),
    forall(member(Nx, ['25F23(WEASEL)', '25F38(QUAIL)', '25F37(CRANE)']),
      ( member(r(_, Nx, A, B, D, T), Rs) -> findall(S/Lf, ( member(S, D), wordnet:lexfile(S, Lf) ), L), format("témoin ~w : ~d -> ~d ~w (témoin ~w)~n", [Nx, A, B, L, T])
      ; format("témoin ~w : hors de la simulation~n", [Nx]) )),
    set_random(seed(3)), include([r(_, _, _, 1, _, oui)]>>true, Rs, Fx), random_permutation(Fx, Pm), premiers(20, Pm, Pk),
    format("~nÉchantillon (graine 3) de 20 clés fixées :~n", []),
    forall(member(r(_, N, A, _, [S], _), Pk), ( iconclass:libelle(N, en, Lb), wordnet:s(S, 1, W1, _, _, _), wordnet:lexfile(S, Lf),
                                                 format("  ~w « ~w » -> ~w (~w, ~w) sur ~d~n", [N, Lb, S, W1, Lf, A]) )),
    format("~nFamilles sans témoin :~n", []),
    forall(( member(P-Gs-Cs, Fs), once(member(r(P, _, _, _, _, non), Rs)) ),
      ( maplist([G, G-D]>>dom(G, D), Gs, H0), maplist([N-K, N-D]>>dom(K, D), Cs, C0),
        forall(( member(N-D, C0), \+ ( member(S, D), member(_-DH, H0), member(H, DH), compatible(S, H) ) ),
               ( memberchk(N-K, Cs), findall(Lf, ( member(S, D), wordnet:lexfile(S, Lf) ), Lfs), format("    clé sans appui ~w ~q ~w~n", [N, K, Lfs]) )) )),
    forall(( member(P-Gs-_, Fs), once(member(r(P, _, _, _, _, non), Rs)) ), format("  ~w ~w~n", [P, Gs])).
premiers(K, Xs, P) :- length(Xs, L), M is min(K, L), length(P, M), append(P, _, Xs).
:- initialization((main, halt)).
