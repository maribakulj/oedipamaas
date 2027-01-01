/*  TESTS DE SPECIFICATION de R-P, amendement v3 (formes relationnelles tirees d'Iconclass, lisibles par le lecteur).

    SPECIFICATION (fait foi) : docs/CAMPAGNE_B_RP.md, § 7 (v3) : R-P3, alternance du genitif anglais, listes, lexique des noms joints,
    I-P1', I-P4', I-P5 ; § 7.1 (decisions de lecture, v3.1) : meme possesseur, formes partagees, jonction additive, etendue, limites ;
    § 6 (v2) pour « meme relation » et la variante entre parentheses ; D-a : docs/CAMPAGNE_B_LOT1.md § 5.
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
    Sans le bout en bout (lent) : -g 'run_tests([rp_v3_preconditions,rp_v3_invariants,rp_v3_listes,rp_v3_partage,rp_v3_sans_x,
    rp_v3_lexique,rp_v3_a_decider_relation])'.

    GROUPES ET CE QU'ILS DOIVENT DONNER
      groupe                    AVANT            v2                  v3.1
      rp_v3_preconditions       reussit          reussit             reussit     (les mots cles cites existent : attendus non vides)
      rp_v3_invariants          reussit          reussit             reussit     (hors R-P inchange, aucune liste vide, ajouts permis)
      rp_v3_sans_x              echoue           reussit             reussit     (aucune cle de X seul)
      rp_v3_listes              echoue           echoue (B1, B2)     reussit
      rp_v3_partage             echoue           echoue              reussit     (§ 7.1 : formes partagees, toutes les notations)
      rp_v3_lexique             echoue en partie echoue (B1, B2)     reussit
      rp_v3_bout_en_bout        echoue (cle X)   echoue (B1, B2)     reussit
      rp_v3_bout_en_bout_faux   echoue           reussit             reussit     (les trois faux et « X seul » ne reviennent pas)
      rp_v3_limites             -                echoue en partie    reussit     (§ 7.1 : non contigu, jonction additive)
      rp_v3_a_decider_relation  -                -                   a decider   (tete fr hors du synset WOLF : voir non_tranche/1)
      rp_v3_generateur          -                echoue              reussit
    Le bout en bout sur AVANT ne sert qu'a verifier que les negatifs ne sont pas vides ; il demande OEDIPAMAAS_INDEX_PERIME=accepter
    (index construits avec le code de main).
    v3.1 : les anciens groupes rp_v3_a_decider_* (tranches par le § 7.1) sont fondus dans les groupes ordinaires, noms de tests gardes.

    v3.2 (§ 7.2, I-P6 : un nom joint relationnel ne coupe pas un nom propre plus long du texte), en fin de fichier :
      groupe                    v3.1 (253524f1)     v3.2
      rp_v32_nom_complet        negatifs echouent   reussit     (OEDIPAMAAS_CAS_RP_V32 : cas par graine du generateur, defaut 4 ; 14 = tous)
      rp_v32_pertes_declarees   reussit             reussit     (pertes declarees du § 7.2 : les tests constatent la limite)

    DESIGNATION RELATIONNELLE (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 9 et 10) : le § 9 RETIRE Q-3 : la jonction
    lexicale des formes de R-P3 est retablie, et la branche relationnelle s'y AJOUTE (deux chemins, N6). Les attentes par la
    jonction (designation_supposee d'une forme jointe) valent de nouveau. § 10, option (a) : une preuve par la branche cite la
    designation du possesseur (designation_supposee sur X) en plus de l'hypothese relationnelle ; les tests qui exigent l'absence
    de designation du possesseur portent donc sur les preuves hors de la branche (la jonction) seules.
      - formes lues par la jonction : trouve/4 ;
      - limites que la branche leve (« Noah's three sons », « les fils de Noah ») : positifs par la branche, trouve_rel/4 ;
      - formes nues, sans determinant ni genitif : jonction, jamais la branche (§ 9, « Hors lot » ; groupe
        rp_v3_sans_determinant).
*/
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- ( exists_source(library(json)) -> use_module(library(json)) ; use_module(library(http/json)) ).
:- use_module(library(filesex)).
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
nom_rp('NOAH\'S SONS', ['NOAH', 'NOE'], ['SONS', 'FILS']).                               % NOE : § 7.1, complement de rang egal
nom_rp('ORION\'S DAUGHTERS', ['ORION'], ['DAUGHTERS', 'FILLES']).
nom_rp('PANDAREUS\' DAUGHTERS', ['PANDAREUS'], ['DAUGHTERS', 'FILLES']).
nom_rp('PROETUS\' DAUGHTERS', ['PROETUS', 'PROTEE'], ['DAUGHTERS', 'FILLES']).            % PROTEE : § 7.1 (limite declaree)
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
% interface (format releve dans la base v3.1) : noms_joints_index porte nom_joint/1 et nom_relationnel/1
noter_lexique(Tag, T) :- ( ( T = nom_joint(K) ; T = nom_relationnel(K) ) -> assertz(cle_lexique(Tag, K)) ; true ).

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

% les noms « Auteur, Titre » (§ 7.1, « Etendue ») : oeuvres litteraires
oeuvre(Kn) :- member(A, ['BYRON, ', 'MACPHERSON, ', 'SHAKESPEARE, ', 'SWIFT, ', 'TENNYSON, ']), atom_concat(A, _, Kn), !.

% l'alternance anglaise : « X'S R » <-> « R OF X » (l'apostrophe seule est admise apres un S)
alternance(K, A) :- forme(K, genitif, X, R), !, atomic_list_concat([R, ' OF ', X], A).
alternance(K, A) :-
    forme(K, of, X, R),
    ( atomic_list_concat([X, '\'S ', R], A) ; sub_atom(X, _, 1, 0, 'S'), atomic_list_concat([X, '\' ', R], A) ).

% permis(Kn, Langue, Cle) : ce que la v3 peut AJOUTER a une liste ou au lexique (I-P1') pour le nom Kn
permis(Kn, L, K) :- source_relationnelle(Kn, L, K).
% § 7.1 : un nom « Auteur, Titre » ne recoit pas d'alternant (l'alternant d'un mot cle d'oeuvre n'est ni exige ni interdit)
permis(Kn, en, A) :- ( source_relationnelle(Kn, en, K) ; segment_relationnel(Kn, K) ), \+ ( K == Kn, oeuvre(Kn) ), alternance(K, A).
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
attendu('11I62(NOAH\'S SONS)', ['NOAH\'S SONS', 'SONS OF NOAH'], ['NOAH\'S SONS', 'FILS DE NOE']).     % § 7.1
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
% « filles de Protée » : admise (§ 7.1, complement de la meme relation dans le libelle fr de la meme notation ; limite declaree)
attendu('95B(PROETUS\' DAUGHTERS)1', ['PROETUS\' DAUGHTERS', 'DAUGHTERS OF PROETUS'], ['PROETUS\' DAUGHTERS', 'FILLES DE PROTEE']).
% § 7.1, formes partagees : la racine 95B recoit les formes attestees sur ses descendantes du meme nom
attendu('95B(ORION\'S DAUGHTERS)', ['ORION\'S DAUGHTERS', 'DAUGHTERS OF ORION'], ['ORION\'S DAUGHTERS', 'FILLES D\'ORION']).
attendu('95B(PANDAREUS\' DAUGHTERS)', ['PANDAREUS\' DAUGHTERS', 'DAUGHTERS OF PANDAREUS'],
        ['PANDAREUS\' DAUGHTERS', 'FILLES DE PANDAREUS']).
attendu('95B(CECROPS\' DAUGHTERS)', ['CECROPS\' DAUGHTERS', 'DAUGHTERS OF CECROPS'], ['CECROPS\' DAUGHTERS', 'FILLES DE CECROPS']).
attendu('95B(PROETUS\' DAUGHTERS)', ['PROETUS\' DAUGHTERS', 'DAUGHTERS OF PROETUS'], ['PROETUS\' DAUGHTERS', 'FILLES DE PROTEE']).
attendu('82AA(LADY OF VERGI)', ['LADY OF VERGI', 'VERGI\'S LADY'], ['LADY OF VERGI']).   % fr « Chastelaine » : a decider

% § 7.1, « Etendue » : les oeuvres litteraires recoivent les formes de leurs mots cles (alternant : ni exige ni interdit)
oeuvre_attendue('83(BYRON, Bride of Abydos)', ['BRIDE OF ABYDOS'], []).                    % fr « Fiancée » : a decider
oeuvre_attendue('83(MACPHERSON, Poems of Ossian)', ['POEMS OF OSSIAN'], ['POEMES D\'OSSIAN']).
oeuvre_attendue('83(SWIFT, Gulliver\'s Travels)', ['GULLIVER\'S TRAVELS'], ['VOYAGES DE GULLIVER']).
oeuvre_attendue('83(TENNYSON, Lady of Shalott)', ['LADY OF SHALOTT'], ['DAME DE SHALOTT']).

% A DECIDER : § 7 exige « la meme relation (tete R, ou sa traduction au sens du § 6 : meme synset WordNet/WOLF) ». Dans WOLF, « dame »
% traduit LADY et « mariée » traduit BRIDE, mais ni « châtelaine » / « chastelaine » ni « fiancée ». Ces deux mots cles fr d'Iconclass
% ne sont donc pas des formes au sens strict (permis, pas exiges par les autres groupes) ; le groupe rp_v3_a_decider_relation les demande.
non_tranche('CHASTELAINE DE VERGI').
non_tranche('FIANCEE D\'ABYDOS').

% les tetes : leurs descendants recoivent leurs formes (§ 7, « comme elles recoivent Kn aujourd'hui »)
tete('11I62(NOAH\'S SONS)'). tete('98C(DION\'S WIFE)'). tete('98C(HASDRUBAL\'S WIFE)'). tete('11H(MARTYRS OF MAROC)').
tete('11H(MARTYRS OF GORKUM)'). tete('11H(MARTYRS OF SEBASTE, FORTY)').
tete('95B(ORION\'S DAUGHTERS)'). tete('95B(PANDAREUS\' DAUGHTERS)'). tete('95B(CECROPS\' DAUGHTERS)').
tete('95B(PROETUS\' DAUGHTERS)').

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
prerequis('82AA(LADY OF VERGI)', en, 'Lady of Vergi').
prerequis('82AA(LADY OF VERGI)', fr, 'Chastelaine de Vergi (la)').
prerequis('83(BYRON, Bride of Abydos)', en, 'Bride of Abydos').
prerequis('83(BYRON, Bride of Abydos)', fr, 'Fiancée d\'Abydos (la)').
prerequis('83(MACPHERSON, Poems of Ossian)', en, 'Poems of Ossian').
prerequis('83(MACPHERSON, Poems of Ossian)', fr, 'Poèmes d\'Ossian').
prerequis('83(SWIFT, Gulliver\'s Travels)', en, 'Gulliver\'s Travels').
prerequis('83(SWIFT, Gulliver\'s Travels)', fr, 'Voyages de Gulliver (les)').
prerequis('83(TENNYSON, Lady of Shalott)', en, 'Lady of Shalott').
prerequis('83(TENNYSON, Lady of Shalott)', fr, 'Dame de Shalott (la)').

% les tetes 95B ne portent pas elles-memes le mot cle fr « filles de … » : leur forme fr vient des descendantes (§ 7.1)
sans_mot_cle_propre('95B(ORION\'S DAUGHTERS)', fr, 'filles d\'Orion').
sans_mot_cle_propre('95B(PANDAREUS\' DAUGHTERS)', fr, 'filles de Pandaréus').
sans_mot_cle_propre('95B(CECROPS\' DAUGHTERS)', fr, 'filles de Cécrops').
sans_mot_cle_propre('95B(PROETUS\' DAUGHTERS)', fr, 'filles de Protée').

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

% Divergence d'analyseur déclarée (D18 bis ; test_rp_impl.pl, attendu_stanza/3) : sur une base AVANT lue par Stanza, la liste
% de main de 11H(MARTYRS OF MAROC) est MARTYRS DU MAROC, MARTYRS OF MAROC : elle ne porte pas la clé de X. L'analyseur est
% celui que la base AVANT inscrit (libelles_lus.pl, analyseur_des_libelles/1), reconnu comme dans test_rp_impl.pl : absent,
% répété ou inconnu : erreur, aucun repli. Le fichier est lu sans être chargé comme module.
:- dynamic fait_analyseur_avant/1, analyseur_avant_lu/1.
analyseur_avant(Nom) :-
    (   analyseur_avant_lu(Nom0) -> true
    ;   dossier(avant, B), directory_file_path(B, 'libelles_lus.pl', P),
        retractall(fait_analyseur_avant(_)), lire_termes(P, noter_analyseur_avant),
        (   findall(A, fait_analyseur_avant(A), [A1]) -> true ; existence_error(analyseur_des_libelles, P) ),
        (   nom_d_analyseur(A1, Nom0) -> true ; domain_error(analyseur_des_libelles, A1) ),
        assertz(analyseur_avant_lu(Nom0))
    ),
    Nom = Nom0.
noter_analyseur_avant(T) :- ( T = analyseur_des_libelles(A) -> assertz(fait_analyseur_avant(A)) ; true ).
nom_d_analyseur(A, udpipe1) :- A == udpipe1.
nom_d_analyseur(A, stanza) :- nonvar(A), A = stanza(V, Ms), atom(V), is_list(Ms), Ms \== [].

cle_de_x_absente_avant('MARTYRS OF MAROC') :- analyseur_avant(Analyseur), Analyseur == stanza.

% ================================================================================================================================
:- begin_tests(rp_v3_preconditions, [condition(deux_bases), setup(charger)]).
test(mot_cle_present, [forall(prerequis(N, L, M))]) :- assertion(iconclass:mot_cle(N, L, M)).
test(tete_sans_mot_cle_propre, [forall(sans_mot_cle_propre(N, L, M))]) :- assertion(\+ iconclass:mot_cle(N, L, M)).
% non vide : avant R-P, les listes de la table portaient la cle de X que la v2 retire
test(avant_porte_x, [forall(attendu(N, _, _))]) :-
    nom_de_code(N, Kn), nom_rp(Kn, Xs, _),
    (   memberchk(Kn, ['MARTYRS OF GORKUM', 'MARTYRS OF SEBASTE, FORTY', 'LADY OF VERGI']) -> true      % aucune cle de X avant
    ;   liste_de_noms(avant, N, en, Ks), intersection(Ks, Xs, I),
        (   cle_de_x_absente_avant(Kn) -> assertion(I == []) ; assertion(I \== []) ) ).
test(avant_sans_forme_nouvelle) :-
    forall(member(K, ['SONS OF NOAH', 'FILS DE NOE', 'WIFE OF DION', 'FEMME DE DION', 'MARTYRS DU MAROC', 'NOAH\'S SONS']),
           assertion(\+ cle_lexique(avant, K))).
:- end_tests(rp_v3_preconditions).

montrer(Xs) :- ( Xs == [] -> true ; length(Xs, N), length(P0, 12), ( append(P0, _, Xs) -> P = P0 ; P = Xs ),
                 format(user_error, "~w cas, dont ~q~n", [N, P]) ).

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
                                             % v3 : « PROETUS… »-fr-'FILLES DE PROTEE' (admise par le § 7.1) ; a sa place :
                                             'PROETUS\' DAUGHTERS'-en-'FILLES DE PROTEE',
                                             'PROETUS\' DAUGHTERS'-fr-'FILLES DE PROMETHEE',
                                             'SHAKESPEARE, THE MERCHANT OF VENICE'-en-'VENICE\'S SHAKESPEARE, THE MERCHANT',
                                             'FILIPPO\'S SON'-fr-'FILS DE PHILIPPE' ]))]) :-
    assertion(\+ permis(Kn, L, K)).
% positif : les formes que le § 7.1 admet
test(filtre_admet, [forall(member(Kn-L-K, [ 'NOAH\'S SONS'-fr-'FILS DE NOE', 'PROETUS\' DAUGHTERS'-fr-'FILLES DE PROTEE',
                                             'ORION\'S DAUGHTERS'-fr-'FILLES D\'ORION', 'NOAH\'S SONS'-en-'SONS OF NOAH' ]))]) :-
    assertion(permis(Kn, L, K)).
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
% exacte : retrait de X et ajout des formes, rien d'autre
test(exacte_en, [forall(attendu(N, En, _))]) :- exacte(N, en, En).
test(exacte_fr, [forall(( attendu(N, _, Fr), N \== '82AA(LADY OF VERGI)' ))]) :- exacte(N, fr, Fr).
% 82AA fr : la liste d'avant, plus au besoin la seule forme non tranchee
test(vergi_fr_rien_d_autre) :- N = '82AA(LADY OF VERGI)', liste_de_noms(avant, N, fr, A), liste_de_noms(nouvelle, N, fr, B),
    subtract(A, B, P), assertion(P == []), subtract(B, A, Aj), assertion(subset(Aj, ['CHASTELAINE DE VERGI'])).
% (anciens rp_v3_a_decider_listes, tranches par le § 7.1)
test(fils_de_noe_liste) :- exacte('11I62(NOAH\'S SONS)', fr, ['NOAH\'S SONS', 'FILS DE NOE']).
test(tete_orion_filles) :- contient_formes('95B(ORION\'S DAUGHTERS)', fr, ['FILLES D\'ORION']).
% § 7.1 « Etendue » : les oeuvres litteraires recoivent les formes ; X seul n'y est pas
test(oeuvres_en, [forall(oeuvre_attendue(N, En, _))]) :- contient_formes(N, en, En), sans_x(nouvelle, N, en).
test(oeuvres_fr, [forall(oeuvre_attendue(N, _, Fr))]) :- contient_formes(N, fr, Fr), sans_x(nouvelle, N, fr).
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
% § 7.1 « Formes partagees par les notations du meme nom » et § 7 « R-P3 », « Alternance » : propriete generale, sur TOUS les noms ou
% R-P s'applique et TOUTES les notations qui portent ce nom (aucun exemple choisi).
forme_du_nom(Kn, L, F) :-
    nom_rp(Kn, _, _), member(L, [en, fr]),
    findall(K, ( mot_cle_du_nom(Kn, L, K), K \== Kn, source_relationnelle(Kn, L, K), \+ non_tranche(K) ), Ks0),
    sort(Ks0, Ks), member(F, Ks).
% les attestations anglaises qui demandent un alternant : Kn (hors nom a virgule, § 7.1) et les mots cles en des noms non litteraires
a_alterner(Kn, K) :- nom_rp(Kn, _, _), \+ sub_atom(Kn, _, _, _, ', '), forme(Kn, Lien, _, _), memberchk(Lien, [genitif, of]), K = Kn.
a_alterner(Kn, K) :- nom_rp(Kn, _, _), \+ oeuvre(Kn), forme_du_nom(Kn, en, K).
alternants_de(K, As) :- findall(A, alternance(K, A), As0), sort(As0, As).
listes_du_nom(Kn, N, L, Ks) :- def_rp(nouvelle, N, L, _), nom_de_code(N, Kn), liste_de_noms(nouvelle, N, L, Ks).
listes_d_avant(Kn, N, L) :- def_rp(avant, N, L, _), nom_de_code(N, Kn), liste_de_noms(avant, N, L, _).

:- begin_tests(rp_v3_partage, [condition(deux_bases), setup(charger)]).
% non vide : 14 noms ont au moins un mot cle fr qui est une forme (releve dans iconclass.pl : NOAH, DION, HASDRUBAL, FILIPPO, MAROC,
% GORKUM, SEBASTE, ORION, PANDAREUS, CECROPS, PROETUS, OSSIAN, GULLIVER, SHALOTT), dont les trois du § 7.1
test(non_vide) :-
    findall(Kn, forme_du_nom(Kn, fr, _), Kns0), sort(Kns0, Kns), length(Kns, Nb), assertion(Nb == 14),
    assertion(once(forme_du_nom('NOAH\'S SONS', fr, 'FILS DE NOE'))),
    assertion(once(forme_du_nom('PROETUS\' DAUGHTERS', fr, 'FILLES DE PROTEE'))),
    assertion(once(forme_du_nom('ORION\'S DAUGHTERS', fr, 'FILLES D\'ORION'))).
test(formes_dans_toutes_les_listes) :-
    findall(N-L-F, ( forme_du_nom(Kn, L, F), listes_du_nom(Kn, N, L, Ks), \+ memberchk(F, Ks) ), Ms0),
    sort(Ms0, Ms), montrer(Ms), length(Ms, Nb), assertion(Nb == 0).
test(alternant_dans_toutes_les_listes_en) :-
    findall(N-K, ( a_alterner(Kn, K), alternants_de(K, As), listes_du_nom(Kn, N, en, Ks),
                   \+ ( member(A, As), memberchk(A, Ks) ) ), Ms0),
    sort(Ms0, Ms), montrer(Ms), length(Ms, Nb), assertion(Nb == 0).
% limite : la liste ne disparait pas (sinon les deux tests precedents seraient vrais a vide)
test(listes_non_disparues) :-
    findall(N-L, ( nom_rp(Kn, _, _), listes_d_avant(Kn, N, L), \+ listes_du_nom(Kn, N, L, _) ), Ms), assertion(Ms == []).
% negatif : une forme d'un nom ne passe pas aux listes d'un autre nom
test(pas_de_forme_d_un_autre_nom) :-
    findall(N-L-F, ( forme_du_nom(Kn, L, F), listes_du_nom(Kn2, N, L, Ks), Kn2 \== Kn,
                     \+ sub_atom(N, _, _, _, Kn), memberchk(F, Ks) ), Ms0),
    sort(Ms0, Ms), montrer(Ms), assertion(Ms == []).
% § 7.1 « un nom Auteur, Titre ne recoit pas d'alternant » : aucune cle ajoutee d'une oeuvre n'est un genitif bati sur le nom entier
test(oeuvre_sans_alternant_du_nom) :-
    findall(N-K, ( listes_du_nom(Kn, N, L, Ks), oeuvre(Kn),
                   ( liste_de_noms(avant, N, L, A) -> true ; A = [] ),
                   member(K, Ks), \+ memberchk(K, A), K \== Kn,
                   member(Auteur, ['BYRON', 'MACPHERSON', 'SHAKESPEARE', 'SWIFT', 'TENNYSON']), sub_atom(K, _, _, _, Auteur) ), Ms),
    assertion(Ms == []).
:- end_tests(rp_v3_partage).

% ================================================================================================================================
% § 7 « Lexique des noms joints. Ces formes entrent dans noms_joints_index comme une source de plus »
:- begin_tests(rp_v3_lexique, [condition(deux_bases), setup(charger)]).
test(formes, [forall(( attendu(_, En, Fr), append(En, Fr, Fs0), sort(Fs0, Fs), member(K, Fs) ))]) :-
    assertion(cle_lexique(nouvelle, K)).
% (ancien rp_v3_a_decider_listes, tranche par le § 7.1)
test(fils_de_noe_lexique) :- cle_lexique(nouvelle, 'FILS DE NOE').
% propriete generale : toute forme d'un nom (partagee, § 7.1) et l'alternant de chaque attestation anglaise sont au lexique
test(formes_partagees) :-
    findall(F, ( forme_du_nom(_, _, F), \+ cle_lexique(nouvelle, F) ), Ms0), sort(Ms0, Ms), montrer(Ms), assertion(Ms == []).
test(alternants) :-
    findall(K, ( a_alterner(_, K), alternants_de(K, As), \+ ( member(A, As), cle_lexique(nouvelle, A) ) ), Ms0),
    sort(Ms0, Ms), montrer(Ms), assertion(Ms == []).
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
% TRANCHE (orchestrateur, 25/12, § 7.1) : la meme relation se juge par WordNet/WOLF (§ 6). CHASTELAINE n'y traduit pas
% LADY, ni FIANCEE BRIDE : ces formes ne sont pas ajoutees (gain manque declare, pas un recul).
:- begin_tests(rp_v3_a_decider_relation, [condition(deux_bases), setup(charger)]).
test(chastelaine_de_vergi) :- liste_de_noms(nouvelle, '82AA(LADY OF VERGI)', fr, Ks), \+ memberchk('CHASTELAINE DE VERGI', Ks).
test(fiancee_d_abydos) :- liste_de_noms(nouvelle, '83(BYRON, Bride of Abydos)', fr, Ks), \+ memberchk('FIANCEE D\'ABYDOS', Ks).
:- end_tests(rp_v3_a_decider_relation).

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

% la notation est rendue, conditionnelle et jamais certifiee (D1c § 10, D-R2)
code_conditionnel(Texte, Langue, N, Code) :-
    document(Texte, Langue, Doc),
    (   code_de(Doc, N, Code) -> true
    ;   findall(M, code_de(Doc, M, _), Ms), format(user_error, "« ~w » : ~w absent (~q)~n", [Texte, N, Ms]), fail ),
    assertion(Code.satisfaction.statut == "conditionnel"),
    assertion(Code.exploitabilite.exploitable == false),
    forall(member(P, Code.satisfaction.preuves), assertion(P.certification.positive == false)).

% la cle d'une hypothese de designation par le nom, dans une preuve
cle_designee(P, K) :-
    member(H, P.hypotheses), H.nature == "designation", term_string(designation_supposee(_, K, _), H.contenu).
% l'hypothese relationnelle (D-R1) d'une preuve, avec les cles de la notation
cles_relationnelles_de(P, Ks) :-
    member(H, P.hypotheses), H.nature == "designation",
    term_string(designation_relationnelle_supposee(_, _, _, Ks), H.contenu).
preuve_relationnelle(P) :- once(cles_relationnelles_de(P, _)).
% (hors des assertion/1 : SWI y hisse les acces pointes avant la liaison de la preuve)
preuve_acceptee(P) :- V = P.verificateur, V == "accepte".
% une preuve d'un code de la notation N (ou descendante) qui designe par la cle K hors de la branche
designe_hors_branche(Doc, N, K) :-
    member(Code, Doc.codes), atom_string(M, Code.notation), atom_concat(N, _, M),
    member(P, Code.satisfaction.preuves), cle_designee(P, K), \+ preuve_relationnelle(P).

% lue par la jonction (§ 9) : au moins une preuve designe par une des formes jointes. Une autre cle (le possesseur) n'est admise
% que dans une preuve qui passe par la branche (§ 10 (a), N6 ; hypothese ordinaire du nom du possesseur, D-R1)
trouve(Texte, Langue, N, Formes) :-
    code_conditionnel(Texte, Langue, N, Code),
    Preuves = Code.satisfaction.preuves,
    assertion(( member(P0, Preuves), cle_designee(P0, K0), memberchk(K0, Formes) )),
    forall(( member(P, Preuves), cle_designee(P, K), \+ memberchk(K, Formes) ), assertion(preuve_relationnelle(P))).

% forme que la jonction ne lit pas (non contigue, ou d'une autre langue) : par la branche, et par elle seule ; aucune designation
% sur un nom relationnel joint ; preuve acceptee par le verificateur
trouve_rel(Texte, Langue, N, Formes) :-
    code_conditionnel(Texte, Langue, N, Code),
    Preuves = Code.satisfaction.preuves,
    assertion(( member(P0, Preuves), cles_relationnelles_de(P0, Ks), once(( member(K0, Ks), memberchk(K0, Formes) )),
                preuve_acceptee(P0) )),
    forall(member(P, Preuves), assertion(preuve_relationnelle(P))),
    assertion(\+ ( member(P1, Preuves), cle_designee(P1, K1), memberchk(K1, Formes) )).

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
% (anciens rp_v3_a_decider_texte, tranches par le § 7.1)
test(les_fils_de_noe) :- trouve('Les fils de Noé.', fr, '11I62(NOAH\'S SONS)', ['FILS DE NOE']).
test(les_filles_d_orion) :- trouve('Les filles d\'Orion.', fr, '95B(ORION\'S DAUGHTERS)', ['FILLES D\'ORION']).
% § 7.1, limite declaree : la traduction fautive d'Iconclass passe telle quelle, le code reste conditionnel
test(les_filles_de_protee) :- trouve('Les filles de Protée.', fr, '95B(PROETUS\' DAUGHTERS)', ['FILLES DE PROTEE']).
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
presentation(fr, '11I62(NOAH\'S SONS)', 'Fils de Noé', 'Les fils de Noé', ['FILS DE NOE']).
presentation(fr, '95B(ORION\'S DAUGHTERS)', 'Filles d\'Orion', 'Les filles d\'Orion', ['FILLES D\'ORION']).
presentation(fr, '95B(PROETUS\' DAUGHTERS)', 'Filles de Protée', 'Les filles de Protée', ['FILLES DE PROTEE']).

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

% § 9, « Hors lot » : les formes sans determinant ni genitif restent atteignables par la jonction, mais pas par la branche
% (P-5). Chaque forme nue a un jumeau determine, ou la branche donne une preuve (« un chemin de plus », § 9) : l'absence de la
% branche sur la forme nue n'est pas jugee seule.
nue_et_jumeau('wife of Dion.', 'the wife of Dion.', en, '98C(DION\'S WIFE)', ['WIFE OF DION', 'DION\'S WIFE']).
nue_et_jumeau('wife of Hasdrubal.', 'Hasdrubal\'s wife.', en, '98C(HASDRUBAL\'S WIFE)', ['WIFE OF HASDRUBAL', 'HASDRUBAL\'S WIFE']).
nue_et_jumeau('Femme de Dion.', 'La femme de Dion.', fr, '98C(DION\'S WIFE)', ['FEMME DE DION']).
nue_et_jumeau('Femme d\'Hasdrubal.', 'La femme d\'Hasdrubal.', fr, '98C(HASDRUBAL\'S WIFE)', ['FEMME D\'HASDRUBAL']).
nue_et_jumeau('Fils de Filippe.', 'Le fils de Filippe.', fr, '82A(FILIPPO\'S SON)', ['FILS DE FILIPPE']).
nue_et_jumeau('Martyrs du Maroc.', 'Les martyrs du Maroc.', fr, '11H(MARTYRS OF MAROC)', ['MARTYRS DU MAROC', 'MARTYRS OF MAROC']).
nue_et_jumeau('Fils de Noé.', 'Les fils de Noé.', fr, '11I62(NOAH\'S SONS)', ['FILS DE NOE']).
nue_et_jumeau('Filles d\'Orion.', 'Les filles d\'Orion.', fr, '95B(ORION\'S DAUGHTERS)', ['FILLES D\'ORION']).
nue_et_jumeau('Filles de Protée.', 'Les filles de Protée.', fr, '95B(PROETUS\' DAUGHTERS)', ['FILLES DE PROTEE']).

% aucune preuve d'un code de N ne passe par la branche en citant une des formes
pas_par_la_branche(Texte, Langue, N, Formes) :-
    document(Texte, Langue, Doc),
    findall(M-Ks, ( code_de(Doc, M, Code), atom_concat(N, _, M), member(P, Code.satisfaction.preuves),
                    cles_relationnelles_de(P, Ks), once(( member(K, Ks), memberchk(K, Formes) )) ), Bs),
    ( Bs == [] -> true ; format(user_error, "« ~w » : preuves par la branche ~q~n", [Texte, Bs]), fail ).
% une preuve acceptee passe par la branche et cite une des formes de la notation
par_la_branche(Texte, Langue, N, Formes) :-
    code_conditionnel(Texte, Langue, N, Code),
    Preuves = Code.satisfaction.preuves,
    assertion(( member(P0, Preuves), cles_relationnelles_de(P0, Ks), once(( member(K0, Ks), memberchk(K0, Formes) )),
                preuve_acceptee(P0) )).

:- begin_tests(rp_v3_sans_determinant, [condition(base_donnee)]).
test(forme_nue_par_la_jonction_seule, [forall(nue_et_jumeau(Nue, _, L, N, F))]) :-
    trouve(Nue, L, N, F), pas_par_la_branche(Nue, L, N, F).
test(jumeau_determine_aussi_par_la_branche, [forall(nue_et_jumeau(_, Det, L, N, F))]) :-
    trouve(Det, L, N, F), par_la_branche(Det, L, N, F).
:- end_tests(rp_v3_sans_determinant).

% ================================================================================================================================
% § 7.1, « Limites declarees » et « Jonction additive »
% ================================================================================================================================
% un referent nomme par la cle K seule : une hypothese de designation sur K, quel que soit le code qui la porte (conditionnel)
designe_par(Doc, K, N) :-
    member(Code, Doc.codes), member(H, Code.hypotheses), H.nature == "designation",
    term_string(designation_supposee(_, K, _), H.contenu), atom_string(N, Code.notation).

conditionnel(Doc, N) :- once(code_de(Doc, N, Code)), Statut = Code.satisfaction.statut, assertion(Statut == "conditionnel").

:- begin_tests(rp_v3_limites, [condition(base_donnee)]).
% « Une forme non contigue (« Noah's three sons ») n'est pas jointe. » Toujours vrai pour la jonction ; la branche leve la limite
% (§ 8 Q-1 : le numeral n'ecarte pas une tete definie ; § 10 : test positif).
test(noah_s_three_sons_non_joint) :-
    trouve_rel('Noah\'s three sons.', en, '11I62(NOAH\'S SONS)', ['NOAH\'S SONS', 'SONS OF NOAH']),
    document('Noah\'s three sons.', en, Doc),
    assertion(\+ ( member(K, ['NOAH\'S SONS', 'SONS OF NOAH']), designe_par(Doc, K, _) )).
% « Jonction additive. [...] le possesseur reste un referent nomme du texte (« Noah's sons building the ark » garde Noah). »
test(nom_joint_trouve) :-
    trouve('Noah\'s sons building the ark.', en, '11I62(NOAH\'S SONS)', ['NOAH\'S SONS', 'SONS OF NOAH']).
test(noah_reste_referent) :-
    document('Noah\'s sons building the ark.', en, Doc),
    findall(N, designe_par(Doc, 'NOAH', N), Ns),
    ( Ns \== [] -> true ; format(user_error, "aucun code ne porte la designation NOAH~n", []), fail ),
    maplist(conditionnel(Doc), Ns).
% negatif : la designation par NOAH seul ne porte jamais le nom joint (X seul ne nomme pas les fils). § 10 (a) : la branche cite
% NOAH dans la description relationnelle ; l'absence s'exige hors d'elle (chemin de la jonction)
test(noah_seul_ne_designe_pas_les_fils) :-
    document('Noah\'s sons building the ark.', en, Doc),
    assertion(once(( code_de(Doc, C0, _), atom_concat('11I62(NOAH\'S SONS)', _, C0) ))),
    assertion(\+ designe_hors_branche(Doc, '11I62(NOAH\'S SONS)', 'NOAH')).
:- end_tests(rp_v3_limites).

% ================================================================================================================================
% § 7.2 (I-P6) « Aucune designation par un nom relationnel quand le nom du possesseur dans le texte est plus long que X. Cela se
% teste de bout en bout. » Le nom ne doit se poursuivre ni apres la suite jointe (mot suivant flat ou compound, ou nom propre
% contigu), ni avant elle dans le cas « X'S R » (mot precedent flat ou compound avec X).
% ================================================================================================================================
% cles_relationnelles(Notation, Cles) : les formes du nom relationnel, dans les deux langues (§ 7, § 7.1)
cles_relationnelles('82A(FILIPPO\'S SON)', ['FILIPPO\'S SON', 'SON OF FILIPPO', 'FILS DE FILIPPE']).
cles_relationnelles('98C(DION\'S WIFE)', ['DION\'S WIFE', 'WIFE OF DION', 'FEMME DE DION']).
cles_relationnelles('98C(HASDRUBAL\'S WIFE)', ['HASDRUBAL\'S WIFE', 'WIFE OF HASDRUBAL', 'FEMME D\'HASDRUBAL']).
cles_relationnelles('11I62(NOAH\'S SONS)', ['NOAH\'S SONS', 'SONS OF NOAH', 'FILS DE NOE']).
cles_relationnelles('95B(ORION\'S DAUGHTERS)', ['ORION\'S DAUGHTERS', 'DAUGHTERS OF ORION', 'FILLES D\'ORION']).

% negatif : ni la notation (ni ses descendantes), ni aucune designation par une forme relationnelle. lire_commande/3 exige un
% document complet et sans erreur : l'absence ne vient pas d'une panne.
nom_non_coupe(Texte, Langue, N) :-
    sans_notation(Texte, Langue, N),
    document(Texte, Langue, Doc),
    cles_relationnelles(N, Cles),
    findall(K-M, ( member(K, Cles), designe_par(Doc, K, M) ), Ds1),
    % ni par la branche (second chemin, § 9) : aucune hypothese relationnelle citant ces formes
    findall(branche-M, ( code_de(Doc, M, Code), member(P, Code.satisfaction.preuves), cles_relationnelles_de(P, Ks),
                         once(( member(K, Ks), memberchk(K, Cles) )) ), Ds2),
    append(Ds1, Ds2, Ds),
    ( Ds == [] -> true ; format(user_error, "« ~w » : designations relationnelles ~q~n", [Texte, Ds]), fail ).

% negatif_v32(Texte, Langue, Notation) : le nom se poursuit APRES la suite jointe
negatif_v32('A portrait of the son of Filippo Lippi.', en, '82A(FILIPPO\'S SON)').
negatif_v32('The wife of Dion Boucicault.', en, '98C(DION\'S WIFE)').
negatif_v32('La femme de Dion Cassius.', fr, '98C(DION\'S WIFE)').
negatif_v32('The sons of Noah Webster.', en, '11I62(NOAH\'S SONS)').
negatif_v32('The daughters of Orion Smith.', en, '95B(ORION\'S DAUGHTERS)').
negatif_v32('Les filles d\'Orion Dupont.', fr, '95B(ORION\'S DAUGHTERS)').
% « X'S R » : le nom commence AVANT la suite jointe (§ 7.2, « ni avant elle »)
negatif_v32('John Noah\'s sons.', en, '11I62(NOAH\'S SONS)').
negatif_v32('A portrait of Giovanni Filippo\'s son.', en, '82A(FILIPPO\'S SON)').

% controles positifs : le meme texte sans la suite du nom designe la notation (les negatifs ne passent pas par une panne)
positif_v32('A portrait of Filippo\'s son.', en, '82A(FILIPPO\'S SON)').
positif_v32('The sons of Noah.', en, '11I62(NOAH\'S SONS)').
positif_v32('La femme de Dion.', fr, '98C(DION\'S WIFE)').
positif_v32('Les filles d\'Orion.', fr, '95B(ORION\'S DAUGHTERS)').
positif_v32('A portrait of the son of Filippo.', en, '82A(FILIPPO\'S SON)').
positif_v32('The wife of Dion.', en, '98C(DION\'S WIFE)').
positif_v32('The daughters of Orion.', en, '95B(ORION\'S DAUGHTERS)').
positif_v32('Noah\'s sons.', en, '11I62(NOAH\'S SONS)').

% cas limites : un autre nom propre ou un autre mot dans le texte, qui ne poursuit pas le nom du possesseur (ni contigu, ni flat,
% ni compound) ; la designation doit rester
limite_v32('The sons of Noah in Paris.', en, '11I62(NOAH\'S SONS)').
limite_v32('The wife of Dion, in Rome.', en, '98C(DION\'S WIFE)').
limite_v32('Les filles d\'Orion à Paris.', fr, '95B(ORION\'S DAUGHTERS)').
limite_v32('The sons of Noah building the ark.', en, '11I62(NOAH\'S SONS)').
limite_v32('A portrait of Mary and Filippo\'s son.', en, '82A(FILIPPO\'S SON)').

trouve_relationnel(Texte, Langue, N) :- cles_relationnelles(N, Cles), trouve(Texte, Langue, N, Cles).

% generateur (I-P6 est une propriete generale) : gabarit_v32(Ou, Langue, Suite, Notation) ; Ou dit de quel cote le nom se poursuit
gabarit_v32(apres, en, 'The son of Filippo', '82A(FILIPPO\'S SON)').
gabarit_v32(apres, en, 'The sons of Noah', '11I62(NOAH\'S SONS)').
gabarit_v32(apres, en, 'The wife of Dion', '98C(DION\'S WIFE)').
gabarit_v32(apres, en, 'The wife of Hasdrubal', '98C(HASDRUBAL\'S WIFE)').
gabarit_v32(apres, en, 'The daughters of Orion', '95B(ORION\'S DAUGHTERS)').
gabarit_v32(apres, fr, 'Le fils de Filippe', '82A(FILIPPO\'S SON)').
gabarit_v32(apres, fr, 'Les fils de Noé', '11I62(NOAH\'S SONS)').
gabarit_v32(apres, fr, 'La femme de Dion', '98C(DION\'S WIFE)').
gabarit_v32(apres, fr, 'La femme d\'Hasdrubal', '98C(HASDRUBAL\'S WIFE)').
gabarit_v32(apres, fr, 'Les filles d\'Orion', '95B(ORION\'S DAUGHTERS)').
gabarit_v32(avant, en, 'Filippo\'s son', '82A(FILIPPO\'S SON)').
gabarit_v32(avant, en, 'Noah\'s sons', '11I62(NOAH\'S SONS)').
gabarit_v32(avant, en, 'Dion\'s wife', '98C(DION\'S WIFE)').
gabarit_v32(avant, en, 'Orion\'s daughters', '95B(ORION\'S DAUGHTERS)').

% noms ajoutes : donnees de test seulement (le § 7.2 exclut toute liste de noms de la regle, pas des essais)
autre_nom(apres, ['Lippi', 'Boucicault', 'Cassius', 'Webster', 'Smith', 'Dupont', 'Martin', 'Durand', 'Barca', 'Taylor']).
autre_nom(avant, ['John', 'Giovanni', 'Mary', 'Paul', 'Anna', 'Peter']).

texte_long(apres, S, Nom, T) :- atomic_list_concat([S, ' ', Nom, '.'], T).
texte_long(avant, S, Nom, T) :- atomic_list_concat([Nom, ' ', S, '.'], T).

% chaque cas : le texte au nom plus long ne designe pas ; le jumeau sans le nom ajoute designe
jouer_v32(Graine, Nb) :-
    set_random(seed(Graine)),
    findall(g(O, L, S, N), gabarit_v32(O, L, S, N), Gs), random_permutation(Gs, Q), length(Q, Max),
    Nb1 is min(Nb, Max), length(Tires, Nb1), append(Tires, _, Q),
    findall(Long-N-Ou,
            ( member(g(O, L, S, N), Tires), autre_nom(O, Noms), random_member(Nom, Noms), texte_long(O, S, Nom, Long),
              atom_concat(S, '.', Court),
              ( \+ catch(nom_non_coupe(Long, L, N), _, fail), Ou = nom_long
              ; \+ catch(trouve_relationnel(Court, L, N), _, fail), Ou = jumeau(Court) ) ),
            Echecs),
    format(user_error, "graine ~w : ~w cas, echecs ~q~n", [Graine, Nb1, Echecs]),
    assertion(Echecs == []).
nombre_de_cas_v32(N) :- ( getenv('OEDIPAMAAS_CAS_RP_V32', A), atom_number(A, N) -> true ; N = 4 ).

:- begin_tests(rp_v32_nom_complet, [condition(base_donnee)]).
test(nom_plus_long, [forall(negatif_v32(T, L, N))]) :- nom_non_coupe(T, L, N).
test(nom_exact, [forall(positif_v32(T, L, N))]) :- trouve_relationnel(T, L, N).
test(nom_non_poursuivi, [forall(limite_v32(T, L, N))]) :- trouve_relationnel(T, L, N).
test(graine_fixee) :- nombre_de_cas_v32(N), jouer_v32(20261226, N).
test(graine_variable) :-
    ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G) -> true ; get_time(T), G is truncate(T) mod 1000000000 ),
    format(user_error, "OEDIPAMAAS_GRAINE=~w~n", [G]), nombre_de_cas_v32(N), jouer_v32(G, N).
:- end_tests(rp_v32_nom_complet).

% ================================================================================================================================
% § 7.2, « Pertes declarees » : ces textes parlent bien des fils de Noe, mais ni la jonction ni la branche ne les lisent. Ils
% etaient trouves sur main par le seul X (« NOAH »), donc par le mauvais chemin ; ils relevent de la designation relationnelle
% generale (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md). Ces tests CONSTATENT la limite : ils ne disent pas que l'absence est
% le resultat souhaitable. Le jour ou la designation relationnelle generale est implementee, c'est la specification qui change
% d'abord, puis ces attendus.
% ================================================================================================================================
perte_declaree('Ham, son of Noah.', en).                  % singulier en apposition : « SON OF NOAH » n'est pas une forme
perte_declaree('Noah\'s son Ham.', en).                   % singulier au genitif : « NOAH'S SON » n'est pas une forme
% « Noah's three sons. » (§ 7.1) et « Les fils de Noah. » (forme mixte) ne sont plus des pertes : la branche les leve (§ 10),
% voir les tests perte_levee_*

:- begin_tests(rp_v32_pertes_declarees, [condition(base_donnee)]).
test(non_trouve, [forall(perte_declaree(T, L))]) :- nom_non_coupe(T, L, '11I62(NOAH\'S SONS)').
% la jonction ne les lit pas : par la branche seule
test(perte_levee_trois_fils) :-
    cles_relationnelles('11I62(NOAH\'S SONS)', C), trouve_rel('Noah\'s three sons.', en, '11I62(NOAH\'S SONS)', C).
test(perte_levee_les_fils_de_noah) :-
    cles_relationnelles('11I62(NOAH\'S SONS)', C), trouve_rel('Les fils de Noah.', fr, '11I62(NOAH\'S SONS)', C).
% controle : les formes contigues et de la langue du texte, elles, sont lues
test(temoin, [forall(member(T-L, ['The sons of Noah.'-en, 'Les fils de Noé.'-fr]))]) :-
    trouve_relationnel(T, L, '11I62(NOAH\'S SONS)').
:- end_tests(rp_v32_pertes_declarees).
