/*  La signature exacte d'une famille de constructions (I-5 ; docs/CHEMIN_COMPLET_2612.md, § 3.4).

    signature(+Type, +Requete, -Sig)     Sig : la forme écrite (chaîne) de signature(Type, Formule) ; Requete : requete(Id, Formule)
                                         ou la formule seule. La requête doit être bien formée (requetes:bien_formee/2), sinon une
                                         erreur : jamais une signature de repli.
    empreinte_signature(+Sig, -Empreinte)   "sha256:HEX" de la chaîne Sig
    signature_valide(+Sig)              la chaîne Sig se relit en signature(Type, Formule) et c'est la forme que signature/3 écrit

    La signature n'abstrait que les mots : l'argument mot de type/2, propriete/2, evenement/2, relation/3 et genre/1 (un lemme ou un
    identifiant de concept) devient w ; la liste de variantes de nom/2 est un seul emplacement de mots, qui devient w quelle que soit sa
    longueur (le nombre de variantes est du lexique, pas du schéma). Tout le reste est
    gardé : le type du libellé, l'arbre des connecteurs et/1 et ou/1 (imbrications, conjonctions à un élément et répétitions comprises),
    le foncteur et l'arité de chaque atome et de chaque contrainte, le rôle de role/3, le nombre de nombre/2, le partage des variables.

    La désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 16) : le constructeur relationnelle/4 et ses
    atomes sont gardés, les mots abstraits comme ailleurs. Dans r(Nombre, Tete, Tetes, Ks), la tête, les lemmes de son synset et les
    clés de la notation sont des mots : w chacun (les deux listes, un seul emplacement, comme nom/2) ; le nombre de la notation est
    gardé. Les marques de relation/3 deviennent w, et leur « ou » garde ses membres (leur nombre dépend de la langue). L'ordre des
    atomes d'une branche est fixé par la grammaire (requetes.pl) : il n'est pas trié.

    Forme canonique. L'ordre des membres d'un et/1 ou d'un ou/1 et le nom des variables ne comptent pas. Les membres sont triés d'abord
    par leur forme sans mots ni variables, puis, à forme égale, par le marquage des variables ; les variables sont alors renommées v1, v2…
    par première apparition. Quand des variables restent indiscernables par leurs occurrences (raffinement de couleurs), on essaie
    chacune et on garde la plus petite forme (étiquetage canonique) : deux requêtes qui ne diffèrent que par l'ordre et les noms ont la
    même signature, et deux requêtes qui diffèrent par le partage d'une variable ont des signatures différentes. Une seule variable par orbite est
    essayée (des automorphismes vérifiés). Au-delà de feuilles_max/1 marquages
    essayés, une erreur (resource_error), jamais une forme non canonique.
*/
:- module(signature_famille, [ signature/3, empreinte_signature/2, signature_valide/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(crypto)).
:- use_module(library(error)).
% chargée ici pour que les lambdas soient compilées de la même façon quel que soit l'ordre de chargement ; une variable capturée se
% déclare par {V}/ (sans quoi la lambda compilée la perd)
:- use_module(library(yall)).
:- use_module(requetes, []).

feuilles_max(100000).

signature(Type, Requete, Sig) :-
    must_be(atom, Type),
    must_be(nonvar, Requete),
    ( Requete = requete(_, F) -> true ; F = Requete ),
    requetes:bien_formee(requete(signature, F), Es),
    ( Es == [] -> true ; throw(error(requete_mal_formee(signature, Es), context(signature_famille:signature/3, _))) ),
    abstraite(F, A),
    variables_de(A, Vs),
    canonique(A, Vs, C),
    renommer(C, R),
    with_output_to(string(Sig), write_term(signature(Type, R), [quoted(true), ignore_ops(true)])).

empreinte_signature(Sig, Empreinte) :-
    must_be(string, Sig),
    crypto_data_hash(Sig, H, [algorithm(sha256), encoding(utf8)]),
    string_concat("sha256:", H, Empreinte).

% signature_valide(+Sig) : un point fixe de la canonicalisation. La formule relue, ses w remplacés par un mot quelconque et ses vI
% par v(vI), doit redonner la même chaîne. Une chaîne illisible, non close, d'une autre forme ou mal formée n'est pas une signature ;
% les autres erreurs (resource_error) passent. Tabulé : la politique est relue à chaque statut, chaque chaîne n'est re-signée qu'une
% fois par fil.
:- table signature_valide/1.
signature_valide(Sig) :-
    must_be(string, Sig),
    catch(term_string(Terme, Sig), error(syntax_error(_), _), fail),
    ground(Terme),
    Terme = signature(Type, F),
    atom(Type),
    concrete(F, G),
    catch(signature(Type, G, Sig2), error(requete_mal_formee(signature, _), _), fail),
    Sig2 == Sig.

% l'inverse de abstraite/2, à un mot près ; un atome de requête inconnu échoue
concrete(et(Fs0), et(Fs)) :- !, is_list(Fs0), maplist(concrete, Fs0, Fs).
concrete(ou(Fs0), ou(Fs)) :- !, is_list(Fs0), maplist(concrete, Fs0, Fs).
concrete(relationnelle(P, r(Nb, w, w, w), X, Fs0), relationnelle(v(P), r(Nb, mot, [mot], [mot]), v(X), Fs)) :- !,
    is_list(Fs0), maplist(concrete, Fs0, Fs).
concrete(type(X, w), type(v(X), mot)).
concrete(nom(X, w), nom(v(X), [mot])).
concrete(propriete(X, w), propriete(v(X), mot)).
concrete(evenement(E, w), evenement(v(E), mot)).
concrete(role(E, R, X), role(v(E), R, v(X))).
concrete(relation(X, w, Y), relation(v(X), mot, v(Y))).
concrete(genre(w), genre(mot)).
concrete(meme(X, Y), meme(v(X), v(Y))).
concrete(distincts(X, Y), distincts(v(X), v(Y))).
concrete(nombre(X, N), nombre(v(X), N)).

% --- L'abstraction des mots --------------------------------------------------------------------------------------------------

abstraite(et(Fs0), et(Fs)) :- !, maplist(abstraite, Fs0, Fs).
abstraite(ou(Fs0), ou(Fs)) :- !, maplist(abstraite, Fs0, Fs).
abstraite(relationnelle(P, r(Nb, _, _, _), X, Fs0), relationnelle(P, r(Nb, w, w, w), X, Fs)) :- !, maplist(abstraite, Fs0, Fs).
abstraite(type(X, _), type(X, w)) :- !.
abstraite(nom(X, _), nom(X, w)) :- !.
abstraite(propriete(X, _), propriete(X, w)) :- !.
abstraite(evenement(E, _), evenement(E, w)) :- !.
abstraite(role(E, R, X), role(E, R, X)) :- !.
abstraite(relation(X, _, Y), relation(X, w, Y)) :- !.
abstraite(genre(_), genre(w)) :- !.
abstraite(meme(X, Y), meme(X, Y)) :- !.
abstraite(distincts(X, Y), distincts(X, Y)) :- !.
abstraite(nombre(X, N), nombre(X, N)) :- !.
abstraite(G, _) :- domain_error(atome_de_requete, G).

connecteur(T, C, Fs) :- ( T = et(Fs) -> C = et ; T = ou(Fs) -> C = ou ).
% la branche relationnelle n'est pas un connecteur : ses atomes sont parcourus, dans leur ordre
branche(relationnelle(P, R, X, Fs), P, R, X, Fs).

variables_de(T, Vs) :- findall(V, sous_variable(T, V), Vs0), sort(Vs0, Vs).
sous_variable(v(N), v(N)) :- !.
sous_variable(T, V) :- is_list(T), !, member(X, T), sous_variable(X, V).
sous_variable(T, V) :- compound(T), arg(_, T, A), sous_variable(A, V).

% --- La forme canonique ------------------------------------------------------------------------------------------------------

% canonique(+Arbre, +Variables, -Ordonne) : l'arbre ordonné (variables d'origine) dont la forme renommée est la plus petite
canonique(A, Vs, Meilleur) :-
    findall(V-0, member(V, Vs), P0), list_to_assoc(P0, Col0),
    raffiner(A, Vs, Col0, Col),
    nb_setval(signature_feuilles, 0),
    aggregate_min(A, Vs, Col, Meilleur).

aggregate_min(A, Vs, Col, Meilleur) :-
    findall(R-O, feuille(A, Vs, Col, R, O), Fs),
    msort(Fs, [_-Meilleur|_]).

% feuille(+Arbre, +Vars, +Couleurs, -FormeRenommee, -Ordonne) : une par marquage discret essayé
feuille(A, Vs, Col, R, O) :-
    (   classe_multiple(Vs, Col, Classe)
    ->  representants(A, Col, Classe, Reps),
        member(V, Reps),
        individualiser(Vs, Col, V, Col1),
        raffiner(A, Vs, Col1, Col2),
        feuille(A, Vs, Col2, R, O)
    ;   compter_feuille,
        ordonner(A, Col, O),
        renommer(O, R)
    ).

compter_feuille :-
    nb_getval(signature_feuilles, N0), N is N0 + 1, nb_setval(signature_feuilles, N),
    feuilles_max(Max),
    ( N =< Max -> true ; throw(error(resource_error(signature_de_famille), context(signature_famille:signature/3, 'trop de variables indiscernables'))) ).

% la première classe (la plus petite couleur) de plusieurs variables
classe_multiple(Vs, Col, Classe) :-
    findall(C-V, ( member(V, Vs), get_assoc(V, Col, C) ), Ps0), keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs),
    member(_-Classe, Gs), Classe = [_, _|_], !.

% une variable par orbite : deux variables qu'un automorphisme de l'arbre (vérifié : l'arbre renommé est identique au tri des
% membres près, et les couleurs sont gardées) envoie l'une sur l'autre donnent les mêmes feuilles. Les automorphismes essayés : les
% échanges de deux variables de la classe, et les échanges de deux membres d'un même connecteur (leurs variables appariées dans
% l'ordre). Seuls ceux qui sont vérifiés élaguent : la recherche reste exacte.
representants(A, Col, Classe, Reps) :-
    normal(A, N),
    foldl(par_echange(A, N, Col), Classe, [], Reps0), reverse(Reps0, Reps1),
    (   Reps1 = [_] -> Reps = Reps1
    ;   findall(Sigma, ( echange_de_membres(A, Col, Sigma), automorphisme(A, N, Col, Sigma) ), Sigmas0), sort(Sigmas0, Sigmas),
        foldl(par_orbite(Sigmas), Reps1, []-[], Reps2-_), reverse(Reps2, Reps)
    ).
par_echange(A, N, Col, V, Reps, Reps1) :-
    (   member(U, Reps), automorphisme(A, N, Col, [U-V, V-U]) -> Reps1 = Reps ; Reps1 = [V|Reps] ).
par_orbite(Sigmas, V, Reps-Vus, Reps1-Vus1) :-
    (   ord_memberchk(V, Vus) -> Reps1 = Reps, Vus1 = Vus
    ;   Reps1 = [V|Reps], orbite(Sigmas, [V], [V], O), ord_union(Vus, O, Vus1)
    ).

orbite(_, [], O, O) :- !.
orbite(Sigmas, [X|Xs], O0, O) :-
    findall(Y, ( member(S, Sigmas), memberchk(X-Y, S), \+ ord_memberchk(Y, O0) ), Ys0), sort(Ys0, Ys),
    ord_union(O0, Ys, O1), append(Xs, Ys, Xs1), orbite(Sigmas, Xs1, O1, O).

% automorphisme(+Arbre, +ArbreNormal, +Couleurs, +Sigma) : Sigma (une permutation des variables, en paires) garde l'arbre et les couleurs
automorphisme(A, N, Col, Sigma) :-
    forall(member(X-Y, Sigma), ( get_assoc(X, Col, C), get_assoc(Y, Col, C) )),
    appliquer(Sigma, A, B), normal(B, M), M == N.

% les échanges de deux membres voisins (même squelette) d'un connecteur : les variables de l'un appariées à celles de l'autre
echange_de_membres(T, Col, Sigma) :-
    connecteur(T, _, Fs),
    (   findall(S-F, ( member(F, Fs), squelette(F, S) ), SFs), append(_, [S1-F1|Reste], SFs), member(S2-F2, Reste), S1 == S2,
        ordonner(F1, Col, O1), ordonner(F2, Col, O2),
        apparier(O1, O2, [], Paires), involution(Paires, Sigma)
    ;   member(F, Fs), echange_de_membres(F, Col, Sigma)
    ).
apparier(v(X), v(Y), P0, P) :- !, ( memberchk(v(X)-Z, P0) -> Z == v(Y), P = P0 ; P = [v(X)-v(Y)|P0] ).
apparier(T1, T2, P0, P) :-
    (   is_list(T1) -> foldl(apparier, T1, T2, P0, P)
    ;   compound(T1) -> compound_name_arguments(T1, F, A1), compound_name_arguments(T2, F, A2), foldl(apparier, A1, A2, P0, P)
    ;   T1 == T2, P = P0
    ).
% la permutation qui échange chaque paire ; échoue si les paires ne forment pas une involution (une variable appariée à deux autres)
involution(Paires, Sigma) :-
    findall(X-Y, ( ( member(X-Y, Paires) ; member(Y-X, Paires) ), X \== Y ), P0), sort(P0, Sigma),
    Sigma \== [],
    pairs_keys(Sigma, Ks), sort(Ks, Ks1), same_length(Ks, Ks1).

appliquer(Sigma, T, S) :-
    (   T = v(_) -> ( memberchk(T-U, Sigma) -> S = U ; S = T )
    ;   compound(T) -> compound_name_arguments(T, F, As), maplist(appliquer(Sigma), As, Bs), compound_name_arguments(S, F, Bs)
    ;   S = T
    ).
normal(T, N) :-
    (   connecteur(T, C, Fs) -> maplist(normal, Fs, Ns0), msort(Ns0, Ns), N =.. [C, Ns]
    ;   branche(T, P, R, X, Fs) -> maplist(normal, Fs, Ns), branche(N, P, R, X, Ns)
    ;   N = T
    ).

individualiser(Vs, Col, V, Col1) :-
    findall(U-C1, ( member(U, Vs), get_assoc(U, Col, C), ( U == V -> C1 is 2 * C ; C1 is 2 * C + 1 ) ), Ps),
    list_to_assoc(Ps, Col1).

% le raffinement des couleurs : deux variables gardent la même couleur tant que leurs occurrences (l'atome, avec les couleurs des
% autres variables, la position, et les formes des ancêtres) ne les distinguent pas
raffiner(A, Vs, Col0, Col) :-
    occurrences(A, Col0, [], Occs0, []),
    msort(Occs0, Occs), group_pairs_by_key(Occs, Gs), list_to_assoc(Gs, ParVar),
    findall(k(C, Os)-V, ( member(V, Vs), get_assoc(V, Col0, C), ( get_assoc(V, ParVar, Os) -> true ; Os = [] ) ), KVs),
    pairs_keys(KVs, Ks0), sort(Ks0, Ks),
    findall(V-I, ( member(K-V, KVs), once(nth0(I, Ks, K)) ), Ps), list_to_assoc(Ps, Col1),
    nombre_de_couleurs(Vs, Col0, N0), nombre_de_couleurs(Vs, Col1, N1),
    ( N1 =:= N0 -> Col = Col1 ; raffiner(A, Vs, Col1, Col) ).
nombre_de_couleurs(Vs, Col, N) :- findall(C, ( member(V, Vs), get_assoc(V, Col, C) ), Cs), sort(Cs, S), length(S, N).

occurrences(T, Col, Chemin, Occs, Fin) :-
    (   connecteur(T, _, Fs)
    ->  forme(T, Col, K),
        foldl(occurrences_du_membre(Col, [K|Chemin]), Fs, Occs, Fin)
    ;   branche(T, _, _, _, Fs)                              % les variables de la branche sont celles de ses atomes
    ->  forme(T, Col, K),
        foldl(occurrences_du_membre(Col, [K|Chemin]), Fs, Occs, Fin)
    ;   T =.. [_|Args],
        forme(T, Col, FA),
        findall(V-o(Chemin, FA, I), ( nth1(I, Args, V), V = v(_) ), Ici),
        append(Ici, Fin, Occs)
    ).

occurrences_du_membre(Col, Chemin, F, Occs, Fin) :- occurrences(F, Col, Chemin, Occs, Fin).

% la forme d'un nœud sous un marquage : les variables remplacées par leur couleur, les membres des connecteurs triés
forme(T, Col, F) :-
    (   connecteur(T, C, Fs) -> maplist({Col}/[X, Y]>>forme_(X, Col, Y), Fs, Gs0), msort(Gs0, Gs), F =.. [C, Gs]
    ;   branche(T, P, R, X, Fs)
    ->  argument(P, Col, P1), argument(X, Col, X1), maplist({Col}/[A, B]>>forme_(A, Col, B), Fs, Gs), branche(F, P1, R, X1, Gs)
    ;   T =.. [N|Args], maplist({Col}/[X, Y]>>argument(X, Col, Y), Args, Bs), F =.. [N|Bs]
    ).
forme_(T, Col, F) :- forme(T, Col, F).
argument(X, Col, Y) :- ( X = v(_) -> get_assoc(X, Col, C), Y = c(C) ; Y = X ).

% la forme sans mots ni variables (toutes les variables d'une même couleur) : la clé de tri première
squelette(T, S) :-
    (   connecteur(T, C, Fs) -> maplist(squelette, Fs, Ss0), msort(Ss0, Ss), S =.. [C, Ss]
    ;   branche(T, _, R, _, Fs) -> maplist(squelette, Fs, Ss), branche(S, c, R, c, Ss)
    ;   T =.. [N|Args], maplist([X, Y]>>( X = v(_) -> Y = c ; Y = X ), Args, Bs), S =.. [N|Bs]
    ).

% l'arbre dont les membres sont rangés par (squelette, forme marquée) ; sous un marquage discret, deux membres de même clé sont
% identiques à l'ordre près de leurs propres membres
ordonner(T, Col, O) :-
    (   connecteur(T, C, Fs)
    ->  findall(k(S, F)-M, ( member(M, Fs), squelette(M, S), forme(M, Col, F) ), KMs), keysort(KMs, Tries),
        pairs_values(Tries, Ms0), maplist({Col}/[M, P]>>ordonner(M, Col, P), Ms0, Ms), O =.. [C, Ms]
    ;   branche(T, P, R, X, Fs)
    ->  maplist({Col}/[M, N]>>ordonner(M, Col, N), Fs, Ms), branche(O, P, R, X, Ms)
    ;   O = T
    ).

% v1, v2… par première apparition
renommer(T, R) :- renommer(T, R, [], _).
renommer(v(N), V, M0, M) :- !,
    (   memberchk(N-V, M0) -> M = M0
    ;   length(M0, L), I is L + 1, atom_concat(v, I, V), M = [N-V|M0]
    ).
renommer(T, R, M0, M) :-
    (   is_list(T) -> foldl([X, Y, A, B]>>renommer(X, Y, A, B), T, R, M0, M)
    ;   compound(T) -> T =.. [F|As], foldl([X, Y, A, B]>>renommer(X, Y, A, B), As, Bs, M0, M), R =.. [F|Bs]
    ;   R = T, M = M0
    ).
