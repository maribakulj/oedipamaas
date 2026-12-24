/*  La table des sortes de K et ses deux invariants (docs/ETAPE2_SENS_LIBELLES.md, § 4.3 et § 6.1), partagée avec l'étape 4.

    Place : dans oedipamaas/k/, parce que c'est une connaissance de K (les sortes sont des concepts de K, les paires disjointes
    un module de contraintes versionné, INTERPRETATIONS § 9.3), sans aucun mot d'une notation. La table est un fichier de données
    à côté (sortes_wordnet30.pl), lu par read_term (jamais consulté) et contrôlé ; le module, lui, ne sait rien de WordNet : les
    pas d'inclusion et les fichiers lexicographiques lui sont donnés par des buts.

    Une paire qui passe INV-S1 a un statut (rectificatif § 4.6) : axiome (un axiome de disjonction déclaré, qui seul exclut)
    ou indice (il reste dans la table et n'exclut rien : INV-S1 montre que des sens sont disjoints, pas qu'un même référent
    figuré ne peut être nommé par deux sortes). Seules personne/animal, personne/plante et animal/plante peuvent être des
    axiomes (liste commune D22, H-SORTES) ; la table les déclare paire_declaree(A, B, axiome|indice).

    charger_table(+Fichier, +Options)
        remplace la table en mémoire. Options (les trois premières obligatoires) :
          inclus(:G)          call(G, S, P, Fondement) : un pas direct S ⊑ P ; énumérable (S et P libres) et S lié
          lexfile(:G)         call(G, S, Lexfile, Fondement) : le fichier lexicographique d'un concept
          concept(:G)         call(G, S) : S est un concept de K
          fondement_paire(F)  le fondement des paires disjointes (hypothese/3, postulat/2 ou attestee/1) ; la variable
                              Version, si elle y figure sous la forme table_sortes(V), est liée à la version de la table.
                              Défaut : hypothese(connaissance_non_attestee, table_sortes(Version), [])
        Vérifie, avec une erreur explicite et sans aucune exception admise : la table non vide (sortes, correspondances
        lexfile, paires) ; les sortes distinctes, concepts de K, elles-mêmes cohérentes (INV-S2) ; les correspondances vers des
        sortes déclarées ; un statut axiome ou indice pour chaque paire, axiome seulement pour les trois paires admises ; INV-S1
        (aucun concept sous les deux sortes d'une paire déclarée, axiome ou indice) ; chaque paire rejetée a bien un concept
        commun. INV-S2 est aussi la condition d'appartenance ci-dessous.

    charger_table_wordnet(+Options)
        charge sortes_wordnet30.pl (à côté de ce fichier) sur le WordNet chargé (module wordnet) : les pas d'inclusion sont hyp
        (attesté) et ins (postulat « l'instance vaut inclusion »), comme dans adaptateur_historique. Options : fondement_paire/1.
    fichier_table_wordnet(-Fichier)        le chemin de cette table

    sorte(?Nom, ?Concept)                  les sortes de la table
    paire_disjointe(?S, ?T, ?Fondement)    les axiomes de disjonction : les seules paires qui excluent (S @< T)
    paire_indice(?S, ?T, ?Fondement)       les paires de statut indice (S @< T) : sans effet
    paire_rejetee(?S, ?T, ?Raison)         les paires rejetées, avec leur raison (communs(N, Exemple, Mot))
    version_table(-V)
    sous_sorte(+Concept, ?Nom)             Concept ⊑* la sorte (clôture réflexive et transitive de inclus)
    coherent(+Concept)                     INV-S2 : la sorte que donne sa lexfile, quand elle en a une, est parmi les sortes
                                           que lui donne l'hyperonymie
    appartient(+Concept, ?Nom)             sous_sorte et coherent : la seule appartenance qui peut fonder une exclusion
    disjoints(+S, +T, -Premisses)          S et T sont disjoints par un axiome (appartenances cohérentes) ;
                                           déterministe (la plus petite paire) ; Premisses : liste triée de Premisse-Fondement
                                           (paire_disjointe/2, non_vacuite, inclus/2, lexfile/2)
    disjoints_avec_indices(+S, +T, -Premisses)
                                           comme disjoints/3, les indices comptés comme des axiomes. Pour un diagnostic seulement
                                           (ce que les indices retireraient) : jamais pour exclure
*/
:- module(k_sortes, [ charger_table/2, charger_table_wordnet/1, fichier_table_wordnet/1, sorte/2, paire_disjointe/3, paire_indice/3,
                      paire_rejetee/3, version_table/1, sous_sorte/2, coherent/1, appartient/2, disjoints/3,
                      disjoints_avec_indices/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(assoc)).
:- use_module(library(option)).
:- use_module(library(ordsets)).
:- use_module(library(filesex)).

:- meta_predicate charger_table(+, :).

:- dynamic sorte_/2, paire_/4, rejetee_/3, lexsorte_/2, version_/1, sous_/2, but_inclus/1, but_lexfile/1, memo_chemin/3,
           memo_disjoints/4.

% les seules paires qui peuvent être des axiomes (§ 4.6), ordonnées
axiome_admis(animal, personne).
axiome_admis(animal, plante).
axiome_admis(personne, plante).

sorte(N, C) :- sorte_(N, C).
paire_disjointe(S, T, F) :- paire_(S, T, axiome, F).
paire_indice(S, T, F) :- paire_(S, T, indice, F).
paire_rejetee(S, T, R) :- rejetee_(S, T, R).
version_table(V) :- version_(V).
sous_sorte(S, N) :- must_be(integer, S), sous_(S, N).

coherent(S) :-
    but_lexfile(Lex),
    findall(A, ( call(Lex, S, Lf, _), lexsorte_(Lf, A) ), As),
    forall(member(A, As), sous_(S, A)).

appartient(S, N) :- sous_sorte(S, N), coherent(S).

disjoints(S, T, Premisses) :- disjoints_memo(axiomes, S, T, Premisses).
disjoints_avec_indices(S, T, Premisses) :- disjoints_memo(avec_indices, S, T, Premisses).

disjoints_memo(Mode, S, T, Premisses) :-
    (   memo_disjoints(Mode, S, T, R) -> true
    ;   ( disjoints_(Mode, S, T, P0) -> R = oui(P0) ; R = non ), assertz(memo_disjoints(Mode, S, T, R))
    ),
    R = oui(Premisses).

statut_du_mode(axiomes, axiome).
statut_du_mode(avec_indices, _).

disjoints_(Mode, S, T, Premisses) :-
    integer(S), integer(T), coherent(S), coherent(T),
    statut_du_mode(Mode, Statut),
    findall(A-B-F-SA-SB,
            ( paire_(A, B, Statut, F),
              ( sous_(S, A), sous_(T, B) -> SA = A, SB = B ; sous_(S, B), sous_(T, A), SA = B, SB = A ) ),
            Ps0),
    sort(Ps0, [A-B-F-SA-SB|_]),
    premisses_appartenance(S, SA, P1),
    premisses_appartenance(T, SB, P2),
    version_(V),
    append([[paire_disjointe(A, B)-F,
             non_vacuite-postulat('sortes:non_vacuite_des_concepts', prov(table_sortes, V))], P1, P2], P0),
    sort(P0, Premisses).

% les faits qui fondent « S ⊑ la sorte N, et cette appartenance n'est pas contestée » : le chemin vers N, la lexfile de S et,
% si elle a une sorte, le chemin vers cette sorte
premisses_appartenance(S, N, Ps) :-
    sorte_(N, C), chemin(S, C, P1),
    but_lexfile(Lex),
    findall(lexfile(S, Lf)-F, call(Lex, S, Lf, F), Ls),
    findall(P, ( member(lexfile(S, Lf)-_, Ls), lexsorte_(Lf, A), sorte_(A, CA), chemin(S, CA, P) ), P2s),
    append([P1, Ls|P2s], Ps0), sort(Ps0, Ps).

% un plus court chemin S -> C par les pas d'inclusion (largeur d'abord, plus petit successeur d'abord), en prémisses
chemin(S, S, []) :- !.
chemin(S, C, Ps) :-
    (   memo_chemin(S, C, Ps0) -> true
    ;   but_inclus(G),
        list_to_assoc([S-[]], Vus),
        (   largeur(G, C, [S], Vus, Ps1) -> true ; existence_error(chemin_d_inclusion, S-C) ),
        sort(Ps1, Ps0), assertz(memo_chemin(S, C, Ps0))
    ),
    Ps = Ps0.

largeur(G, C, Front, Vus0, Ps) :-
    Front \== [],
    findall(P-pas(X, F), ( member(X, Front), call(G, X, P, F) ), Succ0),
    sort(Succ0, Succ),
    foldl(ajouter_successeur, Succ, etat(Vus0, []), etat(Vus, Nouv0)),
    (   get_assoc(C, Vus, Ps) -> true
    ;   reverse(Nouv0, Nouv), largeur(G, C, Nouv, Vus, Ps)
    ).

ajouter_successeur(P-pas(X, F), etat(Vus0, N0), etat(Vus, N)) :-
    (   get_assoc(P, Vus0, _) -> Vus = Vus0, N = N0
    ;   get_assoc(X, Vus0, PsX), put_assoc(P, Vus0, [inclus(X, P)-F|PsX], Vus), N = [P|N0]
    ).

% --- la table sur WordNet ------------------------------------------------------------------------------------------------

fichier_table_wordnet(F) :-
    module_property(k_sortes, file(Ici)), file_directory_name(Ici, D), directory_file_path(D, 'sortes_wordnet30.pl', F).

charger_table_wordnet(Options) :-
    ( current_predicate(wordnet:hyp/2) -> true ; existence_error(module_charge, wordnet) ),
    fichier_table_wordnet(F),
    charger_table(F, [inclus(k_sortes:pas_wordnet), lexfile(k_sortes:lexfile_wordnet), concept(k_sortes:concept_wordnet)
                     |Options]).

pas_wordnet(S, P, attestee(prov(wordnet30, hyp))) :- wordnet:hyp(S, P).
pas_wordnet(S, P, postulat('historique:instance_vaut_inclusion', prov(wordnet30, ins))) :- wordnet:ins(S, P), \+ wordnet:hyp(S, P).
lexfile_wordnet(S, Lf, attestee(prov(wordnet30, lexfile))) :- wordnet:lexfile(S, Lf).
concept_wordnet(S) :- once(wordnet:s(S, _, _, _, _, _)).

% --- le chargement ---------------------------------------------------------------------------------------------------------

charger_table(Fichier, M:Options) :-
    must_be(atom, Fichier), must_be(list, Options),
    ( option(inclus(Inc0), Options) -> true ; existence_error(option, inclus) ),
    ( option(lexfile(Lex0), Options) -> true ; existence_error(option, lexfile) ),
    ( option(concept(Con0), Options) -> true ; existence_error(option, concept) ),
    option(fondement_paire(Fond), Options, hypothese(connaissance_non_attestee, table_sortes(_), [])),
    qualifier(M, Inc0, Inc), qualifier(M, Lex0, Lex), qualifier(M, Con0, Con),
    lire_table(Fichier, Termes),
    vider,
    assertz(but_inclus(Inc)), assertz(but_lexfile(Lex)),
    charger_termes(Termes, Con, Fond).

qualifier(_, M:G, M:G) :- !.
qualifier(M, G, M:G).

vider :-
    retractall(sorte_(_, _)), retractall(paire_(_, _, _, _)), retractall(rejetee_(_, _, _)), retractall(lexsorte_(_, _)),
    retractall(version_(_)), retractall(sous_(_, _)), retractall(but_inclus(_)), retractall(but_lexfile(_)),
    retractall(memo_chemin(_, _, _)), retractall(memo_disjoints(_, _, _, _)).

lire_table(Fichier, Termes) :-
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Fichier, Termes), close(S)).

lire_termes(S, Fichier, Termes) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> Termes = []
    ;   ( ground(T), forme_de_table(T) -> true ; domain_error(terme_de_la_table_des_sortes(Fichier), T) ),
        Termes = [T|Ts], lire_termes(S, Fichier, Ts)
    ).

forme_de_table(version_table(V)) :- atom(V).
forme_de_table(sorte(N, C)) :- atom(N), integer(C).
forme_de_table(lexfile_sorte(L, N)) :- atom(L), atom(N).
forme_de_table(paire_declaree(A, B, S)) :- atom(A), atom(B), memberchk(S, [axiome, indice]).
forme_de_table(paire_rejetee(A, B, communs(K, E, W))) :- atom(A), atom(B), integer(K), integer(E), atom(W).

charger_termes(Termes, Con, Fond) :-
    findall(V, member(version_table(V), Termes), Vs),
    ( Vs = [Version] -> assertz(version_(Version)) ; domain_error(une_version_de_table, Vs) ),
    findall(N-C, member(sorte(N, C), Termes), Sortes),
    non_vide(sortes, Sortes),
    pairs_keys_values(Sortes, Ns, Cs), distincts(sortes, Ns), distincts(concepts_des_sortes, Cs),
    forall(member(N-C, Sortes), ( call(Con, C) -> assertz(sorte_(N, C)) ; existence_error(concept_de_sorte, N-C) )),
    findall(L-N, member(lexfile_sorte(L, N), Termes), Lexs),
    non_vide(correspondances_lexfile, Lexs),
    pairs_keys(Lexs, Lfs), distincts(lexfiles, Lfs),
    forall(member(L-N, Lexs), ( sorte_(N, _) -> assertz(lexsorte_(L, N)) ; existence_error(sorte, N) )),
    but_inclus(Inc),
    descendants_des_sortes(Sortes, Inc, Desc),
    forall(member(N-Ds, Desc), forall(member(D, Ds), assertz(sous_(D, N)))),
    forall(member(N-C, Sortes), ( coherent(C) -> true ; domain_error(inv_s2_sorte_coherente, N-C) )),
    findall((A-B)-St, member(paire_declaree(A, B, St), Termes), Decl0),
    non_vide(paires_declarees, Decl0),
    maplist([P0-St, P-St]>>ordonner_paire(P0, P), Decl0, DeclSt),
    pairs_keys(DeclSt, Decl), distincts(paires_declarees, Decl),
    forall(member((A-B)-axiome, DeclSt),
           ( axiome_admis(A, B) -> true ; domain_error(axiome_de_disjonction_admis, A-B) )),
    ( Fond = hypothese(_, table_sortes(Version), _) -> true ; Fond = postulat(_, _) -> true ; Fond = attestee(_) -> true
    ; domain_error(fondement_de_paire, Fond) ),
    must_be(ground, Fond),
    list_to_assoc(Desc, DescA),
    forall(member((A-B)-St, DeclSt), ( inv_s1(DescA, A, B), assertz(paire_(A, B, St, Fond)) )),
    findall(A-B-R, member(paire_rejetee(A, B, R), Termes), Rej),
    forall(member(A0-B0-R, Rej),
           ( ordonner_paire(A0-B0, A-B),
             ( memberchk(A-B, Decl) -> domain_error(paire_a_la_fois_declaree_et_rejetee, A-B) ; true ),
             communs(DescA, A, B, I), ( I \== [] -> assertz(rejetee_(A, B, R)) ; domain_error(paire_rejetee_sans_concept_commun, A-B) ) )).

non_vide(Quoi, L) :- ( L \== [] -> true ; domain_error(ensemble_non_vide, Quoi) ).
distincts(Quoi, L) :- length(L, N), sort(L, S), ( length(S, N) -> true ; domain_error(sans_doublon, Quoi-L) ).
ordonner_paire(A-B, P) :-
    ( A == B -> domain_error(paire_de_deux_sortes, A-B) ; A @< B -> P = A-B ; P = B-A ),
    ( sorte_(A, _), sorte_(B, _) -> true ; existence_error(sorte, A-B) ).

descendants_des_sortes(Sortes, Inc, Desc) :-
    findall(P-S, call(Inc, S, P, _), Aretes0), sort(Aretes0, Aretes),
    non_vide(pas_d_inclusion, Aretes),
    group_pairs_by_key(Aretes, Groupes), list_to_assoc(Groupes, Fils),
    maplist({Fils}/[N-C, N-Ds]>>( fermeture([C], Fils, [C], Ds) ), Sortes, Desc).

fermeture([], _, Vus, Vus).
fermeture([X|Front], Fils, Vus0, Vus) :-
    ( get_assoc(X, Fils, Ks0) -> sort(Ks0, Ks) ; Ks = [] ),
    ord_subtract(Ks, Vus0, Neufs), ord_union(Vus0, Neufs, Vus1), append(Neufs, Front, Front1),
    fermeture(Front1, Fils, Vus1, Vus).

communs(DescA, A, B, I) :- get_assoc(A, DescA, DA), get_assoc(B, DescA, DB), ord_intersection(DA, DB, I).
inv_s1(DescA, A, B) :-
    communs(DescA, A, B, I),
    ( I == [] -> true ; I = [E|_], domain_error(inv_s1_paire_disjointe, paire(A, B, concept_commun(E))) ).
