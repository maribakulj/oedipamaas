/*  TESTS DE SPECIFICATION de R-P, amendement v3 (formes relationnelles tirees d'Iconclass, lisibles par le lecteur).

    SPECIFICATION (fait foi) : docs/CAMPAGNE_B_RP.md, § 7 (v3) : R-P3, alternance du genitif anglais, listes, lexique des noms joints,
    I-P1', I-P4', I-P5 ; § 6 (v2) pour « meme relation » et la variante entre parentheses ; D-a : docs/CAMPAGNE_B_LOT1.md § 5.
    Les attendus viennent de ces textes, des mots cles d'Iconclass (BASE/iconclass.pl) et de l'etat d'avant R-P (la base AVANT, qui sert
    seulement de reference de « ce que R-P change »). Aucun attendu n'est tire d'une sortie de la v3, ecrite en parallele et non lue.

    DONNEES
      OEDIPAMAAS_BASE        la base testee (v3). Sans elle, aucun test ne tourne (les groupes sont conditionnes).
      OEDIPAMAAS_BASE_AVANT  la base d'avant R-P (defaut : /home/user/donnees/campagne_b_1912/lot_rp/bases/avant).
      OEDIPAMAAS_RACINE      racine de l'arbre du depot dont le code sert aux tests de bout en bout (defaut : ../.. du fichier).
      OEDIPAMAAS_GRAINE      graine du generateur « graine variable » (sinon l'horloge), ecrite sur la sortie d'erreur.
      OEDIPAMAAS_CAS_RP_V3   nombre de cas tires par graine (defaut 4 ; chaque cas est un lancement de la commande).

    LANCEMENT (locale UTF-8) :
      LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_BASE=B swipl -g run_tests -t halt tests/plunit/test_rp_v3_spec.pl
    Sans le bout en bout (lent) : -g 'run_tests([rp_v3_preconditions,rp_v3_invariants,rp_v3_listes,rp_v3_sans_x,rp_v3_lexique,
    rp_v3_a_decider_listes])'.

    GROUPES ET CE QU'ILS DOIVENT DONNER
      groupe                    AVANT            v2                  v3
      rp_v3_preconditions       reussit          reussit             reussit     (les mots cles cites existent : attendus non vides)
      rp_v3_invariants          reussit          reussit             reussit     (hors R-P inchange, aucune liste vide, ajouts permis)
      rp_v3_sans_x              echoue           reussit             reussit     (aucune cle de X seul)
      rp_v3_listes              echoue           echoue (B1, B2)     reussit
      rp_v3_lexique             echoue en partie echoue (B1, B2)     reussit
      rp_v3_bout_en_bout        echoue (cle X)   echoue (B1, B2)     reussit
      rp_v3_bout_en_bout_faux   echoue           reussit             reussit     (les trois faux et « X seul » ne reviennent pas)
      rp_v3_generateur          -                echoue              reussit
      rp_v3_a_decider_*         points que la specification ne tranche pas : un echec est « a decider », pas un defaut certain.
    Le bout en bout sur AVANT ne sert qu'a verifier que les negatifs ne sont pas vides ; il demande OEDIPAMAAS_INDEX_PERIME=accepter
    (index construits avec le code de main).
*/
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- ( exists_source(library(json)) -> use_module(library(json)) ; use_module(library(http/json)) ).
:- encoding(utf8).

:- dynamic racine_du_code/1.
:- ( getenv('OEDIPAMAAS_RACINE', R), R \== '' -> true
   ; prolog_load_context(directory, D), atom_concat(D, '/../..', R) ),
   assertz(racine_du_code(R)),
   format(user_error, "code teste (bout en bout) : ~w~n", [R]).

:- dynamic charge/1, fait_avant/3, ecart_ajoute/3, liste_vide/3, def_rp/4, cle_lexique/2.

base_donnee :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
dossier(nouvelle, B) :- getenv('OEDIPAMAAS_BASE', B).
dossier(avant, B) :-
    ( getenv('OEDIPAMAAS_BASE_AVANT', B), B \== '' -> true ; B = '/home/user/donnees/campagne_b_1912/lot_rp/bases/avant' ).
% les groupes de la couche 1 demandent les deux bases ; sans la base AVANT, ils sont sautes, avec un message
deux_bases :-
    base_donnee, dossier(avant, B),
    ( exists_directory(B) -> true
    ; format(user_error, "couche 1 sautee : base AVANT absente (~w) ; poser OEDIPAMAAS_BASE_AVANT~n", [B]), fail ).

% ================================================================================================================================
% Les noms ou R-P s'applique (individu et recit), releves dans lot_rp/INVENTAIRE.md (« Individus et recits, R-P appliquee ») :
% nom(Kn, X, TetesPermises) ; X = le possesseur et ses ecritures (§ 6 : variante, traduction) ; TetesPermises = la tete R et ses traductions.
% ================================================================================================================================
nom_rp('AEDON, WIFE OF POLYTECHNUS', ['POLYTECHNUS'], ['WIFE', 'FEMME', 'EPOUSE']).
nom_rp('AEDON, WIFE OF ZETHUS', ['ZETHUS'], ['WIFE', 'FEMME', 'EPOUSE']).
nom_rp('BYRON, BRIDE OF ABYDOS', ['ABYDOS'], ['BRIDE', 'FIANCEE', 'MARIEE']).
nom_rp('CECROPS\' DAUGHTERS', ['CECROPS'], ['DAUGHTERS', 'FILLES']).
nom_rp('DION\'S WIFE', ['DION'], ['WIFE', 'FEMME', 'EPOUSE']).
nom_rp('FILIPPO\'S SON', ['FILIPPO', 'FILIPPE', 'PHILIPPE'], ['SON', 'FILS']).
nom_rp('GLAUCUS, SON OF MINOS', ['MINOS'], ['SON', 'FILS']).
nom_rp('HASDRUBAL\'S WIFE', ['HASDRUBAL'], ['WIFE', 'FEMME', 'EPOUSE']).
nom_rp('LADY OF VERGI', ['VERGI'], ['LADY', 'DAME', 'CHATELAINE', 'CHASTELAINE']).
nom_rp('MACPHERSON, POEMS OF OSSIAN', ['OSSIAN'], ['POEMS', 'POEMES']).
nom_rp('MARTYRS OF GORKUM', ['GORKUM'], ['MARTYRS']).
nom_rp('MARTYRS OF MAROC', ['MAROC'], ['MARTYRS']).
nom_rp('MARTYRS OF SEBASTE, FORTY', ['SEBASTE'], ['MARTYRS']).
nom_rp('NOAH\'S SONS', ['NOAH', 'NOE'], ['SONS', 'FILS']).
nom_rp('ORION\'S DAUGHTERS', ['ORION'], ['DAUGHTERS', 'FILLES']).
nom_rp('PANDAREUS\' DAUGHTERS', ['PANDAREUS'], ['DAUGHTERS', 'FILLES']).
nom_rp('PROETUS\' DAUGHTERS', ['PROETUS'], ['DAUGHTERS', 'FILLES']).
nom_rp('SHAKESPEARE, MIDSUMMERNIGHT\'S DREAM', ['MIDSUMMERNIGHT'], ['DREAM', 'SONGE']).
nom_rp('SHAKESPEARE, THE MERCHANT OF VENICE', ['VENICE', 'VENISE'], ['MERCHANT', 'MARCHAND']).
nom_rp('SHAKESPEARE, THE MERRY WIVES OF WINDSOR', ['WINDSOR'], ['WIVES', 'COMMERES', 'FEMMES']).
nom_rp('SHAKESPEARE, TWO GENTLEMEN OF VERONA', ['VERONA', 'VERONE'], ['GENTLEMEN', 'GENTILSHOMMES']).
nom_rp('SWIFT, GULLIVER\'S TRAVELS', ['GULLIVER'], ['TRAVELS', 'VOYAGES']).
nom_rp('TENNYSON, LADY OF SHALOTT', ['SHALOTT'], ['LADY', 'DAME']).

% le nom R-P d'une notation : entre parentheses dans son code (les codes des oeuvres litteraires ne sont pas en capitales)
nom_de_code(N, Kn) :- upcase_atom(N, U), nom_rp(Kn, _, _), format(atom(P), '(~w)', [Kn]), sub_atom(U, _, _, _, P), !.

% ================================================================================================================================
% Chargement des bases (une seule fois par base)
% ================================================================================================================================
charger_iconclass :- charge(iconclass), !.
charger_iconclass :-
    dossier(nouvelle, B), atom_concat(B, '/iconclass', F),
    load_files(F, [if(not_loaded), silent(true)]), assertz(charge(iconclass)).

charger :- charge(bases), !.
charger :-
    charger_iconclass,
    forall(member(F, ['definitions_index.pl', 'requetes_index.pl']), ( charger_fichier(avant, F), comparer_fichier(F) )),
    charger_lexique(avant), charger_lexique(nouvelle),
    assertz(charge(bases)).

lire_termes(Fichier, Termes_vus) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_flux(S, Termes_vus), close(S)).
lire_flux(S, But) :-
    repeat, read_term(S, T, []),
    ( T == end_of_file -> ! ; ( T = (:- _) -> true ; call(But, T) ), fail ).

cle_nl(T, N, L) :- functor(T, F, _), memberchk(F, [definition, statut, sens, requete_compilee]), arg(1, T, N), arg(2, T, L).

charger_fichier(Tag, F) :-
    dossier(Tag, B), directory_file_path(B, F, P), lire_termes(P, noter(Tag)).
noter(Tag, T) :-
    ( cle_nl(T, N, L) -> true ; throw(terme_inattendu(T)) ),
    numbervars(T, 0, _), term_hash(T, H),
    assertz(fait_avant(H, T, N-L)),
    ( T = definition(N, L, D), nom_de_code(N, _) -> assertz(def_rp(Tag, N, L, D)) ; true ).
% la base testee est comparee au fil de sa lecture : ce qui n'est pas dans AVANT est un ecart ajoute ; ce qui reste d'AVANT, retire
comparer_fichier(F) :-
    dossier(nouvelle, B), directory_file_path(B, F, P), lire_termes(P, comparer).
comparer(T) :-
    ( cle_nl(T, N, L) -> true ; throw(terme_inattendu(T)) ),
    (   T = definition(N, L, D0)
    ->  ( contient_liste_vide(D0) -> assertz(liste_vide(definition, N, L)) ; true ),
        ( nom_de_code(N, _) -> assertz(def_rp(nouvelle, N, L, D0)) ; true )
    ;   true ),
    numbervars(T, 0, _), term_hash(T, H),
    ( clause(fait_avant(H, T, N-L), true, Ref) -> erase(Ref) ; assertz(ecart_ajoute(T, N, L)) ).
contient_liste_vide(T) :- sub_terme(nom(Ks), T), Ks == [], !.
sub_terme(S, T) :- S = T.
sub_terme(S, T) :- compound(T), T \= '$VAR'(_), arg(_, T, A), sub_terme(S, A).

charger_lexique(Tag) :-
    dossier(Tag, B), directory_file_path(B, 'noms_joints_index.pl', P),
    lire_termes(P, noter_lexique(Tag)).
noter_lexique(Tag, T) :- ( T = nom_joint(K) -> assertz(cle_lexique(Tag, K)) ; true ).

% ================================================================================================================================
% La cle d'un texte (capitales sans accents, espaces simples), independante du code teste ; l'article final entre parentheses est
% l'article initial (§ 7, « fils de Noé (les) »), qui ne fait pas partie de la cle
% ================================================================================================================================
cle(Texte, K) :-
    atom_codes(Texte, Cs0), maplist(sans_accent, Cs0, Cs1), atom_codes(A, Cs1), upcase_atom(A, U), normalize_space(atom(K), U).
sans_accent(C0, C) :- ( accent(C0, C1) -> C = C1 ; C = C0 ).
accent(0'é, 0'e). accent(0'è, 0'e). accent(0'ê, 0'e). accent(0'ë, 0'e). accent(0'à, 0'a). accent(0'â, 0'a). accent(0'î, 0'i).
accent(0'ï, 0'i). accent(0'ô, 0'o). accent(0'ö, 0'o). accent(0'ù, 0'u). accent(0'û, 0'u). accent(0'ü, 0'u). accent(0'ç, 0'c).
accent(0'É, 0'E). accent(0'È, 0'E). accent(0'À, 0'A). accent(0'Ç, 0'C). accent(0'’, 0'\').
cle_de_mot_cle(Mot, K) :-
    cle(Mot, K0),
    ( member(Art, ['LES', 'LA', 'LE', 'L\'', 'THE', 'AN', 'A', 'UNE', 'UN']), format(atom(Fin), ' (~w)', [Art]), atom_concat(K, Fin, K0)
    -> true ; K = K0 ).

mot_cle(N, L, K) :- iconclass:mot_cle(N, L, M), cle_de_mot_cle(M, K).

% forme relationnelle (§ 7) : « X'S R », « X' R », « R OF X », « R DE X », « R D'X », « R DU X », « R DES X »
forme(K, genitif, X, R) :-
    member(G, ['\'S ', '\' ']), sub_atom(K, B, Lg, A, G), !, sub_atom(K, 0, B, _, X), sub_atom(K, _, A, 0, R), Lg > 0.
forme(K, Lien, X, R) :-
    member(Lien-S, [of-' OF ', de-' DE ', du-' DU ', des-' DES ', d-' D\'']), sub_atom(K, B, _, A, S), !,
    sub_atom(K, 0, B, _, R), sub_atom(K, _, A, 0, X).

tete_de(genitif, R, T) :- !, atomic_list_concat(Ms, ' ', R), last(Ms, T).
tete_de(_, R, T) :- atomic_list_concat(Ms, ' ', R), last(Ms, T).

% D-a : prefixe commun d'au moins 4 lettres couvrant au moins la longueur du plus court moins 2 (premiers mots)
forme_da(A, B) :- A == B, !.
forme_da(A, B) :-
    premier_mot(A, A1), premier_mot(B, B1), atom_chars(A1, As), atom_chars(B1, Bs), prefixe_commun(As, Bs, N),
    atom_length(A1, La), atom_length(B1, Lb), N >= 4, N >= min(La, Lb) - 2.
premier_mot(A, M) :- atomic_list_concat([M|_], ' ', A), !.
prefixe_commun([C|As], [C|Bs], N) :- !, prefixe_commun(As, Bs, N0), N is N0 + 1.
prefixe_commun(_, _, 0).

possesseur_permis(Kn, X) :- nom_rp(Kn, Xs, _), member(X0, Xs), forme_da(X, X0), !.

% l'alternance anglaise : « X'S R » <-> « R OF X » (l'apostrophe seule est admise apres un S)
alternance(K, A) :- forme(K, genitif, X, R), !, atomic_list_concat([R, ' OF ', X], A).
alternance(K, A) :-
    forme(K, of, X, R),
    ( atomic_list_concat([X, '\'S ', R], A) ; sub_atom(X, _, 1, 0, 'S'), atomic_list_concat([X, '\' ', R], A) ).

% permis(Kn, Langue, Cle) : ce que la v3 peut AJOUTER a une liste ou au lexique (I-P1') pour le nom Kn
permis(Kn, L, K) :- source_relationnelle(Kn, L, K).
permis(Kn, en, A) :- ( source_relationnelle(Kn, en, K) ; segment_relationnel(Kn, K) ), alternance(K, A).
permis(Kn, en, K) :- segment_relationnel(Kn, K).
source_relationnelle(Kn, _, Kn).
source_relationnelle(Kn, L, K) :-
    member(L, [en, fr]), mot_cle_du_nom(Kn, L, K), forme(K, Lien, X, R),
    ( L == en -> memberchk(Lien, [genitif, of]) ; memberchk(Lien, [de, du, des, d]) ),
    possesseur_permis(Kn, X), nom_rp(Kn, _, Tetes), tete_de(Lien, R, T), memberchk(T, Tetes).
% « AEDON, WIFE OF ZETHUS » : la relation se lit dans le segment (§ 6) : permis, jamais exige
segment_relationnel(Kn, S) :- atomic_list_concat([_, S0], ', ', Kn), forme(S0, _, _, _), S = S0.

:- dynamic kw_nom/3.
mot_cle_du_nom(Kn, L, K) :-
    ( kw_nom(_, _, _) -> true ; indexer_mots_cles ),
    kw_nom(Kn, L, K).
indexer_mots_cles :-
    findall(Kn-L-K, ( member(L, [en, fr]), iconclass:mot_cle(N, L, M), nom_de_code(N, Kn), cle_de_mot_cle(M, K) ), Ts0),
    sort(Ts0, Ts),
    forall(member(Kn-L-K, Ts), assertz(kw_nom(Kn, L, K))).

% ================================================================================================================================
% La table : formes exigees. attendu(Notation, En, Fr) ; les formes citees sont les mots cles de la notation (prerequis/3) et
% l'alternant anglais. 95B(...)1 et ...2 : les descendants qui portent le mot cle fr (la tete ne le porte pas : voir a_decider).
% ================================================================================================================================
attendu('11I62(NOAH\'S SONS)', ['NOAH\'S SONS', 'SONS OF NOAH'], ['NOAH\'S SONS']).       % fr « fils de Noé » : voir a_decider
attendu('98C(DION\'S WIFE)', ['DION\'S WIFE', 'WIFE OF DION'], ['DION\'S WIFE', 'FEMME DE DION']).
attendu('98C(HASDRUBAL\'S WIFE)', ['HASDRUBAL\'S WIFE', 'WIFE OF HASDRUBAL'], ['HASDRUBAL\'S WIFE', 'FEMME D\'HASDRUBAL']).
attendu('82A(FILIPPO\'S SON)', ['FILIPPO\'S SON', 'SON OF FILIPPO'], ['FILIPPO\'S SON', 'FILS DE FILIPPE']).
attendu('11H(MARTYRS OF MAROC)', ['MARTYRS OF MAROC', 'MAROC\'S MARTYRS'], ['MARTYRS OF MAROC', 'MARTYRS DU MAROC']).
attendu('11H(MARTYRS OF GORKUM)', ['MARTYRS OF GORKUM', 'GORKUM\'S MARTYRS'], ['MARTYRS OF GORKUM', 'MARTYRS DE GORKUM']).
attendu('11H(MARTYRS OF SEBASTE, FORTY)', ['MARTYRS OF SEBASTE, FORTY', 'MARTYRS OF SEBASTE', 'SEBASTE\'S MARTYRS'],
        ['MARTYRS OF SEBASTE, FORTY', 'MARTYRS DE SEBASTE']).
attendu('95B(ORION\'S DAUGHTERS)1', ['ORION\'S DAUGHTERS', 'DAUGHTERS OF ORION'], ['ORION\'S DAUGHTERS', 'FILLES D\'ORION']).
attendu('95B(PANDAREUS\' DAUGHTERS)2', ['PANDAREUS\' DAUGHTERS', 'DAUGHTERS OF PANDAREUS'],
        ['PANDAREUS\' DAUGHTERS', 'FILLES DE PANDAREUS']).
attendu('95B(CECROPS\' DAUGHTERS)1', ['CECROPS\' DAUGHTERS', 'DAUGHTERS OF CECROPS'], ['CECROPS\' DAUGHTERS', 'FILLES DE CECROPS']).
% « filles de Protée » : Protée n'est ni Proetus, ni une forme au sens de D-a (prefixe commun « PRO », 3 lettres) : pas ajoutee
attendu('95B(PROETUS\' DAUGHTERS)1', ['PROETUS\' DAUGHTERS', 'DAUGHTERS OF PROETUS'], ['PROETUS\' DAUGHTERS']).

% les tetes : leurs descendants recoivent leurs formes (§ 7, « comme elles recoivent Kn aujourd'hui »)
tete('11I62(NOAH\'S SONS)'). tete('98C(DION\'S WIFE)'). tete('98C(HASDRUBAL\'S WIFE)'). tete('11H(MARTYRS OF MAROC)').
tete('11H(MARTYRS OF GORKUM)'). tete('11H(MARTYRS OF SEBASTE, FORTY)').

% les mots cles que la table cite, ecrits comme dans iconclass.pl
prerequis('11I62(NOAH\'S SONS)', en, 'Noah\'s sons').
prerequis('11I62(NOAH\'S SONS)', fr, 'fils de Noé (les)').
prerequis('98C(DION\'S WIFE)', en, 'Dion\'s wife').
prerequis('98C(DION\'S WIFE)', fr, 'femme de Dion').
prerequis('98C(HASDRUBAL\'S WIFE)', en, 'Hasdrubal\'s wife').
prerequis('98C(HASDRUBAL\'S WIFE)', fr, 'femme d\'Hasdrubal').
prerequis('82A(FILIPPO\'S SON)', en, 'Filippo\'s son').
prerequis('82A(FILIPPO\'S SON)', fr, 'fils de Filippe').
prerequis('11H(MARTYRS OF MAROC)', en, 'Martyrs of Maroc').
prerequis('11H(MARTYRS OF MAROC)', fr, 'Martyrs du Maroc').
prerequis('11H(MARTYRS OF GORKUM)', en, 'Martyrs of Gorkum').
prerequis('11H(MARTYRS OF GORKUM)', fr, 'Martyrs de Gorkum').
prerequis('11H(MARTYRS OF SEBASTE, FORTY)', en, 'Martyrs of Sebaste').
prerequis('11H(MARTYRS OF SEBASTE, FORTY)', fr, 'Martyrs de Sebaste').
prerequis('95B(ORION\'S DAUGHTERS)', en, 'Orion\'s daughters').
prerequis('95B(ORION\'S DAUGHTERS)1', fr, 'filles d\'Orion').
prerequis('95B(PANDAREUS\' DAUGHTERS)', en, 'Pandareus\' daughters').
prerequis('95B(PANDAREUS\' DAUGHTERS)2', fr, 'filles de Pandaréus').
prerequis('95B(CECROPS\' DAUGHTERS)', en, 'Cecrops\' daughters').
prerequis('95B(CECROPS\' DAUGHTERS)1', fr, 'filles de Cécrops').
prerequis('95B(PROETUS\' DAUGHTERS)', en, 'Proetus\' daughters').
prerequis('95B(PROETUS\' DAUGHTERS)1', fr, 'filles de Protée').

% la liste des noms d'une notation : les listes nom/1 de sa definition qui contiennent Kn
listes_de_noms(Tag, N, L, Listes) :-
    nom_de_code(N, Kn), once(def_rp(Tag, N, L, D)),
    findall(Ks, ( sub_terme(nom(Ks), D), memberchk(Kn, Ks) ), Listes).
liste_de_noms(Tag, N, L, Ks) :-
    listes_de_noms(Tag, N, L, Ls), Ls \== [], append(Ls, A), sort(A, Ks).

contient_formes(N, L, Formes) :-
    (   liste_de_noms(nouvelle, N, L, Ks) -> true ; format(user_error, "~w ~w : aucune liste de noms~n", [N, L]), fail ),
    sort(Formes, F), subtract(F, Ks, Manque),
    ( Manque == [] -> true ; format(user_error, "~w ~w : manque ~q dans ~q~n", [N, L, Manque, Ks]), fail ).

% sans la cle de X seul
sans_x(Tag, N, L) :-
    nom_de_code(N, Kn), nom_rp(Kn, Xs, _),
    forall(liste_de_noms(Tag, N, L, Ks),
           ( intersection(Ks, Xs, I), ( I == [] -> true ; format(user_error, "~w ~w : cle de X seul ~q~n", [N, L, I]), fail ) )).

% la liste exacte attendue : (AVANT moins les cles de X) plus les formes (I-P1' : retrait, puis R-P3 et rien d'autre)
exacte(N, L, Formes) :-
    nom_de_code(N, Kn), nom_rp(Kn, Xs, _), liste_de_noms(avant, N, L, A),
    subtract(A, Xs, Gardees), append(Gardees, Formes, E0), sort(E0, E),
    (   liste_de_noms(nouvelle, N, L, B), B == E -> true
    ;   ( liste_de_noms(nouvelle, N, L, B1) -> true ; B1 = aucune ),
        format(user_error, "~w ~w : obtenu ~q~n   attendu ~q~n", [N, L, B1, E]), fail ).

sous_arbre(N, M) :- iconclass:enfant(N, C, _), atom_concat(N, _, C), C \== N, ( M = C ; sous_arbre(C, M) ).

% ================================================================================================================================
:- begin_tests(rp_v3_preconditions, [condition(deux_bases), setup(charger)]).
test(mot_cle_present, [forall(prerequis(N, L, M))]) :- assertion(iconclass:mot_cle(N, L, M)).
% non vide : avant R-P, les listes de la table portaient la cle de X que la v2 retire
test(avant_porte_x, [forall(attendu(N, _, _))]) :-
    nom_de_code(N, Kn), nom_rp(Kn, Xs, _),
    (   memberchk(Kn, ['MARTYRS OF GORKUM', 'MARTYRS OF SEBASTE, FORTY']) -> true      % aucune cle de X avant
    ;   liste_de_noms(avant, N, en, Ks), intersection(Ks, Xs, I), assertion(I \== []) ).
test(avant_sans_forme_nouvelle) :-
    forall(member(K, ['SONS OF NOAH', 'FILS DE NOE', 'WIFE OF DION', 'FEMME DE DION', 'MARTYRS DU MAROC', 'NOAH\'S SONS']),
           assertion(\+ cle_lexique(avant, K))).
:- end_tests(rp_v3_preconditions).

% ================================================================================================================================
% Ce qui doit etre vrai de toute base conforme (et l'est trivialement de la base AVANT)
:- begin_tests(rp_v3_invariants, [condition(deux_bases), setup(charger)]).
% aucune notation hors R-P ne change : definition, statut, sens (definitions_index) et requete compilee (requetes_index)
test(hors_rp_inchange) :-
    findall(N-L, ( ( ecart_ajoute(_, N, L) ; fait_avant(_, _, N-L) ), \+ nom_de_code(N, _) ), Es0), sort(Es0, Es),
    length(Es, Nb), ( Nb == 0 -> true ; length(P, 10), ( append(P, _, Es) -> true ; P = Es ),
                      format(user_error, "~w couples (notation, langue) hors R-P changent, dont ~q~n", [Nb, P]) ),
    assertion(Nb == 0).
% negatif / non vide : le comparateur voit une clause modifiee et la compte
test(comparateur_voit_un_ecart, [setup(assertz(ecart_ajoute(x, 'ZZZ', en), R)), cleanup(erase(R))]) :-
    once(( ecart_ajoute(_, N, _), \+ nom_de_code(N, _) )), N == 'ZZZ'.
% limite : les notations descendantes et les oeuvres a casse mixte sont bien reconnues comme R-P, un voisin ne l'est pas
test(perimetre_rp) :-
    nom_de_code('11I62(NOAH\'S SONS)11', _), nom_de_code('83(MACPHERSON, Poems of Ossian)', _),
    \+ nom_de_code('11H(JOHN OF GOD)', _), \+ nom_de_code('11I62(NOAH)', _).

test(aucune_liste_vide) :-
    findall(N-L, liste_vide(_, N, L), Vs), assertion(Vs == []).
test(aucune_liste_vide_detecteur) :- contient_liste_vide(def(individu, [un_de([[nom([])]])], [], [], [])),
    \+ contient_liste_vide(def(individu, [un_de([[nom(['A'])]])], [], [], [])).

% Kn reste dans les deux langues, partout ou il etait (I-P1')
test(kn_garde) :-
    findall(N-L, ( def_rp(avant, N, L, _), liste_de_noms(avant, N, L, _), \+ liste_de_noms(nouvelle, N, L, _) ), M),
    assertion(M == []).
% retrait pur hors X : toute cle d'avant qui n'est pas X (ou une ecriture de X) reste (I-P1')
test(cles_non_x_gardees) :-
    findall(N-L-Perdues,
            ( def_rp(avant, N, L, _), liste_de_noms(avant, N, L, A), liste_de_noms(nouvelle, N, L, B),
              subtract(A, B, P0), nom_de_code(N, Kn), nom_rp(Kn, Xs, _), subtract(P0, Xs, Perdues), Perdues \== [] ), Ps0),
    sort(Ps0, Ps), length(Ps, Nb), montrer(Ps), assertion(Nb == 0).
% propriete generale, exhaustive sur les notations R-P : toute cle AJOUTEE est le mot cle relationnel de la MEME langue (meme
% relation, meme possesseur), Kn, ou l'alternant anglais. Elle interdit la forme d'une langue dans l'autre (Kn excepte), la cle de
% X seul et toute traduction fabriquee.
test(ajouts_permis_seulement) :-
    findall(N-L-K,
            ( def_rp(nouvelle, N, L, _), liste_de_noms(nouvelle, N, L, B),
              ( liste_de_noms(avant, N, L, A) -> true ; A = [] ),
              subtract(B, A, Aj), nom_de_code(N, Kn), member(K, Aj), \+ permis(Kn, L, K) ), Is0),
    sort(Is0, Is), montrer(Is), assertion(Is == []).
% negatif : le filtre refuse bien l'interdit
test(filtre_refuse, [forall(member(Kn-L-K, [ 'NOAH\'S SONS'-en-'NOAH', 'NOAH\'S SONS'-en-'FILS DE NOE',
                                             'NOAH\'S SONS'-fr-'SONS OF NOAH', 'DION\'S WIFE'-fr-'WIFE OF DION',
                                             'MARTYRS OF MAROC'-fr-'MAROC\'S MARTYRS', 'MARTYRS OF MAROC'-en-'MARTYRS DU MAROC',
                                             'PROETUS\' DAUGHTERS'-fr-'FILLES DE PROTEE',
                                             'FILIPPO\'S SON'-fr-'FILS DE PHILIPPE' ]))]) :-
    assertion(\+ permis(Kn, L, K)).
montrer(Xs) :- ( Xs == [] -> true ; length(Xs, N), length(P, 12), ( append(P, _, Xs) -> true ; P = Xs ),
                 format(user_error, "~w cas, dont ~q~n", [N, P]) ).
:- end_tests(rp_v3_invariants).

% ================================================================================================================================
% § 7 « on n'ajoute jamais une cle faite de X seul »
:- begin_tests(rp_v3_sans_x, [condition(deux_bases), setup(charger)]).
test(table, [forall(( attendu(N, _, _), member(L, [en, fr]) ))]) :- assertion(sans_x(nouvelle, N, L)).
test(toutes_les_notations_rp) :-
    findall(N-L, ( def_rp(nouvelle, N, L, _), liste_de_noms(nouvelle, N, L, Ks), nom_de_code(N, Kn), nom_rp(Kn, Xs, _),
                   intersection(Ks, Xs, I), I \== [] ), Es0),
    sort(Es0, Es), length(Es, Nb), assertion(Nb == 0).
:- end_tests(rp_v3_sans_x).

% ================================================================================================================================
% § 7 « Listes. Chaque forme entre dans la liste de sa langue. Kn reste dans les deux. »
:- begin_tests(rp_v3_listes, [condition(deux_bases), setup(charger)]).
test(formes_en, [forall(attendu(N, En, _))]) :- contient_formes(N, en, En).
test(formes_fr, [forall(attendu(N, _, Fr))]) :- contient_formes(N, fr, Fr).
% exacte : retrait de X et ajout des formes, rien d'autre (11I62 fr : voir a_decider)
test(exacte_en, [forall(attendu(N, En, _))]) :- exacte(N, en, En).
test(exacte_fr, [forall(( attendu(N, _, Fr), N \== '11I62(NOAH\'S SONS)' ))]) :- exacte(N, fr, Fr).
% tete d'ORION : l'alternant de son mot cle anglais
test(tete_orion_alternant) :- contient_formes('95B(ORION\'S DAUGHTERS)', en, ['ORION\'S DAUGHTERS', 'DAUGHTERS OF ORION']).
% limite : les descendants, de tout type, recoivent les formes de la tete, sans la cle de X
test(descendants, [forall(tete(N))]) :-
    attendu(N, En, Fr),
    findall(M-L-Manque,
            ( sous_arbre(N, M), member(L-F, [en-En, fr-Fr]), liste_de_noms(avant, M, L, _),
              ( liste_de_noms(nouvelle, M, L, B) -> true ; B = [] ),
              sort(F, SF), subtract(SF, B, Manque), Manque \== [] ), Ms),
    length(Ms, Nb), ( Nb == 0 -> true ; Ms = [P|_], format(user_error, "~w : ~w descendants sans les formes, dont ~q~n", [N, Nb, P]) ),
    assertion(Nb == 0).
test(descendants_sans_x, [forall(tete(N))]) :-
    forall(( sous_arbre(N, M), member(L, [en, fr]) ), assertion(sans_x(nouvelle, M, L))).
% non vide : chaque tete a des descendants a liste de noms
test(descendants_non_vide, [forall(tete(N))]) :-
    once(( sous_arbre(N, M), liste_de_noms(avant, M, en, _) )).
:- end_tests(rp_v3_listes).

% ================================================================================================================================
% § 7 « Lexique des noms joints. Ces formes entrent dans noms_joints_index comme une source de plus »
:- begin_tests(rp_v3_lexique, [condition(deux_bases), setup(charger)]).
test(formes, [forall(( attendu(_, En, Fr), append(En, Fr, Fs0), sort(Fs0, Fs), member(K, Fs) ))]) :-
    assertion(cle_lexique(nouvelle, K)).
% limite : rien de l'ancien lexique n'est perdu
test(ancien_garde) :- findall(K, ( cle_lexique(avant, K), \+ cle_lexique(nouvelle, K) ), P), assertion(P == []).
% negatif : aucune cle de X seul ; toute cle ajoutee est une forme permise d'un nom R-P
test(pas_de_x_seul) :- forall(( nom_rp(_, Xs, _), member(X, Xs) ), assertion(\+ cle_lexique(nouvelle, X))).
test(ajouts_permis_seulement) :-
    findall(K, ( cle_lexique(nouvelle, K), \+ cle_lexique(avant, K), \+ ( nom_rp(Kn, _, _), member(L, [en, fr]), permis(Kn, L, K) ) ), Is),
    length(Is, Nb), ( Nb == 0 -> true ; format(user_error, "cles ajoutees non permises : ~q~n", [Is]) ), assertion(Nb == 0).
% propriete generale : toute cle d'une liste R-P, hors les cles d'avant et PASIPHAE et al., est au lexique (I-P5, cote lexique)
test(listes_changees_lisibles) :-
    findall(N-L-K, ( def_rp(nouvelle, N, L, _), liste_de_noms(nouvelle, N, L, B), liste_de_noms(avant, N, L, A),
                     subtract(B, A, Aj), member(K, Aj), \+ cle_lexique(nouvelle, K) ), Es0),
    sort(Es0, Es), length(Es, Nb), assertion(Nb == 0).
% et toute liste changee par R-P contient au moins une cle relationnelle du lexique
test(liste_changee_a_une_cle_du_lexique) :-
    findall(N-L, ( def_rp(avant, N, L, _), liste_de_noms(avant, N, L, A), nom_de_code(N, Kn), nom_rp(Kn, Xs, _),
                   intersection(A, Xs, I), I \== [],
                   \+ ( liste_de_noms(nouvelle, N, L, B), member(K, B), cle_lexique(nouvelle, K), forme(K, _, _, _) ) ), Es0),
    sort(Es0, Es), length(Es, Nb), ( Nb == 0 -> true ; Es = [P|_], format(user_error, "~w listes illisibles, dont ~q~n", [Nb, P]) ),
    assertion(Nb == 0).
:- end_tests(rp_v3_lexique).

% ================================================================================================================================
% A DECIDER. (1) § 7 exige « une forme de X au sens de D-a ou sa variante » : NOE n'est ni l'un ni l'autre pour NOAH (prefixe commun
% « NO »), alors que le meme § 7 donne « fils de Noé (les) » en exemple et que la sonde « mot cle fr » est demandee au compte.
% Lecture testee : le mot cle fr de la meme relation est le complement de rang egal (D-c, § 1) : FILS DE NOE est une forme.
% (2) « les mots cles de la notation » : la tete 95B(ORION'S DAUGHTERS) ne porte pas « filles d'Orion », ses descendants oui.
% Lecture testee : ce sont des formes relationnelles « de l'individu », la tete les recoit aussi.
:- begin_tests(rp_v3_a_decider_listes, [condition(deux_bases), setup(charger)]).
test(fils_de_noe_liste) :- exacte('11I62(NOAH\'S SONS)', fr, ['NOAH\'S SONS', 'FILS DE NOE']).
test(fils_de_noe_lexique) :- cle_lexique(nouvelle, 'FILS DE NOE').
test(tete_orion_filles) :- contient_formes('95B(ORION\'S DAUGHTERS)', fr, ['FILLES D\'ORION']).
:- end_tests(rp_v3_a_decider_listes).

% ================================================================================================================================
% DE BOUT EN BOUT (I-P5 se verifie par le texte)
% ================================================================================================================================
lire_commande(Texte, Langue, Doc) :-
    racine_du_code(R), atom_concat(R, '/oedipamaas/socle/commande.pl', C), dossier(nouvelle, B),
    current_prolog_flag(executable, Swipl),
    environ_utf8(Env),
    setup_call_cleanup(
        process_create(Swipl, [C, '--base', B, '--texte', Texte, '--langue', Langue, '--delai-ms', '120000'],
                       [stdout(pipe(Out)), stderr(pipe(Err)), process(Pid), environment(Env)]),
        ( set_stream(Out, encoding(utf8)), set_stream(Err, encoding(utf8)),
          read_string(Out, _, S), read_string(Err, _, E) ),
        ( close(Out), close(Err) )),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; format(user_error, "commande : ~w~n~w~n", [Statut, E]), fail ),
    atom_json_dict(S, Doc, []),
    % un document incomplet ou en erreur ne prouve ni presence ni absence
    assertion(Doc.complet == true), assertion(Doc.erreur == null).
environ_utf8(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']).

:- dynamic memo/3.
document(Texte, Langue, Doc) :- memo(Texte, Langue, Doc), !.
document(Texte, Langue, Doc) :- lire_commande(Texte, Langue, Doc), assertz(memo(Texte, Langue, Doc)).

code_de(Doc, N, Code) :- member(Code, Doc.codes), atom_string(N, Code.notation).

% la notation est trouvee, par une designation supposee d'une des formes, et n'est jamais certifiee (D1c § 10)
trouve(Texte, Langue, N, Formes) :-
    document(Texte, Langue, Doc),
    (   code_de(Doc, N, Code) -> true
    ;   findall(M, code_de(Doc, M, _), Ms), format(user_error, "« ~w » : ~w absent (~q)~n", [Texte, N, Ms]), fail ),
    assertion(Code.satisfaction.statut == "conditionnel"),
    assertion(Code.exploitabilite.exploitable == false),
    forall(member(P, Code.satisfaction.preuves), assertion(P.certification.positive == false)),
    findall(K, ( member(H, Code.hypotheses), H.nature == "designation",
                 term_string(designation_supposee(_, K, _), H.contenu) ), Ks),
    assertion(Ks \== []),
    forall(member(K, Ks), assertion(memberchk(K, Formes))).

sans_notation(Texte, Langue, Prefixe) :-
    document(Texte, Langue, Doc),
    findall(M, ( code_de(Doc, M, _), atom_concat(Prefixe, _, M) ), Ms),
    ( Ms == [] -> true ; format(user_error, "« ~w » : ~q~n", [Texte, Ms]), fail ).

% sonde(Texte, Langue, Notation, FormesDeDesignationPermises)
sonde('Noah\'s sons.', en, '11I62(NOAH\'S SONS)', ['NOAH\'S SONS', 'SONS OF NOAH']).
sonde('The sons of Noah.', en, '11I62(NOAH\'S SONS)', ['SONS OF NOAH', 'NOAH\'S SONS']).
sonde('Les martyrs du Maroc.', fr, '11H(MARTYRS OF MAROC)', ['MARTYRS DU MAROC', 'MARTYRS OF MAROC']).
sonde('Dion\'s wife.', en, '98C(DION\'S WIFE)', ['DION\'S WIFE', 'WIFE OF DION']).
sonde('La femme de Dion.', fr, '98C(DION\'S WIFE)', ['FEMME DE DION']).
sonde('La femme d\'Hasdrubal.', fr, '98C(HASDRUBAL\'S WIFE)', ['FEMME D\'HASDRUBAL']).
sonde('Maroc\'s martyrs.', en, '11H(MARTYRS OF MAROC)', ['MAROC\'S MARTYRS', 'MARTYRS OF MAROC']).

:- begin_tests(rp_v3_bout_en_bout, [condition(base_donnee)]).
% controle du harnais : une forme deja au lexique avant la v3 est trouvee (reussit sur la v2 comme sur la v3)
test(controle) :- trouve('Martyrs of Gorkum.', en, '11H(MARTYRS OF GORKUM)', ['MARTYRS OF GORKUM', 'MARTYRS DE GORKUM']).
test(sonde, [forall(sonde(T, L, N, F))]) :- trouve(T, L, N, F).
:- end_tests(rp_v3_bout_en_bout).

% negatif : les trois faux mesures (PR 132) et « X seul » ne reviennent pas
faux('Campement de caïds (Maroc)', fr, '11H(MARTYRS OF MAROC)').
faux('aux armes de Philippe de Béthune', fr, '82A(FILIPPO\'S SON)').
faux('Noah\'s Arcs', en, '11I62(NOAH\'S SONS)').
faux('Dion.', fr, '98C(DION\'S WIFE)').
faux('Hasdrubal.', fr, '98C(HASDRUBAL\'S WIFE)').

:- begin_tests(rp_v3_bout_en_bout_faux, [condition(base_donnee)]).
test(absent, [forall(faux(T, L, N))]) :- sans_notation(T, L, N).
:- end_tests(rp_v3_bout_en_bout_faux).

% ================================================================================================================================
% Generateur : une forme attendue, presentee avec ou sans article, dans un texte minimal ; la notation doit etre trouvee (I-P5).
% presentation(Langue, Notation, SansArticle, AvecArticle, Formes de designation permises)
% ================================================================================================================================
presentation(en, '98C(DION\'S WIFE)', 'wife of Dion', 'the wife of Dion', ['WIFE OF DION', 'DION\'S WIFE']).
presentation(en, '98C(HASDRUBAL\'S WIFE)', 'Hasdrubal\'s wife', 'wife of Hasdrubal', ['WIFE OF HASDRUBAL', 'HASDRUBAL\'S WIFE']).
presentation(en, '82A(FILIPPO\'S SON)', 'Filippo\'s son', 'the son of Filippo', ['SON OF FILIPPO', 'FILIPPO\'S SON']).
presentation(en, '11H(MARTYRS OF MAROC)', 'Martyrs of Maroc', 'the martyrs of Maroc', ['MARTYRS OF MAROC', 'MAROC\'S MARTYRS']).
presentation(en, '11H(MARTYRS OF GORKUM)', 'Gorkum\'s martyrs', 'the martyrs of Gorkum',
             ['MARTYRS OF GORKUM', 'GORKUM\'S MARTYRS', 'MARTYRS DE GORKUM']).
presentation(en, '95B(ORION\'S DAUGHTERS)', 'Orion\'s daughters', 'the daughters of Orion', ['DAUGHTERS OF ORION', 'ORION\'S DAUGHTERS']).
presentation(fr, '98C(DION\'S WIFE)', 'Femme de Dion', 'La femme de Dion', ['FEMME DE DION']).
presentation(fr, '98C(HASDRUBAL\'S WIFE)', 'Femme d\'Hasdrubal', 'La femme d\'Hasdrubal', ['FEMME D\'HASDRUBAL']).
presentation(fr, '82A(FILIPPO\'S SON)', 'Fils de Filippe', 'Le fils de Filippe', ['FILS DE FILIPPE']).
presentation(fr, '11H(MARTYRS OF MAROC)', 'Martyrs du Maroc', 'Les martyrs du Maroc', ['MARTYRS DU MAROC', 'MARTYRS OF MAROC']).

jouer(Graine, Nb) :-
    set_random(seed(Graine)),
    findall(p(L, N, S, A, F), presentation(L, N, S, A, F), Ps), random_permutation(Ps, Q), length(Q, Max),
    Nb1 is min(Nb, Max), length(Tires, Nb1), append(Tires, _, Q),
    findall(T-N, ( member(p(L, N, S, A, F), Tires), random_member(T0, [S, A]), random_member(Fin, ['.', '']), atom_concat(T0, Fin, T),
                   \+ catch(trouve(T, L, N, F), _, fail) ), Echecs),
    format(user_error, "graine ~w : ~w cas, echecs ~q~n", [Graine, Nb1, Echecs]),
    assertion(Echecs == []).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_RP_V3', A), atom_number(A, N) -> true ; N = 4 ).

:- begin_tests(rp_v3_generateur, [condition(base_donnee)]).
test(graine_fixee) :- nombre_de_cas(N), jouer(20261225, N).
test(graine_variable) :-
    ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G) -> true ; get_time(T), G is truncate(T) mod 1000000000 ),
    format(user_error, "OEDIPAMAAS_GRAINE=~w~n", [G]), nombre_de_cas(N), jouer(G, N).
:- end_tests(rp_v3_generateur).

% A DECIDER, de bout en bout (memes points que rp_v3_a_decider_listes)
:- begin_tests(rp_v3_a_decider_texte, [condition(base_donnee)]).
test(les_fils_de_noe) :- trouve('Les fils de Noé.', fr, '11I62(NOAH\'S SONS)', ['FILS DE NOE']).
test(les_filles_d_orion) :- trouve('Les filles d\'Orion.', fr, '95B(ORION\'S DAUGHTERS)', ['FILLES D\'ORION']).
:- end_tests(rp_v3_a_decider_texte).
