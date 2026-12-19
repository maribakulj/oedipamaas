:- encoding(utf8).
% Agregation des mesures des effets de Q-A1 (a), 19/12 (brouillon researcher).
%   LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g main -t halt agreger.pl > sorties/agregat.md
%   Entrees : les k.pl et manifeste.pl des quatre K construits (dossier k/), les quatre TSV de mesure_requetes.pl (dossier sorties/).
%   Aucune ecriture ailleurs que la sortie standard.
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(yall)).

ks([avant_synthetique_a, apres_synthetique_a, avant_synthetique_a_attestees, apres_synthetique_a_attestees]).

% --- lecture des K compilés (termes simples) ---------------------------------------------------------------------------------------------------
termes(Nom, Ts) :- atomic_list_concat(['k/', Nom, '/k.pl'], F), setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ts), close(S)).
lire(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire(S, R) ).
manifeste(Nom, M) :- atomic_list_concat(['k/', Nom, '/manifeste.pl'], F), setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, M), close(S)).

nature(attestee(_), attestee).
nature(postulat(_, _), postulat).
nature(hypothese(N, _, _), N).

% faits d'individus d'un K : fait(Type, A, B, Nature)
faits_individus(Ts, Fs) :-
    findall(f(alias, A, B, N), ( member(alias_k(A, B, _, _, _), Ts), member(fondement_k(alias(A, B), Fo), Ts), nature(Fo, N) ), F1),
    findall(f(distincts, A, B, N), ( member(distincts_k(A, B, S, _, _), Ts), member(fondement_k(distincts(A, B, S), Fo), Ts), nature(Fo, N) ), F2),
    append(F1, F2, Fs).

% --- T1 : les faits non certains ---------------------------------------------------------------------------------------------------------------------
t1 :-
    format("### T1. Faits d'individus émis, par nature~n~n| K | alias | dont attestés | dont non attestés | dont contestés | distincts | dont attestés | dont non attestés | dont contestés | manifeste : non certains (alias / distincts) |~n|---|---|---|---|---|---|---|---|---|---|~n"),
    forall(ks(Ks), forall(member(Nom, Ks),
        (   termes(Nom, Ts), faits_individus(Ts, Fs), manifeste(Nom, M),
            compte(Fs, alias, T1, A1, N1, C1), compte(Fs, distincts, T2, A2, N2, C2),
            (   memberchk(comptes(compiler_alias_non_certains, Ma), M) -> true ; Ma = '(absent)' ),
            (   memberchk(comptes(compiler_distincts_non_certains, Md), M) -> true ; Md = '(absent)' ),
            format("| ~w | ~w | ~w | ~w | ~w | ~w | ~w | ~w | ~w | ~w / ~w |~n", [Nom, T1, A1, N1, C1, T2, A2, N2, C2, Ma, Md]) ))),
    nl.
compte(Fs, Type, T, A, N, C) :-
    findall(x, member(f(Type, _, _, _), Fs), L), length(L, T),
    findall(x, member(f(Type, _, _, attestee), Fs), L1), length(L1, A),
    findall(x, member(f(Type, _, _, connaissance_non_attestee), Fs), L2), length(L2, N),
    findall(x, member(f(Type, _, _, connaissance_contestee), Fs), L3), length(L3, C).

% --- T2 : les conflits F-2 ---------------------------------------------------------------------------------------------------------------------------
:- dynamic mod_k/1.
t2 :-
    forall(member(Nom, [apres_synthetique_a, apres_synthetique_a_attestees, avant_synthetique_a]),
        (   termes(Nom, Ts), faits_individus(Ts, Fs),
            findall(A-B, ( member(f(alias, A, B, N), Fs), \+ memberchk(N, [attestee, postulat]) ), NC),
            findall(A-B, member(f(alias, A, B, N), Fs), _),
            findall(A-B, ( member(f(alias, A, B, N), Fs), memberchk(N, [attestee, postulat]) ), Cert),
            findall(A-B, ( member(f(distincts, A, B, N), Fs), memberchk(N, [attestee, postulat]) ), Dc),
            classes(Cert, Fs, Cl), 
            findall(A-B-Gen, ( member(A-B, NC), cl_de(Cl, A, CA), cl_de(Cl, B, CB), cd(Cl, Dc, CA, CB),
                               graphe_classes(Fs, Cl, Eg), comp(Eg, CA, Comp), length(Comp, NCl),
                               ( NCl =:= 2 -> Gen = direct_isole ; Gen = sur_chemin(NCl) ) ), Conf),
            length(NC, NNC), length(Conf, NConf),
            format("- ~w : alias non certains ~w, conflits F-2 (alias non certain à extrémités certainement distinctes) ~w : ~w~n", [Nom, NNC, NConf, Conf]) )),
    nl.
classes(Cert, Fs, Cl) :-
    findall(I, ( member(f(_, A, B, _), Fs), member(I, [A, B]) ), Is0), sort(Is0, Is),
    findall(I-Rep, ( member(I, Is), atteints(Cert, I, [Rep|_]) ), Cl).
cl_de(Cl, I, C) :- memberchk(I-C, Cl).
cd(Cl, Dc, CA, CB) :- member(A-B, Dc), cl_de(Cl, A, C1), cl_de(Cl, B, C2), ( C1-C2 == CA-CB ; C1-C2 == CB-CA ), !.
graphe_classes(Fs, Cl, Eg) :- findall(C1-C2, ( member(f(alias, A, B, _), Fs), cl_de(Cl, A, C1), cl_de(Cl, B, C2), C1 \== C2 ), E0), sort(E0, Eg).
comp(Eg, C, Comp) :- atteints(Eg, C, Comp).
atteints(Es, X, Vus) :- atteints_(Es, [X], [X], V0), sort(V0, Vus).
atteints_(_, [], V, V).
atteints_(Es, [X|F], V0, V) :-
    findall(Y, ( ( member(X-Y, Es) ; member(Y-X, Es) ), \+ memberchk(Y, V0) ), Ns0), sort(Ns0, Ns),
    append(V0, Ns, V1), append(F, Ns, F1), atteints_(Es, F1, V1, V).

% --- lecture des TSV ---------------------------------------------------------------------------------------------------------------------------------
lignes(Nom, Rs) :-
    atomic_list_concat(['sorties/', Nom, '.tsv'], F), read_file_to_string(F, S, [encoding(utf8)]),
    split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist(ligne, Ls, Rs).
ligne(L, r(Id, St, NH, Ns, E, X, C, StM, V)) :-
    split_string(L, "\t", "", [I, S, N, Na, E0, X0, C0, SM, V0]), term_string(Id, I),
    maplist([A, B]>>atom_string(B, A), [S, E0, X0, C0, SM, V0], [St, E, X, C, StM, V]),
    number_string(NH, N), term_string(Ns, Na).

rang(etablie, 3) :- !.
rang(etablie_sous_hypotheses, 2) :- !.
rang(_, 1).
cmp(A, B, egal) :- A == B, !.
cmp(A, B, Cl) :- rang(A, RA), rang(B, RB), ( RB > RA -> Cl = gain ; RB < RA -> Cl = perte ; Cl = lateral ).

% id : Forme-LT-LQ-Cles-Groupe
id_forme(F-_-_-_-_, F). id_langues(_-LT-LQ-_-_, LT-LQ). id_cles(_-_-_-C-_, C). id_groupe(_-_-_-_-G, G).

charger :-
    forall(( member(N, [avant_complet, apres_complet, avant_att, apres_att]), tsv(N, Nom) ),
           ( lignes(Nom, Rs), retractall(lu(N, _)), assertz(lu(N, Rs)) )).
:- dynamic lu/2.
tsv(avant_complet, avant_synthetique_a). tsv(apres_complet, apres_synthetique_a).
tsv(avant_att, avant_synthetique_a_attestees). tsv(apres_att, apres_synthetique_a_attestees).

% jointure : j(Id, AvC, ApC, AvA, ApA) avec r/9
joints(Js) :-
    lu(avant_complet, A), lu(apres_complet, B), lu(avant_att, C), lu(apres_att, D),
    length(A, N), length(B, N), length(C, N), length(D, N),
    findall(j(Id, R1, R2, R3, R4), ( nth1(I, A, R1), nth1(I, B, R2), nth1(I, C, R3), nth1(I, D, R4),
                                     R1 = r(Id, _, _, _, _, _, _, _, _), R2 = r(Id, _, _, _, _, _, _, _, _),
                                     R3 = r(Id, _, _, _, _, _, _, _, _), R4 = r(Id, _, _, _, _, _, _, _, _) ), Js).

% --- T3 : transitions AVANT -> APRÈS (complet), par forme -------------------------------------------------------------------------------------------
t3(Js) :-
    format("### T3. Statuts AVANT -> APRÈS, mode `complet`, par forme de requête~n~n| forme | requêtes | inchangées | gains | pertes | latéraux | pertes `etablie` -> moins | gains -> `etablie` |~n|---|---|---|---|---|---|---|---|~n"),
    forall(member(Fm, [a, b, c, d, e, tous]),
        (   findall(Cl-J, ( member(J, Js), J = j(Id, r(_, S1, _, _, _, _, _, _, _), r(_, S2, _, _, _, _, _, _, _), _, _), id_forme(Id, F0), ( Fm == tous ; Fm == F0 ), cmp(S1, S2, Cl) ), L),
            length(L, N), n(L, egal, Ne), n(L, gain, Ng), n(L, perte, Np), n(L, lateral, Nl),
            findall(x, ( member(perte-j(_, r(_, etablie, _, _, _, _, _, _, _), r(_, S, _, _, _, _, _, _, _), _, _), L), S \== etablie ), Pe), length(Pe, NPe),
            findall(x, ( member(gain-j(_, _, r(_, etablie, _, _, _, _, _, _, _), _, _), L)), Ge), length(Ge, NGe),
            format("| ~w | ~w | ~w | ~w | ~w | ~w | ~w | ~w |~n", [Fm, N, Ne, Ng, Np, Nl, NPe, NGe]) )),
    nl.
n(L, C, N) :- findall(x, member(C-_, L), X), length(X, N).

% transitions détaillées (statut AVANT, statut K⁻ (APRÈS sans alias réfutés), statut APRÈS) par groupe
t3b(Js) :-
    format("### T3b. Triplets (AVANT, K⁻, APRÈS) en mode `complet`, hors triplets constants~n~n| groupe | AVANT | K⁻ | APRÈS | requêtes |~n|---|---|---|---|---|~n"),
    findall(t(G, S1, SM, S2), ( member(j(Id, r(_, S1, _, _, _, _, _, _, _), r(_, S2, _, _, _, _, _, SM, _), _, _), Js), id_groupe(Id, G) ), T0),
    msort(T0, T1), clumped(T1, Cs),
    forall(( member(t(G, S1, SM, S2)-K, Cs), \+ ( S1 == S2, S2 == SM ) ), format("| ~w | ~w | ~w | ~w | ~w |~n", [G, S1, SM, S2, K])),
    aggregate_all(sum(K), ( member(t(_, S, S, S)-K, Cs) ), Inchg),
    aggregate_all(sum(K), member(_-K, Cs), Tot),
    format("~n(~w requêtes sur ~w ont le même statut AVANT, sous K⁻ et APRÈS.)~n~n", [Inchg, Tot]).

% --- T4 : renforcements : C_E / C_X / C_C contre le témoin K⁻ ----------------------------------------------------------------------------------------
% vérité de terrain : APRÈS est plus fort que K⁻ (rang) ; prédicteurs : C_E, C_X, C_C du prototype, sur les requêtes dont APRÈS a une preuve (rang >= 2)
t4(Js) :-
    findall(p(Ap, Ev, X, C, Verite), ( member(j(_, _, r(_, S2, _, _, E, X, C, SM, _), _, _), Js), rang(S2, R2), R2 >= 2, rang(SM, RM),
                                      ( R2 > RM -> Verite = plus_fort ; Verite = non ), Ap = S2, Ev = E ), Ps),
    format("### T4. Critères du prototype sur les requêtes APRÈS à preuve (`etablie` ou `etablie_sous_hypotheses`), contre le témoin K⁻~n~n| statut APRÈS | APRÈS plus fort que K⁻ | C_E depend | C_E independant | C_X depend | C_C contamine |~n|---|---|---|---|---|---|~n"),
    forall(( member(S, [etablie, etablie_sous_hypotheses]), member(V, [plus_fort, non]) ),
        (   include({S, V}/[p(S0, _, _, _, V0)]>>( S0 == S, V0 == V ), Ps, L), length(L, N),
            nb(L, E, depend, Nd), nb(L, E, independant, Ni), findall(x, member(p(_, _, depend, _, _), L), Lx), length(Lx, Nx),
            findall(x, member(p(_, _, _, contamine, _), L), Lc), length(Lc, Nc),
            format("| ~w | ~w (~w requêtes) | ~w | ~w | ~w | ~w |~n", [S, V, N, Nd, Ni, Nx, Nc]) )),
    nl.
nb(L, _, Val, N) :- findall(x, member(p(_, Val, _, _, _), L), X), length(X, N).

% --- T5 : complet contre attestees_seules -----------------------------------------------------------------------------------------------------------------
t5(Js) :-
    format("### T5. `complet` contre `attestees_seules`, par forme (requêtes dont les statuts diffèrent)~n~n| forme | AVANT : diffèrent | APRÈS : diffèrent | dont complet plus fort | dont complet plus faible | dont latéral |~n|---|---|---|---|---|---|~n"),
    forall(member(Fm, [a, b, c, d, e, tous]),
        (   findall(j(Id, A, B, C, D), ( member(j(Id, A, B, C, D), Js), id_forme(Id, F0), ( Fm == tous ; Fm == F0 ) ), L),
            findall(x, ( member(j(_, r(_, S1, _, _, _, _, _, _, _), _, r(_, S3, _, _, _, _, _, _, _), _), L), S1 \== S3 ), Av), length(Av, NAv),
            findall(Cl, ( member(j(_, _, r(_, S2, _, _, _, _, _, _, _), _, r(_, S4, _, _, _, _, _, _, _)), L), S2 \== S4, cmp(S4, S2, Cl) ), Ap), length(Ap, NAp),
            findall(x, member(gain, Ap), G), length(G, NG), findall(x, member(perte, Ap), P), length(P, NP), findall(x, member(lateral, Ap), La), length(La, NL),
            format("| ~w | ~w | ~w | ~w | ~w | ~w |~n", [Fm, NAv, NAp, NG, NP, NL]) )),
    nl.

% --- lignes illustratives : toutes les requêtes dont AVANT et APRÈS diffèrent, regroupées par (forme, clés), langues ramenées à fr-fr ou en-en --------------------------------
t6(Js) :-
    format("### T6. Requêtes qui changent de statut (langues fr-fr et en-en ; les couples fr-en / en-fr sont dans le TSV)~n~n| forme | clés | langues | AVANT | K⁻ | APRÈS (hypothèses) | C_E | C_X | C_C | attestees_seules (AVANT = APRÈS) |~n|---|---|---|---|---|---|---|---|---|---|~n"),
    forall(( member(j(Id, r(_, S1, _, _, _, _, _, _, _), r(_, S2, _, Ns, E, X, C, SM, _), r(_, SA, _, _, _, _, _, _, _), _), Js), S1 \== S2,
             id_langues(Id, LT-LQ), LT == LQ, id_forme(Id, F), id_cles(Id, Cs) ),
           format("| ~w | ~w | ~w | ~w | ~w | ~w ~w | ~w | ~w | ~w | ~w |~n", [F, Cs, LT, S1, SM, S2, Ns, E, X, C, SA])),
    nl.


% --- T5b : mêmes statuts mais hypothèses différentes entre complet et attestees_seules ------------------------------------------------------------------
t5b(Js) :-
    findall(x, ( member(j(_, r(_, S1, _, N1, _, _, _, _, _), _, r(_, S3, _, N3, _, _, _, _, _), _), Js), S1 == S3, N1 \== N3 ), A), length(A, NA),
    findall(x, ( member(j(_, _, r(_, S2, _, N2, _, _, _, _, _), _, r(_, S4, _, N4, _, _, _, _, _)), Js), S2 == S4, N2 \== N4 ), B), length(B, NB),
    format("### T5b. Mêmes statuts, natures d'hypothèses différentes entre `complet` et `attestees_seules`~n~nAVANT : ~w requêtes ; APRÈS : ~w requêtes.~n~n", [NA, NB]).

% --- T7 : paires par type de relation non attestée ------------------------------------------------------------------------------------------------------
t7(Js) :-
    format("### T7. Requêtes par paire de clés : une ligne par paire dont au moins une requête change de statut, et les paires à distincts non attesté (langues égales, fr-fr / en-en)~n~n| paire | requêtes (4 langues x 4 formes b-e) qui changent | forme(s) | gain | perte | latéral |~n|---|---|---|---|---|---|~n"),
    findall(Cles, ( member(j(Id, _, _, _, _), Js), id_cles(Id, Cles), length(Cles, 2) ), C0), sort(C0, Cs),
    forall(member(Cl, Cs),
        (   findall(F-Cmp, ( member(j(Id, r(_, S1, _, _, _, _, _, _, _), r(_, S2, _, _, _, _, _, _, _), _, _), Js), id_cles(Id, Cl), id_forme(Id, F), S1 \== S2, cmp(S1, S2, Cmp) ), L),
            ( L == [] -> true ; length(L, N), findall(F, member(F-_, L), Fs0), sort(Fs0, Fs),
            findall(x, member(_-gain, L), G), length(G, NG), findall(x, member(_-perte, L), P), length(P, NP), findall(x, member(_-lateral, L), La), length(La, NL),
            format("| ~w | ~w | ~w | ~w | ~w | ~w |~n", [Cl, N, Fs, NG, NP, NL]) ) )),
    findall(Cl, ( member(Cl, [['ALDOVRAND', 'BERENGUER'], ['YSOLINE', 'YSOLINE']]) ), Dist),
    forall(member(Cl, Dist),
        (   findall(x, ( member(j(Id, r(_, S1, _, _, _, _, _, _, _), r(_, S2, _, _, _, _, _, _, _), _, _), Js), id_cles(Id, Cl), S1 \== S2 ), D), length(D, ND),
            findall(x, ( member(j(Id, _, _, _, _), Js), id_cles(Id, Cl) ), T), length(T, NT),
            format("~n- paire ~w (distincts non attesté) : ~w requêtes mesurées, ~w changent de statut.~n", [Cl, NT, ND]) )),
    nl.

main :- charger, joints(Js), t1, t2, t3(Js), t3b(Js), t4(Js), t5(Js), t5b(Js), t6(Js), t7(Js).
