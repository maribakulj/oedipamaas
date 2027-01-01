/*  Tests indépendants, d'après la spécification seule (SPEC_IMPL_I3_I5_TEMOIN.md, notée SPEC, amendements v0.2, v0.3 et v0.3.1 compris ;
    docs/CHEMIN_COMPLET_2612.md, § 3, invariants I-1 à I-6) : signature exacte des familles (I-5), politique d'approbation (I-3, I-4), témoins des preuves.
    Du code testé, seuls l'interface (noms, arités, formes des termes et des champs) est reprise. Les attendus viennent de SPEC.

    Sans donnée externe, sauf le bloc signature_requetes_compilees (sauté si la base est absente : OEDIPAMAAS_BASE_CHEMIN, par
    défaut /home/user/donnees/chemin_2612/base). Les tests de bout en bout par la commande sont dans
    tests/test_politique_temoin_independant.py.

    Générateurs : graine fixée 2612, et graine variable par la variable d'environnement OEDIPAMAAS_GRAINE_I5 (affichée).

    Ordre de chargement (SPEC v0.2) : signature/3 doit fonctionner quand library(yall) est chargée avant le module ; les
    bibliothèques (yall comprise, par use_module(library(yall))) et les modules qui importent signature_famille le sont donc
    avant lui, et aucun chargement « en premier » ne masque le défaut. Le bloc signature_chargement refait chaque ordre réel
    dans un processus neuf.  */
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(yall)).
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
:- use_module('../../oedipamaas/socle/signature_famille', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(libelles_d_essai, [libelle_d_essai/2, libeller_les_requetes/0]).

:- dynamic requetes_index:requete_compilee/8.

% --- Outils -------------------------------------------------------------------------------------------------------------------

sig(Type, F, S) :- requetes_iconclass:signature(Type, requete(n, F), S).
sig(F, S) :- sig(classe, F, S).

sha256_prefixe(S, H) :- crypto_data_hash(S, Hex, [algorithm(sha256), encoding(utf8)]), string_concat("sha256:", Hex, H).

% SPEC v0.2 : « sha256 de la forme écrite de (Signature, Langue) ». La spécification ne fixe pas l'écrivain : on admet les deux
% formes écrites relisibles standard de Prolog du couple (writeq et write_canonical), Signature étant la chaîne de l'entrée.
empreintes_du_couple(S, L, Hs) :-
    atom_string(A, L),
    with_output_to(string(F1), writeq((S, A))), with_output_to(string(F2), write_canonical((S, A))),
    maplist(sha256_prefixe, [F1, F2], Hs).

% les empreintes publiées des familles d'une liste d'entrées, par couple (Signature, "langue")
% (accès aux champs hors des méta-appels : la notation pointée s'évaluerait avant le but qui lie le dictionnaire)
familles_de(Entrees, CoupleH) :-
    politique([Entrees], P), get_dict(familles, P, Fs), maplist(couple_empreinte, Fs, CoupleH).
couple_empreinte(F, (S-L)-H) :- get_dict(signature, F, S), get_dict(langue, F, L), get_dict(empreinte, F, H).

langue_aleatoire(L) :-
    random_between(1, 4, N), length(Cs, N),
    maplist([C]>>random_member(C, [a, e, n, f, r, g, 'Z', '-', ' ', '\'', 'é', '1']), Cs), atomic_list_concat(Cs, L).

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

% --- L'oracle de la signature, écrit d'après SPEC § 1 et v0.3 (C6) ---------------------------------------------------------------
% Deux requêtes ont la même signature si et seulement si leurs formes sont égales à une bijection des variables, une bijection des
% emplacements de mots et l'ordre des membres des connecteurs près (énumération de toutes les bijections : réservé à peu de symboles).
% v0.3 : un emplacement de mots est un symbole m(Contenu) : deux emplacements de même contenu sont un même symbole (la partition
% d'égalité est gardée) ; le contenu d'un nom est l'ensemble de ses variantes (v0.2) ; le mot d'une relation reste écrit.

sans_mots(et(Fs), et(Gs)) :- !, maplist(sans_mots, Fs, Gs).
sans_mots(ou(Fs), ou(Gs)) :- !, maplist(sans_mots, Fs, Gs).
sans_mots(type(X, W), type(X, m(W))).
sans_mots(propriete(X, W), propriete(X, m(W))).
sans_mots(evenement(E, W), evenement(E, m(W))).
sans_mots(relation(X, R, Y), relation(X, R, Y)).
sans_mots(nom(X, Ks), nom(X, m(S))) :- sort(Ks, S).
sans_mots(genre(W), genre(m(W))).
sans_mots(role(E, R, X), role(E, R, X)).
sans_mots(meme(X, Y), meme(X, Y)).
sans_mots(distincts(X, Y), distincts(X, Y)).
sans_mots(nombre(X, N), nombre(X, N)).

variables_de(F, Vs) :- findall(V, ( sub_term(V, F), nonvar(V), V = v(_) ), L), sort(L, Vs).
symboles_de(F, Ss) :- findall(S, ( sub_term(S, F), nonvar(S), ( S = v(_) -> true ; S = m(_) ) ), L), sort(L, Ss).
generique(v(_), v(x)).
generique(m(_), m(x)).

substituer(M, v(N), W) :- !, memberchk(v(N)-W, M).
substituer(M, m(C), W) :- !, memberchk(m(C)-W, M).
substituer(M, T, U) :- is_list(T), !, maplist(substituer(M), T, U).
substituer(M, T, U) :- compound(T), !, T =.. [F|As], maplist(substituer(M), As, Bs), U =.. [F|Bs].
substituer(_, T, T).

rangee(et(Fs), et(S)) :- !, maplist(rangee, Fs, Gs), msort(Gs, S).
rangee(ou(Fs), ou(S)) :- !, maplist(rangee, Fs, Gs), msort(Gs, S).
rangee(A, A).

isomorphes(F1, F2) :-
    sans_mots(F1, A1), sans_mots(F2, A2),
    symboles_de(A1, V1), symboles_de(A2, V2), same_length(V1, V2),
    squelette(A1, K), squelette(A2, K),                           % filtres nécessaires, pour élaguer
    maplist(occurrences_de(A1), V1, I1), maplist(occurrences_de(A2), V2, I2),
    msort(I1, M), msort(I2, M),
    rangee(A2, C2),
    pairs_keys_values(P1, I1, V1), pairs_keys_values(P2, I2, V2),
    once(( apparier(P1, P2, Paires), substituer(Paires, A1, B), rangee(B, C2) )).

apparier([], _, []).
apparier([I-V|R], P2, [V-W|S]) :- select(I-W, P2, Reste), apparier(R, Reste, S).

squelette(F, K) :- symboles_de(F, Ss), findall(S-G0, ( member(S, Ss), generique(S, G0) ), M), substituer(M, F, G), rangee(G, K).
% les atomes où paraît le symbole V, V marqué et les autres effacés : invariant sous renommage et réordonnancement
occurrences_de(F, V, Os) :-
    findall(A, ( sub_term(A, F), compound(A), A \= et(_), A \= ou(_), A \= v(_), A \= m(_), \+ is_list(A), occurs_var(V, A) ), As),
    maplist(marquer(V), As, Bs), msort(Bs, Os).
occurs_var(V, A) :- once(( sub_term(X, A), X == V )).
marquer(V, A, B) :- symboles_de(A, Ss), maplist({V}/[S, S-N]>>marque(V, S, N), Ss, M), substituer(M, A, B).
marque(V, S, N) :- ( S == V -> Q = moi ; Q = autre ), compound_name_arity(S, Nom, 1), compound_name_arguments(N, Nom, [Q]).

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
atome_(5, nom(X, Ws)) :- referent(X), variantes(Ws).
atome_(6, evenement(E, W)) :- evenement_(E), mot(W).
atome_(7, role(E, R, X)) :- evenement_(E), referent(X), random_member(R, [agent, patient]).
atome_(8, et([type(X, W), type(Y, W2), distincts(X, Y)])) :-
    referent(X), repeat, referent(Y), Y \== X, !, mot(W), mot(W2).

variantes(Ws) :- random_between(1, 4, N), length(Ws, N), maplist([W]>>random_member(W, [lion, agneau, roi, georges, 'saint georges']), Ws).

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
% § 16.1 : dans une branche, l'ordre de Tetes (un ensemble) et des marques (un « ou ») ne compte pas ; les trois atomes, eux, sont à
% des places fixes (type, marque, nom du possesseur). Ks reste écrit comme dans l'atome nom : son image vient de remplacer_mots.
melanger(relationnelle(P, r(Nb, T, Ts, Ks), X, [A, D, N]), relationnelle(P, r(Nb, T, Us, Ks), X, [A, E, N])) :- !,
    random_permutation(Ts, Us), melanger(D, E).
melanger(A, A).

renommer(F, G) :-
    variables_de(F, Vs), length(Vs, N), findall(J, between(1, N, J), Is), random_permutation(Is, P),
    maplist([V, I, V-v(Nom)]>>atom_concat(z, I, Nom), Vs, P, M), substituer(M, F, G).

% remplacer_mots(+F, -G) : d'autres mots, à partition d'égalité des emplacements gardée (v0.3) : chaque mot distinct devient un mot neuf
% distinct, chaque ensemble de variantes un ensemble neuf distinct (la longueur change aussi) ; les mots de relation restent.
% §§ 16.1 et 17.3 : la partition porte aussi sur la branche relationnelle(P, r(Nombre, Tete, Tetes, Ks), X, Atomes) : ses atomes, Tete,
% chaque élément de Tetes (un emplacement de mot : même image que Tete et que tout atome type, propriete, evenement ou genre qui porte ce
% mot) et Ks (un seul emplacement de nom, l'ensemble de ses variantes, partagé avec l'atome nom de la notation). Nombre, les marques et
% les variables restent. Les mots d'un en-tête sont des atomes : pas de concept entier.
% Un élément de Tetes (mot(W)) n'est jamais confondu avec un ensemble de clés (noms(S)), même de graphie identique : les deux reçoivent
% des images indépendantes. L'image d'un mot est un atome, celle d'un nom une liste.
remplacer_mots(F, G) :-
    findall(C, contenu_de(F, C), Cs0), sort(Cs0, Cs),
    random_permutation([chien, cheval, 'saint georges', 'épée', 1000, w, v1, w1, w2], Reserve0),
    ( a_une_branche(F) -> exclude(integer, Reserve0, Reserve) ; Reserve = Reserve0 ),
    foldl(mot_neuf, Cs, Paires, Reserve-1, _),
    remplacer(Paires, F, G).
contenu_de(F, C) :- sub_term(A, F), nonvar(A), mot_ou_nom(A, C).
mot_ou_nom(type(_, W), mot(W)).
mot_ou_nom(propriete(_, W), mot(W)).
mot_ou_nom(evenement(_, W), mot(W)).
mot_ou_nom(genre(W), mot(W)).
mot_ou_nom(nom(_, Ks), noms(S)) :- sort(Ks, S).
mot_ou_nom(relationnelle(_, r(_, T, _, _), _, _), mot(T)).
mot_ou_nom(relationnelle(_, r(_, _, Ts, _), _, _), mot(W)) :- member(W, Ts).
mot_ou_nom(relationnelle(_, r(_, _, _, Ks), _, _), noms(S)) :- sort(Ks, S).
a_une_branche(F) :- once(( sub_term(B, F), nonvar(B), B = relationnelle(_, _, _, _) )).
% une clé est un atome ; chaque ensemble neuf a un élément propre (cle_I), qui le distingue des autres
mot_neuf(mot(W), mot(W)-N, R0-I, R-J) :- !, J is I + 1, ( R0 = [N|R] -> true ; R = R0, atom_concat(neuf, I, N) ).
mot_neuf(noms(S), noms(S)-[Propre|Autres], R-I, R-J) :-
    J is I + 1, atom_concat(cle_, I, Propre), random_between(0, 5, K), length(Autres, K),
    maplist([X]>>random_member(X, [chien, 'saint georges', 'épée', w, v1]), Autres).
remplacer(P, et(Fs), et(Gs)) :- !, maplist(remplacer(P), Fs, Gs).
remplacer(P, ou(Fs), ou(Gs)) :- !, maplist(remplacer(P), Fs, Gs).
remplacer(P, type(X, W), type(X, N)) :- !, memberchk(mot(W)-N, P).
remplacer(P, propriete(X, W), propriete(X, N)) :- !, memberchk(mot(W)-N, P).
remplacer(P, evenement(X, W), evenement(X, N)) :- !, memberchk(mot(W)-N, P).
remplacer(P, genre(W), genre(N)) :- !, memberchk(mot(W)-N, P).
remplacer(P, nom(X, Ks), nom(X, N)) :- !, sort(Ks, S), memberchk(noms(S)-N, P).
remplacer(P, relationnelle(Q, r(Nb, T, Ts, Ks), X, As), relationnelle(Q, r(Nb, U, Us, Ls), X, Bs)) :- !,
    memberchk(mot(T)-U, P), maplist({P}/[W, N]>>memberchk(mot(W)-N, P), Ts, Us),
    sort(Ks, S), memberchk(noms(S)-Ls, P), maplist(remplacer(P), As, Bs).
remplacer(_, A, A).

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
test(les_mots_de_tous_les_atomes_sont_abstraits) :-          % v0.3 : sauf le mot de relation, gardé (CE2)
    sig(et([type(v(x), lion), propriete(v(x), rouge), relation(v(x), sur, v(y)), nom(v(y), [georges]), evenement(v(e), tuer),
            role(v(e), agent, v(y))]), S1),
    sig(et([type(v(x), chien), propriete(v(x), vert), relation(v(x), sur, v(y)), nom(v(y), [michel]), evenement(v(e), porter),
            role(v(e), agent, v(y))]), S2),
    assertion(S1 == S2),
    sig(et([type(v(x), chien), propriete(v(x), vert), relation(v(x), sous, v(y)), nom(v(y), [michel]), evenement(v(e), porter),
            role(v(e), agent, v(y))]), S3),
    assertion(S1 \== S3).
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

% --- Les noms propres (SPEC v0.2) : une liste de variantes est un seul emplacement de mots ------------------------------------

noms_de(F, Ls) :- findall(N, ( sub_term(A, F), nonvar(A), A = nom(_, K), length(K, N) ), Ls).

campagne_noms(Graine, N) :-
    set_random(seed(Graine)),
    findall(Longueurs,
            ( between(1, N, _),
              requete_aleatoire(F0), F = et([F0, nom(v(a), [georges])]),
              requetes:bien_formee(requete(g, F), []),
              remplacer_mots(F, G0), melanger(G0, G1), renommer(G1, G),
              sig(F, S), sig(G, S2),
              ( S == S2 -> true ; format(user_error, "~Nnoms, graine ~w : ~q ~q~n", [Graine, F, G]) ), assertion(S == S2),
              % négatif : un atome nom de plus n'est pas une variante de plus
              variantes(Vs), sig(et([F, nom(v(a), Vs)]), S3), assertion(S3 \== S),
              noms_de(F, L1), noms_de(G, L2), append(L1, L2, Longueurs) ),
            Ls),
    append(Ls, Toutes), sort(Toutes, U), length(U, K), assertion(K >= 4).      % le générateur varie bien les longueurs

:- begin_tests(signature_noms).

test(le_nombre_de_variantes_ne_compte_pas) :-
    sig(nom(v(x), [georges]), S1), sig(nom(v(x), [michel, 'saint michel', michael]), S2),
    assertion(S1 == S2), assertion(sub_string(S1, _, _, _, "nom(v1,w1)")).   % v0.3 : w1
test(longueurs_de_un_a_trente) :-                 % limite
    sig(nom(v(x), [a]), S),
    forall(between(1, 30, N), ( length(Ks, N), maplist(=(georges), Ks), sig(nom(v(x), Ks), S2), assertion(S2 == S) )).
test(deux_atomes_nom_ne_sont_pas_deux_variantes) :-      % négatif : le nombre d'atomes et leurs variables restent
    sig(nom(v(x), [a, b]), S1),
    sig(et([nom(v(x), [a]), nom(v(x), [b])]), S2),
    sig(et([nom(v(x), [a]), nom(v(y), [b])]), S3),
    sig(type(v(x), a), S4),
    sort([S1, S2, S3, S4], U), assertion(length(U, 4)).
test(generateur_noms_graine_fixee) :- campagne_noms(2612, 300).
test(generateur_noms_graine_variable) :- graine_variable(G), campagne_noms(G, 300).

:- end_tests(signature_noms).

% --- L'interface de SPEC § 1 dans les ordres de chargement réels, chacun dans un processus neuf ---------------------------------

socle(Module, Chemin) :-
    source_file(socle(_, _), F), file_directory_name(F, D), atom_concat(D, '/../../oedipamaas/socle/', S0),
    atom_concat(S0, Module, A), absolute_file_name(A, Chemin, [file_type(prolog), access(read)]).

a_charger(library(L), library(L), '') :- !.
a_charger(M, C, ', []') :- socle(M, C).

% charger les modules dans cet ordre, puis demander la signature de « lion » par le module dit
signature_en_processus(Modules, Par, Exit, Sortie) :-
    findall(U, ( member(M, Modules), a_charger(M, C, Imports), format(atom(U), "use_module(~q~w)", [C, Imports]) ), Us),
    format(atom(But), "~q:signature(classe, requete(n, type(v(x), lion)), S), write(S)", [Par]),
    append(Us, [But], Buts), atomic_list_concat(Buts, ', ', Tout),
    format(atom(G), "catch((~w), E, (print_message(error, E), halt(1)))", [Tout]),
    process_create(path(swipl), ['-f', none, '-g', G, '-t', halt],
                   [stdout(pipe(O)), stderr(null), process(Pid), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    set_stream(O, encoding(utf8)), read_string(O, _, Sortie), close(O), process_wait(Pid, exit(Exit)).

ordre(temoin_positif_signature_famille_seul, [signature_famille], signature_famille).
ordre(interface_de_la_spec_requetes_iconclass, [requetes_iconclass], requetes_iconclass).
ordre(yall_avant_le_module, [library(yall), signature_famille], signature_famille).          % SPEC v0.2
ordre(yall_avant_requetes_iconclass, [library(yall), requetes_iconclass], requetes_iconclass).
ordre(codage_seul, [codage], signature_famille).
ordre(sortie_noyau_puis_codage, [sortie_noyau, codage], signature_famille).
ordre(commande_puis_codage, [oedipamaas, codage], signature_famille).

:- begin_tests(signature_chargement).

test(signature_calculable, [forall(ordre(Nom, Ms, Par))]) :-
    signature_en_processus(Ms, Par, Exit, Sortie),
    assertion(Nom-Exit-Sortie == Nom-0-"signature(classe,type(v1,w1))").      % v0.3 : w1

:- end_tests(signature_chargement).

% --- Le témoin lui-même sur la branche relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 2, 16.1 et 17.3) -----------------
% Ces tests portent sur l'instrument (remplacer_mots, melanger, renommer), pas sur le moteur : sans eux, un renommage qui s'arrête à
% la branche passerait inaperçu sur une base sans branche.

% le contre-exemple : la notation par ses clés, ou par la branche dont l'en-tête reprend les mêmes clés
contre_exemple(ou([nom(v(p), Ks), relationnelle(v(p), r(pluriel, martyr, [martyr], Ks), v(dr_x1),
                        [type(v(p), martyr), relation(v(p), of, v(dr_x1)), nom(v(dr_x1), ['MOROCCO'])])])) :-
    Ks = ['MARTYRS OF MOROCCO', 'FRANCISCAN MARTYRS'].

% les emplacements de mot d'une requête, dans l'ordre de lecture, écrits d'après §§ 16.1 et 17.3 : un mot seul, ou un ensemble de variantes
places(et(Fs), Ps) :- !, places_de(Fs, Ps).
places(ou(Fs), Ps) :- !, places_de(Fs, Ps).
% § 17.3 : Tetes se lit élément par élément, chaque élément est un emplacement de mot ; Ks est un emplacement de nom
places(relationnelle(_, r(_, T, Ts, Ks), _, As), [mot(T)|Ps]) :- !,
    findall(mot(W), member(W, Ts), P1), sort(Ks, S), places_de(As, P2), append([P1, [noms(S)], P2], Ps).
places(type(_, W), [mot(W)]) :- !.
places(propriete(_, W), [mot(W)]) :- !.
places(evenement(_, W), [mot(W)]) :- !.
places(genre(W), [mot(W)]) :- !.
places(nom(_, Ks), [noms(S)]) :- !, sort(Ks, S).
places(_, []).
places_de(Fs, Ps) :- maplist(places, Fs, Ls), append(Ls, Ps).

% la partition d'égalité : pour chaque place, le rang de la première place de même contenu
partition(F, Is) :- places(F, Ps), maplist({Ps}/[P, I]>>once(nth1(I, Ps, P)), Ps, Is).

% ce qui doit rester : la formule, ses mots effacés (les marques, Nombre et les variables restent)
ossature(et(Fs), et(Gs)) :- !, maplist(ossature, Fs, Gs).
ossature(ou(Fs), ou(Gs)) :- !, maplist(ossature, Fs, Gs).
ossature(relationnelle(P, r(Nb, _, Ts, _), X, As), relationnelle(P, r(Nb, m, Us, m), X, Bs)) :- !,
    maplist([_, m]>>true, Ts, Us), maplist(ossature, As, Bs).
ossature(type(X, _), type(X, m)) :- !.
ossature(propriete(X, _), propriete(X, m)) :- !.
ossature(evenement(X, _), evenement(X, m)) :- !.
ossature(genre(_), genre(m)) :- !.
ossature(nom(X, _), nom(X, m)) :- !.
ossature(A, A).

% le contrôle complet d'un renommage : partition gardée, aucun contenu d'origine laissé, ossature intacte, requête bien formée
renommage_conforme(F, G) :-
    partition(F, I), partition(G, J), places(F, Ps), places(G, Qs),
    assertion(I == J), assertion(ossature_egale(F, G)),
    assertion(\+ ( member(P, Ps), memberchk(P, Qs) )),
    assertion(requetes:bien_formee(requete(g, G), [])).
ossature_egale(F, G) :- ossature(F, A), ossature(G, B), A =@= B.

% requêtes à branche tirées au hasard : mots et clés pris dans de petits ensembles, pour que les partages soient fréquents ; des clés
% de même graphie qu'un lemme (§ 17.3 : jamais égales à un élément de Tetes)
lemme(W) :- random_member(W, [martyr, son, daughter, lion]).
cles(Ks) :- random_member(Ks, [['NOAH'], ['LOT'], ['NOAH\'S SONS', 'SONS OF NOAH'], ['ADAM', 'ADAMO'], [son], [martyr, son]]).
branche_alea(X, relationnelle(v(p), r(Nb, T, Ts, Ks), v(X), [type(v(p), T), D, nom(v(X), KsX)])) :-
    random_member(Nb, [singulier, pluriel]), lemme(T), cles(Ks), cles(KsX),
    random_between(1, 3, N), length(Ts, N), maplist(lemme, Ts),
    (   maybe(0.5) -> random_member(M, [of, '\'s', de]), D = relation(v(p), M, v(X))
    ;   D = ou([relation(v(p), of, v(X)), relation(v(p), '\'s', v(X))]) ).
requete_a_branche(ou(Ds)) :-
    branche_alea(dr_x1, B), B = relationnelle(_, r(_, _, _, Ks), _, _),
    ( maybe(0.3) -> branche_alea(dr_x2, B2), Bs = [B, B2] ; Bs = [B] ),
    ( maybe(0.7) -> N = nom(v(p), Ks) ; cles(K2), N = nom(v(p), K2) ),
    lemme(W), ( maybe(0.5) -> Autre = [type(v(p), W)] ; Autre = [] ),
    append([[N], Autre, Bs], Ds).

campagne_temoin(Graine, N) :-
    set_random(seed(Graine)),
    forall(between(1, N, _),
           ( requete_a_branche(F), assertion(requetes:bien_formee(requete(g, F), [])),
             melanger(F, F1), renommer(F1, F2), remplacer_mots(F2, G),
             % melanger change l'ordre des membres : le contrôle compare la requête avant et après le seul renommage des mots
             ( partition(F2, I), partition(G, I) -> true ; format(user_error, "~Ntémoin, graine ~w : ~q ~q~n", [Graine, F2, G]) ),
             renommage_conforme(F2, G) )).

:- begin_tests(temoin_branche).

test(contre_exemple_partage_de_ks_garde_et_mots_changes) :-
    contre_exemple(F),
    forall(between(0, 200, Graine),
           ( set_random(seed(Graine)), remplacer_mots(F, G),
             G = ou([nom(v(p), Ks1), relationnelle(v(p), r(pluriel, T, Tetes, Ks2), v(dr_x1),
                                                  [type(v(p), T2), relation(v(p), M, v(dr_x1)), nom(v(dr_x1), KsX)])]),
             assertion(Ks1 == Ks2), assertion(T == T2), assertion(Tetes == [T]), assertion(M == of),
             assertion(T \== martyr), assertion(KsX \== ['MOROCCO']),
             renommage_conforme(F, G) )).
% négatif : un renommage qui s'arrête à la branche (le défaut corrigé : le nom extérieur renommé seul) ne garde pas la partition, et
% le contrôle le voit ; ce qui était distinct (clés du possesseur, clés de la notation) reste distinct
test(un_renommage_arrete_a_la_branche_est_vu) :-
    contre_exemple(F), F = ou([nom(V, _), B]),
    G = ou([nom(V, [cle_neuve]), B]),
    partition(F, I), partition(G, J), assertion(I \== J).
test(les_contenus_distincts_restent_distincts) :-
    contre_exemple(F),
    forall(between(0, 50, Graine),
           ( set_random(seed(Graine)), remplacer_mots(F, G),
             G = ou([nom(_, Ks), relationnelle(_, _, _, [_, _, nom(_, KsX)])]),
             sort(Ks, S), sort(KsX, SX), assertion(S \== SX) )).
% limites : plusieurs lemmes dans Tetes (ensemble), deux marques, un mot de l'en-tête repris au dehors, deux branches ; l'en-tête ne
% reçoit jamais le concept entier de la réserve
test(limites_tetes_multiples_marques_mot_partage_dehors) :-
    F = ou([nom(v(p), ['NOAH\'S SONS']), type(v(p), child),
            relationnelle(v(p), r(singulier, fils, [son, child], ['NOAH\'S SONS']), v(dr_x1),
                          [type(v(p), fils), ou([relation(v(p), de, v(dr_x1)), relation(v(p), d, v(dr_x1))]),
                           nom(v(dr_x1), ['NOAH'])])]),
    forall(between(0, 300, Graine),
           ( set_random(seed(Graine)), melanger(F, F1), renommer(F1, F2), remplacer_mots(F2, G),
             renommage_conforme(F2, G),
             assertion(\+ ( sub_term(X, G), integer(X) )),
             assertion(( sub_term(R, G), nonvar(R), R = relation(_, de, _) )),
             assertion(( sub_term(R2, G), nonvar(R2), R2 = relation(_, d, _) )) )).
% § 17.3 : un élément de Tetes et des clés de même graphie sont deux emplacements de sortes différentes. Positif : l'élément garde
% l'image de Tete et du mot du dehors. Négatif : il ne reçoit pas l'image des clés. Limite : les clés égalent Tetes comme ensemble.
test(un_element_de_tetes_n_est_pas_un_ensemble_de_cles) :-
    Ks = [son, child],
    F = ou([nom(v(p), Ks), type(v(p), child),
            relationnelle(v(p), r(pluriel, son, [son, child], Ks), v(dr_x1),
                          [type(v(p), son), relation(v(p), of, v(dr_x1)), nom(v(dr_x1), [son])])]),
    forall(between(0, 100, Graine),
           ( set_random(seed(Graine)), remplacer_mots(F, G),
             renommage_conforme(F, G),
             G = ou([nom(_, Cles), type(_, Dehors), relationnelle(_, r(_, T, [E1, E2], Cles2), _, [type(_, T2), _, nom(_, KsX)])]),
             assertion(( E1 == T, T2 == T, E2 == Dehors, E1 \== E2 )),
             assertion(( is_list(Cles), Cles2 == Cles )), assertion(( is_list(KsX), KsX \== Cles )),
             assertion(( atom(E1), atom(E2) )),
             % négatif : un renommage qui donnerait à Tetes l'image des clés romprait la partition, et le contrôle le verrait
             G = ou([N1, N2, relationnelle(P, r(Nb, T, _, Cles2), X, As)]),
             partition(F, I), partition(ou([N1, N2, relationnelle(P, r(Nb, T, Cles, Cles2), X, As)]), J), assertion(I \== J) )).
test(generateur_temoin_branche_graine_fixee) :- campagne_temoin(2612, 500).
test(generateur_temoin_branche_graine_variable) :- graine_variable(G), campagne_temoin(G, 500).

:- end_tests(temoin_branche).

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

% SPEC v0.2 : 11H(GEORGE), même signature en fr et en en, quel que soit le nombre de variantes
test(saint_georges_meme_signature_en_fr_et_en_en, [nondet]) :-
    findall(L-T-F, ( member(L, [fr, en]), requetes_index:requete_compilee('11H(GEORGE)', L, _, requete(_, F), _, _, _, T/_/_) ), Rs0),
    sort(Rs0, Rs), assertion(memberchk(fr-_-_, Rs)), assertion(memberchk(en-_-_, Rs)),
    findall(L-N, ( member(L-_-F, Rs), noms_de(F, [N|_]) ), Ns), format(user_error, "~N% 11H(GEORGE), variantes : ~w~n", [Ns]),
    assertion(( member(fr-A, Ns), member(en-B, Ns), A =\= B )),        % la prémisse : des nombres différents
    findall(S, ( member(_-T-F, Rs), sig(T, F, S) ), Ss0), sort(Ss0, Ss), assertion(Ss = [_]),
    Ss = [S0|_], member(_-T0-nom(V, _), Rs), !,
    forall(between(1, 12, N), ( length(Ks, N), maplist(=('GEORGE'), Ks), sig(T0, nom(V, Ks), S1), assertion(S1 == S0) )).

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

% 1.10 : l'entrée d'arité 2 n'est admise que pour une signature sans paire libre ; les exemples qui en ont une sont écartés de ces listes
sigs(L) :- findall(S, ( exemple(_, F), sig(F, S), identite_famille:paires_libres_de_signature(S, []) ), L).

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
                   assertion(Ks == [empreinte, langue, regime_identite, signature]),      % 1.10 : le régime s'ajoute
                   assertion(F.regime_identite == "sans_objet"),
                   S = F.signature, L = F.langue, empreintes_du_couple(S, L, Hs), assertion(memberchk(F.empreinte, Hs)) ), SLs),
    msort(SLs, Obs), msort([S1-"en", S2-"fr"], Att), assertion(Obs == Att).
% SPEC v0.2 : deux approbations de même signature et de langues différentes ont deux empreintes
test(meme_signature_deux_langues_deux_empreintes, [forall(member(L1-L2, [fr-en, en-essai, 'zh-Hant'-'zh-hant']))]) :-
    sigs([S|_]), familles_de([famille_justifiee(S, L1), famille_justifiee(S, L2)], Fs),
    pairs_values(Fs, Hs), assertion(Hs = [_, _]), sort(Hs, U), assertion(length(U, 2)),
    sha256_prefixe(S, SansLangue), assertion(\+ memberchk(SansLangue, Hs)).
test(empreinte_de_famille_ne_depend_que_du_couple) :-     % négatif : ni des autres entrées, ni de leur ordre
    sigs([S1, S2, S3|_]), familles_de([famille_justifiee(S1, fr)], [C-H]),
    familles_de([famille_justifiee(S3, en), famille_justifiee(S1, fr), famille_justifiee(S2, essai)], Fs),
    assertion(memberchk(C-H, Fs)).
test(generateur_empreintes_de_familles_graine_fixee) :- campagne_familles(2612, 200).
test(generateur_empreintes_de_familles_graine_variable) :- graine_variable(G), campagne_familles(G, 200).

campagne_familles(Graine, N) :-
    sigs(Sigs), set_random(seed(Graine)),
    findall(Fs, ( between(1, N, _), random_between(1, 4, K), length(Es, K),
                  maplist({Sigs}/[famille_justifiee(S, L)]>>
                              ( random_member(S, Sigs), ( maybe(0.5) -> random_member(L, [fr, en, essai]) ; langue_aleatoire(L) ) ), Es),
                  familles_de(Es, Fs) ), Fss),
    append(Fss, Toutes0), sort(Toutes0, Toutes),
    pairs_keys(Toutes, Couples), pairs_values(Toutes, Hs),
    sort(Couples, UC), sort(Hs, UH), length(Toutes, NT), length(UC, NC), length(UH, NH),
    assertion(NC == NT), assertion(NH == NT).      % une empreinte par couple, un couple par empreinte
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

% SPEC v0.2, « Langue d'une entrée » : tout atome de langue est accepté ; un terme non atomique ou non instancié est refusé.
% (Les chaînes et les nombres sont atomiques sans être des atomes : la spécification ne tranche pas, ils ne sont pas testés.)
requete_en(L, Sig) :-
    sig(classe, type(v(x), lion), Sig),
    assertz(requetes_index:requete_compilee('E', L, classe, requete('E', type(v(x), lion)), aucune, compilee, [], classe/1/[[type]])).
oublier_requete_en :- retractall(requetes_index:requete_compilee('E', _, _, _, _, _, _, _)).

justifiee_au_codage(L) :- codage:famille_de_requete_justifiee(classe/1/[[type]], requete(n, type(v(x), chien)), L).

refusee(E) :-
    avec_politique([[E]], ( leve_une_erreur(codage:familles_de_la_politique(_), _),
                            leve_une_erreur(sortie_noyau:politique_du_noyau(_), _),
                            leve_une_erreur(justifiee_au_codage(fr), _) )).

langue_acceptee(L, Autre) :-
    setup_call_cleanup(
        requete_en(L, Sig),
        avec_politique([[famille_justifiee(Sig, L)]],
            ( codage:familles_de_la_politique(Es), assertion(Es == [famille_justifiee(Sig, L)]),
              familles_de([famille_justifiee(Sig, L)], [(Sig-LS)-_]), atom_string(L, LA), assertion(LS == LA),
              assertion(( justifiee_au_codage(L) -> true )), assertion(\+ justifiee_au_codage(Autre)),
              sortie_noyau:famille_justifiee('E'-L, B), assertion(B == true) )),
        oublier_requete_en).

:- begin_tests(politique_langue).

test(langue_d_essai_acceptee, [forall(member(L, [essai, gen]))]) :- langue_acceptee(L, en).
test(langue_d_essai_n_approuve_pas_une_autre_langue) :-      % négatif (I-4)
    setup_call_cleanup(
        requete_en(essai, Sig),
        avec_politique([[famille_justifiee(Sig, en)]], ( sortie_noyau:famille_justifiee('E'-essai, B), assertion(B == false),
                                                        assertion(\+ justifiee_au_codage(essai)) )),
        oublier_requete_en).
test(atomes_de_langue_inhabituels, [forall(member(L, ['zh-Hant', 'Langue d’essai', x]))]) :- langue_acceptee(L, en).   % limite
test(terme_non_atomique_refuse, [forall(member(L, [lang(fr), 'fr'-'CA', [fr], [fr, en], f(_)]))]) :-
    sig(type(v(x), lion), S), refusee(famille_justifiee(S, L)).
test(langue_non_instanciee_refusee) :-                       % limite : elle s'unifierait à toute langue
    sig(type(v(x), lion), S), refusee(famille_justifiee(S, _)).
test(langue_refusee_melee_a_une_entree_valide) :-
    sig(type(v(x), lion), S),
    avec_politique([[famille_justifiee(S, essai)], [famille_justifiee(S, _)]],
                   ( leve_une_erreur(codage:familles_de_la_politique(_), _),
                     leve_une_erreur(sortie_noyau:politique_du_noyau(_), _) )).
test(generateur_langues_graine_fixee) :- campagne_langues(2612, 100).
test(generateur_langues_graine_variable) :- graine_variable(G), campagne_langues(G, 100).

campagne_langues(Graine, N) :-
    set_random(seed(Graine)),
    findall(L-Autre, ( between(1, N, _), langue_aleatoire(L), langue_aleatoire(Autre), L \== Autre ), Ps),
    assertion(Ps \== []),
    forall(member(L-Autre, Ps), langue_acceptee(L, Autre)).

:- end_tests(politique_langue).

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

coder_(L, R) :-
    forall(entree(N, _, _), libelle_d_essai(N, L)),
    graphe(L, G), k_essai(K), codage:coder(L, G, indexe, [k(K), normaliser(non)], R).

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

types_d_appui(P, Ts) :- findall(T, ( member(X, P.temoins), T = X.type_appui ), Ts0), msort(Ts0, Ts).

% deux ou trois entités ; chaque atome demande le mot de son entité (mot_egal) ou « fruit » sur une pomme (chemin_de_sens) ; des
% distinctions entre variables. L'attendu vient de la construction et de SPEC v0.2, pas de la sortie.
campagne_types(Graine, N) :-
    set_random(seed(Graine)),
    forall(between(1, N, _), cas_types(Graine)).
cas_types(Graine) :-
    random_between(2, 3, K),
    findall(I-W, ( between(1, K, I), random_member(W, [homme, pomme]) ), Ms),
    findall(e(E, W, Pid)-passage(Pid, D, F),
            ( member(I-W, Ms), atom_concat(e, I, E), atom_concat(p_, I, Pid), D is (I - 1) * 6, F is D + 5 ), EPs),
    pairs_keys_values(EPs, Es, Passages),
    findall(W, member(_-W, Ms), Mots), atomics_to_string(Mots, " ", Texte),
    findall(type(v(V), Q)-TA,
            ( member(I-W, Ms), atom_concat(x, I, V),
              ( W == pomme, maybe(0.5) -> Q = fruit, TA = "chemin_de_sens" ; Q = W, TA = "mot_egal" ) ), AtTs),
    pairs_keys_values(AtTs, Atomes, Types),
    findall(distincts(v(X), v(Y))-distinct(A, B),
            ( member(I-_, Ms), member(J-_, Ms), I < J, maybe(0.6), atom_concat(x, I, X), atom_concat(x, J, Y),
              atom_concat(e, I, A), atom_concat(e, J, B) ), Cs),
    pairs_keys_values(Cs, Contraintes, Faits),
    append(Atomes, Contraintes, Tous), append(Passages, Faits, Extra),
    un_graphe(Texte, Es, Extra, G),
    temoigner(et(Tous), G, Texte, Preuves, _),
    sort(Types, U), ( U = [Seul] -> Attendu = Seul ; Attendu = "mixte" ),
    % la preuve qui lie chaque variable à son entité existe ; toutes les preuves suivent la règle du type
    forall(member(P, Preuves),
           ( findall(T, ( member(X, P.temoins), T = X.type_appui, T \== "contrainte" ), NC), sort(NC, UNC),
             ( UNC = [S] -> R = S ; R = "mixte" ),
             ( P.type_preuve == R -> true ; format(user_error, "~Ntypes, graine ~w : ~q ~q~n", [Graine, Tous, P]) ),
             assertion(P.type_preuve == R),
             forall(member(X, P.temoins),
                    ( sub_string(X.atome, 0, _, _, "distincts") -> assertion(X.type_appui == "contrainte") ; assertion(X.type_appui \== "contrainte") )) )),
    maplist(get_dict(type_preuve), Preuves, TypesRendus), assertion(memberchk(Attendu, TypesRendus)).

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
    assertion(sub_string(N.atome, 0, _, _, "distincts")), assertion(N.type_appui == "contrainte"),
    forall(member(T, Pleins), assertion(T.type_appui \== "contrainte")).
% SPEC v0.2 : une contrainte n'entre pas dans le calcul de « mixte »
test(mot_egal_plus_contrainte_reste_mot_egal) :-
    un_graphe("homme pomme", [e(e1, homme, p_1), e(e2, pomme, p_2)], [passage(p_1, 0, 5), passage(p_2, 6, 11), distinct(e1, e2)], G),
    temoigner(et([type(v(x), homme), type(v(y), pomme), distincts(v(x), v(y))]), G, "homme pomme", Preuves, U),
    forall(member(P, Preuves),
           ( types_d_appui(P, Ts), assertion(Ts == ["contrainte", "mot_egal", "mot_egal"]),
             assertion(P.type_preuve == "mot_egal"), assertion(P.sans_lien_lexical == false) )),
    assertion(U.sans_lien_lexical == false).
test(deux_types_non_contraintes_et_contrainte_mixte) :-      % négatif : la contrainte ne masque pas « mixte »
    un_graphe("homme pomme", [e(e1, homme, p_1), e(e2, pomme, p_2)], [passage(p_1, 0, 5), passage(p_2, 6, 11), distinct(e1, e2)], G),
    temoigner(et([type(v(x), homme), type(v(y), fruit), distincts(v(x), v(y))]), G, "homme pomme", [P|_], _),
    types_d_appui(P, Ts), assertion(Ts == ["chemin_de_sens", "contrainte", "mot_egal"]), assertion(P.type_preuve == "mixte").
test(chemin_de_sens_plus_contrainte) :-                      % limite : un seul appui non-contrainte d'un autre type que mot_egal
    un_graphe("pomme pomme", [e(e1, pomme, p_1), e(e2, pomme, p_2)], [passage(p_1, 0, 5), passage(p_2, 6, 11), distinct(e1, e2)], G),
    temoigner(et([type(v(x), fruit), type(v(y), fruit), distincts(v(x), v(y))]), G, "pomme pomme", [P|_], _),
    types_d_appui(P, Ts), assertion(Ts == ["chemin_de_sens", "chemin_de_sens", "contrainte"]),
    assertion(P.type_preuve == "chemin_de_sens").
test(generateur_types_de_preuve_graine_fixee) :- campagne_types(2612, 30).
test(generateur_types_de_preuve_graine_variable) :- graine_variable(G), campagne_types(G, 30).
test(contrainte_de_nombre_null_avec_raison) :-        % limite : contrainte sur une seule variable
    un_graphe("homme", [e(e1, homme, p_1)], [passage(p_1, 0, 5), nombre(e1, 2)], G),
    temoigner(et([type(v(x), homme), nombre(v(x), 2)]), G, "homme", [P], _),
    assertion(length(P.temoins, 2)), maplist(controler_temoin("homme"), P.temoins),
    findall(D, ( member(T, P.temoins), D = T.debut ), Ds0), msort(Ds0, Ds), assertion(Ds == [0, null]),
    types_d_appui(P, Ts), assertion(Ts == ["contrainte", "mot_egal"]), assertion(P.type_preuve == "mot_egal").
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

% ==============================================================================================================================
% Les contre-exemples des revues, en tests fixes (SPEC v0.3 et v0.3.1) : CE1 (partition d'égalité des mots), CE2 (mots de relation),
% puis R-1 et CE9 (codage:statut/10). CE1, CE2 et CE9 sont les noms de SPEC et de la revue de la PR #156.

% paire_fixe(Nom, F1, F2, Attendu) : « egales » ou « differentes » au sens de la signature. Les attendus sont écrits à la main d'après
% SPEC : ils contrôlent à la fois le moteur et l'oracle ci-dessus.
deux_types(W1, W2, et([type(v(x), W1), type(v(y), W2)])).

de_(R, et([type(v(x), homme), type(v(y), arbre), relation(v(x), R, v(y))])).

% CE1 (v0.3, C6)
paire_fixe(ce1_homme_homme_contre_homme_femme, F1, F2, differentes) :- deux_types(homme, homme, F1), deux_types(homme, femme, F2).
paire_fixe(ce1_revue_homme_homme_contre_homme_pomme, F1, F2, differentes) :- deux_types(homme, homme, F1), deux_types(homme, pomme, F2).
paire_fixe(ce1_memes_partitions_egales, F1, F2, egales) :- deux_types(homme, homme, F1), deux_types(lion, lion, F2).
paire_fixe(ce1_memes_partitions_distinctes, F1, F2, egales) :- deux_types(homme, femme, F1), deux_types(lion, agneau, F2).
paire_fixe(ce1_ordre_des_mots_sans_effet, F1, F2, egales) :- deux_types(homme, femme, F1), deux_types(femme, homme, F2).
paire_fixe(ce1_limite_meme_variable, et([type(v(x), homme), type(v(x), homme)]), et([type(v(x), homme), type(v(x), femme)]), differentes).
paire_fixe(ce1_limite_disjonction, ou([type(v(x), a), type(v(x), a)]), ou([type(v(x), a), type(v(x), b)]), differentes).
paire_fixe(ce1_limite_trois_emplacements,          % deux égaux sur trois : la place de l'égalité compte, pas seulement leur nombre
           et([type(v(x), a), type(v(y), a), propriete(v(x), b)]), et([type(v(x), a), type(v(y), b), propriete(v(x), a)]), differentes).
% v0.3 : « deux emplacements égaux ont le même indice » : vaut aussi quand le mot est un identifiant de concept (un entier)
paire_fixe(ce1_limite_concepts_egaux_ou_non, F1, F2, differentes) :- deux_types(1000, 1000, F1), deux_types(1000, 2001, F2).
paire_fixe(ce1_limite_concept_ou_mot_meme_partition, F1, F2, egales) :- deux_types(1000, 1000, F1), deux_types(lion, lion, F2).
% v0.3.1 : même indice quel que soit le foncteur qui porte le mot
paire_fixe(foncteurs_type_propriete_egaux, et([type(v(x), rouge), propriete(v(y), rouge)]),
           et([type(v(x), homme), propriete(v(y), rouge)]), differentes).
paire_fixe(foncteurs_type_propriete_renommes, et([type(v(x), a), propriete(v(y), a)]),
           et([type(v(x), b), propriete(v(y), b)]), egales).
paire_fixe(foncteurs_type_evenement, et([type(v(x), combat), evenement(v(e), combat), role(v(e), agent, v(x))]),
           et([type(v(x), homme), evenement(v(e), combat), role(v(e), agent, v(x))]), differentes).
paire_fixe(foncteurs_type_genre, et([genre(portrait), type(v(x), portrait)]), et([genre(portrait), type(v(x), homme)]), differentes).
% v0.3.1 : deux listes sont égales si elles ont le même ensemble de variantes ; une liste n'est jamais égale à un atome
paire_fixe(listes_meme_ensemble, et([nom(v(x), [a, b]), nom(v(y), [b, a, a])]), et([nom(v(x), [c]), nom(v(y), [c])]), egales).
paire_fixe(listes_ensembles_differents, et([nom(v(x), [a, b]), nom(v(y), [a, c])]), et([nom(v(x), [c]), nom(v(y), [c])]), differentes).
paire_fixe(listes_qui_se_recouvrent, et([nom(v(x), [a, b]), nom(v(y), [a, c])]), et([nom(v(x), [d]), nom(v(y), [e])]), egales).
paire_fixe(liste_jamais_egale_a_un_atome, et([nom(v(x), [georges]), type(v(y), georges)]),
           et([nom(v(x), [georges]), type(v(y), lion)]), egales).
% CE2 (v0.3, C6) : le mot d'une relation reste écrit
paire_fixe(ce2_de_contre_tient, F1, F2, differentes) :- de_(de, F1), de_(tient, F2).
paire_fixe(ce2_relation_seule, relation(v(x), de, v(y)), relation(v(x), tient, v(y)), differentes).
paire_fixe(ce2_meme_relation_autres_mots, F1, et([type(v(x), lion), type(v(y), ange), relation(v(x), de, v(y))]), egales) :- de_(de, F1).
paire_fixe(ce2_limite_of_et_de, F1, F2, differentes) :- de_(de, F1), de_(of, F2).          % le mot écrit, pas un rôle traduit
paire_fixe(ce2_limite_deux_relations, et([relation(v(x), de, v(y)), relation(v(y), sur, v(x))]),
           et([relation(v(x), sur, v(y)), relation(v(y), sur, v(x))]), differentes).

% --- CE1 et CE2 au codage : approuver l'une des deux ne justifie pas l'autre (fonctions publiques du module codage)

justifiee_fr(F) :- codage:famille_de_requete_justifiee(classe/1/[[type]], requete(n, F), fr).

entree_ce1('HH', F) :- deux_types(homme, homme, F).
entree_ce1('HF', F) :- deux_types(homme, femme, F).

index_ce1 :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(entree_ce1(N, F),
           assertz(requetes_index:requete_compilee(N, fr, classe, requete(N, F), aucune, compilee, [], classe/1/[[type]]))),
    libeller_les_requetes,
    codage:reindexer.

coder_ce1(Statuts) :-
    un_graphe("homme femme", [e(e1, homme, p_1), e(e2, femme, p_2)], [passage(p_1, 0, 5), passage(p_2, 6, 11)], G),
    k_essai(K), codage:coder(fr, G, indexe, [k(K), normaliser(non)], R),
    findall(N-S, member(code(N, S, _, _), R), L), msort(L, Statuts).

% --- R-1 et CE9 : codage:statut/10 (K, graphe, langue, requête, statut de compilation, famille, satisfaction, preuves, statut, preuves)
% Les preuves sont celles que le noyau construit lui-même : « fruit » par mot égal (sans hypothèse), « pomme », mot polysémique (avec).

q_fruit(requete('F', type(v(x), fruit))).
statut_de_compilation(St) :- member(St, [compilee, partielle, non_prise_en_charge]).    % le vocabulaire du protocole

graphe_fruit(Quoi, G) :-
    ( Quoi == libre -> Es = [e(e1, fruit, p_1)], Ps = [passage(p_1, 0, 5)]
    ; Quoi == hypothese -> Es = [e(e2, pomme, p_2)], Ps = [passage(p_2, 6, 11)]
    ; Es = [e(e1, fruit, p_1), e(e2, pomme, p_2)], Ps = [passage(p_1, 0, 5), passage(p_2, 6, 11)] ),
    un_graphe("fruit pomme", Es, Ps, G).

preuves_fruit(Quoi, Statut, Ps) :-
    q_fruit(Q), graphe_fruit(Quoi, G), k_essai(K),
    setup_call_cleanup(
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          assertz(requetes_index:requete_compilee('F', fr, classe, Q, aucune, compilee, [], classe/1/[[type]])),
          codage:reindexer ),
        codage:coder(fr, G, indexe, [k(K), normaliser(non)], [code('F', Statut, Ps, _)]),
        vider_index).

% Une preuve nomme l'empreinte du graphe sur lequel elle a été construite. Pour donner à statut/10, sur le seul graphe « les_deux »,
% les preuves des deux sortes, on y reporte l'empreinte de ce graphe ; les tests positifs vérifient que le vérificateur les accepte.
preuves_sur_les_deux(Quoi, Ps) :-
    preuves_fruit(les_deux, _, Ref), once(sub_term(graphe(H), Ref)), preuves_fruit(Quoi, _, Ps0), maplist(reporter(H), Ps0, Ps).
reporter(H, graphe(_), graphe(H)) :- !.
reporter(H, T, U) :- is_list(T), !, maplist(reporter(H), T, U).
reporter(H, T, U) :- compound(T), !, T =.. [F|As], maplist(reporter(H), As, Bs), U =.. [F|Bs].
reporter(_, T, T).

% l'issue d'un appel : statut(S), echec (échec silencieux) ou erreur(Formel)
issue_statut(St, Sat, Ps, Issue) :-
    q_fruit(Q), graphe_fruit(les_deux, G), k_essai(K),
    catch(( codage:statut(K, G, fr, Q, St, classe/1/[[type]], Sat, Ps, S, _) -> Issue = statut(S) ; Issue = echec ),
          E, ( E = error(F, _) -> Issue = erreur(F) ; Issue = erreur(E) )).

% la liste vide de familles, puis la famille de la requête approuvée : la règle ne dépend pas de la politique
politique_fruit([]).
politique_fruit([famille_justifiee(S, fr)]) :- q_fruit(requete(_, F)), sig(F, S).

exiger_erreur(St, Sat, Ps) :-
    forall(politique_fruit(Pol),
           ( avec_politique([Pol], issue_statut(St, Sat, Ps, I)),
             ( I = erreur(_) -> true ; format(user_error, "~N~w/~w, preuves ~p : ~q au lieu d'une erreur~n", [Sat, St, Ps, I]) ),
             assertion(I = erreur(_)) )).

exiger_sans_preuve(Sat, Ps, Attendu) :-
    forall(( statut_de_compilation(St), politique_fruit(Pol) ),
           ( avec_politique([Pol], issue_statut(St, Sat, Ps, I)), assertion(Sat-St-I == Sat-St-erreur(Attendu)) )).

:- begin_tests(revue_ce_signature).          % SPEC v0.3 et v0.3.1

test(oracle_sur_les_paires_fixes, [forall(paire_fixe(Nom, F1, F2, Att))]) :-
    ( isomorphes(F1, F2) -> Obs = egales ; Obs = differentes ), assertion(Nom-Obs == Nom-Att).
test(moteur_sur_les_paires_fixes, [forall(paire_fixe(Nom, F1, F2, Att))]) :-
    sig(F1, S1), sig(F2, S2), ( S1 == S2 -> Obs = egales ; Obs = differentes ), assertion(Nom-Obs == Nom-Att).

:- end_tests(revue_ce_signature).

% 1.10 : ces signatures ont une paire libre (deux variables) ; l'approbation est celle qui admet toutes les preuves (coreference_comprise)
:- begin_tests(revue_ce_approbation, [cleanup(vider_index)]).

% positif : l'approbation justifie sa propre requête ; négatif : pas l'autre, dans les deux sens
test(ce1_approuver_l_une_ne_justifie_pas_l_autre, [forall(member(W1-W2, [homme-femme, femme-homme]))]) :-
    deux_types(W1, W1, Pareils), deux_types(W1, W2, Autres),
    forall(member(Approuvee-Autre, [Pareils-Autres, Autres-Pareils]),
           ( sig(Approuvee, S),
             avec_politique([[famille_justifiee(S, fr, coreference_comprise)]], ( assertion(justifiee_fr(Approuvee)), assertion(\+ justifiee_fr(Autre)) )) )).
test(ce1_au_codage_homme_femme_approuvee, [setup(index_ce1)]) :-
    coder_ce1(R0), assertion(R0 == ['HF'-etablissable, 'HH'-etablissable]),
    deux_types(homme, femme, F), sig(F, S),
    avec_politique([[famille_justifiee(S, fr, coreference_comprise)]], coder_ce1(R)), assertion(R == ['HF'-etabli, 'HH'-etablissable]).
test(ce1_au_codage_homme_homme_approuvee, [setup(index_ce1)]) :-
    deux_types(homme, homme, F), sig(F, S),
    avec_politique([[famille_justifiee(S, fr, coreference_comprise)]], coder_ce1(R)), assertion(R == ['HF'-etablissable, 'HH'-etabli]).
test(ce1_limite_la_partition_approuvee_vaut_pour_d_autres_mots) :-
    deux_types(homme, femme, F), sig(F, S), deux_types(lion, agneau, G), deux_types(lion, lion, H),
    avec_politique([[famille_justifiee(S, fr, coreference_comprise)]], ( assertion(justifiee_fr(G)), assertion(\+ justifiee_fr(H)) )).
test(ce2_approuver_une_relation_ne_justifie_pas_l_autre, [forall(member(R-R2, [de-tient, tient-de]))]) :-
    de_(R, F), de_(R2, G), sig(F, S),
    avec_politique([[famille_justifiee(S, fr, coreference_comprise)]], ( assertion(justifiee_fr(F)), assertion(\+ justifiee_fr(G)) )).
test(ce2_limite_meme_relation_autres_mots_justifiee) :-
    de_(de, F), sig(F, S),
    avec_politique([[famille_justifiee(S, fr, coreference_comprise)]],
                   justifiee_fr(et([type(v(a), lion), type(v(b), ange), relation(v(a), de, v(b))]))).

:- end_tests(revue_ce_approbation).

:- begin_tests(revue_statut_etabli, [cleanup(vider_index)]).       % SPEC v0.3 (R-1) et v0.3.1 (CE9)

% positifs : avec ses preuves, le statut se calcule ; ils attestent que les appels des tests négatifs sont bien formés
test(preuve_sans_hypothese_sous_etablie) :-
    preuves_fruit(libre, St0, _), assertion(St0 == etablissable),
    preuves_sur_les_deux(libre, Ps), assertion(Ps = [_|_]),
    findall(Pol-I, ( politique_fruit(Pol), avec_politique([Pol], issue_statut(compilee, etablie, Ps, I)) ), L),
    assertion(L = [[]-statut(etablissable), [_]-statut(etabli)]).
test(preuve_a_hypothese_sous_etablie_sous_hypotheses) :-     % limite de R-1 : sous ce statut, l'hypothèse est normale
    preuves_fruit(hypothese, St0, _), assertion(St0 == conditionnel),
    preuves_sur_les_deux(hypothese, Ps), assertion(Ps = [_|_]),
    forall(politique_fruit(Pol),
           ( avec_politique([Pol], issue_statut(compilee, etablie_sous_hypotheses, Ps, I)), assertion(I == statut(conditionnel)) )).

% R-1 : une preuve à hypothèse sous « etablie » : erreur, ni etabli, ni etablissable, ni candidat, ni conditionnel
test(r1_preuve_a_hypothese_sous_etablie, [forall(statut_de_compilation(St))]) :-
    preuves_sur_les_deux(hypothese, Ps), exiger_erreur(St, etablie, Ps).
test(r1_limite_une_seule_preuve_a_hypothese_parmi_d_autres, [forall(statut_de_compilation(St))]) :-
    preuves_sur_les_deux(libre, Libres), preuves_sur_les_deux(hypothese, Hyps),
    append(Libres, Hyps, Ps1), append(Hyps, Libres, Ps2),
    exiger_erreur(St, etablie, Ps1), exiger_erreur(St, etablie, Ps2).

% CE9 : la liste des preuves doit être une liste non vide
test(ce9_liste_vide, [forall(member(Sat, [etablie, etablie_sous_hypotheses]))]) :-
    exiger_sans_preuve(Sat, [], erreur_interne(etablie_sans_preuve)).
test(ce9_non_liste, [forall(( member(Sat, [etablie, etablie_sous_hypotheses]), member(Ps, [aucune, preuve(a), "", [a|b]]) ))]) :-
    exiger_sans_preuve(Sat, Ps, type_error(list, Ps)).
test(ce9_limite_liste_non_instanciee, [forall(member(Sat, [etablie, etablie_sous_hypotheses]))]) :-
    % SPEC ne nomme pas l'erreur pour une variable : une erreur, et surtout pas un statut obtenu en liant la liste
    exiger_erreur(compilee, Sat, _).
test(ce9_negatif_la_regle_ne_vise_que_les_satisfactions_etablies) :-
    issue_statut(compilee, inconnue, [], I), assertion(I == statut(sans_suffisante)).

:- end_tests(revue_statut_etabli).

% --- La partition d'égalité, en négatif (v0.3) : une seule occurrence de mot changée, sans autre changement -----------------------
% Les paires « mutant » ci-dessus ne changent que le partage des variables ; celles-ci ne changent que celui des mots.

emplacement(T, []) :- nonvar(T), mot_ou_nom(T, _).
emplacement(T, [I|P]) :- is_list(T), !, nth1(I, T, X), emplacement(X, P).
emplacement(T, [I|P]) :- compound(T), arg(I, T, X), emplacement(X, P).

autre_mot(nom(X, Ks), nom(X, N)) :- !, sort(Ks, S), repeat, variantes(N), \+ sort(N, S), !.
autre_mot(A, B) :- A =.. [F, X, W], !, random_member(N, [lion, agneau, roi, chien]), ( N == W -> autre_mot(A, B) ; B =.. [F, X, N] ).

muter_mots(F, G) :-
    findall(P, emplacement(F, P), Ps), Ps \== [], random_member(P, Ps),
    sous_terme(P, F, A), autre_mot(A, B), remplacer_a(P, F, B, G0), melanger(G0, G1), renommer(G1, G).
sous_terme([], T, T) :- !.
sous_terme([I|P], T, U) :- is_list(T), !, nth1(I, T, X), sous_terme(P, X, U).
sous_terme([I|P], T, U) :- arg(I, T, X), sous_terme(P, X, U).

campagne_mots(Graine, N) :-
    set_random(seed(Graine)),
    findall(Att-D,
            ( between(1, N, _), requete_aleatoire(F), muter_mots(F, G),
              ( isomorphes(F, G) -> Att = egales ; Att = differentes ), desaccord(F, G, D) ),
            Rs),
    findall(X, ( member(_-Ds, Rs), member(X, Ds) ), Des),
    aggregate_all(count, member(egales-_, Rs), NE), aggregate_all(count, member(differentes-_, Rs), ND),
    assertion(NE > N // 20), assertion(ND > N // 10),
    ( Des = [Premier|_] -> length(Des, K), format(user_error, "~N~d désaccord(s), mots, graine ~w ; premier : ~q~n", [K, Graine, Premier]) ; true ),
    assertion(Des == []).

:- begin_tests(revue_partition_generateur).

test(un_mot_change_graine_fixee) :- campagne_mots(2612, 600).
test(un_mot_change_graine_variable) :- graine_variable(G), campagne_mots(G, 600).

:- end_tests(revue_partition_generateur).
