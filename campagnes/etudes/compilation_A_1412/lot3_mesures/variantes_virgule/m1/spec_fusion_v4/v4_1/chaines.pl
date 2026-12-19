/* chaines.pl : lignes à plusieurs paires de D_M1 v4. Compare (1) la fusion séquentielle dans les deux ordres,
   (2) la fusion simultanée (substitution σ de toutes les paires), (3) Deplaces séquentiel contre Deplaces sur la Q_s
   d'origine, (4) le test fusion_declaree (iii) lu sous σ. Lecture seule, sans K.
   swipl -q -f none chaines.pl -- INDEX DANS_PL */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(occurs)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- dynamic dans/4, rq/3.
:- discontiguous retirer_meme/4, ren/3.
a_type(Qs, V) :- sub_term(type(v(V), _), Qs), !.
gr(Q, X, Y, G, R) :- ( a_type(Q, X) -> G = X, R = Y ; G = Y, R = X ).
atomes(et(Fs), As) :- !, maplist(atomes, Fs, Ls), append(Ls, As).
atomes(ou(Fs), As) :- !, maplist(atomes, Fs, Ls), append(Ls, As).
atomes(non(F), As) :- !, atomes(F, As).
atomes(A, [A]).
est_meme(X, Y, A) :- ( A == meme(v(X), v(Y)) ; A == meme(v(Y), v(X)) ).
retirer_meme(et(As0), X, Y, et(As)) :- !, exclude(est_meme(X, Y), As0, As1), maplist(rm(X, Y), As1, As).
rm(X, Y, A0, A1) :- retirer_meme(A0, X, Y, A1).
retirer_meme(A, _, _, A).
ren(v(V), S, v(W)) :- !, ( memberchk(V-W0, S) -> W = W0 ; W = V ).
ren(T, S, T2) :- compound(T), !, T =.. [F|As], maplist(ren_(S), As, Bs), T2 =.. [F|Bs].
ren_(S, A, B) :- ren(A, S, B).
ren(T, _, T).
dedoub(et(As0), et(As)) :- !, maplist(dedoub, As0, As1), sd(As1, As).
dedoub(A, A).
sd([], []).
sd([A|As], [A|Bs]) :- exclude(==(A), As, As1), sd(As1, Bs).
deplaces(Q, X, Y, R, Ds) :- atomes(Q, As), findall(A, ( member(A, As), \+ est_meme(X, Y, A), sub_term(v(R), A) ), Ds).
seq(Q0, Ps, Q, Ns) :- foldl(un, Ps, Q0-[], Q-Ns0), reverse(Ns0, Ns).
un(X-Y, Qa-Na, Qb-[apposition_fusionnee(G, R, Ds)|Na]) :- gr(Qa, X, Y, G, R), deplaces(Qa, X, Y, R, Ds),
        retirer_meme(Qa, X, Y, Q1), ren(Q1, [R-G], Q2), dedoub(Q2, Qb).
simul(Q0, Ps, Q, Ns, S) :- findall(R-G, ( member(X-Y, Ps), gr(Q0, X, Y, G, R) ), S),
    findall(apposition_fusionnee(G, R, Ds), ( member(X-Y, Ps), gr(Q0, X, Y, G, R), deplaces(Q0, X, Y, R, Ds) ), Ns),
    foldl(rmp, Ps, Q0, Q1), ren(Q1, S, Q2), dedoub(Q2, Q).
rmp(X-Y, A, B) :- retirer_meme(A, X, Y, B).
iii(Q, S, apposition_fusionnee(_, _, Ds)) :- forall(member(A, Ds), ( ren(A, S, A1), atomes(Q, As), memberchk(A1, As) )).
iii_lit(Q, apposition_fusionnee(G, R, Ds)) :- forall(member(A, Ds), ( ren(A, [R-G], A1), atomes(Q, As), memberchk(A1, As) )).
main([Idx, Dans]) :-
    consult(Dans),
    findall(N-L, ( dans(N, L, _, _), aggregate_all(count, dans(N, L, _, _), K), K >= 2 ), NL0), sort(NL0, NLs),
    open(Idx, read, St, [encoding(utf8)]),
    repeat, read_term(St, T, []),
    ( T == end_of_file -> ! ; T = requete_compilee(N, L, _, requete(_, Q), _, _, _, _), memberchk(N-L, NLs) -> assertz(rq(N, L, Q)), fail ; fail ),
    close(St), length(NLs, NbL), format("lignes a plusieurs paires : ~w~n", [NbL]),
    forall(member(N-L, NLs), (
        rq(N, L, Q0), findall(X-Y, dans(N, L, X, Y), Ps), reverse(Ps, Pr),
        seq(Q0, Ps, Qs, Ns), seq(Q0, Pr, Qr, Nr0), reverse(Nr0, Nr), simul(Q0, Ps, Qm, Nm, S), simul(Q0, Pr, _, Nm2r, _), reverse(Nm2r, Nm2),
        ( Qs == Qr -> A1 = q_ordre_indifferent ; A1 = 'Q_ORDRE_DIFFERENT' ),
        ( Qs == Qm -> A2 = seq_egale_simul ; A2 = 'SEQ_DIFFERENTE_SIMUL' ),
        ( Ns == Nr -> A3 = notes_seq_ordre_indiff ; A3 = notes_seq_dependent_ordre ),
        ( Nm == Nm2 -> A4 = notes_orig_ordre_indiff ; A4 = 'NOTES_ORIG_DEPENDENT_ORDRE' ),
        ( Ns == Nm -> A5 = notes_seq_egales_orig ; A5 = notes_seq_differentes_orig ),
        ( forall(member(No, Ns), iii_lit(Qs, No)) -> A6 = iii_litterale_ok ; A6 = iii_litterale_echec ),
        ( forall(member(No, Nm), iii(Qs, S, No)) -> A7 = iii_sigma_orig_ok ; A7 = 'III_SIGMA_ORIG_ECHEC' ),
        format("~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, A1, A2, A3, A4, A5, A6, A7]) )).
