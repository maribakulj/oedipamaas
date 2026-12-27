:- encoding(utf8).
/*  P3 v0.3 : le lecteur des textes, sans analyseur (analyses UD écrites à la main). Attendus écrits d'après la
    spécification seule : SPEC_P3_v02.md § 7 (règle d'émission R1 à R8, forme de la préposition, cas tranchés),
    inchangée par SPEC_P3_v03.md § 7 ; v0.3 § 2.1 (forme de Λ, Λ1 à Λ6), § 4.1 et § 4.2 (bot, aucune valeur par
    défaut, le français sans correspondance déclarée), § 9 (I-T1 : G0 après = G0 avant plus des complement/3).

    Aucune ressource verbale n'est chargée ici (ni en CI) : le test ne demande aucun rôle décidé ; il demande que
    ceux que la spécification interdit ne le soient pas.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_lecteur.pl  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/assertions').
:- use_module('../../oedipamaas/socle/requetes').
:- use_module(donnees_p3v3/p3v3_analyses).
:- use_module(donnees_p3v3/arbre_de_base).
:- use_module(donnees_p3v3/strate).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

:- initialization(( unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE') )).

:- dynamic dossier/1.
:- prolog_load_context(directory, D), asserta(dossier(D)).

% =================================================================================================================
% Outils
% =================================================================================================================

lire(La, Specs, Fs, Pos) :-
    construire(Specs, Texte, Ph, Pos),
    once(interpretation:interpreter(Texte, La, description, Ph, Fs)).

couvre(Fs, Pos, Id, P) :- memberchk(d(Id, D, F), Pos), memberchk(passage(P, D0, F0), Fs), D0 =< D, F =< F0.
ent(Fs, Pos, Id, E) :- member(entite(E, _, P), Fs), couvre(Fs, Pos, Id, P), !.
evt(Fs, Pos, Id, V) :- member(evenement(V, _, P), Fs), couvre(Fs, Pos, Id, P), !.

complements(Fs, Cs) :- findall(V-L-E, member(complement(V, L, E), Fs), Cs0), msort(Cs0, Cs).

% les compléments attendus : les att(_, evenement, _, _) (R1) ; le reste est une abstention
voulus(Fs, Pos, Att, Cs) :-
    findall(V-L-E,
            ( member(att(P, evenement, L, C), Att),
              ( evt(Fs, Pos, P, V) -> true ; V = absent(P) ),
              ( ent(Fs, Pos, C, E) -> true ; E = sans_referent(C) ) ),
            Cs0),
    msort(Cs0, Cs).

rangs_case(Specs, Cases) :-
    findall(I, ( member(P, Specs), nth1(I, P, w(_, _, _, _, _, _, case)) ), Cases).

cas_emission(Id) :- cas(Id, _, _, Att), memberchk(att(_, evenement, _, _), Att).
cas_abstention(Id) :- cas(Id, _, _, Att), \+ memberchk(att(_, evenement, _, _), Att).

% =================================================================================================================
% Les cas écrits à la main
% =================================================================================================================

:- begin_tests(p3v3_emission).

test(complement_emis, [forall(cas_emission(Id)), true(Obtenu == Voulu)]) :-
    cas(Id, La, Specs, Att), lire(La, Specs, Fs, Pos), complements(Fs, Obtenu), voulus(Fs, Pos, Att, Voulu).

test(direction_gardee, [true(R1-R2 == [to]-[from])]) :-
    cas(en_to_passif, en, [Ws], _),
    once(select(w(c, to, to, C, T, H, R), Ws, w(c, from, from, C, T, H, R), Ws2)),
    lire(en, [Ws], Fs1, _), lire(en, [Ws2], Fs2, _),
    findall(L, member(complement(_, L, _), Fs1), R1), findall(L, member(complement(_, L, _), Fs2), R2).

test(graphe_valide, [forall(cas(Id, _, _, _)), true(Es == [])]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, _), rangs_case(Specs, Cases), ecarts_lambda(Cases, Fs, Es).

test(francais_sans_role_decide, [forall(cas(Id, fr, _, _)), true(D == [])]) :-
    cas(Id, fr, Specs, _), lire(fr, Specs, Fs, _), decides(Fs, D).

:- end_tests(p3v3_emission).

:- begin_tests(p3v3_abstention).

test(aucun_complement, [forall(cas_abstention(Id)), true(Cs == [])]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, _), complements(Fs, Cs).

test(aucune_strate_sans_complement, [forall(cas_abstention(Id)), true(F == [])]) :-
    cas(Id, La, Specs, _), lire(La, Specs, Fs, _),
    findall(X, ( member(X, Fs), ( X = choix(_, _, _) ; X = fait_en(_, _) ; X = exclu(_, _) ) ), F).

:- end_tests(p3v3_abstention).

% =================================================================================================================
% v0.2 § 7 : les cas tranchés
% =================================================================================================================

verbe_fin(['VerbForm'='Fin', 'Tense'='Pres']).

% « God speaks <prépositions> Cyrus » ; Cas : les mots case et fixed, tête y
dieu_parle(Cas, Specs) :-
    verbe_fin(T),
    append([ w(s, 'God', 'God', 'PROPN', [], v, nsubj), w(v, speaks, speak, 'VERB', T, 0, root) | Cas ],
           [ w(y, 'Cyrus', 'Cyrus', 'PROPN', [], v, obl) ], Ws),
    Specs = [Ws].
case(Id, Forme, Lemme, w(Id, Forme, Lemme, 'ADP', [], y, case)).

prepositions_de(La, Specs, Ls, Fs) :-
    lire(La, Specs, Fs, _), findall(L, member(complement(_, L, _), Fs), Ls).

% R5 : sans, without, après, after ; R6 : according to, selon
abstention(en, [without]).
abstention(en, [after]).
abstention(fr, [sans]).
abstention(fr, ['après']).
abstention(fr, [selon]).
abstention(en, [according, to]).
% R3 : deux « case » sans « fixed », aucun rangé
abstention(en, [from, out]).
abstention(fr, [depuis, vers]).

phrase_abstention(La, [P], Specs) :- case(c, P, P, C), phrase_de(La, [C], Specs).
phrase_abstention(en, [according, to], Specs) :-
    case(c, according, accord, C), phrase_de(en, [C, w(f, to, to, 'ADP', [], c, fixed)], Specs).
phrase_abstention(La, [P1, P2], Specs) :-
    [P1, P2] \== [according, to], case(c1, P1, P1, C1), case(c2, P2, P2, C2), phrase_de(La, [C1, C2], Specs).
phrase_de(en, Cas, Specs) :- dieu_parle(Cas, Specs).
phrase_de(fr, Cas, [[ w(s, 'Dieu', 'Dieu', 'PROPN', [], v, nsubj), w(v, parle, parler, 'VERB', T, 0, root) | Reste ]]) :-
    verbe_fin(T), append(Cas, [ w(y, 'Cyrus', 'Cyrus', 'PROPN', [], v, obl) ], Reste).

% § 7.2 : les quatre contractions, et elles seules
contraction(au, 'à').
contraction(aux, 'à').
contraction(du, de).
contraction(des, de).

:- begin_tests(p3v3_cas_tranches).

test(abstention, [forall(abstention(La, Ps)), true(Ls == [])]) :-
    once(phrase_abstention(La, Ps, Specs)), prepositions_de(La, Specs, Ls, _).

% témoin positif des mêmes phrases : avec « to » / « à », le complément est émis
test(temoin, [forall(member(La-P, [en-to, fr-'à'])), true(Ls == [P])]) :-
    case(c, P, P, C), phrase_de(La, [C], Specs), prepositions_de(La, Specs, Ls, _).

test(contraction, [forall(contraction(Lemme, L)), true(Ls == [L])]) :-
    case(c, Lemme, Lemme, C), phrase_de(fr, [C], Specs), prepositions_de(fr, Specs, Ls, _).

% limite : « au » dans un composé (« au-dessus de » : au dessus de) : chaque composant contracté est ramené
test(contraction_dans_un_compose, [true(Ls == ['à_dessus_de'])]) :-
    case(c, au, au, C),
    phrase_de(fr, [C, w(f1, dessus, dessus, 'ADV', [], c, fixed), w(f2, de, de, 'ADP', [], c, fixed)], Specs),
    prepositions_de(fr, Specs, Ls, _).

% R8 : « to Peter and John » : seul le premier conjoint
test(conjonction, [true(N-L == 1-[to])]) :-
    verbe_fin(T),
    Specs = [[ w(s, 'God', 'God', 'PROPN', [], v, nsubj), w(v, speaks, speak, 'VERB', T, 0, root),
               w(c, to, to, 'ADP', [], y, case), w(y, 'Peter', 'Peter', 'PROPN', [], v, obl),
               w(a, and, and, 'CCONJ', [], z, cc), w(z, 'John', 'John', 'PROPN', [], y, conj) ]],
    lire(en, Specs, Fs, Pos), findall(P, member(complement(_, P, _), Fs), L), length(L, N),
    ent(Fs, Pos, y, Y), assertion(memberchk(complement(_, to, Y), Fs)).

% verbe nié, verbe modal : le complément est émis, avec l'état de l'événement
test(verbe_nie_emis, [true(Ls == [to])]) :-
    Specs = [[ w(s, 'God', 'God', 'PROPN', [], v, nsubj), w(a, does, do, 'AUX', [], v, aux),
               w(n, not, not, 'PART', [], v, advmod), w(v, speak, speak, 'VERB', ['VerbForm'='Inf'], 0, root),
               w(c, to, to, 'ADP', [], y, case), w(y, 'Cyrus', 'Cyrus', 'PROPN', [], v, obl) ]],
    prepositions_de(en, Specs, Ls, Fs),
    assertion(member(evenement(_, speak, _), Fs)).

% aucune valeur par défaut : un verbe inconnu de toute ressource, avec « to », n'a aucun rôle décidé
test(verbe_inconnu_jamais_decide, [true(D == [])]) :-
    verbe_fin(T),
    Specs = [[ w(s, 'God', 'God', 'PROPN', [], v, nsubj), w(v, zorps, zorp, 'VERB', T, 0, root),
               w(c, to, to, 'ADP', [], y, case), w(y, 'Cyrus', 'Cyrus', 'PROPN', [], v, obl) ]],
    lire(en, Specs, Fs, _), assertion(member(complement(_, to, _), Fs)), decides(Fs, D).

% « by » hors passif : émis ; lecture relation(by) = bot dans le site (v0.3 § 7) : aucun rôle décidé
test(by_hors_passif, [true(Ls-D == [by]-[])]) :-
    cas(en_by_actif, en, Specs, _), prepositions_de(en, Specs, Ls, Fs), decides(Fs, D).

% R7 « comme pour un rôle » : un pronom personnel a un complément si et seulement si, en objet, il a un rôle
test(pronom_comme_un_role, [true(AComp == ARole)]) :-
    verbe_fin(T),
    cas(en_pronom, en, Specs, _), lire(en, Specs, Fs1, _),
    O = [[ w(s, 'Christ', 'Christ', 'PROPN', [], v, nsubj), w(v, sees, see, 'VERB', T, 0, root),
           w(p, him, he, 'PRON', ['PronType'='Prs'], v, obj) ]],
    lire(en, O, Fs2, _),
    ( member(complement(_, _, _), Fs1) -> AComp = oui ; AComp = non ),
    ( member(role(_, patient, _), Fs2) -> ARole = oui ; ARole = non ).

:- end_tests(p3v3_cas_tranches).

% =================================================================================================================
% Les mêmes propriétés sur des phrases générées (graine fixe 20261227 et OEDIPAMAAS_GRAINE_P3)
% =================================================================================================================

graine_l(20261227).
graine_l(G) :- graine(G).

fautifs(Graine, Controle) :-
    generer(Graine, Cas),
    findall(N-Id-La-Mots-E,
            ( member(cas(Id, La, [Mots], Att), Cas), ecart_genere(Controle, La, Mots, Att, E), E \== [],
              length(Mots, N) ),
            Fautifs),
    (   Fautifs == [] -> true
    ;   length(Fautifs, K), msort(Fautifs, [_-Id1-La1-Mots1-E1|_]),
        findall(Fo, member(w(_, Fo, _, _, _, _, _), Mots1), Fos), atomic_list_concat(Fos, ' ', Texte),
        format(user_error, "~np3v3 lecteur, ~w, graine ~d : ~d cas fautifs ; le plus court ~w ~w « ~w » : ~q~n",
               [Controle, Graine, K, Id1, La1, Texte, E1]),
        fail
    ).
ecart_genere(Controle, La, Mots, Att, E) :-
    ( lire(La, [Mots], Fs, Pos) -> controle(Controle, La, [Mots], Fs, Pos, Att, E) ; E = lecture_en_echec ).
controle(emission, _, _, Fs, Pos, Att, E) :-
    complements(Fs, O), voulus(Fs, Pos, Att, V), ( O == V -> E = [] ; E = [obtenu(O), attendu(V)] ).
controle(strate, La, Specs, Fs, _, _, E) :-
    rangs_case(Specs, Cases), ecarts_lambda(Cases, Fs, E0),
    ( La == fr, decides(Fs, D), D \== [] -> E = [francais_decide(D)|E0] ; E = E0 ).

:- begin_tests(p3v3_genere_lecteur).

test(couverture, [forall(graine_l(G))]) :-
    generer(G, Cas),
    assertion(( member(cas(_, _, _, A), Cas), memberchk(att(_, evenement, _, _), A) )),
    assertion(( member(cas(_, fr, _, B), Cas), memberchk(att(_, evenement, _, _), B) )),
    assertion(( member(cas(_, _, _, []), Cas) )).
test(emission, [forall(graine_l(G))]) :- fautifs(G, emission).
test(strate, [forall(graine_l(G))]) :- fautifs(G, strate).

:- end_tests(p3v3_genere_lecteur).

% =================================================================================================================
% Les attendus sont réalisables : l'événement et le référent de chaque complément attendu existent déjà dans la lecture,
% et aucun rôle ne relie ce couple (R2). Ce contrôle vaut avant comme après l'extension.
% =================================================================================================================

irrealisable(La, Specs, Att, X) :-
    lire(La, Specs, Fs, Pos), voulus(Fs, Pos, Att, Cs), member(V-L-E, Cs),
    (   V = absent(P) -> X = sans_evenement(P)
    ;   E = sans_referent(C) -> X = sans_referent(C)
    ;   memberchk(role(V, R, E), Fs) -> X = role_deja(L, R) ).

:- begin_tests(p3v3_attendus_realisables).

test(cas_ecrits, [true(Xs == [])]) :-
    findall(Id-X, ( cas(Id, La, Specs, Att), irrealisable(La, Specs, Att, X) ), Xs).
test(cas_generes, [forall(graine_l(G)), true(Xs == [])]) :-
    generer(G, Cas),
    findall(Id-X, ( member(cas(Id, La, Specs, Att), Cas), irrealisable(La, Specs, Att, X) ), Xs0),
    ( Xs0 = [A, B, C|_] -> Xs = [A, B, C] ; Xs = Xs0 ).

:- end_tests(p3v3_attendus_realisables).

% =================================================================================================================
% I-T1 (v0.3 § 9) : le graphe d'après = le graphe d'avant plus des complement/3 (et Λ à part)
% =================================================================================================================

cas_compares(Cas) :-
    findall(c(Id, La, Specs), cas(Id, La, Specs, _), Ecrits),
    findall(c(g(G, I), La, [Mots]), ( graine_l(G), generer(G, L), member(cas(g(I), La, [Mots], _), L) ), Gen),
    append(Ecrits, Gen, Cas).

:- begin_tests(p3v3_i_t1, [condition(base_disponible)]).

test(g0_inchange, [true(Fautifs == [])]) :-
    cas_compares(Cas),
    findall(cas(I, La, Texte, Ph), ( member(c(I, La, Specs), Cas), construire(Specs, Texte, Ph, _) ), Entrees),
    dossier(Dir), directory_file_path(Dir, 'donnees_p3v3/base_lecteur.pl', Script),
    lancer_sur_la_base(Script, Entrees, [], Sorties),
    length(Entrees, N), length(Sorties, N),
    findall(I-diff(Plus, Moins),
            ( member(cas(I, La, Texte, Ph), Entrees), memberchk(res(I, Fs0), Sorties),
              once(interpretation:interpreter(Texte, La, description, Ph, Fs)),
              sans_p3(Fs, Fs1), msort(Fs1, A), msort(Fs0, B), A \== B,
              subtract(A, B, Plus), subtract(B, A, Moins) ),
            Fautifs0),
    ( Fautifs0 = [F|_] -> length(Fautifs0, K), format(user_error, "~nI-T1 : ~d cas, premier ~q~n", [K, F]) ; true ),
    Fautifs = Fautifs0.

:- end_tests(p3v3_i_t1).

:- ( base_disponible -> true
   ; format(user_error, "~nAVERTISSEMENT : commit de base absent, groupe p3v3_i_t1 sauté~n", []) ).
