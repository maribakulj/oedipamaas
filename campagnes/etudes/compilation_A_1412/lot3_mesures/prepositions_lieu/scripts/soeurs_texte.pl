% Sœurs par le libellé : même langue, mêmes mots hors prépositions (jetons de dépendance « case »), prépositions différentes, dont l'une au moins
% est réduite à un rôle lieu|instrument dans Q_s de l'une des lignes (atomes.tsv). Lecture seule.
:- encoding(utf8).
:- consult(charge).
:- use_module(library(lists)).
:- use_module(library(readutil)).
:- dynamic a/3.
:- initialization(main, main).

main :-
    current_prolog_flag(argv, [Dossier]),
    directory_file_path(Dossier, 'atomes.tsv', FA),
    read_file_to_string(FA, S, [encoding(utf8)]), split_string(S, "\n", "", [_|Ls]),
    forall(( member(L, Ls), L \== "" ),
           ( split_string(L, "\t", "", [N0,La0,St0,Ro0|_]), atom_string(N,N0), atom_string(La,La0), atom_string(Ro,Ro0), atom_string(_,St0),
             ( a(N,La,Ro) -> true ; assertz(a(N,La,Ro)) ) )),
    aggregate_all(count, a(_,_,_), NA), ( NA > 0 -> true ; throw(error(existence_error(atomes, FA), _)) ),
    charger,
    load_files('/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl', [silent(true)]),
    findall(La-Cle-(N-Ps), ( libelles_lus:partie(N, La, 1, _, _, _, _), cle(N, La, Cle, Ps) ), Ts),
    msort(Ts, Sorted),
    findall(La-Cle-Ms, setof(M, member(La-Cle-M, Sorted), Ms), Gs),
    directory_file_path(Dossier, 'soeurs_texte.tsv', FO),
    setup_call_cleanup(open(FO, write, O, [encoding(utf8)]),
      ( format(O, "groupe\tN\tlangue\tstatut\tprepositions\tlieu_ou_instrument_reduit\tparent_probable\ttexte_hors_prepositions~n", []),
        nb_setval(g, 0), nb_setval(gc, 0), nb_setval(gp, 0), nb_setval(gcp, 0),
        forall(( member(La-Cle-Ms, Gs), Ms = [_,_|_], findall(Ps, member(_-Ps, Ms), PL0), sort(PL0, PL), PL = [_,_|_],
                 member(Nx-_, Ms), a(Nx, La, _) ),
          ( nb_getval(g, G0), G is G0+1, nb_setval(g, G),
            ( member(Ny-_, Ms), a(Ny, La, _), requetes_index:requete_compilee(Ny, La, _, _, _, compilee, _, _) -> HC = compilee ; HC = sans_compilee ),
            ( member(N1-_, Ms), member(N2-_, Ms), N1 @< N2, parent(N1, P), parent(N2, P) -> HP = parent_commun ; HP = parents_differents ),
            ( HC == compilee -> incr(gc) ; true ), ( HP == parent_commun -> incr(gp) ; true ),
            ( HC == compilee, HP == parent_commun -> incr(gcp) ; true ),
            forall(member(N-Ps, Ms),
              ( ( requetes_index:requete_compilee(N, La, _, _, _, St, _, _) -> true ; St = sans_requete ),
                ( a(N, La, _) -> Red = oui ; Red = non ), parent(N, Pa),
                atomic_list_concat(Ps, ',', PsT),
                format(O, "G~d/~w/~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [G, HC, HP, N, La, St, PsT, Red, Pa, Cle]) )) )) ),
      close(O)),
    nb_getval(g, GT), nb_getval(gc, GC), nb_getval(gp, GP), nb_getval(gcp, GCP),
    format("groupes ~d ; avec une ligne compilee ~d ; avec parent commun ~d ; compilee et parent commun ~d~n", [GT, GC, GP, GCP]).

incr(K) :- nb_getval(K, V), V1 is V+1, nb_setval(K, V1).
parent(N, P) :- atom_length(N, Len), Len > 1, Len1 is Len-1, sub_atom(N, 0, Len1, _, P).
cle(N, La, Cle, Ps) :-
    catch(fidelite:lecture_de_la_ligne(N, La, Ts), error(existence_error(lecture, _), _), fail),
    findall(F, ( member(t(_,_,F,_,_,_,D), Ts), \+ sub_atom(D, 0, _, _, case) ), Fs), atomic_list_concat(Fs, ' ', Cle),
    findall(Le, ( member(t(_,_,_,Le,_,_,D), Ts), sub_atom(D, 0, _, _, case) ), Ps).
