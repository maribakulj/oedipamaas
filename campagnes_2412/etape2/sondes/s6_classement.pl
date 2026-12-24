% S6 : simulation, en lecture, de la contrainte de classement par sortes disjointes (spécification § 4.3, règle C-cls) sur
% les gabarits anglais « classifieur : clé » (requêtes et([type(x, Clé), type(x, G) | ou([type(x, G1), ...])])).
% Une valeur s de la clé est exclue si, pour tout classifieur G et tout sens g de G, s et g sont sous deux sortes
% déclarées disjointes ; un couple de sortes n'est déclaré disjoint que si aucun synset n'est sous les deux (INV-S1).
:- consult(charger).
:- use_module(library(random)).
:- ensure_loaded(sortes_communes).
:- B = '/home/user/donnees/campagnes_2012/c5_suivante/etats/E11/base', atom_concat(B, '/requetes_index.qlf', Q), load_files(Q, [silent(true)]).







sens_n(W, Ss) :- findall(S, wordnet:s(S, _, W, n, _, _), S0), sort(S0, Ss).
gabarit(N, K, Gs) :-
    requetes_index:requete_compilee(N, en, gabarit, requete(N, et([type(v(x), K), G|_])), _, _, _, _),
    ( G = type(v(x), G1) -> Gs = [G1] ; G = ou(Alts), findall(Gi, member(type(v(x), Gi), Alts), Gs) ).
admis(Gs, S) :- member(G, Gs), sens_n(G, SGs), member(SG, SGs), \+ disjoints_coherents(S, SG), !.
main :-
    preparer_sortes,
    findall(N-K-Ss-Rs, ( gabarit(N, K, Gs), sens_n(K, Ss), Ss = [_,_|_], include(admis(Gs), Ss, Rs) ), Xs),
    length(Xs, T), format("gabarits anglais « classifieur : clé » dont la clé a au moins deux sens nominaux : ~d~n", [T]),
    aggregate_all(count, member(_-_-_-[_], Xs), F), aggregate_all(count, member(_-_-_-[], Xs), Z),
    aggregate_all(count, ( member(_-_-Ss-Rs, Xs), Rs = [_,_|_], length(Ss, A), length(Rs, B), B < A ), R),
    aggregate_all(count, ( member(_-_-Ss-Rs, Xs), length(Ss, A), length(Rs, A) ), O),
    format("   fixées (un sens restant) ~d ; réduites mais ouvertes ~d ; rien d'exclu ~d ; aucun sens restant ~d~n", [F, R, O, Z]),
    set_random(seed(5)), include([_-_-_-Rs]>>(Rs = [_]), Xs, Fx), random_permutation(Fx, P), premiers(20, P, Pk),
    format("~nÉchantillon (graine 5) de 20 clés fixées :~n", []),
    forall(member(N-K-Ss-[S], Pk), ( iconclass:libelle(N, en, Lb), wordnet:s(S, 1, W1, _, _, _), wordnet:lexfile(S, Lf), length(Ss, NS),
                                       format("  ~w « ~w » : ~q -> ~w (~w, ~w) sur ~d~n", [N, Lb, K, S, W1, Lf, NS]) )),
    include([_-_-_-Rs]>>(Rs == []), Xs, Zx), premiers(10, Zx, Pz),
    format("~nAucun sens restant (10 premiers) :~n", []),
    forall(member(N-K-Ss-_, Pz), ( iconclass:libelle(N, en, Lb), findall(Lf, ( member(S, Ss), wordnet:lexfile(S, Lf) ), Lfs),
                                    format("  ~w « ~w » : ~q ~w~n", [N, Lb, K, Lfs]) )),
    forall(member(Nx, ['25F23(WEASEL)', '25F37(CRANE)', '25F38(QUAIL)', '25G41(ROSE)']),
      ( member(Nx-K-Ss-Rs, Xs) -> findall(S/Lf, ( member(S, Rs), wordnet:lexfile(S, Lf) ), Lr), format("témoin ~w ~q : ~w~n", [Nx, K, Lr])
      ; format("témoin ~w : hors de la simulation~n", [Nx]) )).
premiers(K, Xs, P) :- length(Xs, L), M is min(K, L), length(P, M), append(P, _, Xs).
:- initialization((main, halt)).
