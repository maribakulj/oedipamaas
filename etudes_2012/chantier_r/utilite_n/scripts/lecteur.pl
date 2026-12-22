/*  Relevé du lecteur du moteur pour l'étude d'utilité de N (outil de mesure hors moteur ; ne modifie rien du moteur).
    Usage : swipl lecteur.pl RACINE_MOTEUR lot|un ENTREE.jsonl SORTIE.jsonl
    Mêmes prédicats que oedipamaas:assertions_de_figure/3 (lire_entree/3, udpipe:analyser_lot/3, lire_la_figure/4) :
    « lot » : une analyse UDPipe par langue pour tout le fichier (textes de N) ;
    « un »  : une analyse par document, chronométrée (documents de la population).                                        */
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(pairs)).

:- initialization(main, main).

main([Racine, Mode0, Entree, Sortie]) :-
    atom_string(Mode, Mode0),
    atomic_list_concat([Racine, '/oedipamaas/socle/oedipamaas.pl'], M), load_files(M, [silent(true)]),
    read_file_to_string(Entree, S, [encoding(utf8)]), split_string(S, "\n", "\r", L0), exclude(==(""), L0, Ls),
    maplist(lire_ligne, Ls, Ds),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]), traiter(Mode, Ds, Out), close(Out)).

lire_ligne(L, d(Id, Doc)) :-
    atom_json_dict(L, J, []), get_dict(id, J, Id),
    dict_pairs(J, T, Ps0), exclude([K-_]>>(K == atome), Ps0, Ps1),
    maplist(oedipamaas:valeur_d_entree, Ps1, Ps), dict_pairs(D1, T, Ps),
    oedipamaas:lire_entree(D1, R, inconnu),
    (   R = ok(Doc) -> true ; throw(entree_refusee(Id, R)) ).

traiter(un, Ds, Out) :-
    forall(member(d(Id, Doc), Ds),
           ( get_dict(langue, Doc, L), oedipamaas:texte_de_figure(Doc, T),
             statistics(walltime, [T0, _]),
             udpipe:analyser_lot([T], L, [Ph]),
             statistics(walltime, [T1, _]),
             TA is T1 - T0,
             une_lecture(Out, Id, Doc, Ph, TA) )).
traiter(lot, Ds, Out) :-
    forall(member(L, ["fr", "en", fr, en]),
           ( include([d(_, D)]>>(get_dict(langue, D, L)), Ds, Sel),
             (   Sel == [] -> true
             ;   maplist([d(_, D), T]>>(oedipamaas:texte_de_figure(D, T)), Sel, Ts),
                 udpipe:analyser_lot(Ts, L, Phs),
                 maplist({Out}/[d(Id, D), Ph]>>une_lecture(Out, Id, D, Ph, -1), Sel, Phs)
             ) )).

une_lecture(Out, Id, Doc, Phrases, TA) :-
    Ctx = ctx{genre: inconnu, strict: false},
    statistics(walltime, [T0, _]),
    catch(( oedipamaas:lire_la_figure(Ctx, Doc, Phrases, Fs) -> Etat = ok ; Etat = "echec", Fs = [] ),
          E, ( format(string(Etat), "~q", [E]), Fs = [] )),
    statistics(walltime, [T1, _]),
    TL is T1 - T0,
    (   Etat == ok -> assertions:valider(Fs, Err), ( Err == [] -> Et = "ok" ; format(string(Et), "invalide ~q", [Err]) ) ; Et = Etat ),
    evenements(Fs, Ev), relations(Fs, Rel), entites(Fs, Ent), proprietes(Fs, Pro),
    J = _{id: Id, etat: Et, temps_analyse_ms: TA, temps_lecture_ms: TL, evenements: Ev, relations: Rel, entites: Ent, proprietes: Pro},
    json_write_dict(Out, J, [width(0)]), nl(Out).

qualif(Fs, A, Pol, Por) :-
    ( memberchk(polarite(A, Pol), Fs) -> true ; Pol = aucune ),
    ( memberchk(portee(A, Por), Fs) -> true ; Por = aucune ).

% les lemmes d'une entité : son type (sauf nom_propre) et ses noms
lemmes_entite(Fs, E, Ls) :-
    findall(T, ( member(entite(E, T, _), Fs), T \== nom_propre ), L1),
    findall(N, member(nom(_, E, N, _), Fs), L2),
    append(L1, L2, L3), maplist(texte, L3, Ls).
texte(T, S) :- ( atomic(T) -> format(string(S), "~w", [T]) ; format(string(S), "~q", [T]) ).

evenements(Fs, L) :-
    findall(_{id: V, lemme: TS, polarite: P, portee: Po, roles: Rs},
            ( member(evenement(V, T, _), Fs), texte(T, TS), qualif(Fs, V, P, Po),
              findall(_{role: R, entite: E, lemmes: Ls}, ( member(role(V, R, E), Fs), lemmes_entite(Fs, E, Ls) ), Rs) ), L).
relations(Fs, L) :-
    findall(_{id: A, lemme: TS, polarite: P, portee: Po, extremites: [X, Y]},
            ( member(relation(A, E1, T, E2, _), Fs), texte(T, TS), qualif(Fs, A, P, Po),
              lemmes_entite(Fs, E1, L1), lemmes_entite(Fs, E2, L2), X = _{entite: E1, lemmes: L1}, Y = _{entite: E2, lemmes: L2} ), L).
entites(Fs, L) :-
    findall(_{id: E, lemmes: Ls, polarite: P, portee: Po},
            ( member(entite(E, _, _), Fs), qualif(Fs, E, P, Po), lemmes_entite(Fs, E, Ls) ), L).
proprietes(Fs, L) :-
    findall(_{id: A, lemme: TS, entite: E, lemmes_entite: Ls, polarite: P, portee: Po},
            ( member(propriete(A, E, T, _), Fs), texte(T, TS), qualif(Fs, A, P, Po), lemmes_entite(Fs, E, Ls) ), L).
