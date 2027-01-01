/*  Les lambdas yall compilées ne doivent pas perdre une variable de la clause appelante.

    Une lambda compilée devient une clause auxiliaire : une variable de la clause appelante qui n'est pas déclarée par {…}/ y est
    neuve. Trois prédicats du moteur en dépendent. Les attendus viennent de leur spécification, jamais d'une sortie du code :

      § 1  requetes_iconclass:un_conjoint_par_dependant/2 : « un dépendant d'un terme à deux conjoints dans le même segment est
           rattaché au premier ». De la liste triée des couples Dépendant-Conjoint, on garde le premier couple de chaque dépendant,
           dans l'ordre.
      § 2  requetes_iconclass:variantes_declarees/4 (E-H, SPEC_HERITAGE_NOMS v0.2 : H-1, H-2, D-EH-A) : Vs, les clés de Ks, dans
           l'ordre de Ks, qui désignent le même individu que K : K, et, si K est dans la liste déclarée, les autres clés de cette
           liste ; sans variante déclarée, K seul.
      § 3  empreinte_code:ecrire_empreinte_du_programme/4 : les entrées sont les fichiers de la base que le programme a lus, SAUF
           son propre produit (BASE/PRODUIT.pl).

    Sans base, sans UDPipe. GÉNÉRATEURS : graine fixée 20270101 ; graine variable : OEDIPAMAAS_GRAINE_LAMBDAS=<entier> (les mêmes
    nombres de cas en plus, à partir d'elle). Un échec écrit la graine et le cas sur la sortie d'erreur.

    Lancement (depuis tests/plunit) : swipl -g run_tests -t halt test_lambdas_compilees.pl  */
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- encoding(utf8).

% les graines : la fixée, et celle de l'environnement si elle est posée (une valeur non entière est une erreur, pas un repli)
graine(20270101).
graine(G) :-
    getenv('OEDIPAMAAS_GRAINE_LAMBDAS', A), A \== '',
    (   atom_number(A, G), integer(G) -> true ; throw(error(type_error(integer, A), 'OEDIPAMAAS_GRAINE_LAMBDAS')) ).

% sur_des_cas(+N, :Generer, :Verifier) : N cas par graine ; le premier cas refusé est écrit avec sa graine et fait échouer
:- meta_predicate sur_des_cas(+, 1, 1).
sur_des_cas(N, Generer, Verifier) :-
    forall(graine(G),
           ( set_random(seed(G)),
             forall(between(1, N, I),
                    ( call(Generer, Cas),
                      (   call(Verifier, Cas) -> true
                      ;   format(user_error, "graine ~w, cas ~w : ~q~n", [G, I, Cas]), fail ) )) )).

% =================================================================================================================== § 1
:- begin_tests(lambdas_un_conjoint_par_dependant).

conjoint(DCs, R) :- requetes_iconclass:un_conjoint_par_dependant(DCs, R).

test(le_premier_conjoint_de_chaque_dependant_est_seul_garde, [nondet, true(R == [d1-c1, d2-c3])]) :-
    conjoint([d1-c1, d1-c2, d2-c3], R).

% négatif : des dépendants tous distincts, rien n'est retiré (même quand ils partagent un conjoint)
test(des_dependants_distincts_sont_tous_gardes, [nondet, true(R == [d1-c1, d2-c1, d3-c2])]) :-
    conjoint([d1-c1, d2-c1, d3-c2], R).

test(liste_vide, [nondet, true(R == [])]) :- conjoint([], R).

test(un_seul_dependant_a_plusieurs_conjoints, [nondet, true(R == [d1-c1])]) :-
    conjoint([d1-c1, d1-c2, d1-c3, d1-c4], R).

% les couples triés, comme l'appelant les donne
couples_aleatoires(DCs) :-
    random_between(0, 8, N), length(L, N), maplist(couple_aleatoire, L), sort(L, DCs).
couple_aleatoire(D-C) :- random_member(D, [d1, d2, d3, d4]), random_member(C, [c1, c2, c3, c4]).

% attendu écrit par récurrence, sans lambda : un couple est gardé si son dépendant n'a pas encore été vu
premiers([], _, []).
premiers([D-C|L], Vus, R) :-
    (   memberchk(D, Vus) -> premiers(L, Vus, R) ; R = [D-C|R1], premiers(L, [D|Vus], R1) ).

premier_par_dependant(DCs) :- premiers(DCs, [], Attendu), once(conjoint(DCs, R)), R == Attendu.

test(sur_des_listes_aleatoires) :-
    sur_des_cas(300, couples_aleatoires, premier_par_dependant).

:- end_tests(lambdas_un_conjoint_par_dependant).

% =================================================================================================================== § 2
:- begin_tests(lambdas_variantes_declarees).

variantes(K, Declarees, Ks, Vs) :- requetes_iconclass:variantes_declarees(K, Declarees, Ks, Vs).

test(seules_les_variantes_declarees_sont_gardees, [nondet, true(Vs == [a, b])]) :-
    variantes(a, [a, b], [a, b, c], Vs).

% négatif (H-2) : K n'est dans aucune liste déclarée, les clés déclarées d'un autre ne s'ajoutent pas
test(la_liste_d_un_autre_ne_s_ajoute_pas, [nondet, true(Vs == [a])]) :-
    variantes(a, [b, c], [a, b, c], Vs).

test(sans_declaration_k_seul, [nondet, true(Vs == [a])]) :-
    variantes(a, [], [a, b, c], Vs).

% D-EH-A : une liste déclarée de variantes reste entière
test(une_liste_entierement_declaree_reste_entiere, [nondet, true(Vs == [a, b, c])]) :-
    variantes(b, [a, b, c], [a, b, c], Vs).

% l'ordre est celui de Ks, pas celui de la déclaration
test(l_ordre_est_celui_de_la_liste_des_cles, [nondet, true(Vs == [c, b])]) :-
    variantes(b, [b, c], [c, a, b], Vs).

% une clé déclarée absente de Ks n'est pas inventée
test(aucune_cle_n_est_ajoutee, [nondet, true(Vs == [a])]) :-
    variantes(a, [a, z], [a, b], Vs).

cas_de_variantes(cas(K, Declarees, Ks)) :-
    Cles = [a, b, c, d, e, f],
    random_between(1, 6, N), random_permutation(Cles, P), length(Ks, N), append(Ks, _, P),
    random_member(K, Ks),
    include(une_fois_sur_deux, Cles, D0), random_permutation(D0, Declarees).
une_fois_sur_deux(_) :- random(X), X < 0.5.

gardee(K, Declarees, X) :- (   X == K -> true ; memberchk(K, Declarees), memberchk(X, Declarees) ).

les_seules_variantes(cas(K, Declarees, Ks)) :-
    include(gardee(K, Declarees), Ks, Attendu), once(variantes(K, Declarees, Ks, Vs)), Vs == Attendu.

test(sur_des_listes_aleatoires) :-
    sur_des_cas(300, cas_de_variantes, les_seules_variantes).

:- end_tests(lambdas_variantes_declarees).

% =================================================================================================================== § 3
:- begin_tests(lambdas_empreinte_sans_son_produit).

% une base temporaire : un fichier Prolog par nom, chargé dans ce processus (il compte alors parmi les fichiers lus)
avec_base_chargee(Noms, Base, But) :-
    setup_call_cleanup(
        ( tmp_file(base_lambdas, Base), make_directory(Base), maplist(ecrire_et_charger(Base), Noms, Chemins) ),
        But,
        ( maplist(unload_file, Chemins), delete_directory_and_contents(Base) )).

ecrire_et_charger(Base, Nom, Chemin) :-
    format(atom(Fichier), "~w.pl", [Nom]), directory_file_path(Base, Fichier, Chemin),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), format(S, "essai_lambdas(~q).~n", [Nom]), close(S)),
    atom_concat(essai_lambdas_, Nom, Module),
    load_files(Module:Chemin, [if(true)]).

% les noms des entrées enregistrées dans l'empreinte de Produit, triés
entrees_ecrites(Base, Produit, Noms) :-
    empreinte_code:ecrire_empreinte_du_programme(Base, Produit, [], []),
    empreinte_code:fichier_empreinte_produit(Base, Produit, E),
    read_file_to_terms(E, [code_produit(_, Produit, _, _, _, Es, _)], [encoding(utf8)]),
    findall(N, member(entree(N, _), Es), Ns), msort(Ns, Noms).

test(le_produit_charge_n_est_pas_une_de_ses_entrees, [nondet]) :-
    avec_base_chargee([requetes_index, iconclass], B,
                      ( entrees_ecrites(B, requetes_index, Noms), assertion(Noms == ['iconclass.pl']) )).

% négatif : seul le produit lui-même est écarté ; les produits amont et un nom voisin restent des entrées
test(les_autres_fichiers_lus_restent_des_entrees, [nondet]) :-
    avec_base_chargee([definitions_index, requetes_index, requetes_index_bis, libelles_lus], B,
                      ( entrees_ecrites(B, requetes_index, Noms),
                        assertion(Noms == ['definitions_index.pl', 'libelles_lus.pl', 'requetes_index_bis.pl']) )).

test(le_produit_seul_charge_ne_laisse_aucune_entree, [nondet]) :-
    avec_base_chargee([definitions_index], B,
                      ( entrees_ecrites(B, definitions_index, Noms), assertion(Noms == []) )).

cas_de_base(cas(Produit, Charges)) :-
    random_member(Produit, [libelles_lus, definitions_index, requetes_index, noms_joints_index]),
    include(une_fois_sur_deux, [libelles_lus, definitions_index, requetes_index, noms_joints_index, iconclass, wordnet], L),
    sort([Produit|L], Charges).
une_fois_sur_deux(_) :- random(X), X < 0.5.

tout_sauf_le_produit(cas(Produit, Charges)) :-
    exclude(==(Produit), Charges, Autres), maplist([N, F]>>file_name_extension(N, pl, F), Autres, Fs0), msort(Fs0, Attendu),
    avec_base_chargee(Charges, B, entrees_ecrites(B, Produit, Noms)),
    Noms == Attendu.

test(sur_des_bases_aleatoires) :-
    sur_des_cas(15, cas_de_base, tout_sauf_le_produit).

:- end_tests(lambdas_empreinte_sans_son_produit).
