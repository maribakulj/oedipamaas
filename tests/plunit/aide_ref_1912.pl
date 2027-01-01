/*  Comparaison aux références 1.4 (e0935dc) de D0-b A1 (test_d0b_genres.pl) et de D-r R3 (test_d_r_recit.pl) : la base des références et la liste
    FERMÉE des changements admis depuis la 1.4.

    DÉCISION (orchestrateur, 31/12, tri des tests sautés, G4 ; sur le modèle de l'amendement A2-D0b). Les références donnees_d0b/ et donnees_d_r/ ne sont pas
    régénérées ; sont seuls admis :
      (i)   les champs que les protocoles 1.7 à 1.9 ajoutent aux codes et aux preuves (usage.rang, usage.sans_lien_lexical ; par preuve : rang, temoins,
            type_preuve, sans_lien_lexical), ignorés ; et ceux de la 1.10, tels que docs/INTEGRATION_NOYAU.md (« Protocole 1.10 ») les écrit :
            par code, categorie et versions_libelle ; par preuve, identites ;
      (ii)  usage.classe appui_lexical_direct -> exploratoire, seulement pour un code dont la définition est `partielle` (règle 2 du protocole 1.6,
            docs/USAGES_SORTIE.md, § 3 et « Version 1.6 » ; commit 6db7289f), et la raison « définition compilée » ajoutée, seulement pour un code `compilee` ;
      (iii) versions/base comparé à la base des références, désignée par OEDIPAMAAS_BASE_REF_1912 (celle du 19/12, donnees_1912/base) : la commande tourne
            sur elle.
    Tout autre écart est un échec. (ii) est appliqué à rebours, champ par champ, sur la sortie : la classe et la raison d'avant sont restituées quand, et
    seulement quand, toutes les conditions de la règle sont réunies ; puis chaque champ est comparé à la référence (aide_r:comparer_sortie/4).  */
:- module(aide_ref_1912, [ lot_sur_base_ref/5, ramener_a_la_1_4/2, comparer_ref_1912/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(aide_r).

:- dynamic lot_memo/4.

% base_ref(-B) : la base des références ; absente, le test ÉCHOUE en nommant la variable (jamais la base courante à sa place)
base_ref(B) :-
    (   getenv('OEDIPAMAAS_BASE_REF_1912', B), B \== '', directory_file_path(B, 'requetes_index.pl', F), exists_file(F) -> true
    ;   format(user_error, "DONNEE D'ACCEPTATION MANQUANTE : OEDIPAMAAS_BASE_REF_1912 (base des references 1.4, avec requetes_index.pl ; docs/TESTS_BASE_INTEGRALE.md) non definie ou incomplete ; ce test ECHOUE~n", []), fail
    ).

% lot_sur_base_ref(+Cle, +Docs, -Exit, -Sorties, -Err) : la commande sur la base des références. Sa chaîne est par construction antérieure au code courant :
% OEDIPAMAAS_INDEX_PERIME=accepter est posée pour CETTE commande seulement (versions.reglages.index_perime n'est pas comparé).
lot_sur_base_ref(Cle, _, Exit, Sorties, Err) :- lot_memo(Cle, Exit, Sorties, Err), !.
lot_sur_base_ref(Cle, Docs, Exit, Sorties, Err) :-
    base_ref(B), aide_r:dossier_neuf(Dir),
    directory_file_path(Dir, 'entree.jsonl', Entree), aide_r:ecrire_entree(Entree, Docs),
    directory_file_path(Dir, 'sortie.jsonl', Sortie), aide_r:commande_pl(Cmd),
    aide_r:lancer(Cmd, ['--base', B, '--entree', Entree, '--sortie', Sortie], ['OEDIPAMAAS_INDEX_PERIME'=accepter], Exit, _, Err),
    (   exists_file(Sortie) -> aide_r:lire_sorties(Sortie, Sorties) ; Sorties = [] ),
    assertz(lot_memo(Cle, Exit, Sorties, Err)).

comparer_ref_1912(Sortie, Attendu, Pb) :-
    ramener_a_la_1_4(Sortie, S), aide_r:comparer_sortie(S, Attendu, noyau, Pb).

% ramener_a_la_1_4(+Sortie, -Sortie1) : (i) et (ii) défaits, aux seuls emplacements documentés ; tout le reste est rendu tel quel
ramener_a_la_1_4(S0, S) :-
    modifier(codes, liste(code_1_4), S0, S1),
    modifier(diagnostic, sous(preuves_avant_interruption, liste(sous(preuves, liste(preuve_1_4)))), S1, S).

% modifier(+Cle, :Transformation, +Dict, -Dict1) : la valeur de Cle transformée si elle est là (null et absent : inchangé)
modifier(K, T, D0, D) :-
    (   get_dict(K, D0, V0), V0 \== null -> appliquer(T, V0, V), put_dict(K, D0, V, D) ; D = D0 ).
appliquer(liste(T), L0, L) :- !, ( is_list(L0) -> maplist(appliquer(T), L0, L) ; L = L0 ).
appliquer(sous(K, T), D0, D) :- !, ( is_dict(D0) -> modifier(K, T, D0, D) ; D = D0 ).
appliquer(T, V0, V) :- call(T, V0, V).

sans_cles(Ks, D0, D) :- foldl([K, A, B]>>( del_dict(K, A, _, B0) -> B = B0 ; B = A ), Ks, D0, D).

preuve_1_4(P0, P) :- sans_cles([rang, temoins, type_preuve, sans_lien_lexical, identites], P0, P).

code_1_4(C00, C) :-
    sans_cles([categorie, versions_libelle], C00, C0),
    modifier(satisfaction, sous(preuves, liste(preuve_1_4)), C0, C1),
    modifier(usage, sans_cles([rang, sans_lien_lexical]), C1, C2),
    (   usage_1_4(C2, U) -> put_dict(usage, C2, U, C) ; C = C2 ).

mention_sans_appui("aucune preuve acceptée n'a d'appui lexical (preuve par clé, alias ou égalité)").

% (ii), première moitié : un code PARTIEL rétrogradé par la seule règle 2 du protocole 1.6
usage_1_4(C, U) :-
    get_dict(compilation, C, Comp), get_dict(statut, Comp, "partielle"),
    get_dict(complet, C, true), get_dict(satisfaction, C, Sat), get_dict(statut, Sat, St), memberchk(St, ["etabli", "conditionnel"]),
    get_dict(exploitabilite, C, Ex), get_dict(exploitable, Ex, false),
    get_dict(usage, C, U0), get_dict(classe, U0, "exploratoire"), get_dict(appui_lexical, U0, "mot_egal_type"), get_dict(raison, U0, R),
    format(string(Base), "règle 3 : statut ~w, au moins une preuve acceptée ; pas appui_lexical_direct : définition partielle (compilation partielle)", [St]),
    format(string(Avant), "règle 2 : statut ~w, code complet, appui lexical mot_egal_type", [St]),
    (   R == Base -> Raison = Avant
    ;   mention_sans_appui(M), format(string(R1), "~s ; ~s", [Base, M]), R == R1, format(string(Raison), "~s par défaut : ~s", [Avant, M])
    ),
    put_dict(_{classe: "appui_lexical_direct", raison: Raison}, U0, U).
% (ii), seconde moitié : un code COMPILÉ garde sa classe et sa raison gagne « définition compilée, »
usage_1_4(C, U) :-
    get_dict(compilation, C, Comp), get_dict(statut, Comp, "compilee"),
    get_dict(usage, C, U0), get_dict(classe, U0, "appui_lexical_direct"), get_dict(raison, U0, R),
    sub_string(R, B, L, A, "code complet, définition compilée, appui lexical"), !,
    sub_string(R, 0, B, _, Debut), sub_string(R, _, A, 0, Fin), L > 0,
    format(string(Raison), "~scode complet, appui lexical~s", [Debut, Fin]),
    put_dict(raison, U0, Raison, U).
