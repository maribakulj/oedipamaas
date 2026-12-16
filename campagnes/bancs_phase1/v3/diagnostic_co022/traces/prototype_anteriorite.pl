/*  PROTOTYPE JETABLE (brouillon, hors dépôt) de la règle proposée « un événement au parfait actif / participe composé / après+V est
    lu comme antérieur ». Il applique la règle par un post-traitement des assertions (modalite(V, affirme) -> modalite(V, ancien)) pour
    MESURER l'effet sur les statuts ; il ne modifie ni le lecteur ni le noyau.

        swipl prototype_anteriorite.pl BASE ENTREE.json SORTIE.tsv [options K de choix_k.pl] [--sans-regle]

    ENTREE.json : [{id, n, langue, langue_requete, description, suffisante}].  SORTIE.tsv : id n langue statut_sans_regle statut_avec_regle
    evenements_antérieurs. Les statuts sans règle sont recalculés ici (contrôle : doivent égaler ceux de la mesure).        */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-n04-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('/home/user/oedipamaas-n04-wt/outils/noyau/choix_k').

main :-
    current_prolog_flag(argv, [Base, Entree, Sortie|Args]),
    options_k(Args, Opts, Rest),
    must_be(list(atom), Rest),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(codage)), use_module(socle(satisfaction)), use_module(socle(verificateur)),
    use_module(socle(conllu)), use_module(socle(udpipe)), use_module(socle(assertions)),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), json_read_dict(S, Paires), close(S)),
    (   Paires == [] -> throw(error(domain_error(non_vide, entree), _)) ; true ),
    findall(La, ( member(P, Paires), atom_string(La, P.langue) ), Ls0), sort(Ls0, Ls),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]), 
        forall(member(La, Ls), traiter_langue(La, Paires, K, Out)), close(Out)).

de_langue(La, P) :- atom_string(La, P.langue).
description_de(P, T) :- T = P.description.

traiter_langue(La, Paires, K, Out) :-
    include(de_langue(La), Paires, Ps),
    maplist(description_de, Ps, Textes),
    udpipe:analyser_lot(Textes, La, Phs),
    length(Ps, N), length(Phs, N1), ( N == N1 -> true ; throw(error(domain_error(meme_nombre, N-N1), _)) ),
    forall(( nth1(I, Ps, P), nth1(I, Phs, Phr) ), ligne(K, La, P, Phr, Out)).

ligne(K, La, P, Phr, Out) :-
    atom_string(Lq, P.langue_requete), term_string(Su, P.suffisante),
    interpretation:interpreter(P.description, La, description, 0, Phr, Fs0),
    interpretation:jetons(Phr, Ts),
    findall(V, ( member(evenement(V, _, Pid), Fs0), jeton_de_passage(Ts, Pid, T), anterieur(Ts, T, La) ), Vs0), sort(Vs0, Vs),
    maplist(marquer(Vs), Fs0, Fs1),
    statut(K, Fs0, Su, Lq, S0),
    (   Vs == [] -> S1 = S0 ; statut(K, Fs1, Su, Lq, S1) ),
    format(Out, "~w\t~w\t~w\t~w\t~w\t~w~n", [P.id, P.n, La, S0, S1, Vs]), flush_output(Out).

statut(K, Fs, Su, Lq, S) :-
    catch(( call_with_inference_limit(satisfaction:satisfaire(K, Fs, Su, [langue_requete(Lq), temps(120)], resultat(S0, _, _)), 1000000000, I),
            ( I == inference_limit_exceeded -> S = limite ; S = S0 ) ), E, ( print_message(error, E), S = erreur )).

marquer(Vs, modalite(V, affirme), modalite(V, ancien)) :- memberchk(V, Vs), !.
marquer(_, F, F).

jeton_de_passage(Ts, Pid, T) :-            % p_S_I -> le jeton (S, I)
    atomic_list_concat([p, SA, IA], '_', Pid), atom_number(SA, S), atom_number(IA, I),
    T = t(S, I, _, _, _, _, _, _, _, _), memberchk(T, Ts).

% --- La règle (spécification, § 4 du rapport) -----------------------------------------------------------------------------
%  Le verbe T est la tête d'un parfait ACTIF (avec « have »/« avoir » : pas « be »/« être », pas de passif « been »/« été »),
%  d'un participe composé ou d'une subordonnée de « after »/« après ».
enf(Ts, t(S, I, _, _, _, _, _, _, _, _), X) :- X = t(S, _, _, _, _, _, I, _, _, _), member(X, Ts).
rel_base(R0, R) :- ( sub_atom(R0, B, _, _, ':') -> sub_atom(R0, 0, B, _, R) ; R = R0 ).
tr(t(_, _, _, _, _, Tr, _, _, _, _), N, V) :- memberchk(N=V, Tr).
lem(t(_, _, _, L, _, _, _, _, _, _), L1) :- downcase_atom(L, L1).
forme(t(_, _, F, _, _, _, _, _, _, _), F1) :- downcase_atom(F, F1).
rel(t(_, _, _, _, _, _, _, R, _, _), R).

passif_perfect(Ts, T) :- enf(Ts, T, X), forme(X, F), memberchk(F, [been, 'été']).
anterieur(Ts, T, en) :-
    T = t(_, _, _, _, 'VERB', _, _, _, _, _), tr(T, 'VerbForm', 'Part'), \+ passif_perfect(Ts, T), \+ enf(Ts, T, t(_, _, _, _, _, _, _, 'aux:pass', _, _)),
    (   enf(Ts, T, A), rel(A, aux), lem(A, have)                         % having / has / have / had + participe passé
    ;   enf(Ts, T, M), rel_base_de(M, mark), lem(M, after)               % « After X has drawn »
    ), !.
anterieur(Ts, T, en) :-                                                   % « after drawing », « After Nicodemus draws » (sans parfait)
    T = t(_, _, _, _, 'VERB', _, _, _, _, _), enf(Ts, T, M), rel_base_de(M, mark), lem(M, after), !.
anterieur(Ts, T, fr) :-
    T = t(_, _, _, _, 'VERB', _, _, _, _, _), tr(T, 'VerbForm', 'Part'), \+ passif_perfect(Ts, T), \+ enf(Ts, T, t(_, _, _, _, _, _, _, 'aux:pass', _, _)),
    (   enf(Ts, T, A), rel_base_de(A, aux), lem(A, avoir)                % ayant dansé, a dansé, avait dansé, après avoir dansé
    ;   enf(Ts, T, M), rel_base_de(M, mark), lem(M, 'après')
    ), !.
anterieur(Ts, T, fr) :-
    T = t(_, _, _, _, 'VERB', _, _, _, _, _), enf(Ts, T, M), rel_base_de(M, mark), lem(M, 'après'), !.
rel_base_de(X, B) :- rel(X, R), rel_base(R, B).
