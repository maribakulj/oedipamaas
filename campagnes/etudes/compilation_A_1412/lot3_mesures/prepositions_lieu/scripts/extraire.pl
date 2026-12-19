% Mesure lot 3 : prépositions réduites à role(_, lieu, _) / role(_, instrument, _) dans les Q_s de l'index (lecture seule).
% Sortie : atomes.tsv (un enregistrement par atome role lieu|instrument et par ligne)
:- encoding(utf8).
:- consult(charge).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).

:- initialization(main, main).

main :-
    current_prolog_flag(argv, Argv),
    must_be(list, Argv),
    ( Argv = [Sortie] -> true ; throw(error(domain_error(argv([sortie]), Argv), _)) ),
    charger,
    load_files('/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl', [silent(true)]),
    findall(N-L-St-F, ( requetes_index:requete_compilee(N, L, _, requete(_, F), _, St, _, _),
                        memberchk(St, [compilee, partielle, non_prise_en_charge]) ), Lignes),
    length(Lignes, NL), format(user_error, "lignes avec requête : ~d~n", [NL]),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
        ( format(Out, "N\tL\tstatut\trole\tprep_lemme\tprep_forme\tcomplement\tmethode\tgardee_meme_complement\tgardee_ailleurs\tV\tX~n", []),
          forall(member(N-L-St-F, Lignes), ligne(Out, N, L, St, F)) ),
        close(Out)).

ligne(Out, N, L, St, F) :-
    fidelite:atomes_de_la_formule(F, As),
    findall(Ro-V-X, ( member(role(v(V), Ro, v(X)), As), memberchk(Ro, [lieu, instrument]) ), Rs0),
    sort(Rs0, Rs),
    (   Rs == [] -> true
    ;   catch(fidelite:lecture_de_la_ligne(N, L, Ts), error(existence_error(lecture, _), _), Ts = absente),
        forall(member(Ro-V-X, Rs), atome(Out, N, L, St, As, Ts, Ro, V, X))
    ).

classe(lieu, P) :- interpretation:lieu_case(P).
classe(instrument, P) :- interpretation:instrument_case(P).

% la préposition source : le jeton « case » du complément (X), ou d'un ancêtre de X qui est lui-même enfant de l'événement, ou d'un coordonné
atome(Out, N, L, St, As, Ts, Ro, V, X) :-
    (   Ts == absente -> Meth = lecture_absente, Lem = '-', For = '-', Loc = '-'
    ;   source(Ts, Ro, V, X, Meth, Lem, For, Loc)
    ),
    (   Lem == '-' -> G1 = '-', G2 = '-'
    ;   ( keep(As, Lem, For, X, same) -> G1 = oui ; G1 = non ),
        ( keep(As, Lem, For, X, any) -> G2 = oui ; G2 = non )
    ),
    (   Ts \== absente, fidelite:position_de_variable(X, P, Ix), member(t(P, Ix, _, Cl, _, _, _), Ts) -> true ; Cl = '-' ),
    Loc = Loc,
    format(Out, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, St, Ro, Lem, For, Cl, Meth, G1, G2, V, X]).

keep(As, Lem, For, X, Mode) :-
    member(relation(_, R, Y), As), atom(R), downcase_atom(R, Rm),
    ( downcase_atom(Lem, Rm) ; downcase_atom(For, Rm) ),
    ( Mode == any -> true ; Y = v(X) ), !.

source(Ts, Ro, V, X, Meth, Lem, For, Loc) :-
    (   fidelite:position_de_variable(X, P, Ix) -> true ; fail ),
    (   fidelite:position_de_variable(V, P0, Iv), P0 == P -> true ; Iv = 0 ),
    (   cas(Ts, Ro, P, Ix, Lem0, For0, Loc0) -> Meth = direct, Lem = Lem0, For = For0, Loc = Loc0
    ;   monte(Ts, P, Ix, Iv, [Ix], Anc), member(Ia, Anc), Ia \== Ix, cas(Ts, Ro, P, Ia, Lem0, For0, Loc0)
    ->  Meth = ancetre, Lem = Lem0, For = For0, Loc = Loc0
    ;   coordonne(Ts, P, Ix, Ic), cas(Ts, Ro, P, Ic, Lem0, For0, Loc0)
    ->  Meth = coordonne, Lem = Lem0, For = For0, Loc = Loc0
    ;   relatif(Ts, P, Ix, Iv, Ro, Lem0, For0, Loc0)
    ->  Meth = relatif, Lem = Lem0, For = For0, Loc = Loc0
    ;   Meth = non_resolue, Lem = '-', For = '-', Loc = '-'
    ), !.
source(_, _, _, _, sans_position, '-', '-', '-').

cas(Ts, Ro, P, I, Lem, For, Loc) :-
    member(t(P, Ic, For, Lem, _, I, D), Ts), rel_de_base(D, case), classe(Ro, Lem), !,
    locution(Ts, P, Ic, Loc).
% la locution : les jetons « fixed » (« in front of », « next to ») ou « flat » rattachés au mot de la préposition
locution(Ts, P, Ic, Loc) :-
    findall(F, ( member(t(P, _, F, _, _, Ic, D), Ts), memberchk(D, [fixed, flat, 'flat:name', mwe]) ), Fs),
    atomic_list_concat(Fs, ' ', Loc0), ( Loc0 == '' -> Loc = '-' ; Loc = Loc0 ).
rel_de_base(D, B) :- ( sub_atom(D, Av, _, _, ':') -> sub_atom(D, 0, Av, _, B) ; B = D ).

% les ancêtres de I (têtes successives) jusqu'à l'événement exclu
monte(Ts, P, I, Iv, Acc, Anc) :-
    (   member(t(P, I, _, _, _, H, _), Ts), H > 0, H \== Iv, \+ memberchk(H, Acc)
    ->  monte(Ts, P, H, Iv, [H|Acc], Anc)
    ;   reverse(Acc, Anc)
    ).
coordonne(Ts, P, I, Ic) :-
    (   member(t(P, I, _, _, _, H, D), Ts), rel_de_base(D, conj), H > 0, Ic = H
    ;   member(t(P, Ic, _, _, _, I, D), Ts), rel_de_base(D, conj)
    ).

% le complément est un pronom relatif (« sur laquelle », « in which ») : enfant de l'événement V (une relative, acl), dont la tête est l'entité X
relatif(Ts, P, Ix, Iv, Ro, Lem, For, Loc) :-
    Iv > 0,
    member(t(P, Iv, _, _, _, Hv, Dv), Ts), rel_de_base(Dv, acl),
    ( Hv == Ix ; monte(Ts, P, Ix, Iv, [Ix], Anc), memberchk(Hv, Anc) ), !,
    member(t(P, Ir, _, _, 'PRON', Iv, Dr), Ts), rel_de_base(Dr, obl),
    cas(Ts, Ro, P, Ir, Lem, For, Loc).
