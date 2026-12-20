:- encoding(utf8).
% Revue C_E : le K⁻ de l'implémentation sur le module de production connaissances_k (couche C, mode complet), comparé à la définition.
:- use_module('/home/user/wt-qa1/oedipamaas/k/connaissances_k', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/alias_refutes').
:- use_module('/home/user/wt-qa1/oedipamaas/socle/satisfaction', []).
main :-
    connaissances_k:charger('/home/user/brouillon/revue_ce/k_couche_c'),
    K = connaissances_k, connaissances_k:mode(Mo), format("mode ~w~n", [Mo]),
    alias_refutes(K, Rs), length(Rs, NR), format("alias réfutés : ~d~n", [NR]),
    forall(member(R, Rs), format("  ~q~n", [R])),
    % définition indépendante : alias non certain, extrémités certainement distinctes
    findall(A-B, ( K:alias(A, B), K:fondement(alias(A, B), F), F \= attestee(_), F \= postulat(_, _),
                   satisfaction:certainement_distincts(K, A, B, _) ), Def0), sort(Def0, Def),
    findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Impl0), sort(Impl0, Impl),
    ( Def == Impl -> writeln('définition = implémentation') ; format("ECART ~q / ~q~n", [Def, Impl]) ),
    k_sans_alias_refutes(K, Km),
    findall(A-B, K:alias(A, B), T0), msort(T0, T), findall(A-B, Km:alias(A, B), G0), msort(G0, Gd),
    subtract(T, Impl, Attendu), ( Attendu == Gd -> writeln('alias/2 de K⁻ = K moins les réfutés') ; format("ECART alias ~q / ~q~n", [Attendu, Gd]) ),
    forall(member(N/Ar, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, retenu/3, lexique_partiel/1, cle_de_nom/2,
                         alias/2, designe/3, distincts/3, version/1, mode/1]),
           ( functor(H, N, Ar),
             ( predicate_property(K:H, defined) -> DK = oui ; DK = non ),
             ( predicate_property(Km:H, defined) -> DM = oui ; DM = non ),
             ( DK == DM -> true ; format("ECART défini ~w/~w : K ~w, K⁻ ~w~n", [N, Ar, DK, DM]) ) )),
    findall(F-Fo, K:fondement(F, Fo), FK0), msort(FK0, FK), findall(F-Fo, Km:fondement(F, Fo), FM0), msort(FM0, FM),
    ( FK == FM -> writeln('fondement/2 identique') ; writeln('ECART fondement') ),
    K:version(V), Km:version(Vm), ( V == Vm -> writeln('version identique') ; writeln('ECART version') ).
:- initialization((main, halt)).
