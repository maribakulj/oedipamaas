% V2 : remplace/2 sans la couverture des prépositions de lieu_case (et, à part, de instrument_case) : quelles lecture changeraient ?
% Rejoue requetes_iconclass:partie/4 (le contrôle de perte de contribution de la réécriture des gérondifs) avec des variantes de remplace/2.
:- encoding(utf8).
:- consult(charge).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- initialization(main, main).

main :-
    current_prolog_flag(argv, [Sortie]),
    charger,
    load_files('/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl', [silent(true)]),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
      ( format(Out, "N\tL\tstatut_index\tpertes_reel\tpertes_sans_lieu\tpertes_sans_instrument\tpertes_sans_lieu_ni_instrument\tchange_sans_lieu\tchange_sans_instrument~n", []),
        forall(( libelles_lus:partie(N, L, 1, _, Net, _, Ph0) ), ligne(Out, N, L, Net, Ph0)) ),
      close(Out)).

ligne(Out, N, L, Net, Ph0) :-
    analyse_corrigee:corriger_analyse(L, Ph0, Ph1),
    (   analyse_corrigee:gerondifs_reecrits(Ph1)
    ->  analyse_corrigee:sans_gerondif(Ph0, Ph1, none, PhS),
        requetes_iconclass:contributions(L, Net, PhS, Avant),
        (   catch(requetes_iconclass:contributions(L, Net, Ph1, Apres), _, fail)
        ->  P0 = Avant-Apres,
            pertes(P0, [lieu, instrument, agent], R0),
            pertes(P0, [instrument, agent], R1),
            pertes(P0, [lieu, agent], R2),
            pertes(P0, [agent], R3),
            ( R0 \== R1 -> C1 = oui ; C1 = non ),
            ( R0 \== R2 -> C2 = oui ; C2 = non ),
            ( requetes_index:requete_compilee(N, L, _, _, _, St, _, _) -> true ; St = absente_de_l_index ),
            format(Out, "~w\t~w\t~w\t~q\t~q\t~q\t~q\t~w\t~w~n", [N, L, St, R0, R1, R2, R3, C1, C2])
        ;   format(Out, "~w\t~w\t-\tlecture_impossible\t-\t-\t-\t-\t-~n", [N, L])
        )
    ;   true
    ).

pertes(Avant-Apres, Roles, Pertes) :-
    findall(P, ( member(C-P, Avant), \+ memberchk(C-_, Apres), \+ remplace_v(Roles, C, Apres) ), Ps),
    sort(Ps, Pertes).
remplace_v(Roles, r(P, E), Apres) :-
    member(Ro, Roles), role_de(Ro, P), memberchk(ro(Ro, E)-_, Apres), !.
role_de(lieu, P) :- interpretation:lieu_case(P).
role_de(instrument, P) :- interpretation:instrument_case(P).
role_de(agent, P) :- interpretation:agent_case(P).
