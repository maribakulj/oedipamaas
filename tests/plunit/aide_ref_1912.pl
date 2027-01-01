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
            sur elle ;
      (iv)  l'empreinte H des termes graphe(H) des preuves (codes, et diagnostic.preuves_avant_interruption) est ramenée à H0, l'empreinte du graphe du
            document privé des seuls faits que la désignation relationnelle écrit EN PLUS (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md : § 7, P-5 ;
            § 8, Q-4 ; §§ 10 à 12 ; liste fermée fait_de_designation/1 ci-dessous). Le graphe est relu du document (mêmes analyses, même base des
            références) ; H n'est remplacé que s'il est l'empreinte du graphe complet ainsi recalculé, avec la fonction du moteur
            (satisfaction:empreinte/2). H n'est ni masqué ni ignoré : un fait hors liste, un fait historique changé ou un H inconnu restent des écarts.
    Tout autre écart est un échec. (ii) est appliqué à rebours, champ par champ, sur la sortie : la classe et la raison d'avant sont restituées quand, et
    seulement quand, toutes les conditions de la règle sont réunies ; puis chaque champ est comparé à la référence (aide_r:comparer_sortie/4).  */
:- module(aide_ref_1912, [ lot_sur_base_ref/5, ramener_a_la_1_4/2, comparer_ref_1912/3, comparer_ref_1912_avec/4,
                          graphe_sans_designation/2, graphe_du_document_ref/2, ramener_empreinte/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(aide_r).

:- dynamic lot_memo/4.
:- dynamic lot_docs/2.          % lot_docs(Cle, Docs) : les documents d'entrée de chaque lot lancé, pour relire leurs graphes (iv)
:- dynamic graphe_memo/2.       % graphe_memo(Id, graphe(G) | non_lu(Message))

:- prolog_load_context(source, F), asserta(ce_fichier(F)).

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
    assertz(lot_docs(Cle, Docs)),
    assertz(lot_memo(Cle, Exit, Sorties, Err)).

% comparer_ref_1912(+Sortie, +Attendu, -Probleme) : (iv) avec le graphe relu du document de la ligne, puis (i) à (iii). Le graphe n'est relu que si la
% ligne porte une preuve ; s'il est alors introuvable, c'est une erreur (jamais une comparaison sans (iv), ni avec un autre graphe)
comparer_ref_1912(Sortie, Attendu, Pb) :-
    (   porte_une_preuve(Sortie)
    ->  get_dict(document, Sortie, Id), graphe_du_document_ref(Id, G)
    ;   G = [] ),
    comparer_ref_1912_avec(G, Sortie, Attendu, Pb).

% comparer_ref_1912_avec(+Graphe, +Sortie, +Attendu, -Probleme) : la même comparaison, le graphe du document étant donné (les témoins de (iv))
comparer_ref_1912_avec(G, Sortie, Attendu, Pb) :-
    ramener_empreinte(G, Sortie, S1), ramener_a_la_1_4(S1, S), aide_r:comparer_sortie(S, Attendu, noyau, Pb).

% --- (iv) : l'empreinte du graphe ---------------------------------------------------------------------------------------------------

% LISTE FERMÉE, recopiée de la spécification (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md), jamais d'une sortie. Les noms et les arités sont ceux du
% contrat des assertions (docs/ASSERTIONS.md).
fait_de_designation(nombre_grammatical(_, _)).       % § 7, P-5 : le trait Number de la tête
fait_de_designation(determination(_, _)).            % § 8, Q-4
fait_de_designation(quantification(_, _)).           % § 8, Q-4
fait_de_designation(modifieur_non_subsectif(_)).     % § 8, Q-4 (§ 7, D-R6)
fait_de_designation(coordonne(_)).                   % § 8, Q-4
fait_de_designation(nom_sans_titre(_, _)).           % § 8, Q-4 (§ 7, D-R7)
fait_de_designation(nom_incomplet(_)).               % § 8, Q-4
fait_de_designation(tete_personne(_)).               % §§ 10 à 12 : le terme « nom de personne » (P-6)

graphe_sans_designation(G, G0) :- exclude(fait_de_designation, G, G0).

% ramener_empreinte(+Graphe, +Sortie, -Sortie1) : H, empreinte de Graphe, remplacée par H0, empreinte de Graphe sans les faits de la liste, aux seuls
% emplacements « ,graphe(H),langues( » des termes de preuves. Sans fait de la liste (H0 = H), la sortie est rendue telle quelle ; un autre H aussi.
ramener_empreinte(G, S0, S) :-
    charger_le_moteur,
    graphe_sans_designation(G, G0),
    (   G0 == G -> S = S0
    ;   satisfaction:empreinte(G, H), satisfaction:empreinte(G0, H0),
        format(string(Avant), ",graphe(~q),langues(", [H]), format(string(Apres), ",graphe(~q),langues(", [H0]),
        modifier(codes, liste(sous(satisfaction, sous(preuves, liste(sous(terme, remplacer_dans(Avant, Apres)))))), S0, S1),
        modifier(diagnostic, sous(preuves_avant_interruption, liste(sous(preuves, liste(sous(terme, remplacer_dans(Avant, Apres)))))), S1, S)
    ).

% la première (et seule) occurrence : la liste des versions d'une preuve
remplacer_dans(Avant, Apres, T0, T) :-
    (   string(T0), sub_string(T0, B, L, A, Avant), string_length(Avant, L)
    ->  sub_string(T0, 0, B, _, Debut), sub_string(T0, _, A, 0, Fin), atomics_to_string([Debut, Apres, Fin], T)
    ;   T = T0 ).

porte_une_preuve(S) :- is_dict(S), get_dict(codes, S, Cs), is_list(Cs), member(C, Cs), get_dict(satisfaction, C, Sat), is_dict(Sat),
    get_dict(preuves, Sat, [_|_]), !.
porte_une_preuve(S) :- is_dict(S), get_dict(diagnostic, S, D), is_dict(D), get_dict(preuves_avant_interruption, D, [_|_]).

charger_le_moteur :-
    ce_fichier(F), file_directory_name(F, D),
    forall(member(Nom, [oedipamaas, normalisation, satisfaction]),
           ( directory_file_path(D, '../../oedipamaas/socle', S), directory_file_path(S, Nom, M), use_module(M, []) )).

% graphe_du_document_ref(+Id, -Graphe) : le graphe que le noyau lit pour le document Id d'un lot lancé sur la base des références. Il est relu dans un
% processus neuf (les ressources de la base des références, sans celles qu'un autre groupe de tests aurait chargées), un lot à la fois.
graphe_du_document_ref(Id, G) :-
    (   graphe_memo(Id, R) -> true
    ;   lot_docs(_, Docs), member(D, Docs), get_dict(id, D, Id0), atom_string(Id0, Id) -> relire_les_graphes(Docs), graphe_memo(Id, R)
    ;   throw(error(existence_error(document_d_un_lot_de_reference, Id), _)) ),
    (   R = graphe(G0) -> G = G0 ; throw(error(graphe_non_relu(Id, R), _)) ).

relire_les_graphes(Docs) :-
    base_ref(B), aide_r:dossier_neuf(Dir),
    directory_file_path(Dir, 'entree.jsonl', Entree), aide_r:ecrire_entree(Entree, Docs),
    directory_file_path(Dir, 'graphes.pl', Sortie), ce_fichier(F),
    process_create(path(swipl), ['-g', 'aide_ref_1912:ecrire_les_graphes', '-t', 'halt', F, '--', B, Entree, Sortie],
                   [stdout(std), stderr(std), process(Pid), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(lecture_des_graphes_en_echec(Statut), _)) ),
    setup_call_cleanup(open(Sortie, read, S, [encoding(utf8)]), lire_graphes(S), close(S)).

lire_graphes(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = g(Id, R), ( graphe_memo(Id, R0), R0 \=@= R -> throw(error(graphes_differents(Id), _)) ; assertz(graphe_memo(Id, R)) ), lire_graphes(S) ).

% le processus neuf : Base, Entree (JSONL), Sortie (un terme g(Id, graphe(G) | non_lu(Message)) par document)
ecrire_les_graphes :-
    (   catch(ecrire_les_graphes_, E, ( print_message(error, E), halt(2) )) -> true ; halt(1) ).
ecrire_les_graphes_ :-
    current_prolog_flag(argv, [B, Entree, Sortie]),
    charger_le_moteur,
    aide_r:lire_sorties(Entree, Docs),       % un lecteur de JSONL
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
                       forall(member(D, Docs), ecrire_un_graphe(B, S, D)),
                       close(S)).
ecrire_un_graphe(B, S, D) :-
    get_dict(id, D, Id),
    (   catch(graphe_lu(B, D, G), E, true)
    ->  ( var(E) -> R = graphe(G) ; format(string(M), "~q", [E]), R = non_lu(M) )
    ;   R = non_lu("sans texte de figure") ),
    format(S, "~q.~n", [g(Id, R)]).
% les assertions de la figure, puis normalisation:enrichir/3 : le graphe que le noyau lit (oedipamaas:source_des_temoins/4)
graphe_lu(B, D, G) :-
    oedipamaas:assertions_de_figure(B, D, Fs), atom_string(L, D.langue), normalisation:enrichir(L, Fs, G).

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

preuve_1_4(P0, P) :- sans_cles([rang, temoins, type_preuve, sans_lien_lexical, identites, meme_sens_suppose], P0, P).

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
