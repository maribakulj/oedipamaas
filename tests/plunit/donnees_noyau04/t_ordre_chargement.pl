:- encoding(utf8).
/*  Le processus fils du test d'ordre de chargement (tests/plunit/test_noyau_04_audit.pl, groupe
    noyau_04_audit_ordre_de_chargement). Il charge le vérificateur dans un ordre donné, SEUL dans son processus (aucun
    module du banc n'est chargé avant lui), puis vérifie des preuves valides écrites par le processus père.

    Usage : swipl t_ordre_chargement.pl ORDRE FICHIER_DE_PREUVES
      ORDRE = satisfaction_puis_verificateur : library(yall), puis satisfaction, puis verificateur (l'ordre de
                                               oedipamaas/socle/codage.pl en production : G5 de l'audit, instancie/3)
            | verificateur_seul              : le vérificateur, et rien d'autre avant lui
      FICHIER_DE_PREUVES : des termes  p(Id, Preuve).  (une preuve valide d'après le contrat, par cas de cas_0_4.pl)
    Sortie : une ligne  OK Id | REJETEE Id Verdict  par preuve, puis  TOTAL n ACCEPTEES m ; code de sortie 0 si toutes acceptées.
    Le harnais de K et de graphes est donnees_noyau04/verif_harnais.pl (sans lambda, donc insensible à l'ordre).  */
:- initialization(main, main).
:- multifile cas_0_4:k04/2, cas_0_4:k04_variante/4, cas_0_4:cas04/11, cas_0_4:mutation04/4.
:- discontiguous cas_0_4:k04/2, cas_0_4:k04_variante/4, cas_0_4:cas04/11.
:- prolog_load_context(directory, D), asserta(ici(D)).

racine_socle(F, Chemin) :- ici(D), atomic_list_concat([D, '/../../../oedipamaas/socle/', F], Chemin).

charger(satisfaction_puis_verificateur) :-
    use_module(library(yall)),
    racine_socle(satisfaction, S), use_module(S),
    racine_socle(verificateur, V), use_module(V).
charger(verificateur_seul) :-
    racine_socle(verificateur, V), use_module(V).

main([Ordre0, Fichier]) :-
    atom_to_term(Ordre0, Ordre, _), charger(Ordre),
    ici(D), atomic_list_concat([D, '/verif_harnais.pl'], H), use_module(H),
    % les cas ajoutés par l'ingénieur de tests (t_cas_en_plus.pl) rejoignent ceux de cas_0_4.pl, dans ce processus seulement
    atomic_list_concat([D, '/t_cas_en_plus.pl'], Plus), load_files(cas_0_4:Plus, [encoding(utf8), silent(true)]),
    ( current_module(yall) -> Yall = oui ; Yall = non ),
    ( current_module(satisfaction) -> Sat = oui ; Sat = non ),
    format("ORDRE ~w yall_charge ~w satisfaction_charge ~w~n", [Ordre, Yall, Sat]),
    setup_call_cleanup(open(Fichier, read, In, [encoding(utf8)]), lire(In, Ps), close(In)),
    findall(x, ( member(p(Id, P), Ps), verifier_un(Id, P) ), Acceptees),
    length(Ps, N), length(Acceptees, M),
    format("TOTAL ~d ACCEPTEES ~d~n", [N, M]),
    ( N =:= M -> halt(0) ; halt(1) ).

lire(In, Ps) :- read_term(In, T, []), ( T == end_of_file -> Ps = [] ; Ps = [T|R], lire(In, R) ).

verifier_un(Id, P) :-
    verif_harnais:cas(Id, _, _, KNom, Mode, LT, LQ, Faits, Q, _, _),
    verif_harnais:k_du_cas(KNom, Mode, K), verif_harnais:graphe_du_cas(LT, Faits, G),
    (   catch(verificateur:verifier(K, G, Q, LQ, P, V), E, V = exception(E))
    ->  true ; V = echec ),
    (   V == accepte -> format("OK ~w~n", [Id])
    ;   format("REJETEE ~w ~q~n", [Id, V]), fail ).
