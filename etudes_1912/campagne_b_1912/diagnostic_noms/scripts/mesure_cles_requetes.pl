/*  Mesure des clés `nom(_, Ks)` des requêtes compilées de requetes_index.pl (FORMULE SUFFISANTE), par langue : pour chaque (langue, clé), le nombre de
    notations distinctes, de lignes et leur répartition par statut. Sert à D1 (appariements manqués), D2 (listes), D3 (comptes).
    swipl mesure_cles_requetes.pl BASE SORTIE_CLES.tsv SORTIE_LIGNES.tsv
      CLES   : langue, cle, nb_notations, nb_compilee, nb_partielle, autres_statuts
      LIGNES : notation, langue, type, statut, raisons(1res), nb_atomes_nom, nb_cles_max_dun_atome            */
:- initialization(main, main).
:- use_module(library(main)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(error)).
main([Base, SortieC, SortieL]) :-
    atom_concat(Base, '/requetes_index.pl', F), use_module(F, []),
    aggregate_all(count, requetes_index:requete_compilee(_, _, _, _, _, _, _, _), NL), must_be(positive_integer, NL),
    open(SortieL, write, SL), format(SL, "notation\tlangue\ttype\tstatut\traisons\tnb_atomes_nom\tmax_cles\n", []),
    forall(requetes_index:requete_compilee(N, L, T, Suff, _Nec, St, Rs, _F),
           (   findall(Ks, ( sub_term(nom(_, Ks), Suff), is_list(Ks) ), Kss), length(Kss, NA),
               findall(Lg, ( member(Ks, Kss), length(Ks, Lg) ), Lgs), ( Lgs == [] -> Mx = 0 ; max_list(Lgs, Mx) ),
               ( Rs = [R|_] -> true ; R = '-' ), term_to_atom(R, RA), format(SL, "~w\t~w\t~w\t~w\t~w\t~w\t~w\n", [N, L, T, St, RA, NA, Mx]),
               forall(( member(Ks, Kss), member(K, Ks) ), ( assertz(obs(L, K, N, St)) )) )),
    close(SL),
    findall(L-K, obs(L, K, _, _), LKs0), sort(LKs0, LKs),
    open(SortieC, write, SC), format(SC, "langue\tcle\tnb_notations\tnb_compilee\tnb_partielle\tautres\n", []),
    forall(member(L-K, LKs),
           ( findall(N, obs(L, K, N, _), Ns0), sort(Ns0, Ns), length(Ns, A),
             findall(N, obs(L, K, N, compilee), C0), sort(C0, C1), length(C1, C),
             findall(N, obs(L, K, N, partielle), P0), sort(P0, P1), length(P1, P),
             Au is A - C - P, format(SC, "~w\t~w\t~w\t~w\t~w\t~w\n", [L, K, A, C, P, Au]) )),
    close(SC), format(user_error, "lignes : ~d~n", [NL]).
:- dynamic obs/4.
