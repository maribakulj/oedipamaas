/*  Tests indépendants, d'après la seule spécification « Identité des entités et trois catégories de codes (protocole 1.10) », v0.1 du
    31/12 et ses amendements v0.2 (V1 à V9), v0.3 (W1 à W4) et v0.3.1 du 1/1 (notée SPEC ; sections A, B et D), et docs/VERSIONS_LIBELLE.md pour la règle des
    versions. Du code testé, seuls l'interface (noms, arités, formes des termes et des champs) est reprise. Le texte de la raison
    cumulée suit ajouter_les_versions de sortie_noyau.pl (PR 176), à quoi V8 renvoie.
    Les cohérences du protocole (SPEC § C) et le bout en bout par la commande (cas D.9) sont dans
    test_identite_categories_protocole_independant.pl.

    Sans donnée externe : K d'essai écrit à la main (k_identite_essai.pl), index de requêtes, édition des libellés et graphes écrits ici.
    Le monde d'essai des versions : la notation N n'a de libellé qu'en fr (la version est seule : établie) ; une autre langue présente,
    sans attestation, la bloque ; le registre des défauts est déclaré absent.

    GÉNÉRATEURS : graine fixée 3112, et graine variable par la variable d'environnement OEDIPAMAAS_GRAINE_IDENTITE (affichée).
    Quand une campagne exige que des genres de cas soient tirés, elle tire au-delà de N jusqu'à les avoir (tirer_couvrant/6, 20 × N
    au plus) : la présence d'un genre ne dépend pas de la chance sur N cas.

    INTERFACES QUE LA SPEC NE NOMME PAS (dites ici, à vérifier contre l'implémentation ; chacune est isolée dans un seul prédicat) :
      - le calcul de la catégorie : aucun prédicat nommé ; les tests passent par codage:coder/5 puis sortie_noyau:codes_vers_json/6 et lisent
        le champ `categorie` du code traduit (evaluer/2) ;
      - les versions courantes que la catégorie compare à celles d'une strate (V7) : l'avant-dernier argument de
        sortie_noyau:codes_vers_json/7.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(yall)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(aggregate)).
:- use_module(library(time)).
:- use_module(library(crypto)).
:- use_module(library(prolog_wrap)).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/signature_famille', []).
:- use_module('../../oedipamaas/socle/identite_famille', []).
:- use_module('../../oedipamaas/socle/categories', []).
:- use_module('../../oedipamaas/socle/alias_refutes', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module(k_identite_essai, []).
:- use_module(k_identite_alias, []).

:- dynamic requetes_index:requete_compilee/8.
:- dynamic iconclass:libelle/3.
:- dynamic fidelite:registre_absent_declare/0.
:- dynamic forme_des_strates_vue/1.

% l'édition d'essai : N (et M) en fr seulement ; de et it existent dans l'édition (par TEMOIN)
installer_l_edition :-
    retractall(iconclass:libelle(_, _, _)),
    forall(member(N-L, ['N'-fr, 'M'-fr, 'TEMOIN'-de, 'TEMOIN'-it]), assertz(iconclass:libelle(N, L, "libellé d'essai"))),
    ( fidelite:registre_absent_declare -> true ; assertz(fidelite:registre_absent_declare) ).
:- initialization(installer_l_edition, now).

% =============================================================================================================================
% Outils communs
% =============================================================================================================================

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_IDENTITE', A), atom_number(A, G) -> true
    ;   get_time(T), G is truncate(T * 1000) mod 1000000 ),
    format(user_error, "~N% graine variable : OEDIPAMAAS_GRAINE_IDENTITE=~w~n", [G]).

sig(F, S) :- signature_famille:signature(classe, F, S).

% Campagnes dont la non-vacuité exige que des genres de cas soient tirés : les N premiers cas, puis d'autres tant qu'un genre de Requis
% manque, 20 × N au plus. call(Cas, Genre) tire et contrôle un cas ; un cas en échec fait échouer la campagne. La suite aléatoire des N
% premiers cas est celle d'une campagne de N cas.
:- meta_predicate tirer_couvrant(+, +, +, +, 1, -).
tirer_couvrant(Campagne, Graine, N, Requis, Cas, Genres) :-
    Borne is 20 * N,
    tirer_couvrant_(1, N-Borne, Requis, Cas, Campagne-Graine, Genres).
tirer_couvrant_(I, N-Borne, Manquants0, Cas, Campagne-Graine, [K|Ks]) :-
    (   call(Cas, K) -> true ; format(user_error, "~Ncampagne ~w, graine ~w : le cas ~d échoue~n", [Campagne, Graine, I]), fail ),
    exclude(==(K), Manquants0, Manquants),
    (   I >= N, Manquants == [] -> Ks = []
    ;   I >= Borne
    ->  format(user_error, "~Ncampagne ~w, graine ~w : ~q jamais tiré en ~d cas (borne 20 × ~d)~n", [Campagne, Graine, Manquants, I, N]),
        fail
    ;   I1 is I + 1,
        tirer_couvrant_(I1, N-Borne, Manquants, Cas, Campagne-Graine, Ks) ).

% une domain_error est levée (SPEC § A.2 : « toute entrée non conforme est une domain_error »)
leve_domain_error(Goal) :-
    catch(( Goal -> R = vrai ; R = faux ), error(domain_error(_, _), _), R = domaine),
    assertion(R == domaine).

avec_clauses(Clauses, Goal) :-
    setup_call_cleanup(maplist([C, Ref]>>assertz(C, Ref), Clauses, Refs), once(Goal), maplist(erase, Refs)).

% Listes : la liste des clauses de codage:familles_justifiees/1, chacune une liste d'entrées
avec_politique(Listes, Goal) :-
    maplist([L, codage:familles_justifiees(L)]>>true, Listes, Cs), avec_clauses(Cs, Goal).

% --- Les strates --------------------------------------------------------------------------------------------------------------
% SPEC § B.3 et V9 : strates_qualifiees/1, une clause porte une liste. Le type de Mesure (« identifiant non vide ») n'est pas fixé :
% atome, sinon chaîne, selon ce que politique_du_noyau/1 accepte et publie.
versions_essai(versions("identite essai 1", "base-essai", "regles-essai")).

forme_des_strates(F) :- forme_des_strates_vue(F), !.
forme_des_strates(F) :-
    sig(type(v(x), chien), S), versions_essai(V),
    (   member(F0, [atome, chaine]), mesure_de(F0, M),
        catch(avec_clauses([categories:strates_qualifiees([strate(sonde, fr, S, [inventaire_mot_egal], 'A', M, V)])],
                           sortie_noyau:politique_du_noyau(P)), _, fail),
        get_dict(strates, P, Ss), length(Ss, 1)
    ->  F = F0
    ;   F = atome
    ),
    assertz(forme_des_strates_vue(F)).
mesure_de(atome, mesure_essai).
mesure_de(chaine, "mesure_essai").

avec_strates([], Goal) :- !, once(Goal).
avec_strates(Ss, Goal) :- avec_clauses([categories:strates_qualifiees(Ss)], Goal).

% strate(Id, Langue, Signature, Natures) avec les valeurs d'essai
strate_essai(Id, L, Sig, Ns, strate(Id, L, Sig, Ns, 'A', M, V)) :- forme_des_strates(F), mesure_de(F, M), versions_essai(V).

% --- Les versions du libellé (V1 ; docs/VERSIONS_LIBELLE.md) ---------------------------------------------------------------------
% avec_monde(+AutresLangues, +Entrees, +Lignes, +Goal) : N a aussi un libellé dans AutresLangues ; Entrees : la politique des versions
% (versions_libelle:versions_attestees/1) ; Lignes : les langues où N a aussi une définition « compilee » (sur la requête F)
avec_monde(Langues, Entrees, Lignes, F, Goal) :-
    findall(iconclass:libelle('N', L, "texte"), member(L, Langues), C1),
    ( Entrees == [] -> C2 = [] ; C2 = [versions_libelle:versions_attestees(Entrees)] ),
    findall(requetes_index:requete_compilee('N', L, classe, requete('N', F), aucune, compilee, [], classe/1/[[type]]),
            member(L, Lignes), C3),
    append([C1, C2, C3], Cs),
    avec_clauses(Cs, Goal).

attestation(F, LQ, version_attestee(S, LQ, notations(['N']), qualification(essai, '2027-01-01', 'docs/essai.md'))) :- sig(F, S).
exclusion(N, L, version_exclue(N, L, source_essai)).

% le tirage des campagnes : des genres pris dans une suite écrite à la main (a au rang 1, b au rang Rang)
genre_au_rang(Compteur, Rang, Genre) :-
    arg(1, Compteur, I0), I is I0 + 1, nb_setarg(1, Compteur, I), ( I =:= Rang -> Genre = b ; Genre = a ).

:- begin_tests(tirage_couvrant).
% couvert dans les N premiers : exactement N cas, comme une campagne de N cas
test(couvert_dans_les_n_premiers, [forall(member(Rang, [1, 5]))]) :-
    tirer_couvrant(essai, 0, 5, [a, b], genre_au_rang(c(0), Rang), Gs), length(Gs, L), assertion(L == 5).
% couvert après N : le tirage s'arrête au premier cas qui complète ; limite : le dernier rang permis, 20 × N
test(couvert_apres_n, [forall(member(Rang, [6, 37, 100]))]) :-
    tirer_couvrant(essai, 0, 5, [a, b], genre_au_rang(c(0), Rang), Gs), length(Gs, L), assertion(L == Rang).
test(jamais_couvert_dans_la_borne, [fail]) :-
    tirer_couvrant(essai, 0, 5, [a, b], genre_au_rang(c(0), 101), _).
test(un_cas_en_echec_fait_echouer, [fail]) :-
    tirer_couvrant(essai, 0, 5, [], [G]>>(G = a, fail), _).
:- end_tests(tirage_couvrant).

% =============================================================================================================================
% A.1 : les paires libres. Oracle de force brute écrit d'après SPEC § A.1
% =============================================================================================================================

% les sélections : tous les enfants d'un « et », un enfant d'un « ou » (NOYAU § 3)
selection(et(Fs), S) :- !, maplist(selection, Fs, Ss), append(Ss, S).
selection(ou(Fs), S) :- !, member(F, Fs), selection(F, S).
selection(A, [A]).

est_contrainte(meme(_, _)).
est_contrainte(distincts(_, _)).
est_contrainte(nombre(_, _)).

tous_les_atomes(F, As) :- findall(A, ( sub_formule(F, A), A \= et(_), A \= ou(_) ), As).
sub_formule(F, F).
sub_formule(et(Fs), G) :- member(F, Fs), sub_formule(F, G).
sub_formule(ou(Fs), G) :- member(F, Fs), sub_formule(F, G).

% la sorte « événement » est globale (bien formée : sorte unique) : premier argument de evenement/2 et de role/3
variables_d_evenement(F, Es) :-
    tous_les_atomes(F, As),
    findall(E, ( member(A, As), ( A = evenement(E, _) ; A = role(E, _, _) ) ), Es0), sort(Es0, Es).

variables_d_atome(type(X, _), [X]).
variables_d_atome(nom(X, _), [X]).
variables_d_atome(propriete(X, _), [X]).
variables_d_atome(evenement(X, _), [X]).
variables_d_atome(role(E, _, X), [E, X]).
variables_d_atome(relation(X, _, Y), [X, Y]).
variables_d_atome(genre(_), []).

% les variables de référent des ATOMES d'une sélection (pas des contraintes)
referents_de_selection(S, Evs, Vs) :-
    findall(V, ( member(A, S), \+ est_contrainte(A), variables_d_atome(A, Va), member(V, Va), \+ memberchk(V, Evs) ), Vs0),
    sort(Vs0, Vs).

% la classe de X : fermeture réflexive, symétrique, transitive des meme/2 de la sélection
classe_de(S, X, C) :- fermer(S, [X], [X], C).
fermer(_, [], Vus, C) :- !, sort(Vus, C).
fermer(S, [X|A], Vus, C) :-
    findall(Y, ( ( member(meme(X, Y), S) ; member(meme(Y, X), S) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys),
    append(A, Ys, A1), append(Vus, Ys, Vus1), fermer(S, A1, Vus1, C).

distinctes_dans(S, CX, CY) :-
    member(distincts(A, B), S), ( memberchk(A, CX), memberchk(B, CY) ; memberchk(A, CY), memberchk(B, CX) ), !.

% libre_dans(+Selection, +Evenements, -X, -Y) : X @< Y, ni identiques ni distinctes
libre_dans(S, Evs, X, Y) :-
    referents_de_selection(S, Evs, Vs),
    member(X, Vs), member(Y, Vs), X @< Y,
    classe_de(S, X, CX), \+ memberchk(Y, CX),
    classe_de(S, Y, CY), \+ distinctes_dans(S, CX, CY).

% coargumentale (V5) : un même événement a pour rôles X' identique à X et Y' identique à Y dans la sélection
nature(S, X, Y, N) :-
    classe_de(S, X, CX), classe_de(S, Y, CY),
    ( member(role(E, _, X1), S), memberchk(X1, CX), member(role(E, _, Y1), S), memberchk(Y1, CY) -> N = coargumentale ; N = simple ).

oracle_paires(F, Ps) :-
    variables_d_evenement(F, Evs),
    findall((X-Y)-N, ( selection(F, S), libre_dans(S, Evs, X, Y), nature(S, X, Y, N) ), L0),
    sort(L0, L), group_pairs_by_key(L, G),
    maplist([(X-Y)-Ns, paire(X, Y, N)]>>( memberchk(coargumentale, Ns) -> N = coargumentale ; N = simple ), G, Ps0),
    msort(Ps0, Ps).

% les variables v(N) et les noms N sont tenus pour la même chose (les formes de sortie ne sont pas fixées au-delà)
nv(v(N), N) :- !.
nv(N, N).
normaliser_paire(paire(X, Y, N), paire(A, B, N)) :- nv(X, A), nv(Y, B).

% paires_libres/2 de l'implémentation : liste triée, X @< Y (contrôlé ici), puis noms normalisés
paires_impl(F, Ps) :-
    identite_famille:paires_libres(F, Ps0),
    assertion(is_list(Ps0)),
    ( msort(Ps0, Ps0), sort(Ps0, Ps0) -> true ; format(user_error, "~Nliste non triée ou avec doublon : ~q~n", [Ps0]), fail ),
    forall(member(paire(X, Y, N), Ps0), ( assertion(X @< Y), assertion(memberchk(N, [simple, coargumentale])) )),
    maplist(normaliser_paire, Ps0, Ps1), msort(Ps1, Ps).

oracle_normalise(F, Ps) :-
    oracle_paires(F, Ps0), maplist(normaliser_paire, Ps0, Ps1), msort(Ps1, Ps).

% --- Le générateur de formules bien formées ------------------------------------------------------------------------------------
ref_gen(v(X)) :- random_member(X, [x, y, z, w]).
ev_gen(v(E)) :- random_member(E, [e, f]).
mot_gen(W) :- random_member(W, [lion, felin, homme, pomme]).

atome_gen(A) :- random_between(1, 12, K), atome_gen(K, A).
atome_gen(1, type(X, W)) :- ref_gen(X), mot_gen(W).
atome_gen(2, type(X, W)) :- ref_gen(X), mot_gen(W).
atome_gen(3, type(X, W)) :- ref_gen(X), mot_gen(W).
atome_gen(4, propriete(X, W)) :- ref_gen(X), mot_gen(W).
atome_gen(5, nom(X, ['GEORGES'])) :- ref_gen(X).
atome_gen(6, relation(X, de, Y)) :- ref_gen(X), ref_gen(Y).
atome_gen(7, role(E, R, X)) :- ev_gen(E), ref_gen(X), random_member(R, [agent, patient]).
atome_gen(8, role(E, R, X)) :- ev_gen(E), ref_gen(X), random_member(R, [agent, patient]).
atome_gen(9, role(E, R, X)) :- ev_gen(E), ref_gen(X), random_member(R, [theme, instrument]).
atome_gen(10, evenement(E, tenir)) :- ev_gen(E).
atome_gen(11, genre(portrait)).
atome_gen(12, type(X, W)) :- ref_gen(X), mot_gen(W).

formule_gen(0, A) :- !, atome_gen(A).
formule_gen(D, F) :-
    random_between(1, 10, K), D1 is D - 1,
    (   K =< 3 -> random_between(2, 3, N), length(Fs, N), maplist(formule_gen(D1), Fs), F = ou(Fs)
    ;   K =< 7 -> et_gen(D1, F)
    ;   atome_gen(F) ).
et_gen(D, et(Ms)) :-
    random_between(1, 4, N), length(Fs, N), maplist(membre_gen(D), Fs),
    findall(V, ( member(A, Fs), A \= et(_), A \= ou(_), variables_d_atome(A, Va), member(V, Va),
                 V = v(Nom), memberchk(Nom, [x, y, z, w]) ), Vs0),
    sort(Vs0, Vs),
    (   Vs == [] -> Cs = []
    ;   random_between(0, 3, C0), C is max(0, C0 - 1), length(Cs, C), maplist(contrainte_gen(Vs), Cs) ),
    append(Fs, Cs, Ms).
membre_gen(D, F) :- ( maybe(0.3) -> formule_gen(D, F) ; atome_gen(F) ).
contrainte_gen(Vs, C) :-
    random_member(X, Vs), random_member(Y, Vs),
    random_between(1, 7, K),
    ( K =< 3, X \== Y -> C = distincts(X, Y) ; K =< 6 -> C = meme(X, Y) ; C = nombre(X, 2) ).

formule_bien_formee(F) :-
    repeat,
    ( maybe(0.85) -> et_gen(2, F) ; formule_gen(3, F) ),
    requetes:bien_formee(requete(t, F), []), !.

% --- Les campagnes A.1 ----------------------------------------------------------------------------------------------------------
campagne_oracle(Graine, N) :-
    set_random(seed(Graine)),
    findall(R, ( between(1, N, _), formule_bien_formee(F), comparer_a_l_oracle(F, R) ), Rs),
    aggregate_all(count, member(r(ok, _, _), Rs), NOk),
    findall(F-D, member(r(faux(D), F, _), Rs), Faux),
    aggregate_all(count, member(r(_, _, vide), Rs), NV), aggregate_all(count, member(r(_, _, simple), Rs), NS),
    aggregate_all(count, member(r(_, _, coarg), Rs), NC),
    format(user_error, "~N% oracle, graine ~w : ~d formules (~d sans paire, ~d simples, ~d avec coargumentale)~n", [Graine, N, NV, NS, NC]),
    ( Faux = [F1-D1|_] -> length(Faux, K), format(user_error, "~N~d désaccord(s), graine ~w ; premier : ~q ~q~n", [K, Graine, F1, D1]) ; true ),
    assertion(Faux == []), assertion(NOk =:= N),
    assertion(NV > N // 20), assertion(NS > N // 10), assertion(NC > N // 20).      % la campagne n'est pas vide
comparer_a_l_oracle(F, r(R, F, Genre)) :-
    oracle_normalise(F, PO),
    paires_impl(F, PI),
    ( PI == PO -> R = ok ; R = faux(oracle(PO)-impl(PI)) ),
    ( PO == [] -> Genre = vide ; memberchk(paire(_, _, coargumentale), PO) -> Genre = coarg ; Genre = simple ).

% renommage des variables : la sortie est l'image renommée
renommer_vars(M, v(N), v(N1)) :- !, memberchk(N-N1, M).
renommer_vars(M, L, L1) :- is_list(L), !, maplist(renommer_vars(M), L, L1).
renommer_vars(M, T, U) :- compound(T), !, T =.. [F|As], maplist(renommer_vars(M), As, Bs), U =.. [F|Bs].
renommer_vars(_, T, T).

renommage(M) :-
    random_permutation([p, q, r, s], R), random_permutation([g, h], E),
    pairs_keys_values(M1, [x, y, z, w], R), pairs_keys_values(M2, [e, f], E), append(M1, M2, M).

image_paire(M, paire(A, B, N), P) :-
    memberchk(A-A1, M), memberchk(B-B1, M), ( A1 @< B1 -> P = paire(A1, B1, N) ; P = paire(B1, A1, N) ).

permuter(et(Fs), et(Gs)) :- !, maplist(permuter, Fs, Hs), random_permutation(Hs, Gs).
permuter(ou(Fs), ou(Gs)) :- !, maplist(permuter, Fs, Hs), random_permutation(Hs, Gs).
permuter(A, A).

campagne_metamorphique(Graine, N) :-
    set_random(seed(Graine)),
    forall(between(1, N, _), ( formule_bien_formee(F), metamorphoses(F, Graine) )).
metamorphoses(F, G) :-
    paires_impl(F, P),
    renommage(M), renommer_vars(M, F, F1), paires_impl(F1, P1),
    maplist(image_paire(M), P, P0), msort(P0, PR),
    exiger(P1 == PR, renommage, G, F-F1-P-P1),
    permuter(F, F2), paires_impl(F2, P2), exiger(P2 == P, permutation, G, F-F2-P-P2),
    ajout_de_meme(F, P, G), ajout_de_distincts(F, P, G),
    sig(F, S), identite_famille:paires_libres_de_signature(S, PS0),
    maplist(normaliser_paire, PS0, PS), natures(PS, NS), natures(P, NP),
    exiger(NS == NP, signature, G, F-S-P-PS0).

natures(Ps, Ns) :- maplist([paire(_, _, N), N]>>true, Ps, Ns0), msort(Ns0, Ns).
couples(Ps, Cs) :- maplist([paire(A, B, _), A-B]>>true, Ps, Cs0), sort(Cs0, Cs).

exiger(Goal, Nom, G, Cas) :-
    ( call(Goal) -> true ; format(user_error, "~Npropriété ~w, graine ~w : ~q~n", [Nom, G, Cas]), fail ).

deux_referents(F, v(X), v(Y)) :-
    findall(Z, ( tous_les_atomes(F, As), member(A, As), variables_d_atome(A, Va), member(v(Z), Va), memberchk(Z, [x, y, z, w]) ), Zs0),
    sort(Zs0, Zs), Zs = [_, _|_], random_member(X, Zs), select(X, Zs, R), random_member(Y, R).

% ajouter meme(X, Y) ne crée aucune paire, et (X, Y) n'en est plus une
ajout_de_meme(F, P, G) :-
    (   deux_referents(F, X, Y), F1 = et([F, meme(X, Y)]), requetes:bien_formee(requete(t, F1), [])
    ->  paires_impl(F1, P1), couples(P, C), couples(P1, C1),
        nv(X, A), nv(Y, B), msort([A, B], [U, V]),
        exiger(( ord_subset(C1, C), \+ memberchk(U-V, C1) ), ajout_de_meme, G, F1-P-P1)
    ;   true ).
ajout_de_distincts(F, P, G) :-
    (   deux_referents(F, X, Y), F1 = et([F, distincts(X, Y)]), requetes:bien_formee(requete(t, F1), [])
    ->  paires_impl(F1, P1), couples(P, C), couples(P1, C1),
        nv(X, A), nv(Y, B), msort([A, B], [U, V]),
        exiger(( ord_subset(C1, C), \+ memberchk(U-V, C1) ), ajout_de_distincts, G, F1-P-P1)
    ;   true ).

% --- Les cas fixes A.1 (SPEC § D, 4 à 7) ----------------------------------------------------------------------------------------
roles_xy(Ds, et([evenement(v(e), tenir), role(v(e), agent, v(x)), role(v(e), patient, v(y))|Ds])).

fixe(une_variable, type(v(x), lion), []).                                                                       % D.7 (F1)
fixe(deux_atomes_une_variable, et([type(v(x), lion), type(v(x), felin)]), []).
fixe(deux_types, et([type(v(x), homme), type(v(y), pomme)]), [paire(x, y, simple)]).
fixe(relation_de, et([relation(v(x), de, v(y))]), [paire(x, y, simple)]).                                        % D.5
fixe(meme_direct, et([type(v(x), lion), type(v(y), felin), meme(v(x), v(y))]), []).                               % D.5
fixe(meme_inverse, et([type(v(x), lion), type(v(y), felin), meme(v(y), v(x))]), []).
fixe(meme_reflexif, et([type(v(x), lion), type(v(y), felin), meme(v(x), v(x))]), [paire(x, y, simple)]).
fixe(distincts_direct, et([type(v(x), lion), type(v(y), felin), distincts(v(x), v(y))]), []).
fixe(distincts_inverse, et([type(v(x), lion), type(v(y), felin), distincts(v(y), v(x))]), []).
fixe(fermeture_meme_puis_distincts,                                                                              % D.5
     et([type(v(x), lion), type(v(y), lion), type(v(z), lion), meme(v(x), v(y)), distincts(v(y), v(z))]), []).
fixe(fermeture_transitive,
     et([type(v(x), lion), type(v(y), lion), type(v(z), lion), type(v(w), lion), meme(v(x), v(y)), meme(v(z), v(y)), meme(v(w), v(z))]), []).
fixe(distincts_transitif_non,            % x≠y et y≠z ne disent rien de x et z
     et([type(v(x), lion), type(v(y), lion), type(v(z), lion), distincts(v(x), v(y)), distincts(v(y), v(z))]), [paire(x, z, simple)]).
fixe(nombre_ne_dit_rien, et([type(v(x), lion), type(v(y), lion), nombre(v(x), 2)]), [paire(x, y, simple)]).
fixe(ou_branches_differentes, ou([type(v(x), lion), type(v(y), felin)]), []).                                     % D.6
fixe(ou_dans_une_branche, ou([type(v(x), lion), et([type(v(x), homme), type(v(y), pomme)])]), [paire(x, y, simple)]). % D.6
fixe(ou_meme_dans_une_branche_seulement,
     et([type(v(x), lion), type(v(y), felin), ou([meme(v(x), v(y)), type(v(x), homme)])]), [paire(x, y, simple)]).
fixe(ou_meme_dans_les_deux_branches, et([type(v(x), lion), type(v(y), felin), ou([meme(v(x), v(y)), meme(v(y), v(x))])]), []).
fixe(roles_sans_distincts, F, [paire(x, y, coargumentale)]) :- roles_xy([], F).                                  % D.4
fixe(roles_avec_distincts, F, []) :- roles_xy([distincts(v(x), v(y))], F).                                       % D.4
fixe(roles_avec_meme, F, []) :- roles_xy([meme(v(x), v(y))], F).
fixe(roles_meme_variable, et([evenement(v(e), tenir), role(v(e), agent, v(x)), role(v(e), patient, v(x))]), []).
fixe(roles_de_deux_evenements,
     et([role(v(e), agent, v(x)), role(v(f), patient, v(y))]), [paire(x, y, simple)]).
fixe(roles_de_deux_branches, ou([role(v(e), agent, v(x)), role(v(e), patient, v(y))]), []).
fixe(roles_dans_une_branche,
     et([type(v(x), homme), type(v(y), pomme), ou([et([role(v(e), agent, v(x)), role(v(e), patient, v(y))]), genre(portrait)])]),
     [paire(x, y, coargumentale)]).
fixe(distincts_dans_une_branche_seulement,
     et([role(v(e), agent, v(x)), role(v(e), patient, v(y)), ou([distincts(v(x), v(y)), genre(portrait)])]),
     [paire(x, y, coargumentale)]).
fixe(coargumentales_a_meme_pres,                                                                                  % V5
     et([role(v(e), agent, v(x)), role(v(e), patient, v(z)), type(v(y), homme), meme(v(z), v(y))]),
     [paire(x, y, coargumentale), paire(x, z, coargumentale)]).
fixe(coargumentales_par_les_deux_identites,                                                                      % V5, limite
     et([type(v(x), homme), type(v(y), pomme), role(v(e), agent, v(z)), role(v(e), patient, v(w)), meme(v(x), v(z)), meme(v(y), v(w))]),
     [paire(w, x, coargumentale), paire(w, z, coargumentale), paire(x, y, coargumentale), paire(y, z, coargumentale)]).
fixe(meme_role_deux_fois,
     et([role(v(e), agent, v(x)), role(v(e), agent, v(y))]), [paire(x, y, coargumentale)]).
fixe(evenements_sans_paire, et([evenement(v(e), tenir), evenement(v(f), tenir)]), []).
fixe(evenement_et_referent, et([evenement(v(e), tenir), type(v(x), lion)]), []).
fixe(genre_seul, genre(portrait), []).

:- begin_tests(a1_paires_libres).

test(cas_fixes, [forall(fixe(Nom, F, Attendu))]) :-
    assertion(requetes:bien_formee(requete(t, F), [])),
    paires_impl(F, P), assertion(Nom-P == Nom-Attendu).
% l'oracle lui-même est d'accord avec les cas écrits à la main (il marche seul)
test(oracle_contre_les_cas_fixes, [forall(fixe(Nom, F, Attendu))]) :-
    oracle_normalise(F, P), assertion(Nom-P == Nom-Attendu).
test(oracle_graine_fixee) :- campagne_oracle(3112, 2500).
test(oracle_graine_variable) :- graine_variable(G), campagne_oracle(G, 2000).
test(metamorphiques_graine_fixee) :- campagne_metamorphique(3112, 700).
test(metamorphiques_graine_variable) :- graine_variable(G), campagne_metamorphique(G, 500).
test(signature_cas_fixes, [forall(fixe(Nom, F, Attendu))]) :-
    sig(F, S), identite_famille:paires_libres_de_signature(S, P0),
    maplist(normaliser_paire, P0, P), natures(P, N1), natures(Attendu, N2), assertion(Nom-N1 == Nom-N2).
test(signature_variables_v1) :-                       % « la même chose sur la forme écrite d'une signature (variables v1…) »
    sig(et([type(v(x), homme), type(v(y), pomme)]), S), identite_famille:paires_libres_de_signature(S, P0),
    maplist(normaliser_paire, P0, P), assertion(P == [paire(v1, v2, simple)]).

% --- la borne : « au-delà, resource_error, jamais un résultat partiel » --------------------------------------------------------
resultat_ou_ressource(F, R) :-
    catch(catch(call_with_time_limit(60, ( identite_famille:paires_libres(F, P0) -> maplist(normaliser_paire, P0, P), R = ok(P) ; R = echec )),
                error(resource_error(_), _), R = ressource),
          time_limit_exceeded, R = ni_resultat_ni_resource_error_en_60_s).

% 2^30 sélections ; la paire (x, y) n'est libre que dans UNE d'elles : une énumération tronquée la manquerait
branches_cachees(Alt, et([type(v(x), lion), type(v(y), felin)|Ous])) :-
    length(Ous, 30), maplist({Alt}/[ou([meme(v(x), v(y)), Alt])]>>true, Ous).
test(borne_paire_cachee_dans_une_selection_sur_2_puissance_30) :-
    branches_cachees(type(v(x), homme), F),
    resultat_ou_ressource(F, R), ( R == ressource -> true ; assertion(R == ok([paire(x, y, simple)])) ).
test(borne_aucune_paire_sur_2_puissance_30) :-
    branches_cachees(meme(v(y), v(x)), F),
    resultat_ou_ressource(F, R), ( R == ressource -> true ; assertion(R == ok([])) ).
test(borne_grand_nombre_de_paires) :-
    numlist(1, 40, Is),
    maplist([I, ou([type(v(A), lion), type(v(B), felin)])]>>( atom_concat(a, I, A), atom_concat(b, I, B) ), Is, Ous),
    resultat_ou_ressource(et(Ous), R),
    ( R == ressource -> true ; assertion(( R = ok(P), length(P, 3120) )) ).       % C(80, 2) - 40

:- end_tests(a1_paires_libres).

% =============================================================================================================================
% A.2 : l'entrée de politique
% =============================================================================================================================

s_libre(S) :- sig(et([type(v(x), homme), type(v(y), pomme)]), S).
s_sans(S) :- sig(type(v(x), lion), S).
s_coarg(S) :- roles_xy([], F), sig(F, S).
s_coarg_distincts(S) :- roles_xy([distincts(v(x), v(y))], F), sig(F, S).
s_meme(S) :- sig(et([type(v(x), lion), type(v(y), felin), meme(v(x), v(y))]), S).
s_mixte(S) :- sig(et([role(v(e), agent, v(x)), role(v(e), patient, v(y)), type(v(z), lion)]), S).   % une coargumentale et deux simples
s_relation(S) :- sig(relation(v(x), de, v(y)), S).

regime(classes_distinctes).
regime(coreference_comprise).

acceptee(Entrees) :- avec_politique([Entrees], codage:familles_de_la_politique(Es)), sort(Entrees, T), assertion(Es == T).
refusee(Entrees) :- avec_politique([Entrees], leve_domain_error(codage:familles_de_la_politique(_))).

entree_de(aucun, S, famille_justifiee(S, fr)) :- !.
entree_de(R, S, famille_justifiee(S, fr, R)).

:- begin_tests(a2_politique).

test(sans_paire_arite_2, [forall(member(P, [s_sans, s_meme, s_coarg_distincts]))]) :-          % D.4, D.7
    call(P, S), acceptee([famille_justifiee(S, fr)]).
test(sans_paire_regime_refuse, [forall(( member(P, [s_sans, s_meme, s_coarg_distincts]), regime(R) ))]) :-
    call(P, S), refusee([famille_justifiee(S, fr, R)]).
test(paire_libre_sans_regime_refusee, [forall(member(P, [s_libre, s_relation]))]) :-           % D.1
    call(P, S), refusee([famille_justifiee(S, fr)]).
test(paire_libre_avec_regime, [forall(( member(P, [s_libre, s_relation]), regime(R) ))]) :-
    call(P, S), acceptee([famille_justifiee(S, fr, R)]).
test(coargumentale_jamais_approuvable, [forall(( member(P, [s_coarg, s_mixte]), member(F, [aucun, classes_distinctes, coreference_comprise]) ))]) :-
    call(P, S), ( F == aucun -> refusee([famille_justifiee(S, fr)]) ; refusee([famille_justifiee(S, fr, F)]) ).    % D.4
test(regime_inconnu_refuse, [forall(member(R, [sans_objet, "classes_distinctes", classes_separees, f(classes_distinctes), 1, _]))]) :-
    s_libre(S), refusee([famille_justifiee(S, fr, R)]).
test(regime_inconnu_sans_paire_refuse) :- s_sans(S), refusee([famille_justifiee(S, fr, autre)]).
test(deux_regimes_pour_un_couple_refuses) :-
    s_libre(S),
    refusee([famille_justifiee(S, fr, classes_distinctes), famille_justifiee(S, fr, coreference_comprise)]).
test(deux_regimes_dans_deux_clauses_refuses) :-
    s_libre(S),
    avec_politique([[famille_justifiee(S, fr, classes_distinctes)], [famille_justifiee(S, fr, coreference_comprise)]],
                   leve_domain_error(codage:familles_de_la_politique(_))).
test(meme_entree_deux_fois_admise) :-                                                           % limite
    s_libre(S), E = famille_justifiee(S, fr, classes_distinctes),
    avec_politique([[E], [E, E]], codage:familles_de_la_politique(Es)), assertion(Es == [E]).
test(deux_langues_deux_regimes_admis) :-                                                        % négatif : (Sig, LQ), pas Sig
    s_libre(S), acceptee([famille_justifiee(S, fr, classes_distinctes), famille_justifiee(S, en, coreference_comprise)]).
test(une_entree_valide_ne_sauve_pas_l_autre) :-
    s_libre(S), s_sans(T),
    refusee([famille_justifiee(T, fr), famille_justifiee(S, fr)]),
    refusee([famille_justifiee(S, fr, classes_distinctes), famille_justifiee(T, fr, classes_distinctes)]).
test(forme_inconnue_refusee, [forall(member(E, [famille_justifiee(_), famille_justifiee(a, b, c, d), autre(x)]))]) :-
    refusee([E]).

% générateur : la signature d'une formule au hasard, les trois formes d'entrée ; l'attendu vient de l'oracle
campagne_admission(Graine, N) :-
    set_random(seed(Graine)),
    tirer_couvrant(admission, Graine, N, [vide, simple, coarg, evenements], cas_admission(Graine), _).   % la campagne n'est pas vide
cas_admission(Graine, Genre) :- formule_bien_formee(F), admission(F, Graine, Genre).
admission(F, Graine, Genre) :-
    oracle_paires(F, PL), sig(F, S),
    (   deux_evenements(F) -> Genre = evenements                                    % W3
    ;   PL == [] -> Genre = vide ; memberchk(paire(_, _, coargumentale), PL) -> Genre = coarg ; Genre = simple ),
    forall(member(Forme, [aucun, classes_distinctes, coreference_comprise]),
           ( entree_de(Forme, S, E), attendu_admis(Genre, Forme, Att),
             avec_politique([[E]], catch(( codage:familles_de_la_politique(_) -> Obs = admise ; Obs = echec ),
                                         error(domain_error(_, _), _), Obs = refusee)),
             exiger(Obs == Att, admission(Forme, Genre), Graine, F-S-Obs) )).
% W3 : une sélection porte deux variables d'événement (meme ne s'applique pas aux événements : requête mal formée)
deux_evenements(F) :-
    selection(F, S), findall(E, ( member(A, S), ( A = evenement(E, _) ; A = role(E, _, _) ) ), Es0), sort(Es0, [_, _|_]), !.
attendu_admis(vide, aucun, admise) :- !.
attendu_admis(simple, classes_distinctes, admise) :- !.
attendu_admis(simple, coreference_comprise, admise) :- !.
attendu_admis(_, _, refusee).

test(generateur_admission_graine_fixee) :- campagne_admission(3112, 250).
test(generateur_admission_graine_variable) :- graine_variable(G), campagne_admission(G, 250).

:- end_tests(a2_politique).

% =============================================================================================================================
% W3 : deux événements dans une sélection : approuvable sous aucun régime
% =============================================================================================================================

% meme événement x agent des deux ; y en plus : arités 2 et 3
q_ev(deux_evenements_une_variable,
     et([evenement(v(e), tenir), role(v(e), agent, v(x)), evenement(v(f), tenir), role(v(f), agent, v(x))])).
q_ev(deux_evenements_deux_variables,
     et([type(v(y), lion), evenement(v(e), tenir), role(v(e), agent, v(x)), evenement(v(f), tenir), role(v(f), agent, v(y))])).
q_ev(deux_evenements_par_les_seuls_roles, et([role(v(e), agent, v(x)), role(v(f), patient, v(x))])).
q_ev(deux_evenements_sans_role, et([type(v(x), lion), evenement(v(e), tenir), evenement(v(f), tenir)])).
q_ev(meme_sur_les_referents_ne_joint_pas_les_evenements,
     et([evenement(v(e), tenir), role(v(e), agent, v(x)), evenement(v(f), tenir), role(v(f), agent, v(y)), meme(v(x), v(y))])).
q_ev(deux_evenements_dans_une_branche,
     et([type(v(x), lion), ou([genre(portrait), et([role(v(e), agent, v(x)), role(v(f), agent, v(x))])])])).

q_un_ev(un_evenement, et([evenement(v(e), tenir), role(v(e), agent, v(x))])).
q_un_ev(un_evenement_deux_roles_distincts,
        et([evenement(v(e), tenir), role(v(e), agent, v(x)), role(v(e), patient, v(y)), distincts(v(x), v(y))])).
q_un_ev(un_evenement_par_branche,
        ou([et([evenement(v(e), tenir), role(v(e), agent, v(x))]), et([evenement(v(f), tenir), role(v(f), patient, v(x))])])).

:- begin_tests(w3_evenements, [cleanup(vider_index)]).

test(deux_evenements_jamais_approuvables,
     [forall(( q_ev(Nom, F), member(Rg, [aucun, classes_distinctes, coreference_comprise]) ))]) :-
    assertion(requetes:bien_formee(requete(t, F), [])), sig(F, S), entree_de(Rg, S, E),
    catch(( avec_politique([[E]], codage:familles_de_la_politique(_)) -> R = admise ; R = echec ),
          error(domain_error(_, _), _), R = refusee),
    assertion(Nom-Rg-R == Nom-Rg-refusee).
test(un_evenement_reste_approuvable, [forall(q_un_ev(_, F))]) :-
    assertion(requetes:bien_formee(requete(t, F), [])), sig(F, S), acceptee([famille_justifiee(S, fr)]).
test(un_evenement_avec_paire_libre_approuvable) :-                      % positif, arité 3
    F = et([type(v(y), lion), evenement(v(e), tenir), role(v(e), agent, v(x))]), sig(F, S),
    forall(regime(R), acceptee([famille_justifiee(S, fr, R)])).
% meme/2 ne s'applique pas aux événements (contrainte_sur_evenement) : l'exception « identifiées par meme » de W3 est sans objet
test(meme_sur_les_evenements_est_mal_forme) :-
    F = et([evenement(v(e), tenir), evenement(v(f), tenir), meme(v(e), v(f))]),
    requetes:bien_formee(requete(t, F), Es), assertion(Es \== []).
test(statut_deux_evenements_sur_un_seul) :-                              % le cas de la revue : ni arité 2 ni arité 3
    q_ev(deux_evenements_une_variable, F), sig(F, S),
    G = [e(e1, homme, p_1)]-[evenement(v1, tenir, p_1), polarite(v1, pos), modalite(v1, affirme), portee(v1, represente),
                             enonciateur(v1, auteur), role(v1, agent, e1)],
    statut(F, G, [], St, _), assertion(St == etablissable),
    leve_domain_error(statut(F, G, [famille_justifiee(S, fr)], _, _)).

:- end_tests(w3_evenements).

% =============================================================================================================================
% W1 (v0.3.1) : sous « classes distinctes », un code n'est établi, exploitable ou certifié que s'il le serait à la fois sur toutes ses
% preuves (règle de main) et sur ses seules preuves du régime
% =============================================================================================================================

% noms(+Entite, +Passage, +Noms, -Faits)
noms(E, P, Noms, Faits) :-
    findall(Fs, ( nth1(I, Noms, Nom), atomic_list_concat([n, E, I], '_', A), nomme(E, Nom, P, A, Fs) ), L), append(L, Faits).
% une entité d'essai : profil(Nom, Mot, Noms)
profil(david_goliath, homme, ['David', 'Goliath']).          % deux noms liés par le seul alias réfuté
profil(samuel_saul, homme, ['Samuel', 'Saul']).              % liés par un alias certain
profil(lion_samuel_saul, lion, ['Samuel', 'Saul']).          % un lion qui porte ces noms : peut remplir x et y
profil(samuel, homme, ['Samuel']).
profil(lion, lion, []).
profil(felin, felin, []).
profil(ours, ours, []).                                      % inventaire clos par postulat
profil(aigle, aigle, []).

graphe_de_profils(Profils, Es-Extra) :-
    findall(I-Pr, nth1(I, Profils, Pr), L),
    maplist([I-Pr, e(E, W, P), Fs]>>( atom_concat(e, I, E), atom_concat(p_, I, P), profil(Pr, W, Noms), noms(E, P, Noms, Fs) ), L, Es, Fss),
    append(Fss, F0),
    findall(distinct(A, B), ( member(e(A, _, _), Es), member(e(B, _, _), Es), A @< B ), Ds),
    append(F0, Ds, Extra).

% le cas de la revue (C1), y remplacé par « un lion » pour que la preuve à deux entités existe seule
q_noms(et([nom(v(x), ['DAVID', 'SAMUEL']), nom(v(x), ['GOLIATH', 'SAUL']), type(v(y), lion)])).
q_cloture(ou([et([type(v(x), lion), type(v(y), felin)]), et([type(v(x), ours), type(v(y), ours)])])).

% le code N de F sur ces entités, famille approuvée sous Regime, par le K à alias ; Retirer : oui | non
code_w1(F, Profils, Regime, Retirer, J) :-
    sig(F, S), graphe_de_profils(Profils, Es-X),
    evaluer(c{q: F, es: Es, extra: X, politique: [famille_justifiee(S, fr, Regime)], k: k_identite_alias, retirer_hors_regime: Retirer}, J).

% ce que W1 compare : statut, exploitabilité, certification (et la catégorie 1 qui la suit)
observe(J, o(St, Ex, Certifie, Cat)) :-
    St = J.satisfaction.statut, get_dict(exploitabilite, J, E), get_dict(exploitable, E, B), get_dict(raison, E, Ra), Ex = B-Ra,
    ( J.usage.classe == "certifie" -> Certifie = oui ; Certifie = non ),
    ( J.categorie.classe == "etabli" -> Cat = etabli ; Cat = autre ).
couples_xy(J, L) :- findall(X-Y, ( member(P, J.satisfaction.preuves), X = P.referents.x, Y = P.referents.y ), L0), msort(L0, L).

% la condition de main : exploitable ⇒ toutes les preuves acceptées et aucune à clôture postulée (le seul postulat de ce K est une clôture)
condition_de_main(J) :-
    (   J.exploitabilite.exploitable == true
    ->  J.qualification.postulats == [], forall(member(P, J.satisfaction.preuves), get_dict(verificateur, P, "accepte"))
    ;   true ).
% jamais plus favorable : ce que J1 accorde, J0 l'accorde aussi
pas_plus_favorable(o(St1, B1-_, C1, Cat1), o(St0, B0-_, C0, Cat0)) :-
    ( St1 == "etabli" -> St0 == "etabli" ; true ), ( B1 == true -> B0 == true ; true ),
    ( C1 == oui -> C0 == oui ; true ), ( Cat1 == etabli -> Cat0 == etabli ; true ).

% le vérificateur refuse, le temps du but, la preuve qui lie (x, y) à Couple
:- dynamic refus_essai/1.
avec_refus(Couple, Goal) :-
    setup_call_cleanup(
        ( assertz(refus_essai(Couple)),
          wrap_predicate(verificateur:verifier(_, _, _, _, P, V), essai_refus, Interne,
                         ( user:preuve_refusee(P) -> V = rejete([essai]) ; Interne )) ),
        once(Goal),
        ( unwrap_predicate(verificateur:verifier/6, essai_refus), retractall(refus_essai(_)) )).
preuve_refusee(preuve(_, _, _, Sigma, _, _)) :- memberchk(v(x)-X, Sigma), memberchk(v(y)-Y, Sigma), refus_essai(X-Y).

:- begin_tests(w1_preuves_hors_regime, [cleanup(vider_index)]).

% montage : trois graphes, leurs preuves (le statut et la garde C_E existante, pas le code nouveau)
test(montage) :-
    q_noms(F),
    code_w1(F, [david_goliath, lion], classes_distinctes, non, J1), couples_xy(J1, L1), assertion(L1 == ["e1"-"e2"]),
    code_w1(F, [lion_samuel_saul], classes_distinctes, non, J2), couples_xy(J2, L2), assertion(L2 == ["e1"-"e1"]),
    code_w1(F, [david_goliath, lion_samuel_saul], classes_distinctes, non, J3), couples_xy(J3, L3),
    assertion(L3 == ["e1"-"e2", "e2"-"e2"]).
test(la_preuve_du_regime_seule_depend_de_l_alias_refute) :-
    q_noms(F), code_w1(F, [david_goliath, lion], classes_distinctes, non, J),
    assertion(J.satisfaction.statut == "etabli"), assertion(J.exploitabilite.exploitable == false),
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, "alias réfuté : ")), assertion(J.usage.classe \== "certifie").
test(la_preuve_hors_regime_seule_ne_donne_rien) :-
    q_noms(F), code_w1(F, [lion_samuel_saul], classes_distinctes, non, J), assertion(J.satisfaction.statut == "etablissable").
% le contre-exemple de la revue (C1)
test(la_preuve_hors_regime_ne_rachete_pas_l_alias_refute) :-
    q_noms(F), code_w1(F, [david_goliath, lion_samuel_saul], classes_distinctes, non, J),
    assertion(J.satisfaction.statut == "etabli"),
    assertion(J.exploitabilite.exploitable == false), assertion(J.usage.classe \== "certifie"),
    assertion(J.categorie.classe \== "etabli"), assertion(condition_de_main(J)),
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, "alias réfuté : ")),
    couples_xy(J, L), assertion(L == ["e1"-"e2", "e2"-"e2"]).             % elles restent montrées
test(coreference_comprise_rien_ne_change) :-                             % positif : la preuve indépendante compte
    q_noms(F), code_w1(F, [david_goliath, lion_samuel_saul], coreference_comprise, non, J),
    assertion(J.exploitabilite.exploitable == true), assertion(J.usage.classe == "certifie").
test(une_preuve_independante_du_regime_rachete) :-                       % limite : la garde ne doit pas tout bloquer
    q_noms(F), code_w1(F, [david_goliath, samuel_saul, lion], classes_distinctes, non, J),
    assertion(J.satisfaction.statut == "etabli"), assertion(J.exploitabilite.exploitable == true),
    assertion(J.usage.classe == "certifie").
% les conditions universelles se lisent sur TOUTES les preuves : une preuve hors régime à clôture postulée ou refusée bloque
test(montage_cloture) :-
    q_cloture(F), code_w1(F, [lion, felin, ours], classes_distinctes, non, J), couples_xy(J, L),
    assertion(L == ["e1"-"e1", "e1"-"e2", "e3"-"e3"]), assertion(J.satisfaction.statut == "etabli"), assertion(J.qualification.postulats \== []).
test(la_preuve_hors_regime_a_cloture_postulee_bloque_comme_sur_main) :-
    q_cloture(F), code_w1(F, [lion, felin, ours], classes_distinctes, non, J),
    assertion(J.exploitabilite.exploitable == false), assertion(J.exploitabilite.raison == "clôture postulée"),
    assertion(J.usage.classe \== "certifie"), assertion(J.categorie.classe \== "etabli"), assertion(condition_de_main(J)),
    code_w1(F, [lion, felin, ours], coreference_comprise, non, Jm), assertion(Jm.exploitabilite.exploitable == false).
test(sans_la_preuve_a_cloture_exploitable) :-                           % positif : le blocage vient bien d'elle
    q_cloture(F), code_w1(F, [lion, felin], classes_distinctes, non, J),
    observe(J, O), assertion(O = o("etabli", true-_, oui, etabli)), assertion(condition_de_main(J)).
test(la_preuve_du_regime_a_cloture_postulee_bloque) :-                   % négatif
    q_cloture(F), code_w1(F, [ours, ours], classes_distinctes, non, J), assertion(J.exploitabilite.exploitable == false).
test(preuve_hors_regime_refusee_bloque_comme_sur_main, [forall(member(Couple, [e1-e1, e3-e3]))]) :-
    q_cloture(F), sig(F, S), graphe_de_profils([lion, felin, ours], Es-X),
    Cas = c{q: F, es: Es, extra: X, politique: [famille_justifiee(S, fr, classes_distinctes)], k: k_identite_alias, rejeter: [Couple]},
    avec_refus(Couple, evaluer(Cas, J)),
    assertion(J.satisfaction.statut == "rejete_par_le_verificateur"), assertion(J.exploitabilite.exploitable == false),
    assertion(J.usage.classe \== "certifie"), assertion(J.categorie.classe \== "etabli").

% Les invariants (v0.3.1) : jamais plus favorable que le code privé de ses preuves hors régime, ni que main (toutes les preuves comptent :
% « coréférence comprise » ; et exploitable ⇒ toutes acceptées, aucune à clôture postulée)
q_au_hasard(F) :-
    random_member(T, [noms, noms, noms, types]),
    (   T == noms
    ->  random_member(X1, [['DAVID', 'SAMUEL'], ['SAMUEL'], ['DAVID']]), random_member(X2, [['GOLIATH', 'SAUL'], ['SAUL'], ['GOLIATH']]),
        random_member(AY, [type(v(y), lion), type(v(y), felin), nom(v(y), ['SAMUEL'])]),
        F = et([nom(v(x), X1), nom(v(x), X2), AY])
    ;   random_member(A-B, [lion-felin, felin-felin, lion-lion]), random_member(C-D, [ours-ours, felin-felin, aigle-aigle]),
        F = ou([et([type(v(x), A), type(v(y), B)]), et([type(v(x), C), type(v(y), D)])]) ).
profils_au_hasard(et(_), Ps) :- !,
    profils_parmi([david_goliath, david_goliath, lion_samuel_saul, lion_samuel_saul, samuel_saul, lion], Ps).
profils_au_hasard(_, Ps) :- profils_parmi([lion, felin, felin, ours, ours, aigle], Ps).
profils_parmi(Pool, Ps) :- random_between(1, 3, N), length(Ps, N), maplist({Pool}/[P]>>random_member(P, Pool), Ps).

campagne_w1(Graine, N) :-
    set_random(seed(Graine)),
    % la campagne n'est pas vide, dans les deux sens
    tirer_couvrant(w1, Graine, N, [mele_exploitable, mele_bloque], cas_w1(Graine), Gs),
    comptes_w1(Gs, NX, NB, NM), length(Gs, Tires),
    format(user_error, "~N% W1, graine ~w : preuves mêlées : ~d établis exploitables, ~d établis bloqués, ~d non établis, \
sur ~d cas tirés (minimum ~d)~n", [Graine, NX, NB, NM, Tires, N]),
    % le taux de cas établis mêlés se juge sur les N premiers cas, sans tirage supplémentaire
    length(Premiers, N), append(Premiers, _, Gs), comptes_w1(Premiers, NX1, NB1, _),
    assertion(NX1 + NB1 > N // 20).
comptes_w1(Gs, NX, NB, NM) :-
    aggregate_all(count, member(mele_exploitable, Gs), NX), aggregate_all(count, member(mele_bloque, Gs), NB),
    aggregate_all(count, member(mele, Gs), NM).
cas_w1(Graine, Genre) :-
    q_au_hasard(F), profils_au_hasard(F, Profils),
    sig(F, S), graphe_de_profils(Profils, Es-X), index_essai([e('N', F, compilee, [])]), graphe(Es, X, G, _),
    avec_monde([], [], [], F, avec_politique([[famille_justifiee(S, fr, classes_distinctes)]], coder(k_identite_alias, G, Codes))),
    (   memberchk(code('N', St, Ps, _), Codes), is_list(Ps),
        include(oracle_dans_le_regime(classes_distinctes, F), Ps, Dedans), Dedans \== [], length(Ps, NP), length(Dedans, ND), ND < NP
    ->  code_w1(F, Profils, classes_distinctes, non, J1), code_w1(F, Profils, classes_distinctes, oui, J0),
        code_w1(F, Profils, coreference_comprise, non, Jm),
        observe(J1, O1), observe(J0, O0), observe(Jm, Om),
        Cas = F-Profils-avec(O1)-sans(O0)-main(Om),
        exiger(pas_plus_favorable(O1, O0), plus_favorable_que_sans_les_preuves_hors_regime, Graine, Cas),
        exiger(pas_plus_favorable(O1, Om), plus_favorable_que_main, Graine, Cas),
        exiger(condition_de_main(J1), condition_de_main, Graine, Cas),
        ( St \== etabli -> Genre = mele ; J1.exploitabilite.exploitable == true -> Genre = mele_exploitable ; Genre = mele_bloque )
    ;   Genre = sans_melange ).

test(invariant_graine_fixee) :- campagne_w1(3112, 150).
test(invariant_graine_variable) :- graine_variable(G), campagne_w1(G, 150).
% régression : les 150 premiers cas de cette graine n'ont aucun établi bloqué (échec de la CI avant le tirage complémentaire)
test(invariant_graine_761220) :- campagne_w1(761220, 150).

:- end_tests(w1_preuves_hors_regime).

% =============================================================================================================================
% Les graphes, l'index d'essai, le codage
% =============================================================================================================================

% graphe(+Entites, +Extra, -Graphe, -Texte) : e(Id, Mot, Passage) ; un passage (0, 3) par entité, lu dans un texte fait des mots
graphe(Es, Extra, [texte(T), doc(fr, inconnu)|Fs], T) :-
    findall(W, member(e(_, W, _), Es), Ws), atomics_to_string(Ws, " ", T0), string_concat(T0, " et la suite du texte", T),
    findall(X, ( member(e(E, W, P), Es),
                 member(X, [entite(E, W, P), polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), L1),
    findall(passage(P, 0, 3), member(e(_, _, P), Es), L2),
    append([L1, L2, Extra], Fs).

nomme(E, Nom, P, A, [nom(A, E, Nom, P), polarite(A, pos), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]).
role_de_tenir(E1, E2, [evenement(v1, tenir, p_1), polarite(v1, pos), modalite(v1, affirme), portee(v1, represente), enonciateur(v1, auteur),
                       role(v1, agent, E1), role(v1, patient, E2)]).

% les graphes des cas D.1 et D.2
g_un_lion([e(e1, lion, p_1)], []).
g_lion_et_felin([e(e1, lion, p_1), e(e2, felin, p_2)], [distinct(e1, e2)]).
g_lion_et_felin_coreferents([e(e1, lion, p_1), e(e2, felin, p_2)], [coref(e1, e2)]).       % deux mentions, une classe
g_un_pierre([e(e1, homme, p_1)], X) :- nomme(e1, 'Pierre', p_1, n1, X).
g_pierre_et_cephas([e(e1, homme, p_1), e(e2, homme, p_2)], X) :-
    nomme(e1, 'Pierre', p_1, n1, A), nomme(e2, 'Cephas', p_2, n2, B), append([distinct(e1, e2)|A], B, X).

index_essai(Entrees) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(e(N, F, St, Rs), Entrees),
           assertz(requetes_index:requete_compilee(N, fr, classe, requete(N, F), aucune, St, Rs, classe/1/[[type]]))),
    codage:reindexer.
vider_index :- retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer.

coder(G, Codes) :- coder(k_identite_essai, G, Codes).
coder(K, G, Codes) :- codage:coder(fr, G, indexe, [k(K), normaliser(non)], Codes).

% le statut du code 'N' (suffisante F, compilée) sous la politique Entrees
statut(F, Es-Extra, Entrees, St, Preuves) :-
    index_essai([e('N', F, compilee, [])]), graphe(Es, Extra, G, _),
    avec_politique([Entrees], coder(G, Codes)),
    ( memberchk(code('N', St0, D, _), Codes) -> St = St0, Preuves = D ; St = absent, Preuves = [] ).

preuves_du_code(D, Ps) :- ( is_list(D) -> Ps = D ; Ps = [] ).

% --- A.3 sur les preuves : l'oracle du régime ------------------------------------------------------------------------------------
% SPEC § A.3 : « pour chaque paire libre dont les deux variables sont liées par la substitution de la preuve et présentes dans la
% sélection prouvée, les deux valeurs (représentants de classe) diffèrent »
oracle_dans_le_regime(coreference_comprise, _, _) :- !.
oracle_dans_le_regime(classes_distinctes, F, preuve(_, _, _, Sigma, Js, _)) :-
    findall(A, ( member(j(_, A, J), Js), J \= contrainte(_) ), Atomes),
    variables_d_evenement(F, Evs), referents_de_selection(Atomes, Evs, Presents),
    oracle_paires(F, Ps),
    forall(( member(paire(X, Y, _), Ps), memberchk(X-Vx, Sigma), memberchk(Y-Vy, Sigma), memberchk(X, Presents), memberchk(Y, Presents) ),
           Vx \== Vy).

% --- la recherche de contre-exemples : requêtes et graphes au hasard --------------------------------------------------------------
% attendus : (a) « etabli » sous classes_distinctes seulement si le graphe a une solution qui met chaque paire libre sur deux classes
% (force brute, sans le moteur) ; (b) « etabli » si et seulement si une preuve rendue est dans le régime ; (c) preuve_dans_le_regime/3 dit
% comme l'oracle ; (d) coreference_comprise : etabli ; (e) preuves inchangées
mot_de_graphe(W) :- random_member(W, [lion, lion, felin, homme, pomme]).
mot_d_entite(Mots, I, W) :- ( maybe(0.85), Mots \== [] -> length(Mots, L), K is (I - 1) mod L, nth0(K, Mots, W) ; mot_de_graphe(W) ).
sous_mot(W, W).
sous_mot(lion, felin).

requete_types(F) :-
    repeat,
    random_between(2, 3, K), length(Vs0, K), append(Vs0, _, [x, y, z]),
    maplist([V, type(v(V), W)]>>mot_de_graphe(W), Vs0, As),
    (   maybe(0.35) -> random_member(A, Vs0), random_member(B, Vs0),
        ( A \== B, maybe -> Cs = [distincts(v(A), v(B))] ; Cs = [meme(v(A), v(B))] ) ; Cs = [] ),
    (   maybe(0.4) -> random_member(U, Vs0), mot_de_graphe(W1), random_member(U2, Vs0), mot_de_graphe(W2),
        ( U \== U2, maybe -> R2 = [meme(v(U), v(U2))] ; R2 = [] ),
        Ou = [ou([et([type(v(U), W1)|R2]), type(v(U2), W2)])] ; Ou = [] ),
    append([As, Cs, Ou], Ms), F = et(Ms),
    requetes:bien_formee(requete(t, F), []),
    oracle_paires(F, Ps), Ps \== [], !.

% les mots des entités sont le plus souvent ceux de la requête, pour que la campagne atteigne des statuts établis
graphe_au_hasard(F, Es, Extra, Classes) :-
    tous_les_atomes(F, As), findall(W, member(type(_, W), As), Mots),
    random_between(1, 3, N), numlist(1, N, Is),
    maplist({Mots}/[I, e(E, W, P)]>>( atom_concat(e, I, E), atom_concat(p_, I, P), mot_d_entite(Mots, I, W) ), Is, Es),
    findall(E1-E2, ( member(e(E1, _, _), Es), member(e(E2, _, _), Es), E1 @< E2 ), Couples),
    maplist([e(E1, _, _), [E1]]>>true, Es, Cl0),
    foldl([A-B, C0, C]>>( maybe(0.2) -> fusionner(A, B, C0, C) ; C = C0 ), Couples, Cl0, Classes),
    findall(coref(A, B), ( member([A|R], Classes), member(B, R) ), Corefs),
    findall(distinct(A, B), ( member(A-B, Couples), \+ ( member(C, Classes), memberchk(A, C), memberchk(B, C) ) ), Dists),
    append(Corefs, Dists, Extra).
fusionner(A, B, Cs0, Cs) :-
    select(CA, Cs0, R), memberchk(A, CA), !,
    ( memberchk(B, CA) -> Cs = Cs0 ; select(CB, R, R1), memberchk(B, CB), append(CA, CB, C), msort(C, Cm), Cs = [Cm|R1] ).
fusionner(_, _, Cs, Cs).

% solutions du graphe, sans le moteur : une classe par variable de la sélection
vrai_sur(Es, Classe, T) :- member(E, Classe), member(e(E, W, _), Es), sous_mot(W, T), !.
solution(F, Es, Classes, S, Aff) :-
    selection(F, S), referents_de_selection(S, [], Vs),
    maplist({Classes}/[V, V-C]>>member(C, Classes), Vs, Aff),
    forall(member(type(X, T), S), ( memberchk(X-C, Aff), vrai_sur(Es, C, T) )),
    forall(member(meme(X, Y), S), ( memberchk(X-C1, Aff), memberchk(Y-C2, Aff), C1 == C2 )),
    forall(member(distincts(X, Y), S), ( memberchk(X-C1, Aff), memberchk(Y-C2, Aff), C1 \== C2 )).
solution_dans_le_regime(F, Es, Classes) :-
    oracle_paires(F, Ps),
    solution(F, Es, Classes, _, Aff),
    forall(( member(paire(X, Y, _), Ps), memberchk(X-C1, Aff), memberchk(Y-C2, Aff) ), C1 \== C2), !.

% =============================================================================================================================
% A.3 : la règle de statut
% =============================================================================================================================

q_lion_felin(et([type(v(x), lion), type(v(y), felin)])).
sig_approuvee(S) :- s_libre(S).           % D.1 : approuvée d'après type(x,homme) ∧ type(y,pomme)

pol_libre(R, [famille_justifiee(S, fr, R)]) :- sig_approuvee(S).

q_ce8(et([nom(v(x), ['PIERRE', 'SIMON']), nom(v(y), ['PIERRE', 'CEPHAS'])])).

attendu_d1(classes_distinctes, g_un_lion, etablissable).
attendu_d1(classes_distinctes, g_lion_et_felin, etabli).
attendu_d1(classes_distinctes, g_lion_et_felin_coreferents, etablissable).
attendu_d1(coreference_comprise, g_un_lion, etabli).
attendu_d1(coreference_comprise, g_lion_et_felin, etabli).
attendu_d1(coreference_comprise, g_lion_et_felin_coreferents, etabli).

reg_reel(Nom, Es-Extra) :- call(Nom, Es, Extra).

% la preuve JSON du code 'N', après traduction, sous la politique
traduire(Es, Extra, F, CompSt, Rs, Entrees, J) :-
    evaluer(c{q: F, es: Es, extra: Extra, comp: CompSt, raisons: Rs, politique: Entrees}, J).

% evaluer(+Cas, -J) : le code 'N' traduit (un dict de la sortie). Clés facultatives et leurs défauts : voir defaut/1.
defaut(c{comp: compilee, raisons: [], extra: [], politique: [], strates: [], autres_langues: [], entrees_versions: [],
         lignes: [], usage: "normal", kversion: defaut, verdicts: "accepte", annexe: defaut, document: complet, statut_force: aucun,
         k: k_identite_essai, retirer_hors_regime: non, rejeter: []}).
evaluer(Cas0, J) :-
    defaut(D), C = D.put(Cas0),
    F = C.q,
    (   C.document == complet -> index_essai([e('N', F, C.comp, C.raisons)])
    ;   index_essai([e('N', F, C.comp, C.raisons), e('M', type(v(x), felin), compilee, [])]) ),
    graphe(C.es, C.extra, G, Texte),
    AL = C.autres_langues, EV = C.entrees_versions, LC = C.lignes,
    K0 = C.k,
    avec_monde(AL, EV, LC, F, avec_politique([C.politique], coder(K0, G, Codes0))),
    modifier_les_codes(C, Codes0, Codes),
    Rj = C.rejeter, Vd = C.verdicts,
    findall(P, ( member(code(_, _, Det, _), Codes), preuves_du_code(Det, Ps), member(P, Ps) ), Preuves),
    findall(H-V, ( member(P, Preuves), variant_sha1(P, H), verdict_d_essai(Rj, Vd, P, V) ), Verdicts),
    % les verdicts sous K⁻ (garde C_E, existante) ; [] si K n'a pas d'alias réfuté
    (   alias_refutes:k_sans_alias_refutes(K0, Km)
    ->  findall(H-Vm, ( member(P, Preuves), variant_sha1(P, H), verificateur:verifier(Km, G, requete('N', F), fr, P, Vm) ), Moins)
    ;   Moins = [] ),
    sortie_noyau:kctx_de(K0, C.usage, KCtx0),
    ( C.kversion == defaut -> KCtx = KCtx0 ; KCtx0 = kctx(K, _, U), KCtx = kctx(K, C.kversion, U) ),
    versions_essai(versions(_, Base, Regles)), KCtx = kctx(_, Kv, _),
    avec_monde(AL, EV, LC, F, avec_politique([C.politique], avec_strates(C.strates,
        sortie_noyau:codes_vers_json(fr, reglage(100000, 30000, [], Verdicts, Moins), Codes, KCtx, source(G, "texte", Texte),
                                     versions(Kv, Base, Regles), sortie(Js, _, _, _))))),
    ( member(J, Js), J.notation == "N" -> true ; format(user_error, "~Naucun code N : ~q~n", [Codes]), fail ).

verdict_d_essai(Rejetees, Defaut, preuve(_, _, _, Sigma, _, _), V) :-
    (   memberchk(v(x)-X, Sigma), ( memberchk(X, Rejetees) -> true ; memberchk(v(y)-Y, Sigma), memberchk(X-Y, Rejetees) )
    ->  V = "rejete" ; V = Defaut ).

% W1 : le code privé de ses preuves hors du régime « classes distinctes » (d'après l'oracle) ; le statut reste celui du noyau
sans_les_preuves_hors_regime(non, _, Codes, Codes) :- !.
sans_les_preuves_hors_regime(oui, F, Codes0, Codes) :- maplist(filtrer_le_code(F), Codes0, Codes).
filtrer_le_code(F, code('N', St, Ps, A), code('N', St, Ps1, A)) :- is_list(Ps), !,
    include(oracle_dans_le_regime(classes_distinctes, F), Ps, Ps1).
filtrer_le_code(_, Code, Code).

modifier_les_codes(C, Codes0, Codes) :-
    Retirer = C.retirer_hors_regime, Q = C.q,
    sans_les_preuves_hors_regime(Retirer, Q, Codes0, Codes00),
    maplist(modifier_le_code(C), Codes00, Codes1),
    % document incomplet : un autre code incomplet, ajouté si le codage ne l'a pas rendu (aucun candidat sur ce graphe)
    (   C.document == incomplet, \+ memberchk(code('M', _, _, _), Codes1)
    ->  append(Codes1, [code('M', incomplet, [], annexe(incomplet, interrompue(incomplet)))], Codes)
    ;   Codes = Codes1 ).
modifier_le_code(C, code('N', St0, Det, A0), code('N', St, Det, A)) :- !,
    ( C.statut_force == aucun -> St = St0 ; St = C.statut_force ),
    ( C.annexe == defaut -> A = A0 ; A = C.annexe ).
modifier_le_code(C, code('M', St, Det, A0), code('M', St, Det, A)) :- !,
    ( C.document == complet -> A = A0 ; A = annexe(incomplet, interrompue(incomplet)) ).
modifier_le_code(_, Code, Code).

raison_identite("etablissable : l'approbation de la famille ne couvre pas la coréférence de deux entités de la requête").

:- begin_tests(a3_regle_de_statut, [cleanup(vider_index)]).

test(ce1_meme_signature) :-                                            % D.1
    s_libre(S1), q_lion_felin(F), sig(F, S2), assertion(S1 == S2).
test(ce1_arite_2_erreur_au_codage) :-                                  % D.1 : « Arité 2 : erreur »
    q_lion_felin(F), sig_approuvee(S), g_un_lion(Es, X),
    leve_domain_error(statut(F, Es-X, [famille_justifiee(S, fr)], _, _)).
test(ce1_et_ce7, [forall(attendu_d1(R, G, Attendu))]) :-               % D.1
    q_lion_felin(F), pol_libre(R, Pol), reg_reel(G, Graphe), statut(F, Graphe, Pol, St, _),
    assertion(R-G-St == R-G-Attendu).
test(ce1_sans_politique_rien_ne_change, [forall(member(G, [g_un_lion, g_lion_et_felin, g_lion_et_felin_coreferents]))]) :-
    q_lion_felin(F), reg_reel(G, Graphe), statut(F, Graphe, [], St, _), assertion(St == etablissable).
test(ce8_arite_2_erreur) :-                                            % D.2
    q_ce8(F), sig(F, S), g_un_pierre(Es, X), leve_domain_error(statut(F, Es-X, [famille_justifiee(S, fr)], _, _)).
test(ce8_une_seule_entite) :-                                          % D.2
    q_ce8(F), sig(F, S), reg_reel(g_un_pierre, G),
    statut(F, G, [famille_justifiee(S, fr, classes_distinctes)], St1, _), assertion(St1 == etablissable),
    statut(F, G, [famille_justifiee(S, fr, coreference_comprise)], St2, _), assertion(St2 == etabli).
test(ce8_deux_entites) :-                                              % D.2
    q_ce8(F), sig(F, S), reg_reel(g_pierre_et_cephas, G),
    forall(regime(R), ( statut(F, G, [famille_justifiee(S, fr, R)], St, _), assertion(R-St == R-etabli) )).
test(preuves_melees_toutes_rendues) :-                                 % D.3 : une preuve sur une entité, une autre sur deux
    q_lion_felin(F), pol_libre(classes_distinctes, Pol), reg_reel(g_lion_et_felin, G),
    statut(F, G, [], St0, P0), statut(F, G, Pol, St1, P1),
    assertion(St0 == etablissable), assertion(St1 == etabli),
    assertion(P1 =@= P0),                                              % ni retirées ni changées
    findall(Vx-Vy, ( member(preuve(_, _, _, Sg, _, _), P1), memberchk(v(x)-Vx, Sg), memberchk(v(y)-Vy, Sg) ), L0), sort(L0, L),
    assertion(L == [e1-e1, e1-e2]).
test(preuve_dans_le_regime_sur_les_preuves_reelles) :-
    q_lion_felin(F), reg_reel(g_lion_et_felin, G), statut(F, G, [], _, Ps), assertion(Ps \== []),
    forall(member(P, Ps),
           ( P = preuve(_, _, _, Sg, _, _), memberchk(v(x)-Vx, Sg), memberchk(v(y)-Vy, Sg),
             ( Vx == Vy -> assertion(\+ identite_famille:preuve_dans_le_regime(classes_distinctes, F, P))
             ; assertion(identite_famille:preuve_dans_le_regime(classes_distinctes, F, P)) ),
             assertion(identite_famille:preuve_dans_le_regime(coreference_comprise, F, P)) )).
test(roles_avec_distincts_arite_2) :-                                  % D.4
    roles_xy([distincts(v(x), v(y)), type(v(x), homme), type(v(y), pomme)], F), sig(F, S),
    role_de_tenir(e1, e2, R), G = [e(e1, homme, p_1), e(e2, pomme, p_2)]-[distinct(e1, e2)|R],
    statut(F, G, [famille_justifiee(S, fr)], St, _), assertion(St == etabli),
    forall(regime(Rg), leve_domain_error(statut(F, G, [famille_justifiee(S, fr, Rg)], _, _))).
test(roles_sans_distincts_non_approuvable) :-                          % D.4
    roles_xy([type(v(x), homme), type(v(y), pomme)], F), sig(F, S),
    role_de_tenir(e1, e2, R), G = [e(e1, homme, p_1), e(e2, pomme, p_2)]-R,
    forall(member(E, [famille_justifiee(S, fr), famille_justifiee(S, fr, classes_distinctes), famille_justifiee(S, fr, coreference_comprise)]),
           leve_domain_error(statut(F, G, [E], _, _))),
    statut(F, G, [], St, _), assertion(St == etablissable).
test(variable_non_liee_ne_joue_pas) :-                                 % SPEC § A.3, parenthèse
    F = ou([type(v(x), lion), et([type(v(x), homme), type(v(y), pomme)])]), sig(F, S),
    statut(F, [e(e1, lion, p_1)]-[], [famille_justifiee(S, fr, classes_distinctes)], St, Ps),
    assertion(St == etabli), assertion(Ps \== []).
% SPEC § A.1 et A.3 : la paire est libre dans Q (première branche) ; la preuve est de la seconde, qui identifie x et y : les deux
% variables sont liées et présentes, leurs valeurs sont égales : hors du régime (V4)
test(paire_libre_ailleurs_identifiee_dans_la_branche_prouvee) :-
    F = ou([et([type(v(x), homme), type(v(y), pomme)]), et([type(v(x), lion), type(v(y), felin), meme(v(x), v(y))])]), sig(F, S),
    statut(F, [e(e1, lion, p_1)]-[], [famille_justifiee(S, fr, classes_distinctes)], St, _),
    assertion(St == etablissable).
test(une_variable_tout_comme_en_1_9) :-                                % D.7
    s_sans(S), statut(type(v(x), lion), [e(e1, lion, p_1)]-[], [famille_justifiee(S, fr)], St, _), assertion(St == etabli).
test(trois_variables_une_seule_collision) :-                           % limite : toutes les paires, pas seulement la première
    F = et([type(v(x), lion), type(v(y), homme), type(v(z), felin)]), sig(F, S),
    G = [e(e1, lion, p_1), e(e2, homme, p_2)]-[distinct(e1, e2)],
    statut(F, G, [famille_justifiee(S, fr, classes_distinctes)], St, _), assertion(St == etablissable),
    G3 = [e(e1, lion, p_1), e(e2, homme, p_2), e(e3, felin, p_3)]-[distinct(e1, e2), distinct(e1, e3), distinct(e2, e3)],
    statut(F, G3, [famille_justifiee(S, fr, classes_distinctes)], St3, _), assertion(St3 == etabli).
test(l_hypothese_reste_conditionnelle) :-                              % négatif : le régime ne change pas les autres statuts
    F = et([type(v(x), chien), type(v(y), chien)]), sig(F, S),
    G = [e(e1, chien, p_1), e(e2, chien, p_2)]-[distinct(e1, e2)],
    forall(regime(R), ( statut(F, G, [famille_justifiee(S, fr, R)], St, _), assertion(St == conditionnel) )).

% synthétique : preuves écrites à la main, au format preuve/6 (NOYAU § 5)
preuve_t(Sigma, Js, preuve(p, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], classement, Sigma, Js, [])).
j_type(Ch, X, T, V, j(Ch, type(X, T), appui(a, V, p, chemin(T, [c])))).
synth(Sigma, F, Js, P) :- F = F, preuve_t(Sigma, Js, P).
test(synthetique_valeurs_differentes) :-
    q_lion_felin(F), j_type([1], v(x), lion, e1, J1), j_type([2], v(y), felin, e2, J2), preuve_t([v(x)-e1, v(y)-e2], [J1, J2], P),
    assertion(identite_famille:preuve_dans_le_regime(classes_distinctes, F, P)).
test(synthetique_meme_valeur) :-
    q_lion_felin(F), j_type([1], v(x), lion, e1, J1), j_type([2], v(y), felin, e1, J2), preuve_t([v(x)-e1, v(y)-e1], [J1, J2], P),
    assertion(\+ identite_famille:preuve_dans_le_regime(classes_distinctes, F, P)),
    assertion(identite_famille:preuve_dans_le_regime(coreference_comprise, F, P)).
test(synthetique_une_variable_non_liee) :-
    F = ou([type(v(x), lion), et([type(v(x), homme), type(v(y), pomme)])]),
    j_type([1], v(x), lion, e1, J1), preuve_t([v(x)-e1], [J1], P),
    assertion(identite_famille:preuve_dans_le_regime(classes_distinctes, F, P)).

campagne_contre_exemples(Graine, N) :-
    set_random(seed(Graine)),
    findall(R, ( between(1, N, _), cas_contre_exemple(Graine, R) ), Rs),
    length(Rs, NR), assertion(NR =:= N),                                 % un cas en échec serait perdu par findall
    findall(S, member(S-_, Rs), Sts),
    aggregate_all(count, member(etabli, Sts), NE), aggregate_all(count, member(etablissable, Sts), NB),
    format(user_error, "~N% contre-exemples, graine ~w : ~d etabli, ~d etablissable, sur ~d~n", [Graine, NE, NB, N]),
    assertion(NE > N // 20), assertion(NB > N // 20).                 % la campagne n'est pas vide
cas_contre_exemple(Graine, StCd-F) :-
    requete_types(F), graphe_au_hasard(F, Es, Extra, Classes),
    oracle_paires(F, Paires),
    (   memberchk(paire(_, _, coargumentale), Paires) -> StCd = ignore
    ;   sig(F, S),
        statut(F, Es-Extra, [], St0, P0),
        statut(F, Es-Extra, [famille_justifiee(S, fr, classes_distinctes)], StCd, P1),
        statut(F, Es-Extra, [famille_justifiee(S, fr, coreference_comprise)], StCc, _),
        controler_contre_exemple(F, Es, Extra, Classes, Graine, St0, P0, StCd, P1, StCc) ).
controler_contre_exemple(F, Es, Extra, Classes, G, St0, P0, StCd, P1, StCc) :-
    Cas = cas(F, Es, Extra, St0-StCd-StCc),
    (   St0 == etablissable
    ->  preuves_du_code(P1, Ps), preuves_du_code(P0, Ps0),
        exiger(Ps =@= Ps0, preuves_inchangees, G, Cas),
        exiger(StCc == etabli, coreference_comprise_etabli, G, Cas),
        (   StCd == etabli -> exiger(solution_dans_le_regime(F, Es, Classes), etabli_sans_deux_entites, G, Cas) ; true ),
        ( member(P, Ps), oracle_dans_le_regime(classes_distinctes, F, P) -> Att = etabli ; Att = etablissable ),
        exiger(StCd == Att, statut_contre_les_preuves(Att), G, Cas),
        forall(member(P, Ps),
               ( ( oracle_dans_le_regime(classes_distinctes, F, P) -> O = vrai ; O = faux ),
                 ( identite_famille:preuve_dans_le_regime(classes_distinctes, F, P) -> I = vrai ; I = faux ),
                 exiger(I == O, preuve_dans_le_regime, G, Cas-P) ))
    ;   % ni établie ni établissable sans politique : la politique n'y change rien
        exiger(( StCd == St0, StCc == St0 ), statut_non_etabli_change, G, Cas) ).

test(contre_exemples_graine_fixee) :- campagne_contre_exemples(3112, 250).
test(contre_exemples_graine_variable) :- graine_variable(G), campagne_contre_exemples(G, 250).

:- end_tests(a3_regle_de_statut).

% --- L'exploitabilité ------------------------------------------------------------------------------------------------------------
:- begin_tests(a3_exploitabilite, [cleanup(vider_index)]).

test(cause_dite_en_clair) :-
    q_lion_felin(F), pol_libre(classes_distinctes, Pol), g_un_lion(Es, X),
    traduire(Es, X, F, compilee, [], Pol, J), raison_identite(R),
    assertion(J.satisfaction.statut == "etablissable"), assertion(J.exploitabilite.exploitable == false),
    assertion(J.exploitabilite.raison == R), assertion(J.usage.classe \== "certifie"),
    assertion(J.qualification.famille_justifiee \== null).
test(dans_le_regime_exploitable) :-
    q_lion_felin(F), pol_libre(classes_distinctes, Pol), g_lion_et_felin(Es, X),
    traduire(Es, X, F, compilee, [], Pol, J),
    assertion(J.satisfaction.statut == "etabli"), assertion(J.exploitabilite.exploitable == true),
    assertion(J.usage.classe == "certifie").
test(famille_non_justifiee_ancien_texte) :-                            % négatif : le texte d'avant n'est pas remplacé
    q_lion_felin(F), g_un_lion(Es, X), traduire(Es, X, F, compilee, [], [], J), raison_identite(R),
    assertion(J.satisfaction.statut == "etablissable"), assertion(J.exploitabilite.raison \== R),
    assertion(J.exploitabilite.raison == "etablissable : la famille de constructions n'est pas justifiée").
test(famille_dans_le_regime_avec_note_plafond_f28) :-                  % limite : l'autre cause, inchangée
    q_lion_felin(F), pol_libre(classes_distinctes, Pol), g_lion_et_felin(Es, X),
    traduire(Es, X, F, compilee, [renforcee(hyperonymie_vers_inclusion)], Pol, J),
    assertion(J.satisfaction.statut == "etablissable"),
    assertion(sub_string(J.exploitabilite.raison, _, _, _, "plafond F-28")).
% V8 : les causes se cumulent. Identité et renforcement : la raison d'identité, puis le suffixe « suffisante renforcée (R) »
test(identite_et_renforcement) :-
    q_lion_felin(F), pol_libre(classes_distinctes, Pol), g_un_lion(Es, X),
    traduire(Es, X, F, compilee, [renforcee(hyperonymie_vers_inclusion)], Pol, J), raison_identite(R),
    assertion(J.satisfaction.statut == "etablissable"), assertion(sub_string(J.exploitabilite.raison, 0, _, _, R)),
    assertion(sub_string(J.exploitabilite.raison, _, _, _, "suffisante renforcée (hyperonymie_vers_inclusion)")).

% un cas évalué sous les langues en plus (les versions qui bloquent)
cas_exploitabilite(Graphe, Regime, Rs, Langues, J) :-
    q_lion_felin(F), ( Regime == aucune_famille -> Pol = [] ; pol_libre(Regime, Pol) ), call(Graphe, Es, X),
    evaluer(c{q: F, es: Es, extra: X, raisons: Rs, politique: Pol, autres_langues: Langues}, J).
raison_versions([de], "version_non_etablie(de)").
raison_versions([de, it], "version_non_etablie(de), version_non_etablie(it)").
a_la_raison_de_version(J) :- member(R, J.raisons_non_etablissement), get_dict(code, R, "version_non_etablie"), !.

test(versions_seules, [forall(( raison_versions(Ls, V), member(Rg, [classes_distinctes, coreference_comprise]) ))]) :-
    cas_exploitabilite(g_lion_et_felin, Rg, [], Ls, J), string_concat("etablissable : ", V, Att),
    assertion(J.satisfaction.statut == "etablissable"), assertion(J.exploitabilite.raison == Att),
    assertion(a_la_raison_de_version(J)).
test(identite_et_versions, [forall(raison_versions(Ls, V))]) :-
    cas_exploitabilite(g_un_lion, classes_distinctes, [], Ls, J), raison_identite(R),
    atomics_to_string([R, " ; ", V], Att),
    assertion(J.satisfaction.statut == "etablissable"), assertion(J.exploitabilite.exploitable == false),
    assertion(J.exploitabilite.raison == Att), assertion(a_la_raison_de_version(J)).
test(renforcement_et_versions) :-
    cas_exploitabilite(g_lion_et_felin, classes_distinctes, [renforcee(hyperonymie_vers_inclusion)], [de], J),
    assertion(J.exploitabilite.raison ==
              "etablissable : suffisante renforcée (hyperonymie_vers_inclusion), plafond F-28 ; version_non_etablie(de)").
test(identite_renforcement_et_versions) :-                             % limite : les trois causes
    cas_exploitabilite(g_un_lion, classes_distinctes, [renforcee(hyperonymie_vers_inclusion)], [de], J), raison_identite(R),
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, R)),
    assertion(sub_string(J.exploitabilite.raison, _, _, _, "suffisante renforcée (hyperonymie_vers_inclusion)")),
    assertion(sub_string(J.exploitabilite.raison, _, _, 0, " ; version_non_etablie(de)")).
test(famille_non_justifiee_les_versions_ne_sont_pas_dites) :-          % négatif
    cas_exploitabilite(g_un_lion, aucune_famille, [], [de], J),
    assertion(J.exploitabilite.raison == "etablissable : la famille de constructions n'est pas justifiée"),
    assertion(\+ a_la_raison_de_version(J)).

:- end_tests(a3_exploitabilite).

% =============================================================================================================================
% A.4 : la sortie
% =============================================================================================================================

politique(Entrees, P) :- avec_politique([Entrees], sortie_noyau:politique_du_noyau(P)).
avec_versions(Listes, Goal) :-
    maplist([L, versions_libelle:versions_attestees(L)]>>true, Listes, Cs), avec_clauses(Cs, Goal).
% l'empreinte d'aujourd'hui (1.9) : « sha256: » de la liste des familles écrite par write_canonical/1
empreinte_d_aujourd_hui(Es, H) :-
    with_output_to(string(T), write_canonical(Es)), crypto_data_hash(T, X, [algorithm(sha256), encoding(utf8)]),
    string_concat("sha256:", X, H).
autre_entree_de_version(S, version_attestee(S, fr, notations(['N']), qualification(q2, '2027-01-01', 'docs/essai.md'))).
autre_entree_de_version(S, version_attestee(S, fr, notations(['N']), qualification(q1, '2027-01-02', 'docs/essai.md'))).
autre_entree_de_version(S, version_attestee(S, fr, notations(['N']), qualification(q1, '2027-01-01', 'docs/autre.md'))).
autre_entree_de_version(S, version_attestee(S, en, notations(['N']), qualification(q1, '2027-01-01', 'docs/essai.md'))).
autre_entree_de_version(_, version_exclue('N', de, src)).

identites_attendues(Proof, Paires, Attendu) :-
    findall(_{variables: [SX, SY], nature: N, classes: Cl},
            ( member(paire(X, Y, Na), Paires), atom_string(X, SX), atom_string(Y, SY), atom_string(Na, N),
              get_dict(X, Proof.referents, Vx), get_dict(Y, Proof.referents, Vy),
              ( Vx == Vy -> Cl = "meme" ; Cl = "differentes" ) ),
            Attendu).

controler_identites(J, F) :-
    oracle_normalise(F, Ps),
    forall(member(P, J.satisfaction.preuves),
           ( identites_attendues(P, Ps, Att),
             assertion(get_dict(identites, P, _)),
             get_dict(identites, P, Ids), maplist(triplet, Ids, Obs), maplist(triplet, Att, Ex),
             assertion(Obs == Ex),                                      % triée, comme l'attendu
             forall(member(D, P.identites), ( dict_keys(D, Ks), assertion(Ks == [classes, nature, variables]) )) )).
dict_keys(D, Ks) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Ks).
triplet(D, V-N-C) :- get_dict(variables, D, V), get_dict(nature, D, N), get_dict(classes, D, C).

:- begin_tests(a4_sortie, [cleanup(vider_index)]).

test(regime_identite_de_chaque_famille) :-
    s_libre(S1), s_relation(S2), s_sans(S3),
    politique([famille_justifiee(S1, fr, classes_distinctes), famille_justifiee(S2, fr, coreference_comprise), famille_justifiee(S3, fr)], P),
    findall(S-R, ( member(Fa, P.familles), S = Fa.signature, R = Fa.regime_identite ), L0), msort(L0, L),
    msort([S1-"classes_distinctes", S2-"coreference_comprise", S3-"sans_objet"], Att), assertion(L == Att),
    forall(member(Fa, P.familles), ( dict_keys(Fa, Ks), assertion(Ks == [empreinte, langue, regime_identite, signature]) )).
test(changer_le_regime_change_l_identite) :-                           % I-3
    s_libre(S),
    politique([famille_justifiee(S, fr, classes_distinctes)], P1), politique([famille_justifiee(S, fr, coreference_comprise)], P2),
    assertion(P1.identifiant \== P2.identifiant), assertion(P1.empreinte \== P2.empreinte),
    politique([famille_justifiee(S, fr, classes_distinctes)], P3), assertion(P3.identifiant-P3.empreinte == P1.identifiant-P1.empreinte).
test(politique_vide) :-                                                 % V2 : identifiant et empreinte d'aujourd'hui
    politique([], P), assertion(P.familles == []), assertion(P.strates == []), assertion(P.versions_attestees == []),
    empreinte_d_aujourd_hui([], H), assertion(P.identifiant == "aucune"), assertion(P.empreinte == H).
test(sans_attestation_ni_strate_identite_d_aujourd_hui) :-             % V2
    s_sans(S1), s_meme(S2), assertion(S1 \== S2), Es = [famille_justifiee(S1, fr), famille_justifiee(S2, fr)],
    politique(Es, P), sort(Es, T), empreinte_d_aujourd_hui(T, H),
    sub_string(H, 7, 12, _, C), string_concat("familles-", C, Id),
    assertion(P.empreinte == H), assertion(P.identifiant == Id).
test(l_empreinte_couvre_les_attestations) :-                            % V2, I-3
    s_sans(S), politique([], P0), politique([famille_justifiee(S, fr)], F0),
    A = version_attestee(S, fr, notations(['N']), qualification(q1, '2027-01-01', 'docs/essai.md')),
    avec_versions([[A]], politique([], P1)), avec_versions([[A]], politique([famille_justifiee(S, fr)], F1)),
    assertion(P1.empreinte \== P0.empreinte), assertion(F1.empreinte \== F0.empreinte), assertion(length(P1.versions_attestees, 1)),
    forall(autre_entree_de_version(S, B),
           ( avec_versions([[B]], politique([], P2)), assertion(P2.empreinte \== P1.empreinte), assertion(P2.empreinte \== P0.empreinte) )),
    avec_versions([[]], politique([], P3)),                              % limite : une clause à liste vide est la liste vide
    assertion(P3.identifiant-P3.empreinte == P0.identifiant-P0.empreinte).
test(les_entrees_publiees_triees) :-                                    % V2 : formes et ordre standard
    s_sans(S), A = version_attestee(S, fr, notations(['N']), qualification(q1, '2027-01-01', 'docs/essai.md')), E = version_exclue('N', de, src),
    avec_versions([[E, A]], politique([], P1)), avec_versions([[A], [E]], politique([], P2)),
    assertion(P1.empreinte == P2.empreinte), assertion(P1.versions_attestees =@= P2.versions_attestees),
    P1.versions_attestees = [JE, JA],
    dict_keys(JA, KA), assertion(KA == [langue, notations, qualification, signature]),
    Q = JA.qualification, dict_keys(Q, KQ), assertion(KQ == [date, id, reference]),
    dict_keys(JE, KE), assertion(KE == [langue, notation, source]),
    assertion(JA.signature == S), assertion(JA.langue == "fr"), assertion(JE.notation == "N"), assertion(JE.langue == "de").
test(entree_de_version_mal_formee_erreur) :-                            % « jamais ignorée »
    leve_domain_error(avec_versions([[n_importe_quoi]], politique([], _))).
test(ordre_standard_des_familles) :-                                    % V6 : arité 2 avant arité 3, quel que soit le texte
    s_libre(S1), s_sans(S2),
    politique([famille_justifiee(S1, fr, classes_distinctes), famille_justifiee(S2, fr)], P),
    findall(R, ( member(Fa, P.familles), R = Fa.regime_identite ), Rs), assertion(Rs == ["sans_objet", "classes_distinctes"]).
test(les_strates_sont_publiees_et_couvertes_par_l_empreinte) :-        % SPEC § B.3
    s_sans(S), politique([], P0),
    strate_essai(s1, fr, S, [inventaire_mot_egal], St1), strate_essai(s2, fr, S, [designation], St2),
    avec_strates([St1], sortie_noyau:politique_du_noyau(P1)), avec_strates([St2], sortie_noyau:politique_du_noyau(P2)),
    assertion(length(P1.strates, 1)), assertion(P1.empreinte \== P0.empreinte), assertion(P2.empreinte \== P1.empreinte),
    assertion(P1.identifiant \== P2.identifiant).
test(identites_une_entite_ou_deux) :-
    q_lion_felin(F), g_lion_et_felin(Es, X), traduire(Es, X, F, compilee, [], [], J),
    controler_identites(J, F),
    findall(C, ( member(P, J.satisfaction.preuves), member(D, P.identites), C = D.classes ), Cs0), msort(Cs0, Cs),
    assertion(Cs == ["differentes", "meme"]).
test(identites_coreference_du_graphe_est_la_meme_classe) :-            % limite : classes, pas mentions
    q_lion_felin(F), g_lion_et_felin_coreferents(Es, X), traduire(Es, X, F, compilee, [], [], J),
    forall(member(P, J.satisfaction.preuves), ( P.identites = [D], assertion(D.classes == "meme") )).
test(identites_vides_sans_paire, [forall(member(F, [type(v(x), lion), et([type(v(x), lion), type(v(y), felin), meme(v(x), v(y))])]))]) :-
    g_un_lion(Es, X), traduire(Es, X, F, compilee, [], [], J),
    assertion(J.satisfaction.preuves \== []),
    forall(member(P, J.satisfaction.preuves), assertion(P.identites == [])).
test(identites_coargumentale) :-
    roles_xy([type(v(x), homme), type(v(y), pomme)], F), role_de_tenir(e1, e2, R),
    traduire([e(e1, homme, p_1), e(e2, pomme, p_2)], R, F, compilee, [], [], J),
    controler_identites(J, F), assertion(J.satisfaction.preuves \== []).
test(identites_trois_variables_triees) :-
    F = et([type(v(z), felin), type(v(y), homme), type(v(x), lion)]),
    traduire([e(e1, lion, p_1), e(e2, homme, p_2)], [distinct(e1, e2)], F, compilee, [], [], J),
    controler_identites(J, F), assertion(J.satisfaction.preuves \== []).
test(identites_variable_non_liee_absente) :-
    F = ou([type(v(x), lion), et([type(v(x), homme), type(v(y), pomme)])]),
    g_un_lion(Es, X), traduire(Es, X, F, compilee, [], [], J),
    forall(member(P, J.satisfaction.preuves), assertion(P.identites == [])).

campagne_identites(Graine, N) :-
    set_random(seed(Graine)),
    forall(between(1, N, _),
           ( requete_types(F), graphe_au_hasard(F, Es, Extra, _),
             index_essai([e('N', F, compilee, [])]), graphe(Es, Extra, G, _), coder(G, Cs),
             ( memberchk(code('N', St, _, _), Cs), memberchk(St, [etablissable, etabli]) ->
                   traduire(Es, Extra, F, compilee, [], [], J), controler_identites(J, F) ; true ) )).
test(identites_generateur_graine_fixee) :- campagne_identites(3112, 60).
test(identites_generateur_graine_variable) :- graine_variable(G), campagne_identites(G, 60).

:- end_tests(a4_sortie).

% =============================================================================================================================
% B : les trois catégories
% =============================================================================================================================

% fix(Nom, Requete, Entites, Extra, Natures) : un code conditionnel, ses natures d'hypothèse (SPEC § B.2), ou non_admise
fix(chien, type(v(x), chien), [e(e1, chien, p_1)], [], [inventaire_mot_egal]).
fix(aigle, type(v(x), aigle), [e(e1, aigle, p_1)], [], [inventaire_mot_egal, lien_non_atteste_mot_partage]).
fix(georges, nom(v(x), ['GEORGES']), [e(e1, homme, p_1)], X, [designation]) :- nomme(e1, 'Georges', p_1, n1, X).
fix(milan_non_partage, type(v(x), rapace), [e(e1, milan, p_1)], [], non_admise).      % le mot de l'appui n'est pas dans la requête
fix(faucon_pas_non_atteste, type(v(x), volatile), [e(e1, faucon, p_1)], [], non_admise).  % non attesté, mais pas un fait sens
fix(bat_lecture_a_supposer, type(v(x), chauve_souris), [e(e1, bat, p_1)], [], non_admise).
fix(chiot_inventaire_sur_inclusion, type(v(x), chien), [e(e1, chiot, p_1)], [], non_admise). % classe « inclusion », pas mot_egal_type

toutes_les_natures([[designation], [inventaire_mot_egal], [lien_non_atteste_mot_partage],
                    [designation, inventaire_mot_egal], [designation, lien_non_atteste_mot_partage],
                    [inventaire_mot_egal, lien_non_atteste_mot_partage],
                    [designation, inventaire_mot_egal, lien_non_atteste_mot_partage]]).

id_de(Ns, Id) :- atomic_list_concat([s|Ns], '_', Id).
sept_strates(Sig, Ss) :-
    toutes_les_natures(Ls), maplist({Sig}/[Ns, S]>>( id_de(Ns, Id), strate_essai(Id, fr, Sig, Ns, S) ), Ls, Ss).

% le cas de base : tout est réuni pour la règle 2 (la version fr de N est seule : établie)
base(Nom, c{q: F, es: Es, extra: X, politique: [famille_justifiee(S, fr)], strates: [St]}) :-
    fix(Nom, F, Es, X, Ns), Ns \== non_admise, sig(F, S), id_de(Ns, Id), strate_essai(Id, fr, S, Ns, St).

categorie(Cas, J, Classe) :- evaluer(Cas, J), assertion(get_dict(categorie, J, _)), Classe = J.categorie.classe.

controler_forme_categorie(J) :-
    dict_keys(J.categorie, Ks), assertion(Ks == [classe, raison, strate]),
    assertion(memberchk(J.categorie.classe, ["etabli", "conditionnel_qualifie", "exploratoire_non_qualifie", "hors_categorie"])),
    ( J.usage.classe == "hors_usage" -> assertion(J.categorie.classe == "hors_categorie")
    ; assertion(J.categorie.classe \== "hors_categorie") ),
    (   J.categorie.classe == "etabli" -> assertion(J.usage.classe == "certifie"), assertion(J.categorie.strate == null) ; true ),
    (   J.categorie.classe == "conditionnel_qualifie"
    ->  assertion(J.satisfaction.statut == "conditionnel"), assertion(string(J.categorie.strate)),
        assertion(J.exploitabilite.exploitable == false), assertion(J.usage.classe \== "certifie")
    ;   assertion(J.categorie.strate == null) ),
    ( J.categorie.classe == "exploratoire_non_qualifie" -> assertion(( string(J.categorie.raison), J.categorie.raison \== "" )) ; true ),
    controler_forme_versions(J).
% V3 : null si la famille du code n'est pas justifiée ; sinon la liste, triée par langue, des états
controler_forme_versions(J) :-
    assertion(get_dict(versions_libelle, J, _)),
    V = J.versions_libelle,
    (   J.qualification.famille_justifiee == true
    ->  assertion(is_list(V)), maplist(langue_de_l_etat, V, Ls), assertion(Ls == ["de", "fr", "it"]), maplist(controler_un_etat, V)
    ;   assertion(V == null) ).
langue_de_l_etat(E, L) :- get_dict(langue, E, L).
controler_un_etat(E) :-
    dict_keys(E, Ks), assertion(Ks == [etat, langue, raison]),
    get_dict(etat, E, Et), assertion(memberchk(Et, ["absente", "contredite", "non_formalisee", "formalisee"])),
    get_dict(raison, E, R), assertion(( R == null ; string(R) )).

% une condition manquante, seule : une modification du cas de base
manque(statut_candidat, chien, _{statut_force: candidat}).
manque(code_incomplet, chien, _{annexe: annexe(incomplet, interrompue(incomplet))}).
manque(document_incomplet, chien, _{document: incomplet}).
manque(compilation_partielle, chien, _{comp: partielle}).
manque(note_renforcee, chien, _{raisons: [renforcee(hyperonymie_vers_inclusion)]}).
manque(famille_non_justifiee, chien, _{politique: []}).
manque(famille_d_une_autre_langue, chien, _{politique: [famille_justifiee(S, en)]}) :- sig(type(v(x), chien), S).
manque(k_usage_tests, chien, _{usage: "tests"}).
manque(masquage, chien, _{kversion: "identite essai 1 ; mode(attestees_seules)", strates: [S]}) :-
    sig(type(v(x), chien), Sg), strate_essai(s_inventaire_mot_egal, fr, Sg, [inventaire_mot_egal], S0),
    S0 = strate(I, L, G, N, Ni, M, versions(_, B, R)), S = strate(I, L, G, N, Ni, M, versions("identite essai 1 ; mode(attestees_seules)", B, R)).
manque(version_non_formalisee_en_plus, chien, _{autres_langues: [de]}).
manque(version_formalisee_en_plus, chien, _{autres_langues: [de], lignes: [de]}).
manque(attestation_d_une_autre_langue, chien, _{autres_langues: [de], entrees_versions: [E]}) :- attestation(type(v(x), chien), en, E).
manque(attestation_d_une_autre_signature, chien, _{autres_langues: [de], entrees_versions: [E]}) :-
    attestation(relation(v(x), de, v(y)), fr, E).
manque(version_de_la_requete_contredite, chien, _{entrees_versions: [E]}) :- exclusion('N', fr, E).
manque(strates_vides, chien, _{strates: []}).
manque(strate_d_une_autre_signature, chien, _{strates: [St]}) :-
    sig(relation(v(x), de, v(y)), S), strate_essai(s1, fr, S, [inventaire_mot_egal], St).
manque(strate_d_une_autre_langue, chien, _{strates: [St]}) :-
    sig(type(v(x), chien), S), strate_essai(s1, en, S, [inventaire_mot_egal], St).
manque(strate_sur_natures_en_plus, chien, _{strates: [St]}) :-
    sig(type(v(x), chien), S), strate_essai(s1, fr, S, [designation, inventaire_mot_egal], St).
manque(strate_sur_natures_en_moins, aigle, _{strates: [St]}) :-
    sig(type(v(x), aigle), S), strate_essai(s1, fr, S, [inventaire_mot_egal], St).
manque(strate_sur_une_autre_nature, chien, _{strates: [St]}) :-
    sig(type(v(x), chien), S), strate_essai(s1, fr, S, [designation], St).
manque(aucune_preuve_acceptee, chien, _{verdicts: "rejete"}).

autres_versions(k, versions(_, B, R), versions("un autre K", B, R)).
autres_versions(base, versions(K, _, R), versions(K, "une autre base", R)).
autres_versions(regles, versions(K, B, _), versions(K, B, "d'autres règles")).

:- begin_tests(b_categories, [cleanup(vider_index)]).

% les fixtures produisent bien les natures voulues (le noyau n'est pas le code testé : contrôle du montage)
test(montage_des_natures, [forall(fix(Nom, F, Es, X, Ns))]) :-
    index_essai([e('N', F, compilee, [])]), graphe(Es, X, G, _), coder(G, Cs),
    assertion(memberchk(code('N', conditionnel, _, _), Cs)), memberchk(code('N', _, [preuve(_, _, _, _, _, Hs)], _), Cs),
    findall(N, member(hyp(N, _), Hs), N0), sort(N0, NsH),
    montage(Nom, Ns, NsH).
montage(chien, _, [inventaire_non_exhaustif]) :- !.
montage(aigle, _, [connaissance_non_attestee, inventaire_non_exhaustif]) :- !.
montage(georges, _, [designation]) :- !.
montage(milan_non_partage, _, [connaissance_non_attestee, inventaire_non_exhaustif]) :- !.
montage(faucon_pas_non_atteste, _, [connaissance_non_attestee]) :- !.
montage(bat_lecture_a_supposer, _, [lecture_sens]) :- !.
montage(chiot_inventaire_sur_inclusion, _, [inventaire_non_exhaustif]).

% V1 : categories:fidelite_des_versions/3 n'a plus de faits à elle, elle lit codage:versions_bloquantes/3
fidelite_de_chien(Pol, Langues, Entrees, E, B) :-
    F = type(v(x), chien), index_essai([e('N', F, compilee, [])]),
    avec_monde(Langues, Entrees, [], F, avec_politique([Pol],
        ( categories:fidelite_des_versions('N', fr, E), ( Pol == [] -> B = sans_objet ; codage:versions_bloquantes('N', fr, B) ) ))).
famille_chien([famille_justifiee(S, fr)]) :- sig(type(v(x), chien), S).

test(fidelite_etablie_version_seule) :-
    famille_chien(Pol), fidelite_de_chien(Pol, [], [], E, B), assertion(B == []), assertion(E == etablie).
test(fidelite_etablie_par_attestation) :-
    famille_chien(Pol), attestation(type(v(x), chien), fr, A), fidelite_de_chien(Pol, [de], [A], E, B),
    assertion(B == []), assertion(E == etablie).
test(fidelite_non_etablie_une_autre_version) :-
    famille_chien(Pol), fidelite_de_chien(Pol, [de], [], E, B),
    assertion(B = [de-non_formalisee(_)]), assertion(E == non_etablie(B)).
test(fidelite_non_etablie_version_contredite_meme_attestee) :-          % limite
    famille_chien(Pol), attestation(type(v(x), chien), fr, A), exclusion('N', fr, X),
    fidelite_de_chien(Pol, [], [A, X], E, B),
    assertion(B == [fr-contredite(source_essai)]), assertion(E == non_etablie(B)).
% sans famille justifiée la fidélité n'est pas calculée : la demander est une erreur d'appel ; le code dit « non_evaluee » par la famille
test(fidelite_non_calculee_sans_famille_justifiee, [forall(member(Ls, [[], [de]])), throws(error(erreur_interne(_), _))]) :-
    fidelite_de_chien([], Ls, [], _, _).
test(plus_de_faits_de_fidelite) :-                                      % « fidelite_declaree/3 disparaît »
    assertion(module_property(categories, file(_))),
    assertion(\+ predicate_property(categories:fidelite_declaree(_, _, _), defined)),
    assertion(\+ predicate_property(categories:fidelite_des_versions(_, _, _), dynamic)).

test(regle_2_positive, [forall(member(Nom, [chien, aigle, georges]))]) :-
    base(Nom, C), categorie(C, J, Cl), controler_forme_categorie(J),
    assertion(Nom-Cl == Nom-"conditionnel_qualifie"), fix(Nom, _, _, _, Ns), id_de(Ns, Id), atom_string(Id, SId),
    assertion(J.categorie.strate == SId).
test(regle_2_niveau_b) :-                                              % limite : les deux niveaux
    base(chien, C), C.strates = [strate(I, L, S, N, _, M, V)],
    categorie(C.put(strates, [strate(I, L, S, N, 'B', M, V)]), _, Cl), assertion(Cl == "conditionnel_qualifie").
test(chaque_condition_manquante_seule, [forall(manque(Cond, Nom, Delta))]) :-
    base(Nom, C), categorie(C, J0, Cl0), assertion(Cond-base-Cl0 == Cond-base-"conditionnel_qualifie"), controler_forme_categorie(J0),
    categorie(C.put(Delta), J, Cl), controler_forme_categorie(J), assertion(Cond-Cl \== Cond-"conditionnel_qualifie"),
    assertion(Cl \== "etabli"),
    ( Cond == aucune_preuve_acceptee -> assertion(Cl == "hors_categorie") ; assertion(Cond-Cl == Cond-"exploratoire_non_qualifie") ).
test(cloture_postulee) :-                                              % « sans clôture postulée »
    F = et([type(v(x), ours), type(v(x), chien)]), sig(F, S), strate_essai(s1, fr, S, [inventaire_mot_egal], St),
    categorie(c{q: F, es: [e(e1, ours, p_1), e(e2, chien, p_2)], extra: [coref(e1, e2)], politique: [famille_justifiee(S, fr)],
                strates: [St]}, J, Cl),
    assertion(J.qualification.postulats \== []), assertion(J.satisfaction.statut == "conditionnel"),
    assertion(Cl == "exploratoire_non_qualifie").
test(rang_2) :-                                                        % « rang 1 » : le même cas qu'aigle, par une relation de rang 2
    F = type(v(x), vautour), sig(F, S), strate_essai(s1, fr, S, [inventaire_mot_egal, lien_non_atteste_mot_partage], St),
    categorie(c{q: F, es: [e(e1, vautour, p_1)], politique: [famille_justifiee(S, fr)], strates: [St]}, J, Cl),
    assertion(J.usage.rang == 2), controler_forme_categorie(J), assertion(Cl == "exploratoire_non_qualifie").
test(versions_differentes, [forall(member(Quoi, [k, base, regles]))]) :-
    base(chien, C), categorie(C, _, Cl0), assertion(Cl0 == "conditionnel_qualifie"),
    C.strates = [strate(I, L, S, N, Ni, M, V0)], autres_versions(Quoi, V0, V),
    categorie(C.put(strates, [strate(I, L, S, N, Ni, M, V)]), J, Cl),
    assertion(Cl == "exploratoire_non_qualifie"),
    assertion(sub_string(J.categorie.raison, _, _, _, "strate mesurée sur d'autres versions")).
% V1 : « fidélité des versions linguistiques non établie (VER-26) : version_non_etablie(de), … »
raison_fidelite(Ls, R) :-
    maplist([L, T]>>format(string(T), "version_non_etablie(~w)", [L]), Ls, Ts), atomics_to_string(Ts, ", ", V),
    string_concat("fidélité des versions linguistiques non établie (VER-26) : ", V, R).
test(fidelite_seule_raison_dite, [forall(member(Ls, [[de], [de, it]]))]) :-
    base(chien, C), categorie(C.put(autres_langues, Ls), J, Cl), controler_forme_categorie(J),
    assertion(Cl == "exploratoire_non_qualifie"), raison_fidelite(Ls, R),
    assertion(sub_string(J.categorie.raison, _, _, _, R)).
test(fidelite_version_contredite_raison) :-
    base(chien, C), exclusion('N', fr, E), categorie(C.put(entrees_versions, [E]), J, Cl),
    assertion(Cl == "exploratoire_non_qualifie"), raison_fidelite([fr], R), assertion(sub_string(J.categorie.raison, _, _, _, R)).
test(qualifie_par_attestation) :-                                       % positif : d'autres versions, la version fr attestée
    base(chien, C), attestation(type(v(x), chien), fr, A),
    categorie(C.put(_{autres_langues: [de, it], entrees_versions: [A]}), J, Cl), controler_forme_categorie(J),
    assertion(Cl == "conditionnel_qualifie").
test(exclusion_d_une_autre_notation_sans_effet) :-                      % limite
    base(chien, C), exclusion('AUTRE', fr, E), categorie(C.put(entrees_versions, [E]), _, Cl),
    assertion(Cl == "conditionnel_qualifie").
% la famille manque d'abord : la fidélité n'est pas évaluée et n'est pas la raison ; une condition antérieure passe avant elle
test(la_fidelite_n_est_pas_la_raison_quand_une_condition_manque_avant,
     [forall(member(D, [_{politique: []}, _{usage: "tests"}, _{raisons: [renforcee(hyperonymie_vers_inclusion)]}, _{comp: partielle}]))]) :-
    base(chien, C), categorie(C.put(D).put(autres_langues, [de]), J, Cl), assertion(Cl == "exploratoire_non_qualifie"),
    assertion(\+ sub_string(J.categorie.raison, _, _, _, "fidélité")).

test(non_admise_jamais_qualifiee, [forall(fix(Nom, F, Es, X, non_admise))]) :-        % les sept ensembles admis présents à la fois
    sig(F, S), sept_strates(S, Ss),
    categorie(c{q: F, es: Es, extra: X, politique: [famille_justifiee(S, fr)], strates: Ss}, J, Cl),
    controler_forme_categorie(J), assertion(Nom-Cl == Nom-"exploratoire_non_qualifie").
test(l_ensemble_exact_parmi_les_sept, [forall(( fix(Nom, F, Es, X, Ns), Ns \== non_admise ))]) :-
    sig(F, S), sept_strates(S, Ss),
    categorie(c{q: F, es: Es, extra: X, politique: [famille_justifiee(S, fr)], strates: Ss}, J, Cl),
    id_de(Ns, Id), atom_string(Id, SId),
    assertion(Nom-Cl-J.categorie.strate == Nom-"conditionnel_qualifie"-SId).

% W2 : la preuve qui porte la strate est elle-même de rang 1, acceptée et dans le régime
cas_ou(Mot, Entites, Rejetees, c{q: F, es: Es, extra: X, politique: [famille_justifiee(S, fr)], strates: [St], rejeter: Rejetees}) :-
    F = ou([type(v(x), Mot), type(v(x), rapace)]), sig(F, S),
    strate_essai(s1, fr, S, [inventaire_mot_egal, lien_non_atteste_mot_partage], St),
    findall(e(E, W, P), ( nth1(I, Entites, E-W), atom_concat(p_, I, P) ), Es),
    findall(distinct(A, B), ( member(A-_, Entites), member(B-_, Entites), A @< B ), X).

test(montage_w2) :-                                       % vautour : rang 2 ; aigle : rang 1 ; milan : rang 1, nature non admise
    forall(member(Mot-W-Rang, [vautour-vautour-2, vautour-milan-1, aigle-aigle-1, aigle-milan-1]),
           ( cas_ou(Mot, [e1-W], [], C), evaluer(C, J), assertion(Mot-W-J.usage.rang == Mot-W-Rang) )).
test(preuve_de_rang_2_ne_porte_pas_la_strate, [forall(member(Es, [[e1-vautour, e2-milan], [e1-milan, e2-vautour]]))]) :-
    cas_ou(vautour, Es, [], C), categorie(C, J, Cl), controler_forme_categorie(J),
    assertion(J.usage.rang == 1), assertion(length(J.satisfaction.preuves, 2)),
    assertion(Cl == "exploratoire_non_qualifie").
test(chaque_preuve_seule_ne_qualifie_pas, [forall(member(E, [e1-vautour, e1-milan]))]) :-
    cas_ou(vautour, [E], [], C), categorie(C, _, Cl), assertion(Cl == "exploratoire_non_qualifie").
test(preuve_de_rang_1_porte_la_strate) :-                               % positif
    cas_ou(aigle, [e1-aigle, e2-milan], [], C), categorie(C, J, Cl), controler_forme_categorie(J),
    assertion(Cl == "conditionnel_qualifie").
test(preuve_rejetee_ne_porte_pas_la_strate) :-                          % acceptée : la preuve de l'aigle, pas une autre
    cas_ou(aigle, [e1-aigle, e2-milan], [e1], C), categorie(C, J, Cl), controler_forme_categorie(J),
    assertion(Cl == "exploratoire_non_qualifie").

% la MÊME preuve doit porter les natures de la strate, être acceptée et être dans le régime
cas_mix(Regime, Verdicts, C) :-
    F = et([type(v(x), chien), type(v(y), chien)]), sig(F, S), strate_essai(s1, fr, S, [inventaire_mot_egal], St),
    C = c{q: F, es: [e(e1, chien, p_1), e(e2, chiot, p_2)], extra: [distinct(e1, e2)], politique: [famille_justifiee(S, fr, Regime)],
          strates: [St], verdicts: Verdicts}.
test(natures_et_regime_sur_la_meme_preuve) :-
    % (e1,e1) a les natures de la strate mais une seule classe ; les preuves à deux classes passent par « chiot » (inclusion : non admise)
    cas_mix(classes_distinctes, "accepte", C), categorie(C, J, Cl), controler_forme_categorie(J),
    assertion(Cl == "exploratoire_non_qualifie").
test(coreference_comprise_qualifie) :-                                  % positif du précédent
    cas_mix(coreference_comprise, "accepte", C), categorie(C, J, Cl), controler_forme_categorie(J),
    assertion(Cl == "conditionnel_qualifie").

test(regle_1_etabli) :-
    s_sans(S), categorie(c{q: type(v(x), lion), es: [e(e1, lion, p_1)], politique: [famille_justifiee(S, fr)]}, J, Cl),
    controler_forme_categorie(J), assertion(J.usage.classe == "certifie"), assertion(Cl == "etabli"), assertion(J.categorie.strate == null).
% V1 : des versions qui bloquent ôtent « etabli » au statut, donc « certifie » : la catégorie ne peut être 1
test(regle_1_versions_bloquantes, [forall(member(Ls, [[de], [de, it]]))]) :-
    s_sans(S), categorie(c{q: type(v(x), lion), es: [e(e1, lion, p_1)], politique: [famille_justifiee(S, fr)], autres_langues: Ls}, J, Cl),
    controler_forme_categorie(J), assertion(J.satisfaction.statut == "etablissable"), assertion(J.usage.classe \== "certifie"),
    assertion(Cl == "exploratoire_non_qualifie").
% V1 : « l'incohérence (certifié, versions bloquantes) est une erreur, jamais une catégorie » ; le statut etabli est ici injecté
test(certifie_avec_versions_bloquantes_est_une_erreur) :-
    s_sans(S),
    catch(( evaluer(c{q: type(v(x), lion), es: [e(e1, lion, p_1)], politique: [famille_justifiee(S, fr)], autres_langues: [de],
                      statut_force: etabli}, J) -> R = categorie(J.categorie) ; R = echec ), error(_, _), R = erreur),
    assertion(R == erreur).
test(regle_1_k_usage_tests) :-                                          % négatif : etabli mais pas certifie
    s_sans(S), categorie(c{q: type(v(x), lion), es: [e(e1, lion, p_1)], politique: [famille_justifiee(S, fr)], usage: "tests"}, J, Cl),
    controler_forme_categorie(J), assertion(J.satisfaction.statut == "etabli"), assertion(Cl == "exploratoire_non_qualifie").
test(etablissable_est_exploratoire) :-                                   % règle 3
    categorie(c{q: type(v(x), lion), es: [e(e1, lion, p_1)]}, J, Cl),
    controler_forme_categorie(J), assertion(J.satisfaction.statut == "etablissable"), assertion(Cl == "exploratoire_non_qualifie").
test(rejete_est_hors_categorie) :-                                       % règle 4
    categorie(c{q: type(v(x), lion), es: [e(e1, lion, p_1)], statut_force: rejete_par_le_verificateur, verdicts: "rejete"}, J, Cl),
    controler_forme_categorie(J), assertion(Cl == "hors_categorie").

% D.8 : politique et strates vides : jamais 1 ni 2, même avec la version fr seule
test(vides_jamais_1_ni_2, [forall(cas_vide(F, Es, X))]) :-
    categorie(c{q: F, es: Es, extra: X}, J, Cl), controler_forme_categorie(J),
    assertion(memberchk(Cl, ["exploratoire_non_qualifie", "hors_categorie"])).
cas_vide(F, Es, X) :- fix(_, F, Es, X, _).
cas_vide(type(v(x), lion), [e(e1, lion, p_1)], []).
cas_vide(et([type(v(x), lion), type(v(y), felin)]), [e(e1, lion, p_1), e(e2, felin, p_2)], [distinct(e1, e2)]).
test(strates_vides_famille_justifiee_jamais_2, [forall(fix(_, F, Es, X, _))]) :-
    sig(F, S), categorie(c{q: F, es: Es, extra: X, politique: [famille_justifiee(S, fr)]}, _, Cl),
    assertion(Cl \== "conditionnel_qualifie").

% I-1 : la catégorie ne modifie aucun autre champ (les strates ne changent que `categorie`)
test(aucun_autre_champ_modifie, [forall(( member(Nom, [chien, aigle, georges]) ))]) :-
    base(Nom, C), evaluer(C, J1), evaluer(C.put(strates, []), J0),
    del_dict(categorie, J1, _, R1), del_dict(categorie, J0, _, R0), assertion(R1 =@= R0).

% générateur : des conditions retirées au hasard, plusieurs à la fois ; l'attendu est la table des règles
campagne_categories(Graine, N) :-
    set_random(seed(Graine)),
    tirer_couvrant(categories, Graine, N, ["conditionnel_qualifie", "exploratoire_non_qualifie", "hors_categorie"],
                   cas_categories(Graine), _).                          % la campagne n'est pas vide
appliquer_le_manque(_-D, C0, C) :- put_dict(D, C0, C).
cas_categories(Graine, Cl) :-
    base(chien, C0),
    findall(Cond-D, ( manque(Cond, chien, D) ), Ms),
    ( maybe(0.2) -> Choisis = [] ; random_between(1, 3, K), random_permutation(Ms, Mp), length(Choisis, K), append(Choisis, _, Mp) ),
    foldl(appliquer_le_manque, Choisis, C0, C),
    ( get_dict(verdicts, C, "rejete") -> Att = "hors_categorie" ; Choisis == [] -> Att = "conditionnel_qualifie" ; Att = "exploratoire_non_qualifie" ),
    pairs_keys(Choisis, Noms),
    categorie(C, J, Cl), controler_forme_categorie(J),
    exiger(Cl == Att, categorie, Graine, Noms-Cl-Att).
test(generateur_conditions_graine_fixee) :- campagne_categories(3112, 80).
test(generateur_conditions_graine_variable) :- graine_variable(G), campagne_categories(G, 80).

:- end_tests(b_categories).

% =============================================================================================================================
% V1 et V3 : l'état des versions par code, le statut et la catégorie ; générateur d'éditions
% =============================================================================================================================

% le code N d'une requête sur un lion, famille justifiée, sous un monde de versions
code_lion(Delta, J) :-
    s_sans(S), evaluer(c{q: type(v(x), lion), es: [e(e1, lion, p_1)], politique: [famille_justifiee(S, fr)]}.put(Delta), J).
etats_du_code(J, Es) :- findall(L-E, ( member(V, J.versions_libelle), L = V.langue, E = V.etat ), Es).

% par langue ajoutée (de, it) : absente | non_formalisee | formalisee | contredite ; fr : formalisee | contredite ; attestée ou non
monde_au_hasard(m(De, It, Fr, Att)) :-
    random_member(De, [absente, absente, non_formalisee, formalisee, contredite]),
    random_member(It, [absente, absente, non_formalisee, formalisee, contredite]),
    random_member(Fr, [formalisee, formalisee, formalisee, contredite]),
    random_member(Att, [oui, non]).
delta_du_monde(m(De, It, Fr, Att), _{autres_langues: Ls, lignes: Cs, entrees_versions: Es}) :-
    findall(L, ( member(L-E, [de-De, it-It]), E \== absente ), Ls),
    findall(L, member(L-formalisee, [de-De, it-It]), Cs),
    findall(X, ( member(L-contredite, [de-De, it-It, fr-Fr]), exclusion('N', L, X) ), Xs),
    ( Att == oui -> attestation(type(v(x), lion), fr, A), Es = [A|Xs] ; Es = Xs ).
% docs/VERSIONS_LIBELLE.md § 1 : les versions bloquantes
bloquantes_attendues(m(De, It, Fr, Att), Bs) :-
    findall(L, ( member(L-E, [de-De, it-It]), E \== absente ), Autres),
    (   Fr \== formalisee -> msort([fr|Autres], Bs)
    ;   ( Att == oui ; Autres == [] ) -> Bs = []
    ;   Bs = Autres ).

controler_un_monde(Graine, M, Genre) :-
    delta_du_monde(M, D), code_lion(D, J), bloquantes_attendues(M, Bs), M = m(De, It, Fr, _),
    etats_du_code(J, Es), maplist([L-E, LS-ES]>>( atom_string(L, LS), atom_string(E, ES) ), [de-De, fr-Fr, it-It], Att),
    exiger(Es == Att, etats_par_code, Graine, M-Es),
    St = J.satisfaction.statut, Cl = J.categorie.classe, R = J.exploitabilite.raison,
    (   Bs == []
    ->  Genre = etablie, exiger(St-Cl == "etabli"-"etabli", statut_et_categorie, Graine, M-St-Cl)
    ;   Genre = bloquee,
        maplist([L, T]>>format(string(T), "version_non_etablie(~w)", [L]), Bs, Ts), atomics_to_string(Ts, ", ", V),
        string_concat("etablissable : ", V, RA),
        exiger(St-Cl-R == "etablissable"-"exploratoire_non_qualifie"-RA, statut_et_raison, Graine, M-St-Cl-R)
    ).
campagne_versions(Graine, N) :-
    set_random(seed(Graine)),
    tirer_couvrant(versions, Graine, N, [etablie, bloquee], cas_versions(Graine), _).   % la campagne n'est pas vide
cas_versions(Graine, Genre) :- monde_au_hasard(M), controler_un_monde(Graine, M, Genre).

:- begin_tests(v3_versions_par_code, [cleanup(vider_index)]).

test(version_seule) :-
    code_lion(_{}, J), controler_forme_versions(J), etats_du_code(J, E),
    assertion(E == ["de"-"absente", "fr"-"formalisee", "it"-"absente"]).
test(les_quatre_etats) :-
    exclusion('N', it, X), code_lion(_{autres_langues: [de, it], entrees_versions: [X]}, J), controler_forme_versions(J),
    etats_du_code(J, E), assertion(E == ["de"-"non_formalisee", "fr"-"formalisee", "it"-"contredite"]).
test(famille_non_justifiee_null, [forall(member(Ls, [[], [de]]))]) :-  % négatif
    evaluer(c{q: type(v(x), lion), es: [e(e1, lion, p_1)], autres_langues: Ls}, J), assertion(J.versions_libelle == null).
test(code_conditionnel_famille_justifiee) :-                            % limite : tout code dont la famille est justifiée
    sig(type(v(x), chien), S),
    evaluer(c{q: type(v(x), chien), es: [e(e1, chien, p_1)], politique: [famille_justifiee(S, fr)]}, J),
    assertion(J.satisfaction.statut == "conditionnel"), controler_forme_versions(J), assertion(is_list(J.versions_libelle)).
test(code_etablissable_par_l_identite) :-
    q_lion_felin(F), pol_libre(classes_distinctes, Pol), g_un_lion(Es, X),
    evaluer(c{q: F, es: Es, extra: X, politique: Pol}, J), controler_forme_versions(J), assertion(is_list(J.versions_libelle)).
test(generateur_versions_graine_fixee) :- campagne_versions(3112, 120).
test(generateur_versions_graine_variable) :- graine_variable(G), campagne_versions(G, 120).

:- end_tests(v3_versions_par_code).

% --- B.3 : les entrées de strates ------------------------------------------------------------------------------------------------
strate_valide(S) :- sig(type(v(x), chien), Sg), strate_essai(s1, fr, Sg, [inventaire_mot_egal], S).

defaut_de_strate(id_non_atome, strate(_, L, S, N, Ni, M, V), strate("s1", L, S, N, Ni, M, V)).
defaut_de_strate(id_variable, strate(_, L, S, N, Ni, M, V), strate(_, L, S, N, Ni, M, V)).
defaut_de_strate(langue_non_atome, strate(I, _, S, N, Ni, M, V), strate(I, "fr", S, N, Ni, M, V)).
defaut_de_strate(signature_invalide, strate(I, L, _, N, Ni, M, V), strate(I, L, "signature(classe,type(v9,w1))", N, Ni, M, V)).
defaut_de_strate(signature_non_chaine, strate(I, L, _, N, Ni, M, V), strate(I, L, signature, N, Ni, M, V)).
defaut_de_strate(natures_vides, strate(I, L, S, _, Ni, M, V), strate(I, L, S, [], Ni, M, V)).
defaut_de_strate(natures_non_triees, strate(I, L, S, _, Ni, M, V), strate(I, L, S, [inventaire_mot_egal, designation], Ni, M, V)).
defaut_de_strate(natures_en_double, strate(I, L, S, _, Ni, M, V), strate(I, L, S, [designation, designation], Ni, M, V)).
defaut_de_strate(nature_non_admise, strate(I, L, S, _, Ni, M, V), strate(I, L, S, [non_admise(lecture_sens)], Ni, M, V)).
defaut_de_strate(nature_inconnue, strate(I, L, S, _, Ni, M, V), strate(I, L, S, [lecture_sens], Ni, M, V)).
defaut_de_strate(natures_non_liste, strate(I, L, S, _, Ni, M, V), strate(I, L, S, designation, Ni, M, V)).
defaut_de_strate(niveau, strate(I, L, S, N, _, M, V), strate(I, L, S, N, 'C', M, V)).
defaut_de_strate(mesure_vide, strate(I, L, S, N, Ni, _, V), strate(I, L, S, N, Ni, '', V)).
defaut_de_strate(versions_de_deux, strate(I, L, S, N, Ni, M, _), strate(I, L, S, N, Ni, M, versions("k", "b"))).
defaut_de_strate(versions_non_terme, strate(I, L, S, N, Ni, M, _), strate(I, L, S, N, Ni, M, "v1")).
defaut_de_strate(arite, strate(I, L, S, N, Ni, M, _), strate(I, L, S, N, Ni, M)).
defaut_de_strate(autre_terme, _, pas_une_strate).

:- begin_tests(b3_strates).

test(entree_valide) :-
    strate_valide(S), avec_strates([S], sortie_noyau:politique_du_noyau(P)), assertion(length(P.strates, 1)).
test(deux_ids_meme_contenu_admis) :-                                                    % limite
    strate_valide(strate(_, L, S, N, Ni, M, V)),
    avec_strates([strate(a, L, S, N, Ni, M, V), strate(b, L, S, N, Ni, M, V)], sortie_noyau:politique_du_noyau(P)),
    assertion(length(P.strates, 2)).
test(entree_non_conforme, [forall(defaut_de_strate(Nom, _, _))]) :-
    strate_valide(S0), defaut_de_strate(Nom, S0, S),
    catch(( avec_strates([S], sortie_noyau:politique_du_noyau(_)) -> R = acceptee ; R = echec ), error(domain_error(_, _), _), R = domaine),
    assertion(Nom-R == Nom-domaine).
test(id_en_double, [forall(member(Ni, ['A', 'B']))]) :-
    strate_valide(S), S = strate(I, L, Sg, N, _, M, V), S2 = strate(I, L, Sg, N, Ni, M, V),
    catch(( avec_strates([S, S2], sortie_noyau:politique_du_noyau(_)) -> R = acceptee ; R = echec ), error(domain_error(_, _), _), R = domaine),
    assertion(R == domaine).
test(vide_en_production) :-
    assertion(module_property(categories, file(_))), assertion(predicate_property(categories:strates_qualifiees(_), dynamic)),
    assertion(\+ ( catch(categories:strates_qualifiees(X), _, fail), X \== [] )).

:- end_tests(b3_strates).
