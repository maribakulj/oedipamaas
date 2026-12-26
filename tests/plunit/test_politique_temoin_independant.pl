/*  Tests indépendants, d'après la spécification seule (SPEC_IMPL_I3_I5_TEMOIN.md, notée SPEC ; docs/CHEMIN_COMPLET_2612.md,
    § 3, invariants I-1 à I-6) : signature exacte des familles (I-5), politique d'approbation (I-3, I-4), témoins des preuves.
    Du code testé, seuls l'interface (noms, arités, formes des termes et des champs) est reprise. Les attendus viennent de SPEC.

    Sans donnée externe, sauf le bloc signature_requetes_compilees (sauté si la base est absente : OEDIPAMAAS_BASE_CHEMIN, par
    défaut /home/user/donnees/chemin_2612/base). Les tests de bout en bout par la commande sont dans
    tests/test_politique_temoin_independant.py.

    Générateurs : graine fixée 2612, et graine variable par la variable d'environnement OEDIPAMAAS_GRAINE_I5 (affichée).

    Ordre de chargement. signature_famille est chargé ici EN PREMIER, avant library(yall) et les modules qui l'importent :
    c'est le seul ordre dans lequel signature/3 fonctionne au commit 8bc1ddf. Les tests de contenu (forme canonique,
    politique, codage) peuvent ainsi porter leur propre verdict ; le défaut de chargement a ses tests à lui, bloc
    signature_chargement, chacun dans un processus neuf et dans les ordres réels de la commande. Aucun attendu n'en dépend.  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/signature_famille', []).     % en premier : voir l'en-tête
:- use_module(library(plunit)).
:- use_module(library(process)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(crypto)).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).

:- dynamic requetes_index:requete_compilee/8.

% --- Outils -------------------------------------------------------------------------------------------------------------------

sig(Type, F, S) :- requetes_iconclass:signature(Type, requete(n, F), S).
sig(F, S) :- sig(classe, F, S).

sha256_prefixe(S, H) :- crypto_data_hash(S, Hex, [algorithm(sha256), encoding(utf8)]), string_concat("sha256:", Hex, H).

% les quatre exemples exigés par SPEC § 1
exemple(un_lion, type(v(x), lion)).
exemple(un_lion_et_un_agneau, et([type(v(x), lion), type(v(y), agneau)])).
exemple(deux_types_meme_variable, et([type(v(x), lion), type(v(x), agneau)])).
exemple(disjonction_imbriquee, et([type(v(x), lion), ou([type(v(x), roi), et([type(v(x), homme), ou([type(v(x), saint), type(v(x), ange)])])])])).

:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), assertz(dossier_des_tests(D)).
racine_du_depot(R) :- dossier_des_tests(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

avec_politique(Listes, Goal) :-
    setup_call_cleanup(maplist([L, R]>>assertz(codage:familles_justifiees(L), R), Listes, Refs), once(Goal), maplist(erase, Refs)).

politique(Listes, P) :- avec_politique(Listes, sortie_noyau:politique_du_noyau(P)).
empreinte_de(Listes, H) :- politique(Listes, P), get_dict(empreinte, P, H).

leve_une_erreur(Goal, E) :- catch(( Goal -> Issue = vrai ; Issue = faux ), error(E, _), Issue = erreur), Issue == erreur.

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_I5', A), atom_number(A, G) -> true
    ;   get_time(T), G is truncate(T * 1000) mod 1000000 ),
    format(user_error, "~N% graine variable : OEDIPAMAAS_GRAINE_I5=~w~n", [G]).

% --- L'oracle de la signature, écrit d'après SPEC § 1 -------------------------------------------------------------------------
% Deux requêtes ont la même signature si et seulement si leurs formes sans mots sont égales à une bijection des variables et à
% l'ordre des membres des connecteurs près (énumération de toutes les bijections : réservé à peu de variables).

sans_mots(et(Fs), et(Gs)) :- !, maplist(sans_mots, Fs, Gs).
sans_mots(ou(Fs), ou(Gs)) :- !, maplist(sans_mots, Fs, Gs).
sans_mots(type(X, _), type(X, w)).
sans_mots(propriete(X, _), propriete(X, w)).
sans_mots(evenement(E, _), evenement(E, w)).
sans_mots(relation(X, _, Y), relation(X, w, Y)).
sans_mots(nom(X, Ks), nom(X, Ws)) :- length(Ks, N), length(Ws, N), maplist(=(w), Ws).
sans_mots(genre(_), genre(w)).
sans_mots(role(E, R, X), role(E, R, X)).
sans_mots(meme(X, Y), meme(X, Y)).
sans_mots(distincts(X, Y), distincts(X, Y)).
sans_mots(nombre(X, N), nombre(X, N)).

variables_de(F, Vs) :- findall(V, ( sub_term(V, F), nonvar(V), V = v(_) ), L), sort(L, Vs).

substituer(M, v(N), W) :- !, memberchk(v(N)-W, M).
substituer(M, T, U) :- is_list(T), !, maplist(substituer(M), T, U).
substituer(M, T, U) :- compound(T), !, T =.. [F|As], maplist(substituer(M), As, Bs), U =.. [F|Bs].
substituer(_, T, T).

rangee(et(Fs), et(S)) :- !, maplist(rangee, Fs, Gs), msort(Gs, S).
rangee(ou(Fs), ou(S)) :- !, maplist(rangee, Fs, Gs), msort(Gs, S).
rangee(A, A).

isomorphes(F1, F2) :-
    sans_mots(F1, A1), sans_mots(F2, A2),
    variables_de(A1, V1), variables_de(A2, V2), same_length(V1, V2),
    squelette(A1, K), squelette(A2, K),                           % filtres nécessaires, pour élaguer
    maplist(occurrences_de(A1), V1, I1), maplist(occurrences_de(A2), V2, I2),
    msort(I1, M), msort(I2, M),
    rangee(A2, C2),
    pairs_keys_values(P1, I1, V1), pairs_keys_values(P2, I2, V2),
    once(( apparier(P1, P2, Paires), substituer(Paires, A1, B), rangee(B, C2) )).

apparier([], _, []).
apparier([I-V|R], P2, [V-W|S]) :- select(I-W, P2, Reste), apparier(R, Reste, S).

squelette(F, K) :- variables_de(F, Vs), findall(V-v(x), member(V, Vs), M), substituer(M, F, G), rangee(G, K).
% les atomes où paraît la variable V, V marquée et les autres effacées : invariant sous renommage et réordonnancement
occurrences_de(F, V, Os) :-
    findall(A, ( sub_term(A, F), compound(A), A \= et(_), A \= ou(_), A \= v(_), \+ is_list(A), occurs_var(V, A) ), As),
    maplist(marquer(V), As, Bs), msort(Bs, Os).
occurs_var(V, A) :- once(( sub_term(X, A), X == V )).
marquer(V, A, B) :- variables_de(A, Vs), maplist({V}/[W, W-N]>>( W == V -> N = v(moi) ; N = v(autre) ), Vs, M), substituer(M, A, B).

% --- Le générateur de requêtes ------------------------------------------------------------------------------------------------

mot(W) :- random_member(W, [lion, agneau, roi]).
referent(v(X)) :- random_member(X, [a, b, c, d]).
evenement_(v(E)) :- random_member(E, [e, f]).

atome_aleatoire(A) :-
    random_between(1, 8, I), atome_(I, A).
atome_(1, type(X, W)) :- referent(X), mot(W).
atome_(2, type(X, W)) :- referent(X), mot(W).
atome_(3, propriete(X, W)) :- referent(X), mot(W).
atome_(4, relation(X, W, Y)) :- referent(X), referent(Y), mot(W).
atome_(5, nom(X, [W])) :- referent(X), mot(W).
atome_(6, evenement(E, W)) :- evenement_(E), mot(W).
atome_(7, role(E, R, X)) :- evenement_(E), referent(X), random_member(R, [agent, patient]).
atome_(8, et([type(X, W), type(Y, W2), distincts(X, Y)])) :-
    referent(X), repeat, referent(Y), Y \== X, !, mot(W), mot(W2).

formule(D, F) :-
    random_between(1, 10, I),
    (   D > 0, I =< 3 -> membres(D, Fs), F = et(Fs)
    ;   D > 0, I =< 5 -> membres(D, Fs), F = ou(Fs)
    ;   atome_aleatoire(F) ).
membres(D, Fs) :- random_between(2, 3, N), D1 is D - 1, length(Fs, N), maplist(formule(D1), Fs).

% une requête bien formée (le filtre du noyau : une variable de chaque événement doit avoir son atome, etc.)
requete_aleatoire(F) :-
    repeat, formule(2, F0), ( F0 = et(_) -> F = F0 ; atome_aleatoire(A), F = et([F0, A]) ),
    requetes:bien_formee(requete(g, F), []), !.

melanger(et(Fs), et(Gs)) :- !, maplist(melanger, Fs, Hs), random_permutation(Hs, Gs).
melanger(ou(Fs), ou(Gs)) :- !, maplist(melanger, Fs, Hs), random_permutation(Hs, Gs).
melanger(A, A).

renommer(F, G) :-
    variables_de(F, Vs), length(Vs, N), findall(J, between(1, N, J), Is), random_permutation(Is, P),
    maplist([V, I, V-v(Nom)]>>atom_concat(z, I, Nom), Vs, P, M), substituer(M, F, G).

remplacer_mots(et(Fs), et(Gs)) :- !, maplist(remplacer_mots, Fs, Gs).
remplacer_mots(ou(Fs), ou(Gs)) :- !, maplist(remplacer_mots, Fs, Gs).
remplacer_mots(type(X, _), type(X, W)) :- !, mot_neuf(W).
remplacer_mots(propriete(X, _), propriete(X, W)) :- !, mot_neuf(W).
remplacer_mots(evenement(X, _), evenement(X, W)) :- !, mot_neuf(W).
remplacer_mots(relation(X, _, Y), relation(X, W, Y)) :- !, mot_neuf(W).
remplacer_mots(nom(X, Ks), nom(X, Ws)) :- !, maplist([_, W]>>random_member(W, [chien, 'saint georges', 'épée', w, v1]), Ks, Ws).   % une clé est un atome
remplacer_mots(A, A).
mot_neuf(W) :- random_member(W, [chien, cheval, 'saint georges', 'épée', 1000, w, v1]).

% changer une seule occurrence d'une variable (le partage change, à l'alpha-équivalence près ou non : l'oracle décide)
muter_partage(F, G) :-
    findall(P-V, occurrence(F, P, V), Os), random_member(P-v(N), Os),
    ( memberchk(N, [e, f]) -> Autres = [e, f, g] ; Autres = [a, b, c, d, h] ),
    exclude(==(N), Autres, As), random_member(M, As),
    remplacer_a(P, F, v(M), G).
occurrence(T, [], T) :- nonvar(T), T = v(_), !.
occurrence(T, [I|P], V) :- is_list(T), !, nth1(I, T, X), occurrence(X, P, V).
occurrence(T, [I|P], V) :- compound(T), arg(I, T, X), occurrence(X, P, V).
remplacer_a([], _, N, N) :- !.
remplacer_a([I|P], T, N, U) :- is_list(T), !, nth1(I, T, X, R), remplacer_a(P, X, N, Y), nth1(I, U, Y, R).
remplacer_a([I|P], T, N, U) :-
    T =.. [F|As], nth1(I, As, X, R), remplacer_a(P, X, N, Y), nth1(I, Bs, Y, R), U =.. [F|Bs].

% échoue si aucune mutation essayée n'est bien formée (une contrainte et ses atomes n'en admettent aucune à une occurrence)
mutant(F, G) :-
    between(1, 30, _), muter_partage(F, G0), requetes:bien_formee(requete(g, G0), []), !,
    melanger(G0, G1), renommer(G1, G).

% le verdict d'une paire : la signature doit être égale exactement quand l'oracle dit isomorphes
desaccord(F1, F2, Desaccord) :-
    sig(F1, S1), sig(F2, S2),
    ( isomorphes(F1, F2) -> Att = egales ; Att = differentes ),
    ( S1 == S2 -> Obs = egales ; Obs = differentes ),
    ( Att == Obs -> Desaccord = [] ; Desaccord = [attendu(Att)-F1-F2-S1-S2] ).

campagne(Graine, N) :-
    set_random(seed(Graine)),
    findall(Att-D,
            ( between(1, N, _),
              requete_aleatoire(F),
              (   random_between(0, 3, 0) -> melanger(F, F1), renommer(F1, F2), remplacer_mots(F2, G)
              ;   random_between(0, 4, 0) -> requete_aleatoire(G)
              ;   mutant(F, M) -> G = M
              ;   requete_aleatoire(G) ),
              desaccord(F, G, D), ( isomorphes(F, G) -> Att = egales ; Att = differentes ) ),
            Rs),
    findall(X, ( member(_-Ds, Rs), member(X, Ds) ), Des),
    aggregate_all(count, member(egales-_, Rs), NE), aggregate_all(count, member(differentes-_, Rs), ND),
    % le générateur exerce les deux sens de l'équivalence
    assertion(NE > N // 10), assertion(ND > N // 10),
    ( Des = [Premier|_] -> length(Des, K), format(user_error, "~N~d désaccord(s), graine ~w ; premier : ~q~n", [K, Graine, Premier]) ; true ),
    assertion(Des == []).

% des graphes réguliers (chaque variable a un successeur par permutation) : tous les sommets se ressemblent localement
graphe_permutations(Vs, K, et(As)) :-
    findall(relation(v(X), aime, v(Y)), ( between(1, K, _), random_permutation(Vs, P), nth1(I, Vs, X), nth1(I, P, Y) ), As).

campagne_symetrique(Graine, N) :-
    set_random(seed(Graine)),
    findall(D,
            ( between(1, N, _),
              random_between(4, 6, NV), length(Vs, NV), append(Vs, _, [a, b, c, d, e, f]),
              random_between(1, 2, K),
              graphe_permutations(Vs, K, F),
              (   maybe(0.3) -> melanger(F, F1), renommer(F1, G) ; graphe_permutations(Vs, K, G) ),
              desaccord(F, G, D) ),
            Ds),
    append(Ds, Des),
    ( Des = [Premier|_] -> format(user_error, "~Ndésaccord symétrique, graine ~w : ~q~n", [Graine, Premier]) ; true ),
    assertion(Des == []).

cycles(Longueurs, et(As)) :-
    foldl([L, A0-I0, A-I]>>( I is I0 + L, findall(relation(v(X), suit, v(Y)),
              ( between(1, L, J), Xi is I0 + J, Yi is I0 + (J mod L) + 1, atom_concat(c, Xi, X), atom_concat(c, Yi, Y) ), N),
              append(A0, N, A) ), Longueurs, []-0, As-_).

% ==============================================================================================================================
:- begin_tests(signature_exemples).          % SPEC § 1 ; CHEMIN_COMPLET I-5

test(les_quatre_exemples_exiges_sont_distincts) :-
    findall(N-S, ( exemple(N, F), sig(F, S) ), L), pairs_values(L, Ss), sort(Ss, U),
    assertion(length(L, 4)), assertion(length(U, 4)).
test(forme_ecrite_chaine) :- sig(type(v(x), lion), S), assertion(string(S)), assertion(S \== "").
test(lion_et_chien_meme_signature) :- sig(type(v(x), lion), S1), sig(type(v(x), chien), S2), assertion(S1 == S2).
test(les_mots_de_tous_les_atomes_sont_abstraits) :-
    sig(et([type(v(x), lion), propriete(v(x), rouge), relation(v(x), sur, v(y)), nom(v(y), [georges]), evenement(v(e), tuer),
            role(v(e), agent, v(y))]), S1),
    sig(et([type(v(x), chien), propriete(v(x), vert), relation(v(x), sous, v(y)), nom(v(y), [michel]), evenement(v(e), porter),
            role(v(e), agent, v(y))]), S2),
    assertion(S1 == S2).
test(un_mot_qui_ressemble_a_une_variable_ou_a_l_abstraction) :-     % limite : mots « w », « v1 », entier de concept
    sig(type(v(x), lion), S), forall(member(W, [w, v1, v2, 1000, 'v(x)']), ( sig(type(v(x), W), S1), assertion(S1 == S) )).
test(renommer_les_variables_ne_change_rien) :-
    sig(et([type(v(x), lion), role(v(e), agent, v(x)), evenement(v(e), tuer), type(v(y), dragon), role(v(e), patient, v(y))]), S1),
    sig(et([type(v(y), lion), role(v(z), agent, v(y)), evenement(v(z), tuer), type(v(x), dragon), role(v(z), patient, v(x))]), S2),
    assertion(S1 == S2).
test(identifiant_de_requete_sans_effet) :-
    requetes_iconclass:signature(classe, requete('A', type(v(x), lion)), S1),
    requetes_iconclass:signature(classe, requete('B', type(v(x), lion)), S2), assertion(S1 == S2).
% « les sous-termes sont triés après abstraction » : l'ordre des conjoints et des disjoints ne compte pas
test(ordre_des_conjoints_sans_effet) :-
    sig(et([propriete(v(x), rouge), type(v(y), lion), relation(v(y), sur, v(x)), type(v(x), arbre)]), S1),
    sig(et([type(v(x), arbre), relation(v(y), sur, v(x)), type(v(y), lion), propriete(v(x), rouge)]), S2),
    assertion(S1 == S2).
test(ordre_des_disjoints_imbriques_sans_effet) :-
    sig(ou([type(v(x), a), et([type(v(x), b), ou([propriete(v(x), c), type(v(x), d)])])]), S1),
    sig(ou([et([ou([type(v(x), d), propriete(v(x), c)]), type(v(x), b)]), type(v(x), a)]), S2),
    assertion(S1 == S2).

test(le_type_du_libelle_est_garde) :- sig(classe, type(v(x), lion), S1), sig(scene, type(v(x), lion), S2), assertion(S1 \== S2).
test(le_foncteur_est_garde) :- sig(type(v(x), rouge), S1), sig(propriete(v(x), rouge), S2), assertion(S1 \== S2).
test(le_role_est_garde) :-
    sig(et([type(v(x), a), evenement(v(e), f), role(v(e), agent, v(x))]), S1),
    sig(et([type(v(x), a), evenement(v(e), f), role(v(e), patient, v(x))]), S2), assertion(S1 \== S2).
test(le_sens_d_une_relation_est_garde) :-
    sig(et([type(v(x), a), propriete(v(y), b), relation(v(x), r, v(y))]), S1),
    sig(et([type(v(x), a), propriete(v(y), b), relation(v(y), r, v(x))]), S2), assertion(S1 \== S2).
test(le_nombre_d_atomes_est_garde_meme_repetes) :-          % limite : répétition
    sig(type(v(x), a), S1), sig(et([type(v(x), a), type(v(x), b)]), S2),
    sig(et([type(v(x), a), type(v(x), b), type(v(x), c)]), S3), sort([S1, S2, S3], U), assertion(length(U, 3)).
test(l_imbrication_est_gardee) :-
    Fs = [ et([type(v(x), a), type(v(x), b), type(v(x), c)]),
           et([et([type(v(x), a), type(v(x), b)]), type(v(x), c)]),
           et([ou([type(v(x), a), type(v(x), b)]), type(v(x), c)]),
           ou([et([type(v(x), a), type(v(x), b)]), type(v(x), c)]),
           ou([type(v(x), a), type(v(x), b), type(v(x), c)]),
           ou([ou([type(v(x), a), type(v(x), b)]), type(v(x), c)]) ],
    maplist(sig, Fs, Ss), sort(Ss, U), assertion(length(U, 6)).
test(une_conjonction_a_un_element_n_est_pas_l_atome) :-     % limite : « l'arbre exact des connecteurs »
    sig(et([type(v(x), a)]), S1), sig(type(v(x), a), S2), assertion(S1 \== S2).
test(le_partage_d_une_variable_distingue) :-
    sig(et([type(v(x), a), type(v(y), b), relation(v(x), r, v(y))]), S1),
    sig(et([type(v(x), a), type(v(y), b), relation(v(x), r, v(x))]), S2), assertion(S1 \== S2).
test(le_partage_entre_branches_d_une_disjonction_distingue) :-
    sig(ou([type(v(x), a), type(v(x), b)]), S1), sig(ou([type(v(x), a), type(v(y), b)]), S2), assertion(S1 \== S2).
test(mots_abstraits_avant_le_tri, [nondet]) :-              % limite : l'ordre des mots ne doit pas guider le renommage
    sig(et([type(v(x), a), type(v(y), b), propriete(v(y), c)]), S1),
    sig(et([type(v(x), z), type(v(y), b), propriete(v(x), c)]), S2), assertion(S1 == S2).

test(cycles_de_meme_regularite) :-                          % limite : indiscernables localement
    forall(member(A-B, [[6]-[3, 3], [8]-[4, 4], [9]-[3, 3, 3], [8]-[5, 3]]),
           ( cycles(A, FA), cycles(B, FB), sig(FA, SA), sig(FB, SB), assertion(SA \== SB) )).
test(cycles_renommes_et_melanges, [nondet]) :-
    set_random(seed(2612)),
    forall(member(L, [[6], [3, 3], [9], [4, 4, 4]]),
           ( cycles(L, F), sig(F, S),
             forall(between(1, 10, _), ( melanger(F, F1), renommer(F1, F2), sig(F2, S2), assertion(S2 == S) )) )).

test(empreinte_sha256_de_la_forme_ecrite) :-
    sig(type(v(x), lion), S), signature_famille:empreinte_signature(S, H), sha256_prefixe(S, Att),
    assertion(H == Att), sig(et([type(v(x), a), type(v(x), b)]), S2), signature_famille:empreinte_signature(S2, H2),
    assertion(H2 \== H).

:- end_tests(signature_exemples).

:- begin_tests(signature_generateur).

test(oracle_graine_fixee) :- campagne(2612, 600).
test(oracle_graine_variable) :- graine_variable(G), campagne(G, 600).
test(graphes_reguliers_graine_fixee) :- campagne_symetrique(2612, 250).
test(graphes_reguliers_graine_variable) :- graine_variable(G), campagne_symetrique(G, 250).

:- end_tests(signature_generateur).

% --- L'interface de SPEC § 1 dans les ordres de chargement réels, chacun dans un processus neuf ---------------------------------

socle(Module, Chemin) :-
    source_file(socle(_, _), F), file_directory_name(F, D), atom_concat(D, '/../../oedipamaas/socle/', S0),
    atom_concat(S0, Module, A), absolute_file_name(A, Chemin, [file_type(prolog), access(read)]).

% charger les modules dans cet ordre, puis demander la signature de « lion » par le module dit
signature_en_processus(Modules, Par, Exit, Sortie) :-
    findall(U, ( member(M, Modules), socle(M, C), format(atom(U), "use_module(~q, [])", [C]) ), Us),
    format(atom(But), "~q:signature(classe, requete(n, type(v(x), lion)), S), write(S)", [Par]),
    append(Us, [But], Buts), atomic_list_concat(Buts, ', ', Tout),
    format(atom(G), "catch((~w), E, (print_message(error, E), halt(1)))", [Tout]),
    process_create(path(swipl), ['-f', none, '-g', G, '-t', halt],
                   [stdout(pipe(O)), stderr(null), process(Pid), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    set_stream(O, encoding(utf8)), read_string(O, _, Sortie), close(O), process_wait(Pid, exit(Exit)).

ordre(temoin_positif_signature_famille_seul, [signature_famille], signature_famille).
ordre(interface_de_la_spec_requetes_iconclass, [requetes_iconclass], requetes_iconclass).
ordre(codage_seul, [codage], signature_famille).
ordre(sortie_noyau_puis_codage, [sortie_noyau, codage], signature_famille).
ordre(commande_puis_codage, [oedipamaas, codage], signature_famille).

:- begin_tests(signature_chargement).

test(signature_calculable, [forall(ordre(Nom, Ms, Par))]) :-
    signature_en_processus(Ms, Par, Exit, Sortie),
    assertion(Nom-Exit-Sortie == Nom-0-"signature(classe,type(v1,w))").

:- end_tests(signature_chargement).

% --- Sur les requêtes réellement compilées (sauté sans base) --------------------------------------------------------------------

base_chemin(B) :-
    ( getenv('OEDIPAMAAS_BASE_CHEMIN', B) -> true ; B = '/home/user/donnees/chemin_2612/base' ),
    directory_file_path(B, 'requetes_index.pl', F), exists_file(F).

charger_index_reel :-
    base_chemin(B), directory_file_path(B, 'requetes_index.pl', F),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    load_files(F, [redefine_module(true)]).

:- begin_tests(signature_requetes_compilees, [condition(base_chemin(_)), setup(charger_index_reel),
                                              cleanup(retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)))]).

test(invariance_sur_un_echantillon_de_suffisantes) :-
    set_random(seed(2612)),
    findall(F, requetes_index:requete_compilee(_, _, _, requete(_, F), _, _, _, _), Toutes),
    length(Toutes, N), assertion(N > 1000),
    findall(F, ( between(1, 2000, _), random_member(F, Toutes), requetes:bien_formee(requete(n, F), []) ), Ech),
    assertion(Ech \== []),
    forall(member(F, Ech),
           ( sig(F, S), melanger(F, F1), renommer(F1, F2), remplacer_mots(F2, F3), sig(F3, S3),
             ( S == S3 -> true ; format(user_error, "~q~n~q~n", [F, F3]), assertion(S == S3) ) )).

:- end_tests(signature_requetes_compilees).

% ==============================================================================================================================
:- begin_tests(politique_identite).          % SPEC § 2 ; I-3 ; I-6

sigs(L) :- findall(S, ( exemple(_, F), sig(F, S) ), L).

test(la_liste_est_vide_sur_la_branche) :- codage:familles_de_la_politique(E), assertion(E == []).
test(liste_vide_identifiant_aucune) :-
    politique([], P), assertion(P.identifiant == "aucune"), assertion(P.familles == []),
    assertion(( string(P.empreinte), string_concat("sha256:", H, P.empreinte), string_length(H, 64) )).
test(liste_vide_explicite_meme_empreinte) :-          % limite : aucune clause, ou une clause vide
    empreinte_de([], H0), empreinte_de([[]], H1), empreinte_de([[], []], H2), assertion(H0 == H1), assertion(H0 == H2).
test(l_empreinte_vide_n_est_ecrite_nulle_part) :-     % « calculée, pas une constante écrite à la main »
    empreinte_de([], H0), string_concat("sha256:", Hex, H0), sub_string(Hex, 0, 16, _, Debut),
    racine_du_depot(R),
    findall(F, ( member(D, [oedipamaas, outils]), directory_file_path(R, D, Dir),
                 directory_member(Dir, F, [recursive(true), extensions([pl, py])]),
                 read_file_to_string(F, C, [encoding(utf8)]), sub_string(C, _, _, _, Debut) ), Fs),
    assertion(Fs == []).
test(ajouter_une_famille_change_l_empreinte_et_la_retirer_la_rend) :-
    sigs([S|_]), empreinte_de([], H0), empreinte_de([[famille_justifiee(S, en)]], H1), empreinte_de([], H2),
    assertion(H0 \== H1), assertion(H0 == H2),
    politique([[famille_justifiee(S, en)]], P), assertion(P.identifiant \== "aucune").
test(deux_listes_de_meme_taille_deux_empreintes) :-
    sigs([S1, S2|_]),
    empreinte_de([[famille_justifiee(S1, en)]], A), empreinte_de([[famille_justifiee(S2, en)]], B),
    empreinte_de([[famille_justifiee(S1, fr)]], C), sort([A, B, C], U), assertion(length(U, 3)).
test(meme_liste_autre_ordre_et_autre_decoupage) :-
    sigs([S1, S2, S3|_]),
    E1 = famille_justifiee(S1, en), E2 = famille_justifiee(S2, fr), E3 = famille_justifiee(S3, en),
    politique([[E1, E2, E3]], P), politique([[E3, E1, E2]], Q), politique([[E2], [E3, E1]], R),
    assertion(Q =@= P), assertion(R =@= P).
test(chaque_famille_dit_signature_langue_empreinte) :-
    sigs([S1, S2|_]),
    politique([[famille_justifiee(S2, fr), famille_justifiee(S1, en)]], P),
    assertion(length(P.familles, 2)),
    findall(S-L, ( member(F, P.familles), dict_pairs(F, _, Ps), pairs_keys(Ps, Ks),
                   assertion(Ks == [empreinte, langue, signature]),
                   S = F.signature, L = F.langue, sha256_prefixe(S, H), assertion(F.empreinte == H) ), SLs),
    msort(SLs, Obs), msort([S1-"en", S2-"fr"], Att), assertion(Obs == Att).
test(generateur_ensembles_egaux_ssi_empreintes_egales_graine_fixee) :- campagne_politique(2612, 200).
test(generateur_ensembles_egaux_ssi_empreintes_egales_graine_variable) :- graine_variable(G), campagne_politique(G, 200).

campagne_politique(Graine, N) :-
    sigs(Sigs), findall(famille_justifiee(S, L), ( member(S, Sigs), member(L, [fr, en]) ), Univers),
    set_random(seed(Graine)),
    findall(Ens-H, ( between(1, N, _), random_between(0, 3, K), random_permutation(Univers, U), length(Tire, K),
                     append(Tire, _, U), empreinte_de([Tire], H), sort(Tire, Ens) ), Rs),
    forall(( member(E1-H1, Rs), member(E2-H2, Rs) ),
           ( E1 == E2 -> assertion(H1 == H2) ; assertion(H1 \== H2) )).

:- end_tests(politique_identite).

:- begin_tests(politique_ancienne_forme).    % SPEC § 1 : Type/NA/Formes refusée par une erreur explicite, pas de repli

ancienne(classe/1/[[type]]).
ancienne(scene/n/[[type], [propriete, type]]).
ancienne(famille_justifiee(classe/1/[[type]], en)).

test(ancienne_forme_refusee_par_la_politique, [forall(ancienne(E))]) :-
    avec_politique([[E]], ( leve_une_erreur(codage:familles_de_la_politique(_), Err1),
                            leve_une_erreur(sortie_noyau:politique_du_noyau(_), _) )),
    assertion(sub_term(E, Err1)).
test(ancienne_forme_refusee_au_codage, [forall(ancienne(E))]) :-
    avec_politique([[E]], leve_une_erreur(codage:famille_de_requete_justifiee(classe/1/[[type]], requete(n, type(v(x), lion)), en), _)).
test(ancienne_forme_melee_a_une_forme_valide) :-       % limite : l'entrée valide ne fait pas passer l'autre
    sig(type(v(x), lion), S),
    avec_politique([[famille_justifiee(S, en), classe/1/[[type]]]],
                   leve_une_erreur(codage:familles_de_la_politique(_), _)),
    avec_politique([[famille_justifiee(S, en)], [classe/1/[[type]]]],
                   leve_une_erreur(sortie_noyau:politique_du_noyau(_), _)).
test(forme_nouvelle_acceptee) :-
    sig(type(v(x), lion), S), avec_politique([[famille_justifiee(S, en)]], codage:familles_de_la_politique(Es)),
    assertion(Es == [famille_justifiee(S, en)]).

:- end_tests(politique_ancienne_forme).

% ==============================================================================================================================
% I-4 (langue, schéma), I-1 et I-2 sur le codage : un index de requêtes écrit ici et le K d'essai de test_codage.pl

graphe(Lang, [texte(T), doc(Lang, inconnu) | Fs]) :-
    T = "homme pomme",
    Fs = [ entite(e1, homme, p_1), polarite(e1, pos), modalite(e1, affirme), portee(e1, represente), enonciateur(e1, auteur),
           entite(e2, pomme, p_2), polarite(e2, pos), modalite(e2, affirme), portee(e2, represente), enonciateur(e2, auteur),
           passage(p_1, 0, 5), passage(p_2, 6, 11) ].

% S : sans hypothèse (mot égal) ; D : deux variables (autre schéma) ; H : mot polysémique, donc hypothèse de sens
entree('S', type(v(x), homme), classe/1/[[type]]).
entree('D', et([type(v(x), homme), type(v(y), pomme)]), classe/1/[[type]]).
entree('H', type(v(x), fruit), classe/1/[[type]]).

index_synthetique :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(( entree(N, F, Fa), member(L, [fr, en]) ),
           assertz(requetes_index:requete_compilee(N, L, classe, requete(N, F), aucune, compilee, [], Fa))),
    codage:reindexer.
vider_index :- retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer.

k_essai(K) :- k04(connaissances_essai, [fr, en], K).

coder_(L, R) :- graphe(L, G), k_essai(K), codage:coder(L, G, indexe, [k(K), normaliser(non)], R).

statut(R, N, S) :- memberchk(code(N, S, _, _), R).
preuves(R, Ps) :- findall(N-D, member(code(N, _, D, _), R), Ps).

:- begin_tests(politique_codage, [setup(index_synthetique), cleanup(vider_index)]).

test(sans_politique, [forall(member(L, [fr, en]))]) :-
    coder_(L, R), statut(R, 'S', S), statut(R, 'D', D), statut(R, 'H', H),
    assertion(S == etablissable), assertion(D == etablissable), assertion(H == conditionnel).

% I-4 : approuvée dans une langue, la même signature ne justifie pas la requête de l'autre langue
test(approbation_dans_une_langue_seulement, [forall(member(L-Autre, [en-fr, fr-en]))]) :-
    sig(classe, type(v(x), homme), Sig),
    avec_politique([[famille_justifiee(Sig, L)]], ( coder_(L, R1), coder_(Autre, R2) )),
    statut(R1, 'S', S1), statut(R2, 'S', S2), assertion(S1 == etabli), assertion(S2 == etablissable).
test(approbation_dans_les_deux_langues) :-             % limite : deux entrées, les deux langues
    sig(classe, type(v(x), homme), Sig),
    avec_politique([[famille_justifiee(Sig, fr), famille_justifiee(Sig, en)]], ( coder_(fr, R1), coder_(en, R2) )),
    statut(R1, 'S', S1), statut(R2, 'S', S2), assertion(S1 == etabli), assertion(S2 == etabli).
% I-4 / I-5 : un autre schéma reste non justifié
test(un_autre_schema_n_est_pas_justifie) :-
    sig(classe, type(v(x), homme), Sig),
    avec_politique([[famille_justifiee(Sig, en)]], coder_(en, R)), statut(R, 'D', D), assertion(D == etablissable).
test(un_autre_type_de_libelle_n_est_pas_justifie) :-
    sig(scene, type(v(x), homme), Sig),
    avec_politique([[famille_justifiee(Sig, en)]], coder_(en, R)), statut(R, 'S', S), assertion(S == etablissable).
% I-2 : aucun code à hypothèse n'est établi parce que sa famille est justifiée ; I-1 : preuves inchangées
test(un_code_a_hypothese_reste_conditionnel_preuves_inchangees, [forall(member(L, [fr, en]))]) :-
    sig(classe, type(v(x), fruit), Sig),              % la signature de H (= celle de S : les mots sont abstraits)
    coder_(L, R0),
    avec_politique([[famille_justifiee(Sig, L)]], coder_(L, R1)),
    statut(R1, 'H', H), assertion(H == conditionnel),
    statut(R1, 'S', S), assertion(S == etabli),       % la politique a bien agi
    preuves(R0, P0), preuves(R1, P1), assertion(P0 =@= P1).

:- end_tests(politique_codage).

% ==============================================================================================================================
% Les témoins (SPEC § 3), par l'interface de traduction sortie_noyau:codes_vers_json/6 sur des graphes construits

% coder une requête unique sur le graphe G et traduire avec la source (champ « texte » de valeur Brut) : les preuves de la sortie
temoigner(F, G, Brut, Preuves, Usage) :-
    setup_call_cleanup(
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          assertz(requetes_index:requete_compilee('T', fr, classe, requete('T', F), aucune, compilee, [], classe/1/[[type]])),
          codage:reindexer ),
        ( k_essai(K),
          codage:coder(fr, G, indexe, [k(K), normaliser(non)], Codes),
          Codes = [code('T', _, Ps, _)], Ps \== [],
          findall(H-"accepte", ( member(P, Ps), variant_sha1(P, H) ), Verdicts),
          sortie_noyau:kctx_de(K, "normal", KCtx),
          sortie_noyau:codes_vers_json(fr, reglage(100000, 30000, [], Verdicts), Codes, KCtx, source(G, "texte", Brut),
                                       sortie([J], _, _, _)),
          Preuves = J.satisfaction.preuves, Usage = J.usage ),
        vider_index).

un_graphe(Texte, Entites, Extra, [texte(Texte), doc(fr, inconnu) | Fs]) :-
    findall(X, ( member(e(E, W, P), Entites),
                 member(X, [entite(E, W, P), polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), Es),
    append(Es, Extra, Fs).

cles_temoin([assertion, atome, champ, debut, fin, mot, portee, referent, type_appui]).

controler_temoin(Brut, T) :-
    cles_temoin(Cs), forall(member(C, Cs), assertion(get_dict(C, T, _))),
    (   T.debut == null
    ->  assertion(T.fin == null), assertion(( get_dict(raison, T, R), string(R), R \== "" ))
    ;   assertion(integer(T.debut)), assertion(T.champ == "texte"),
        L is T.fin - T.debut, assertion(L >= 0),
        ( sub_string(Brut, T.debut, L, _, M) -> true ; M = hors_bornes ), assertion(M == T.mot) ).

% un texte de N mots « homme » séparés de blancs variés, précédé de blancs que la lecture retire ; un passage par mot
texte_construit(N, Brut, Texte, Entites, Passages) :-
    length(Seps, N), maplist([S]>>random_member(S, [" ", "  ", " é ", " 🎨 ", "\n", " — "]), Seps),
    random_member(Tete0, ["", "Voici ", "L’œuvre : ", "𝔸 "]),
    foldl([S, I0-T0-E0-P0, I-T-E-P]>>( I is I0 + 1, string_length(T0, D), string_concat(T0, "homme", T1), F is D + 5,
              string_concat(T1, S, T), atom_concat(e, I, Ent), atom_concat(p_, I, Pid),
              append(E0, [e(Ent, homme, Pid)], E), append(P0, [passage(Pid, D, F)], P) ),
          Seps, 0-Tete0-[]-[], _-Texte0-Entites-Passages),
    split_string(Texte0, "", " \t\n", [Texte]),
    random_member(Avant, ["", " ", "\n\n  ", "\t"]), random_member(Apres, ["", "  \n"]),
    atomics_to_string([Avant, Texte, Apres], Brut).

campagne_temoins(Graine, N) :-
    set_random(seed(Graine)),
    forall(between(1, N, _),
           ( random_between(1, 4, K), texte_construit(K, Brut, Texte, Es, Ps),
             un_graphe(Texte, Es, Ps, G), temoigner(type(v(x), homme), G, Brut, Preuves, _),
             assertion(length(Preuves, K)),
             findall(D-F, ( member(P, Preuves), member(T, P.temoins), controler_temoin(Brut, T), D = T.debut, F = T.fin ), DFs),
             sort(DFs, U), assertion(length(U, K)) )).          % K occurrences : K paires de décalages distinctes

:- begin_tests(temoins_construits, [cleanup(vider_index)]).

test(deux_occurrences_deux_decalages) :-
    un_graphe("homme homme", [e(e1, homme, p_1), e(e2, homme, p_2)], [passage(p_1, 0, 5), passage(p_2, 6, 11)], G),
    temoigner(type(v(x), homme), G, "homme homme", Preuves, _),
    findall(R-D-F-M, ( member(P, Preuves), member(T, P.temoins), R = T.referent, D = T.debut, F = T.fin, M = T.mot ), L0),
    msort(L0, L), assertion(L == ["e1"-0-5-"homme", "e2"-6-11-"homme"]).
test(mot_egal_type_et_indicateur) :-
    un_graphe("homme", [e(e1, homme, p_1)], [passage(p_1, 0, 5)], G),
    temoigner(type(v(x), homme), G, "homme", [P], U),
    assertion(P.type_preuve == "mot_egal"), assertion(P.sans_lien_lexical == false), assertion(U.sans_lien_lexical == false),
    P.temoins = [T], assertion(T.type_appui == "mot_egal"), assertion(T.referent == "e1"), assertion(T.champ == "texte"),
    assertion(sub_string(T.atome, _, _, _, "homme")), assertion(sub_string(T.assertion, _, _, _, "e1")).
test(un_temoin_par_atome_satisfait) :-
    un_graphe("homme pomme", [e(e1, homme, p_1), e(e2, pomme, p_2)], [passage(p_1, 0, 5), passage(p_2, 6, 11)], G),
    temoigner(et([type(v(x), homme), type(v(y), pomme)]), G, "homme pomme", [P|_], _),
    findall(M, ( member(T, P.temoins), M = T.mot ), Ms0), msort(Ms0, Ms), assertion(Ms == ["homme", "pomme"]).
% SPEC § 3 : « si le graphe ne donne pas les décalages, le champ vaut null avec une raison, jamais une valeur devinée ». La
% satisfaction refuse un graphe où un passage manque (graphe_invalide) : par le noyau, le seul appui sans passage est celui d'une
% contrainte (son assertion, distinct/2 ou nombre/2, ne porte pas de passage). Une entrée par j(...) du terme, contraintes comprises.
test(contrainte_distincts_null_avec_raison) :-
    un_graphe("homme pomme", [e(e1, homme, p_1), e(e2, pomme, p_2)], [passage(p_1, 0, 5), passage(p_2, 6, 11), distinct(e1, e2)], G),
    temoigner(et([type(v(x), homme), type(v(y), pomme), distincts(v(x), v(y))]), G, "homme pomme", [P|_], _),
    assertion(length(P.temoins, 3)),
    maplist(controler_temoin("homme pomme"), P.temoins),
    partition([T]>>get_dict(debut, T, null), P.temoins, Nuls, Pleins),
    assertion(length(Pleins, 2)), assertion(Nuls = [_]),
    Nuls = [N|_], assertion(N.fin == null), assertion(N.mot == null), assertion(N.champ == null), assertion(N.portee == null),
    assertion(sub_string(N.atome, 0, _, _, "distincts")).
test(contrainte_de_nombre_null_avec_raison) :-        % limite : contrainte sur une seule variable
    un_graphe("homme", [e(e1, homme, p_1)], [passage(p_1, 0, 5), nombre(e1, 2)], G),
    temoigner(et([type(v(x), homme), nombre(v(x), 2)]), G, "homme", [P], _),
    assertion(length(P.temoins, 2)), maplist(controler_temoin("homme"), P.temoins),
    findall(D, ( member(T, P.temoins), D = T.debut ), Ds0), msort(Ds0, Ds), assertion(Ds == [0, null]).
test(blancs_de_tete_du_champ) :-                     % les décalages sont dans le champ tel que reçu
    un_graphe("homme", [e(e1, homme, p_1)], [passage(p_1, 0, 5)], G),
    temoigner(type(v(x), homme), G, " \n\t homme \n", [P], _), P.temoins = [T], assertion(T.debut-T.fin == 4-9).
test(portee_portee_par_le_graphe) :-
    un_graphe("homme", [e(e1, homme, p_1)], [passage(p_1, 0, 5)], G),
    temoigner(type(v(x), homme), G, "homme", [P], _), P.temoins = [T],
    assertion(is_dict(T.portee)), assertion(T.portee.negation == false), assertion(T.portee.modalite \== null).
test(generateur_decalages_graine_fixee) :- campagne_temoins(2612, 40).
test(generateur_decalages_graine_variable) :- graine_variable(G), campagne_temoins(G, 40).

:- end_tests(temoins_construits).
