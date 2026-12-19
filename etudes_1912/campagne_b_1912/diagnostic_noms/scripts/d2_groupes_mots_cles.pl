/*  D2 (règle R-K) : notations d'individu dont les mots clés « Nom (St) » désignent PLUSIEURS personnes dans une même langue (au moins deux noms de tête sans
    mot commun de 4 lettres) : notations de groupe (« FOURTEEN HOLY HELPERS »), de paire (« COSMAS & DAMIAN »), de scène avec co-participants. Leurs noms de mots clés sont
    ceux des MEMBRES, pas du référent. Sortie : notation, nb_noms_par_langue, noms (en ; fr).  swipl d2_groupes_mots_cles.pl BASE SORTIE.tsv   */
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(noms_propres)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(error)).
main([Base, Sortie]) :-
    atom_concat(Base, '/iconclass.qlf', Q), load_files(Q, [redefine_module(true)]),
    findall(N, iconclass:n(N), Ns0), sort(Ns0, Ns), nb_setval(g, 0),
    open(Sortie, write, S), format(S, "notation\tnb_en\tnb_fr\tnoms_en\tnoms_fr\n", []),
    forall(member(N, Ns),
           ( noms_kw(N, en, Ken), noms_kw(N, fr, Kfr),
             (   ( multiples(Ken) ; multiples(Kfr) )
             ->  length(Ken, A), length(Kfr, B), atomic_list_concat(Ken, '|', SA), atomic_list_concat(Kfr, '|', SB),
                 format(S, "~w\t~w\t~w\t~w\t~w\n", [N, A, B, SA, SB]), nb_getval(g, G), G1 is G + 1, nb_setval(g, G1)
             ;   true ) )),
    close(S), nb_getval(g, T), format(user_error, "notations à noms de mots clés multiples : ~d~n", [T]).
noms_kw(N, L, Ks) :-
    findall(K, ( iconclass:mot_cle(N, L, Mc), sub_atom(Mc, _, _, _, ' ('), sub_atom(Mc, 0, 1, _, I), char_type(I, upper(_)),
                 re_match("\\((st\\.?|ste\\.?|saint|sainte|san|santa|santo|sankt)\\)"/i, Mc),
                 noms_propres:tete_mot_cle(Mc, Nom), noms_propres:normaliser_nom(Nom, K) ), Ks0), sort(Ks0, Ks).
multiples(Ks) :- member(A, Ks), member(B, Ks), A @< B, \+ commun(A, B), !.
commun(A, B) :- atomic_list_concat(As, ' ', A), atomic_list_concat(Bs, ' ', B), member(X, As), atom_length(X, L), L >= 4, memberchk(X, Bs), !.
