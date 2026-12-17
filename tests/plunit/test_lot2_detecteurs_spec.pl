/*  TESTS DE SPÉCIFICATION du lot 2 (chantier A) : les détecteurs C15 à C19 des pertes démontrées que C1 à C14 laissent passer.

    SPÉCIFICATION. SPEC_LOT2_DETECTEURS.md (copie de référence : /home/user/donnees/etudes/compilation_A_1412/lot2_detecteurs/, SHA-256
    1a233bd67d07dc42a67a1479ae98435780457c660f1e0a319df159f53519b2d3), citée par « § n », « C15 » à « C19 », « C-1 » ; les exemples et les
    contre-exemples viennent du DIAGNOSTIC (lot1_adjudication/motifs_masques/jugement/DIAGNOSTIC.md), de verdicts.tsv et de
    retenus_conditions.tsv du même dossier. Les attendus viennent de ces textes et de rien d'autre : ni du code testé, ni de ses sorties.
    Le code n'a servi qu'à lire des interfaces (compiler_avec_voisins/3, libelles_lus:partie/7, forme des raisons).

    LES RAISONS (§ 2) : C15 negation_de_modificateur/1, C16 genitif_lu_comme_identite/2, C17 absolue_lue_comme_apposition/2,
    C18 repere_temporel_perdu/1, C19 adversaire_mal_rattache/2. Une ligne qui porte une raison n'est pas `compilee` (§ 1).
    Le canal testé est compiler_avec_voisins/3 : « avec C8, C9 et C14 » (§ 1).

    CE QUE LE FICHIER TIENT
      lot2_raisons_declarees      (sans base) une raison de détecteur n'est pas une note.
      lot2_spec_reel              (base) les exemples du diagnostic, ligne par ligne : positifs (73G47, 11H(MARK)61, 33C43, 71Z21...) et
                                  négatifs (« ordre du Carmel », « Psammétique, roi d'Égypte », 71F215 contre C19, « before » spatiaux...).
      lot2_spec_reel_tsv          (base, TSV) les 183 lignes de retenus_conditions.tsv (source toutes_compilee) : partielle, raison nommée,
                                  arguments cohérents avec Q_s ; les comptes du TSV sont ceux du § 2 (N 90, G 76, A 2, T 10, C 5).
      lot2_synthetiques           (base) des lectures écrites à la main (partie/7 remplacée le temps du test) : un positif, un négatif et un cas
                                  limite par condition ; couples métamorphiques (même lecture, un seul trait changé).
      lot2_generateurs            (base) quatre générateurs à graine (C15, C16, C17, C18) ; l'attendu est la condition de la spécification,
                                  écrite ici (formule fermée pour C16, C17 ; définition sur la lecture et Q_s pour C15, C18).
      lot2_c1_et_stabilite        (base) C-1 : une ligne déjà partielle reçoit aussi la raison ; la compilation est déterministe.
      lot2_oracle_diagnostic      (base, OEDIPAMAAS_INDEX_AVANT_LOT2) l'oracle écrit ici d'après § 2 retient, sur l'index d'AVANT, les lignes du
                                  diagnostic : il valide les tests de l'index complet avant de s'en servir.
      lot2_avant_apres_reduit     (base, OEDIPAMAAS_INDEX_AVANT_LOT2) Q_s, Q_n, type et famille des lignes du diagnostic égaux à ceux de l'index
                                  d'avant, aucune ligne partielle ne devient compilee.
      lot2_index_complet          (OEDIPAMAAS_INDEX_AVANT_LOT2 et OEDIPAMAAS_INDEX_APRES_LOT2, base) l'invariant sur toutes les lignes, les comptes
                                  par détecteur, l'égalité avec le TSV et avec l'oracle écrit ici.
    Un groupe dont la condition est fausse est SAUTÉ AVEC UN AVERTISSEMENT sur la sortie d'erreur (jamais de saut silencieux).

    VARIABLES D'ENVIRONNEMENT : OEDIPAMAAS_BASE ; OEDIPAMAAS_INDEX_AVANT_LOT2 et OEDIPAMAAS_INDEX_APRES_LOT2 (deux requetes_index.pl de la même
    base, avant et après le lot) ; OEDIPAMAAS_RETENUS_LOT2 (retenus_conditions.tsv ; défaut : le dossier de l'étude) ;
    OEDIPAMAAS_GRAINE (graine variable des générateurs ; défaut : tirée de l'horloge et écrite sur la sortie d'erreur ; la graine fixée est 20261216).

    LECTURE DES RÉSULTATS. Un test qui échoue contre l'implémentation est un résultat, pas un test à ajuster (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/libelles_iconclass', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(yall)).

% libelles_lus:partie/7 est remplacée, le temps d'un test, par des lectures écrites à la main : le prédicat doit être dynamique AVANT que la base le charge
:- dynamic libelles_lus:partie/7.
:- dynamic base_chargee/0, memo_tsv/3, memo_index/2, hote_chauffe/0.

% ================================================================================================================================
% La base : conditions, avertissements (jamais de saut silencieux), chargement
% ================================================================================================================================

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    directory_file_path(B, 'libelles_lus.pl', FL), exists_file(FL),
    directory_file_path(B, 'definitions_index.pl', FD), exists_file(FD),
    !.

index_avant(P) :- getenv('OEDIPAMAAS_INDEX_AVANT_LOT2', P), P \== '', exists_file(P).
index_apres(P) :- getenv('OEDIPAMAAS_INDEX_APRES_LOT2', P), P \== '', exists_file(P).
avant_disponible :- base_disponible, index_avant(_), tsv_disponible.
deux_index_disponibles :- base_disponible, index_avant(_), index_apres(_), tsv_disponible.

tsv_chemin(P) :-
    (   getenv('OEDIPAMAAS_RETENUS_LOT2', P0), P0 \== '' -> P = P0
    ;   P = '/home/user/donnees/etudes/compilation_A_1412/lot1_adjudication/motifs_masques/jugement/retenus_conditions.tsv'
    ).
verdicts_chemin(P) :- tsv_chemin(T), file_directory_name(T, D), directory_file_path(D, 'verdicts.tsv', P).
tsv_disponible :- tsv_chemin(P), exists_file(P), verdicts_chemin(V), exists_file(V).
base_et_tsv :- base_disponible, tsv_disponible.

:- initialization(avertir_des_groupes_sautes).
avertir_des_groupes_sautes :-
    (   base_disponible -> true
    ;   format(user_error, "test_lot2_detecteurs_spec : ATTENTION : OEDIPAMAAS_BASE absente ou incomplete (iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl, definitions_index.pl) : les groupes spec_reel, spec_reel_tsv, synthetiques, generateurs, c1_et_stabilite, oracle_diagnostic, avant_apres_reduit et index_complet sont SAUTES~n", []) ),
    (   tsv_disponible -> true
    ;   format(user_error, "test_lot2_detecteurs_spec : ATTENTION : retenus_conditions.tsv / verdicts.tsv absents (OEDIPAMAAS_RETENUS_LOT2) : les groupes spec_reel_tsv, oracle_diagnostic, avant_apres_reduit et index_complet sont SAUTES~n", []) ),
    (   index_avant(_) -> true
    ;   format(user_error, "test_lot2_detecteurs_spec : ATTENTION : OEDIPAMAAS_INDEX_AVANT_LOT2 (requetes_index.pl produit AVANT le lot 2, a la meme base) absente : les groupes oracle_diagnostic, avant_apres_reduit et index_complet sont SAUTES~n", []) ),
    (   ( index_avant(_), index_apres(_) ) -> true
    ;   format(user_error, "test_lot2_detecteurs_spec : ATTENTION : OEDIPAMAAS_INDEX_AVANT_LOT2 et OEDIPAMAAS_INDEX_APRES_LOT2 absentes : le groupe index_complet est SAUTE~n", []) ),
    graines.                                                     % la graine variable est écrite au chargement (plunit retient la sortie d'erreur des tests qui réussissent)

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        charger_fichier(Base, requetes_index),                      % l'index de la base : l'univers de B4 pour compiler_avec_voisins/3
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        base_declaree_sans_registre,                               % C14 est hors du lot : l'absence du registre est DÉCLARÉE (compiler_avec_voisins/3)
        graines,
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% une base « sans registre » déclarée : un dossier qui ne contient que l'empreinte déclarant sans_registre (fidelite:charger_registre_de_la_base/1)
base_declaree_sans_registre :-
    tmp_file(lot2_sans_registre, D), make_directory(D),
    directory_file_path(D, 'requetes_index.code.empreinte', E),
    setup_call_cleanup(open(E, write, S, [encoding(utf8)]),
                       format(S, "code_produit(2,requetes_index,a,b,[],[],[sans_registre]).~n", []), close(S)),
    fidelite:charger_registre_de_la_base(D),
    delete_directory_and_contents(D).

% ================================================================================================================================
% Les graines
% ================================================================================================================================

graine_fixee(20261216).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(lot2_graine_tiree, S) -> true
    ;   get_time(T), S is floor(T) mod 100000000, nb_setval(lot2_graine_tiree, S)
    ).
graines :-
    graine_fixee(F), graine_variable(V),
    format(user_error, "test_lot2_detecteurs_spec : graine fixee ~d ; graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [F, V, V]).
avec_graine(S, But) :- set_random(seed(S)), call(But).
:- meta_predicate avec_graine(+, 0), sous_lectures(+, 0).

% ================================================================================================================================
% Les compilations en direct ; les lectures synthétiques
% ================================================================================================================================

voisins(N, L, C) :- once(requetes_iconclass:compiler_avec_voisins(N, L, C)).

c_type(compilation(_, _, T, _, _, _, _, _), T).
c_suff(compilation(_, _, _, S, _, _, _, _), S).
c_nec(compilation(_, _, _, _, Ne, _, _, _), Ne).
c_statut(compilation(_, _, _, _, _, St, _, _), St).
c_raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).
c_famille(compilation(_, _, _, _, _, _, _, Fa), Fa).
c_requetes(C, t(T, S, Ne, Fa)) :- c_type(C, T), c_suff(C, S), c_nec(C, Ne), c_famille(C, Fa).

% Un mot : w(Forme, Lemme, Upos, Traits, Tete, Dep) ; positions calculées (une espace avant chaque mot, sauf avant la ponctuation).
mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F
    ;   memberchk(F, [',', ';', ':', '.', ')']) -> Deb = Prec, Txt = F
    ;   Deb is Prec + 1, atom_concat(' ', F, Txt)
    ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

% partie_synth(+N, +L, +Mots, +Marques, -Partie)
partie_synth(N, L, Ws, Marques, partie(N, L, 1, propre, Net, Marques, [phrase(Ms)])) :- mots_lus(Ws, Net, Ms).

% sous_lectures(+Parties, :But) : remplace les parties lues des lignes (N, L) des Parties par celles-ci, exécute But une fois, restaure (toujours)
sous_lectures(Parties, But) :-
    findall(N-L, ( member(P0, Parties), ( P0 = partie(N, L, _, _, _, _, _) ; P0 = sans(N, L) ) ), Ks0), sort(Ks0, Ks),
    findall(partie(N, L, A, B, C, D, E), ( member(N-L, Ks), libelles_lus:partie(N, L, A, B, C, D, E) ), Anciennes),
    setup_call_cleanup(
        ( forall(member(N-L, Ks), retractall(libelles_lus:partie(N, L, _, _, _, _, _))),
          forall(( member(P, Parties), P = partie(_, _, _, _, _, _, _) ), assertz(libelles_lus:P)) ),
        once(But),
        ( forall(member(N-L, Ks), retractall(libelles_lus:partie(N, L, _, _, _, _, _))),
          forall(member(P, Anciennes), assertz(libelles_lus:P)) )).

hote('71E1135').                                     % la notation d'accueil des lectures synthétiques : une scène réelle, sans personne héritée (aucune raison propre à la notation)
autre(en, fr).
autre(fr, en).

% La famille (scène ou classe) d'une notation est fixée au PREMIER appel du compilateur pour cette notation, d'après la lecture compilée alors (observation :
% le même comportement existe dans le code du lot 1 ; sans cette précaution, le résultat d'un cas synthétique dépendrait du cas compilé avant lui). La notation
% d'accueil est donc « chauffée » avec ses lectures RÉELLES (la scène) avant tout cas synthétique.
chauffer_hote :-
    (   hote_chauffe -> true
    ;   hote(N), forall(member(L, [en, fr]), voisins(N, L, _)), assertz(hote_chauffe)
    ).

% une lecture synthétique d'une seule langue (l'autre retirée) ; la ligne compilée
synth(L, Ws, C) :- synth(L, Ws, [], C).
synth(L, Ws, Marques, C) :-
    chauffer_hote,
    hote(N), autre(L, Au),
    partie_synth(N, L, Ws, Marques, P),
    sous_lectures([P, sans(N, Au)], voisins(N, L, C)).
% deux lectures (anglais, français) ; la ligne de la langue L
synth2(WsEn, WsFr, L, C) :-
    chauffer_hote,
    hote(N), partie_synth(N, en, WsEn, [], PEn), partie_synth(N, fr, WsFr, [], PFr),
    sous_lectures([PEn, PFr], voisins(N, L, C)).

% un but qui lie des variables : assertion/1 ne garde pas ses liaisons ; verif/1 réussit avec les liaisons du but, ou signale l'échec par assertion/1
verif(G) :- ( call(G) -> true ; assertion(G) ).

% ================================================================================================================================
% Les raisons des détecteurs (§ 2)
% ================================================================================================================================

detecteur(c15, negation_de_modificateur, 1, 'N').
detecteur(c16, genitif_lu_comme_identite, 2, 'G').
detecteur(c17, absolue_lue_comme_apposition, 2, 'A').
detecteur(c18, repere_temporel_perdu, 1, 'T').
detecteur(c19, adversaire_mal_rattache, 2, 'C').
detecteurs([c15, c16, c17, c18, c19]).
lettre_de(Cond, D) :- detecteur(D, _, _, Cond).

% la raison nommée du détecteur D dans Rs (une au moins)
raison_de(D, Rs, R) :- detecteur(D, Nom, Ar, _), member(R, Rs), functor(R, Nom, Ar).
a_raison(D, Rs) :- raison_de(D, Rs, _), !.
% les détecteurs dont une raison figure dans Rs
detecteurs_de(Rs, Ds) :- findall(D, ( detecteur(D, _, _, _), a_raison(D, Rs) ), Ds).
% une raison de la famille du lot 2 par son seul nom (toute arité) : un détecteur mal formé est vu
raison_au_nom_du_lot(R) :- functor(R, Nom, _), detecteur(_, Nom, _, _), !.
raison_du_lot_bien_formee(R) :- functor(R, Nom, Ar), detecteur(_, Nom, Ar, _), !.

% lot 3 : (SPEC_LOT3_DETECTEURS.md §§ 1 et 2) les raisons C20 et C21, relation_generalisee(Prep, lieu|instrument), Prep atome, viennent d'un AUTRE lot : le code testé ici est
% celui du dépôt, qui applique le lot 3 après le lot 2. raison_du_lot_bien_formee/1 ne les reconnaît toujours PAS (les contrôles du lot 2 restent entiers) ; on les reconnaît à
% part, par raison_du_lot3_bien_formee/1, et on les retire (sans_raisons_du_lot3/3) là où le lot 2 compare les raisons ou le statut à ce qu'il a lui-même produit.
raison_du_lot3_bien_formee(relation_generalisee(Prep, Role)) :- atom(Prep), memberchk(Role, [lieu, instrument]).
% lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS § 2, amendée le 17/12 ; L3-19) : une préposition introuvable pose la raison bloquante preposition_introuvable(Role), Role = lieu ou instrument : encore un effet du lot 3
raison_du_lot3_bien_formee(preposition_introuvable(Role)) :- memberchk(Role, [lieu, instrument]).

% lot 3 suite v4.2 : L-16 (SPEC_FUSION_M1.md v4.2 § 4.4, K-8 ; L3-22) : le moteur renomme les variables d'aspect dans les raisons (préfixe a<k>_ : non_lie([v(e_1_6)]) devient non_lie([v(a1_e_1_6)]))
% là où l'index d'avant, plus ancien, porte la variable nue. Une raison d'avant est donc « gardée » si la même raison, modulo ce préfixe, figure après ; de même pour « ajoutée ».
sans_prefixe_aspect(T0, T) :-
    (   var(T0) -> T = T0
    ;   atom(T0), atomic_list_concat([P1|Rest], '_', T0), Rest = [E|_], memberchk(E, [e, v]), atom_concat(a, Ds, P1), atom_number(Ds, _) -> atomic_list_concat(Rest, '_', T)
    ;   is_list(T0) -> maplist(sans_prefixe_aspect, T0, T)
    ;   compound(T0) -> T0 =.. [F|As], maplist(sans_prefixe_aspect, As, Bs), T =.. [F|Bs]
    ;   T = T0 ).
raison_presente(R, Rs) :- sans_prefixe_aspect(R, R1), member(R2, Rs), sans_prefixe_aspect(R2, R3), R1 == R3, !.
sans_raisons_du_lot3(Rs, Lot3, Reste) :- partition(raison_du_lot3_bien_formee, Rs, Lot3, Reste).

% lot 3 suite : (SPEC_LOT3_DETECTEURS.md § 7, SPEC_FUSION_M1.md v4.1) le code testé ici applique, après le lot 3, la suite du lot 3 : C22 genitif_de_nom_d_action/2, C23
% suffisante_insatisfiable/2, L3-14 identite_hors_domaine/2 et renforcement_non_inscrit/1, la fusion des appositions M1 (note apposition_fusionnee/3 ; Q_s et famille changent, Q_n jamais),
% et les erreurs de leurs détecteurs (c22, c23, d_m1). Ce sont les effets d'un AUTRE lot : le lot 2 ne les juge pas, mais il ne les laisse passer que sous leur forme exacte.
raison_de_la_suite(R) :- compound(R), functor(R, F, A), memberchk(F/A, [genitif_de_nom_d_action/2, suffisante_insatisfiable/2, identite_hors_domaine/2,
                                                                          renforcement_non_inscrit/1, apposition_fusionnee/3]).
raison_de_la_suite(detecteur_en_echec(D)) :- memberchk(D, [c22, c23, d_m1]).
raison_de_la_suite(detecteur_en_erreur(D, _)) :- memberchk(D, [c22, c23, d_m1]).
raison_de_la_suite(divergence_des_langues_apres_fusion).       % lot 3 suite v4.2 : C9 sur la forme quotient (SPEC_FUSION_M1.md v4.2 § 2.10), raison bloquante qui n'est pas une note
raison_bloquante_de_la_suite(R) :- raison_de_la_suite(R), R \= apposition_fusionnee(_, _, _).   % une note ne change jamais le statut
effet_nouveau_de_la_suite(RA, X) :- raison_de_la_suite(X), \+ raison_presente(X, RA).

% isole_suite(+Avant, +Apres, -ApresIsole) : « Apres » privé des seuls effets de la suite du lot 3 (ce qui n'est pas déjà dans la ligne d'avant).
%   (1) les raisons et notes de la suite absentes d'Avant sont retirées ;
%   (2) si une note apposition_fusionnee/3 est présente, Q_s et la famille sont ceux d'Avant (la fusion les a changées ; Q_n et le type restent comparés tels quels, et
%       fusion_coherente/2 contrôle que la fusion n'a changé que cela) ;
%   (3) une ligne passée de compilee à partielle qu'il ne reste aucune raison nouvelle une fois ce retrait fait n'a quitté compilee que par la suite : son statut est compilee.
%   Toute autre raison nouvelle (lot 2, lot 3, étrangère) reste, et avec elle le statut : c'est ce que le lot 2 juge.
isole_suite(compilation(_, _, _, S0, _, St0, R0, F0), compilation(N, L, T, S, Ne, St, R, F), compilation(N, L, T, S1, Ne, St1, R1, F1)) :-
    exclude(effet_nouveau_de_la_suite(R0), R, R1),
    (   memberchk(apposition_fusionnee(_, _, _), R) -> S1 = S0, F1 = F0 ; S1 = S, F1 = F ),
    (   St0 == compilee, St == partielle, member(Y, R), raison_bloquante_de_la_suite(Y), \+ memberchk(Y, R0),          % la suite a posé au moins une raison bloquante...
        \+ ( member(X, R1), \+ raison_presente(X, R0) )                                                                 % ...et il ne reste aucune autre raison nouvelle (lot 3 suite v4.2 : modulo le préfixe d'aspect)
    ->  St1 = compilee ; St1 = St ).

variables_de(T, Vs) :- findall(X, ( sub_term(v(X), T), atom(X) ), L), sort(L, Vs).
% fusion_coherente(+Avant, +ApresComplet) : sans note, Q_s est inchangée ; avec des notes, les seules variables perdues par Q_s sont les variables retirées R des notes
% (le rôle de la fusion), et Q_n n'a pas changé.
fusion_coherente(compilation(_, _, _, S0, Ne0, _, _, _), compilation(_, _, _, S, Ne, _, Rs, _)) :-
    Ne0 == Ne,
    findall(R, member(apposition_fusionnee(_, R, _), Rs), Rm0), sort(Rm0, Rm),
    (   Rm == [] -> S0 == S
    ;   variables_de(S0, V0), variables_de(S, V), subtract(V0, V, Perdues), sort(Perdues, P1), P1 == Rm, subtract(V, V0, Nouvelles), Nouvelles == [] ).

propres(Rs, Ps) :- exclude(analyse_corrigee:note, Rs, Ps).

% aucune raison du lot dans la ligne
sans_raison_du_lot(Rs) :- \+ ( member(R, Rs), raison_au_nom_du_lot(R) ).

% la ligne est partielle et porte la raison du détecteur D (§ 1 : une ligne qui porte une raison n'est pas compilee)
partielle_avec(C, D) :- c_statut(C, partielle), c_raisons(C, Rs), a_raison(D, Rs).

% les atomes de Q_s (§ 2 : « un atome meme(X, Y) de Q_s », « un atome type(_, L) ou propriete(_, L) de Q_s ») : tous ceux de la requête, dans les conjonctions et dans
% les alternatives d'un `ou` (une ligne à variantes séparées par « ; » ou « , » est un `ou` d'alternatives, chacune une conjonction)
atomes_de(requete(_, F), As) :- !, atomes_f(F, As).
atomes_de(_, []).
atomes_f(et(L), As) :- !, findall(A, ( member(F, L), atomes_f(F, Sub), member(A, Sub) ), As).
atomes_f(ou(L), As) :- !, findall(A, ( member(F, L), atomes_f(F, Sub), member(A, Sub) ), As).
atomes_f(A, [A]).
% lot 3 suite : les atomes de Q_s tels que le lot 2 les a lus AVANT la fusion des appositions M1 : Q_s, plus, pour chaque note apposition_fusionnee(G, R, Deplaces), les atomes d'origine
% où figure v(R) (Deplaces, v4.1 § 2.9 (a)) et le meme(G, R) que la fusion a retiré (son orientation n'est pas dans la note : les deux). Sans note, c'est Q_s, telle quelle.
atomes_du(C, As) :- c_suff(C, S), c_raisons(C, Rs), atomes_de(S, As0), atomes_d_avant_fusion(Rs, Ex), append(As0, Ex, As).
atomes_d_avant_fusion(Rs, Ex) :-
    findall(A, ( member(apposition_fusionnee(G, R, Dep), Rs), ( member(A, Dep) ; A = meme(v(G), v(R)) ; A = meme(v(R), v(G)) ) ), Ex).
atomes_de_la_ligne(Su, Rs, As) :- atomes_de(Su, As0), atomes_d_avant_fusion(Rs, Ex), append(As0, Ex, As).

sans_v(v(X), X) :- !.
sans_v(X, X).
meme_variable(A, B) :- sans_v(A, X), sans_v(B, Y), X == Y.

% les arguments de la raison désignent les variables de Q_s qu'elle met en cause (§ 2 : meme(X, Y), relation(X, R, Y))
arguments_coherents(c15, R, _) :- R =.. [_, M], ( atom(M) ; string(M) ), !.
arguments_coherents(c18, R, _) :- R =.. [_, M], ( atom(M) ; string(M) ), !.
arguments_coherents(c16, R, As) :- R =.. [_, X, Y], member(meme(X1, Y1), As), ( meme_variable(X, X1), meme_variable(Y, Y1) ; meme_variable(X, Y1), meme_variable(Y, X1) ), !.   % P-3 : ordre du libellé
arguments_coherents(c17, R, As) :- R =.. [_, X, Y], member(meme(X1, Y1), As), meme_variable(X, X1), meme_variable(Y, Y1), !.
arguments_coherents(c19, R, As) :- R =.. [_, X, Y], member(relation(X1, Rel, Y1), As), memberchk(Rel, [against, contre]),
    meme_variable(X, X1), meme_variable(Y, Y1), !.

% ================================================================================================================================
% L'oracle écrit ICI, d'après le § 2 de la spécification (sur la lecture et Q_s ; aucune connaissance K)
%   orc_set(+Langue, +Phrases, +PhrasesFrDeLaMemeNotation, +AtomesDeQ_s, -Detecteurs) : la liste triée des détecteurs qui retiennent la ligne
% ================================================================================================================================

% les « positions » : une variable e_P_I (ou v_P_I) porte la phrase P et le rang I du mot dont elle vient (DIAGNOSTIC § 3)
pos_var(v(V), P-I) :-
    atom(V), atomic_list_concat([K, A, B], '_', V), memberchk(K, [e, v]),
    atom_number(A, P), atom_number(B, I).

mot_a(Ph, P, I, Mot) :- nth1(P, Ph, phrase(Ms)), member(Mot, Ms), Mot = mot(I, _, _, _, _, _, _, _, _), !.
phrase_ms(Ph, P, Ms) :- nth1(P, Ph, phrase(Ms)).

% C15
nega(F, U) :- downcase_atom(F, non), U == 'ADV'.
nega(F, U) :- downcase_atom(F, not), U == 'PART'.
orc_c15(Ph, As) :-
    member(phrase(Ms), Ph),
    member(mot(_, F, _, U, _, H, _, _, _), Ms), integer(H), H > 0, nega(F, U),
    member(mot(H, _, Lm, _, _, _, _, _, _), Ms),
    (   member(type(_, Lm), As) ; member(propriete(_, Lm), As) ), !.

% C16
liste_appositive([ville, cité, île, mont, montagne, royaume, pays, terre, fleuve, rivière, nom, ordre, mois,
                  city, island, mount, kingdom, land, river, name, order, month]).
mot_de_passage(F) :- downcase_atom(F, G), memberchk(G, [de, 'd\'', du, des, of]).
% le premier mot avant le rang J, en sautant les déterminants autres que du/des, les adjectifs et les numéraux
saute(mot(_, F, _, U, _, _, _, _, _)) :- ( U == 'ADJ' ; U == 'NUM' ; U == 'DET', \+ ( downcase_atom(F, G), memberchk(G, [du, des]) ) ), !.
premier_mot_avant(Ms, J, Mot) :- K is J - 1, premier_avant(Ms, K, Mot).
premier_avant(Ms, K, Mot) :-
    K >= 1, member(M, Ms), M = mot(K, _, _, _, _, _, _, _, _), !,
    (   saute(M) -> K1 is K - 1, premier_avant(Ms, K1, Mot) ; Mot = M ).
relie(As, X, Y) :- ( member(relation(X, _, Y), As) ; member(relation(Y, _, X), As) ; member(role(X, _, Y), As) ; member(role(Y, _, X), As) ), !.
orc_c16(Ph, As) :-
    member(meme(A, B), As),
    pos_var(A, P-IA), pos_var(B, P-IB), IA =\= IB,                       % P-3 : X et Y sont pris dans l'ordre du libellé, quel que soit l'ordre des arguments de meme
    (   IA < IB -> X = A, Y = B, I = IA, J = IB ; X = B, Y = A, I = IB, J = IA ),
    phrase_ms(Ph, P, Ms),
    \+ ( member(mot(K, _, _, 'PUNCT', _, _, _, _, _), Ms), K > I, K < J ),
    premier_mot_avant(Ms, J, mot(_, F, _, _, _, _, _, _, _)), mot_de_passage(F),
    \+ relie(As, X, Y),
    member(mot(I, _, LmX, _, _, _, _, _, _), Ms),
    liste_appositive(Liste), \+ memberchk(LmX, Liste), !.

% C17
corps_fr_en([main, cou, tête, bras, épaule, pied, dos, hand, neck, head, arm, shoulder, foot, back]).
intro_absolue(F) :- downcase_atom(F, G), memberchk(G, [à, au, aux, in]).
% Y suit une virgule : le premier mot avant Y, en sautant les seuls déterminants, est une virgule
suit_virgule(Ms, J) :- K is J - 1, virgule_avant(Ms, K).
virgule_avant(Ms, K) :-
    K >= 1, member(M, Ms), M = mot(K, F, _, U, _, _, _, _, _), !,
    (   U == 'DET' -> K1 is K - 1, virgule_avant(Ms, K1) ; F == ',' ).
orc_c17(Ph, As) :-
    member(meme(_, Y), As), pos_var(Y, P-J),
    phrase_ms(Ph, P, Ms),
    suit_virgule(Ms, J),
    member(mot(D, _, LmD, 'NOUN', _, J, _, _, _), Ms),
    corps_fr_en(Corps), memberchk(LmD, Corps),
    member(mot(_, F, _, _, _, D, case, _, _), Ms), intro_absolue(F), !.

% C18
t_fr([après, avant, pendant, durant, lors, depuis, 'jusqu\'', jusque]).          % P-5 : « jusqu' » = lemme « jusque » ; liste lue par forme OU lemme
t_en([after, during, while, since, until]).
orc_c18(L, Ph, FrPh, As) :-
    member(phrase(Ms), Ph),
    member(mot(_, F0, Lm, U, _, _, _, _, _), Ms), memberchk(U, ['ADP', 'SCONJ']),
    downcase_atom(F0, F), downcase_atom(Lm, LmB),
    (   L == fr -> t_fr(Fr), ( memberchk(F, Fr) ; memberchk(LmB, Fr) )              % P-5 : forme OU lemme
    ;   L == en, ( t_en(En), memberchk(F, En) ; F == before, fr_a_avant_ou_apres(FrPh) )
    ),
    \+ ( member(relation(_, R, _), As), ( R == F ; R == Lm ) ), !.
fr_a_avant_ou_apres(FrPh) :-
    member(phrase(Ms), FrPh), member(mot(_, F, _, 'ADP', _, _, _, _, _), Ms), downcase_atom(F, G), memberchk(G, [avant, après]), !.

% C19
precede(H, X) :- pos_var(H, P1-I1), pos_var(X, P2-I2), ( P1 < P2 ; P1 =:= P2, I1 < I2 ), !.
orc_c19(As) :-
    member(relation(X, R, Y), As), memberchk(R, [against, contre]),
    \+ member(type(X, _), As), \+ member(evenement(X, _), As),
    (   member(relation(H, G, X), As), memberchk(G, [of, de, du, des, '\'s']) ; member(role(H, _, X), As) ),
    H \== Y, precede(H, X), \+ relie(As, H, Y), !.

orc_set(L, Ph, FrPh, As, Ds) :-
    findall(D, ( member(D-But, [ c15-orc_c15(Ph, As), c16-orc_c16(Ph, As), c17-orc_c17(Ph, As), c18-orc_c18(L, Ph, FrPh, As), c19-orc_c19(As) ]),
                 call(But) ), Ds).

% l'oracle sur une compilation donnée (Su = Q_s) et ses lectures dans la base chargée (partie 1 de la ligne)
orc_ligne(N, L, Su, Ds) :-
    (   libelles_lus:partie(N, L, 1, _, _, _, Ph0) -> true ; Ph0 = [] ),
    (   L == en, libelles_lus:partie(N, fr, 1, _, _, _, FrPh0) -> true ; FrPh0 = [] ),
    analyse_corrigee:corriger_analyse(L, Ph0, Ph),                           % P-8 : la lecture corrigée, celle du compilateur
    analyse_corrigee:corriger_analyse(fr, FrPh0, FrPh),
    atomes_de(Su, As),
    orc_set(L, Ph, FrPh, As, Ds).

% ================================================================================================================================
% Lecture du TSV du diagnostic (source toutes_compilee) et de l'échantillon (verdicts.tsv)
% ================================================================================================================================

% tsv_ligne(?Detecteur, ?Notation, ?Langue) : l'ensemble des lignes `compilee` retenues par l'oracle du diagnostic
tsv_charge :-
    (   memo_tsv(_, _, _) -> true
    ;   tsv_chemin(P), read_file_to_string(P, Str, [encoding(utf8)]),
        split_string(Str, "\n", "", Ls),
        findall(D-N-L,
                ( member(Li, Ls), split_string(Li, "\t", "", [S, C, N0, L0|_]), S == "toutes_compilee",
                  atom_string(CA, C), lettre_de(CA, D), atom_string(N, N0), atom_string(L, L0) ), Rows0),
        sort(Rows0, Rows),
        forall(member(D-N-L, Rows), assertz(memo_tsv(D, N, L)))
    ).
tsv_ligne(D, N, L) :- tsv_charge, memo_tsv(D, N, L).
tsv_cle(N-L) :- tsv_ligne(_, N, L).
tsv_cles(Ks) :- tsv_charge, findall(N-L, memo_tsv(_, N, L), Ks0), sort(Ks0, Ks).
tsv_detecteurs_de(N, L, Ds) :- tsv_charge, findall(D, memo_tsv(D, N, L), Ds0), sort(Ds0, Ds).

echantillon_cle(N-L) :-
    verdicts_chemin(P), read_file_to_string(P, Str, [encoding(utf8)]),
    split_string(Str, "\n", "", [_|Ls]),
    member(Li, Ls), split_string(Li, "\t", "", [_, _, N0, L0|_]), N0 \== "", atom_string(N, N0), atom_string(L, L0).
echantillon_cles(Ks) :- findall(K, echantillon_cle(K), Ks0), sort(Ks0, Ks).

% ================================================================================================================================
% La lecture des index (requetes_index.pl) : liste de compilation/8
% ================================================================================================================================

lire_index_fichier(F, Cs) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_fichier_index(S, Cs), close(S)).
lire_fichier_index(S, Cs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Cs = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)
    ->  Cs = [compilation(N, L, Ty, Su, Ne, St, Rs, Fa)|Cs1], lire_fichier_index(S, Cs1)
    ;   lire_fichier_index(S, Cs)
    ).
% un index lu une seule fois par processus
index_lu(Nom, Cs) :-
    (   memo_index(Nom, Cs0) -> Cs = Cs0
    ;   (   Nom == avant -> index_avant(P) ; index_apres(P) ),
        lire_index_fichier(P, Cs), assertz(memo_index(Nom, Cs))
    ).
% N-L -> la liste des compilations de la clé (quelques clés figurent deux fois dans l'index)
ligne_assoc(Cs, Assoc) :-
    findall((N-L)-C, ( member(C, Cs), C = compilation(N, L, _, _, _, _, _, _) ), Ps),
    keysort(Ps, Sorted), group_pairs_by_key(Sorted, Groups), list_to_assoc(Groups, Assoc).

% ================================================================================================================================
% notes : une raison de détecteur n'est pas une note (une note ne change pas le statut ; § 1 : « une raison... n'est pas compilee »)
% ================================================================================================================================

% ================================================================================================================================
% lot 3 suite : l'isolation de l'effet des lots suivants (sans base) : ce que la vue isolée retire, et ce qu'elle laisse
% ================================================================================================================================

:- begin_tests(lot2_suite_isolation).
ligne(St, Rs, S, F, compilation('X1', fr, scene, requete(r1, S), requete(n1, nn), St, Rs, F)).
test(c22_seule_rend_la_ligne_a_compilee) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [genitif_de_nom_d_action(e_1_2, e_1_1)], q, f, P), isole_suite(A, P, I), assertion(I == A).
test(compilee_vers_partielle_sans_aucune_raison_reste_partielle) :-          % rien n'explique la perte de compilee : la vue isolée ne l'excuse pas
    ligne(compilee, [], q, f, A), ligne(partielle, [], q, f, P), isole_suite(A, P, I), I = compilation(_, _, _, _, _, St, _, _), assertion(St == partielle).
test(compilee_vers_partielle_avec_une_note_seule_reste_partielle) :-          % une note ne change jamais le statut
    ligne(compilee, [], q, f, A), ligne(partielle, [apposition_fusionnee(e_1_2, e_1_1, [])], q, f, P), isole_suite(A, P, I), I = compilation(_, _, _, _, _, St, _, _), assertion(St == partielle).
test(une_raison_du_lot_2_reste_et_le_statut_aussi) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [negation_de_modificateur(non), genitif_de_nom_d_action(e_1_2, e_1_1)], q, f, P),
    isole_suite(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [negation_de_modificateur(non)]).
test(une_raison_du_lot_3_reste_et_le_statut_aussi) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [relation_generalisee(in, lieu), identite_hors_domaine(e_1_1, e_1_2)], q, f, P),
    isole_suite(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [relation_generalisee(in, lieu)]).
test(la_fusion_restitue_q_s_et_la_famille_mais_pas_q_n) :-
    A = compilation('X1', fr, scene, requete(r1, q0), requete(n1, nn), compilee, [], f0),
    P = compilation('X1', fr, scene, requete(r1, q1), requete(n1, nn2), compilee, [apposition_fusionnee(e_1_2, e_1_1, [])], f1),
    isole_suite(A, P, I), I = compilation(_, _, _, S, Ne, _, Rs, F), assertion(S == requete(r1, q0)), assertion(F == f0), assertion(Ne == requete(n1, nn2)), assertion(Rs == []).
test(sans_note_q_s_n_est_pas_restituee_un_changement_reste_visible) :-
    ligne(compilee, [], q, f, A), ligne(compilee, [], q2, f, P), isole_suite(A, P, I), I = compilation(_, _, _, S, _, _, _, _), assertion(S == requete(r1, q2)).
test(une_raison_de_la_suite_deja_presente_avant_reste) :-
    ligne(partielle, [suffisante_insatisfiable(e_1_1, e_1_2)], q, f, A), ligne(partielle, [suffisante_insatisfiable(e_1_1, e_1_2), identite_hors_domaine(e_1_1, e_1_3)], q, f, P),
    isole_suite(A, P, I), assertion(I == A).
test(une_erreur_de_detecteur_hors_de_la_suite_reste) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [detecteur_en_erreur(c20, x)], q, f, P),
    isole_suite(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [detecteur_en_erreur(c20, x)]).
% lot 3 suite v4.2 : D5, quotient C9 et L-16 dans la vue isolée
test(d5_preposition_introuvable_est_une_raison_du_lot_3_bien_formee_et_une_autre_valeur_ne_l_est_pas) :-
    forall(member(Role, [lieu, instrument]), assertion(raison_du_lot3_bien_formee(preposition_introuvable(Role)))),
    assertion(\+ raison_du_lot3_bien_formee(preposition_introuvable(temps))),
    assertion(\+ raison_du_lot_bien_formee(preposition_introuvable(lieu))).               % le lot 2 ne la connaît toujours pas : elle se retire à part
test(d5_une_ligne_qui_ne_porte_que_preposition_introuvable_sur_compilee_est_une_violation_du_lot_2) :-
    A = compilation('X1', fr, scene, requete(r1, q), requete(n1, nn), compilee, [], f),
    P = compilation('X1', fr, scene, requete(r1, q), requete(n1, nn), compilee, [preposition_introuvable(lieu)], f),
    transition_violations(A, P, Vs), assertion(Vs = [v(raison_du_lot3_sur_compilee, _, _)|_]).
test(c9_le_quotient_rend_la_ligne_a_compilee_s_il_est_seul_cause) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [divergence_des_langues_apres_fusion], q, f, P), isole_suite(A, P, I), assertion(I == A).
test(c9_la_raison_du_quotient_avec_une_raison_du_lot_2_reste_partielle) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [negation_de_modificateur(non), divergence_des_langues_apres_fusion], q, f, P),
    isole_suite(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [negation_de_modificateur(non)]).
test(l16_une_raison_renommee_par_le_prefixe_d_aspect_est_la_meme_raison) :-
    assertion(raison_presente(non_lie([v(e_1_6), v(e_1_8)]), [non_lie([v(a1_e_1_6), v(a1_e_1_8)])])),
    assertion(raison_presente(non_lie([v(a2_e_1_6)]), [non_lie([v(e_1_6)])])),
    assertion(raison_presente(construction_negative(a1_e_1_7), [construction_negative(e_1_7)])).
test(l16_limite_une_autre_variable_ou_un_autre_nom_n_est_pas_la_meme_raison) :-
    assertion(\+ raison_presente(non_lie([v(e_1_6)]), [non_lie([v(a1_e_1_7)])])),
    assertion(\+ raison_presente(non_lie([v(e_1_6)]), [evenement_sans_participant(a1_e_1_6)])),
    assertion(\+ raison_presente(construction_negative(n_e_1_7), [construction_negative(e_1_7)])).         % un identifiant d'assertion n'est pas une variable d'aspect
test(l16_une_raison_renommee_n_est_pas_une_raison_nouvelle_pour_la_vue_isolee) :-
    ligne(compilee, [], q, f, A0), A0 = compilation(N, L, T, S, Ne, _, _, F), A = compilation(N, L, T, S, Ne, partielle, [non_lie([v(e_1_6)])], F),
    P = compilation(N, L, T, S, Ne, partielle, [non_lie([v(a1_e_1_6)]), genitif_de_nom_d_action(e_1_2, e_1_1)], F),
    isole_suite(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [non_lie([v(a1_e_1_6)])]).
test(fusion_coherente_la_variable_perdue_est_le_r_de_la_note) :-
    A = compilation('X1', fr, scene, requete(r1, et([type(v(e_1_1), roi), nom(v(e_1_2), [a]), meme(v(e_1_1), v(e_1_2))])), requete(n1, nn), compilee, [], f),
    P = compilation('X1', fr, scene, requete(r1, et([type(v(e_1_1), roi), nom(v(e_1_1), [a])])), requete(n1, nn), compilee, [apposition_fusionnee(e_1_1, e_1_2, [nom(v(e_1_2), [a])])], f),
    assertion(fusion_coherente(A, P)).
test(fusion_incoherente_une_variable_perdue_sans_note, [fail]) :-
    A = compilation('X1', fr, scene, requete(r1, et([type(v(e_1_1), roi), nom(v(e_1_2), [a])])), requete(n1, nn), compilee, [], f),
    P = compilation('X1', fr, scene, requete(r1, et([type(v(e_1_1), roi)])), requete(n1, nn), compilee, [], f),
    fusion_coherente(A, P).
test(fusion_incoherente_q_n_changee, [fail]) :-
    A = compilation('X1', fr, scene, requete(r1, q), requete(n1, nn), compilee, [], f),
    P = compilation('X1', fr, scene, requete(r1, q), requete(n1, nn2), compilee, [], f),
    fusion_coherente(A, P).
test(atomes_d_avant_fusion_ajoute_les_deplaces_et_le_meme) :-
    atomes_d_avant_fusion([apposition_fusionnee(g, r, [nom(v(r), [a])])], Ex),
    assertion(memberchk(nom(v(r), [a]), Ex)), assertion(memberchk(meme(v(g), v(r)), Ex)), assertion(memberchk(meme(v(r), v(g)), Ex)).
test(atomes_d_avant_fusion_sans_note_est_vide) :- atomes_d_avant_fusion([negation_de_modificateur(non)], Ex), assertion(Ex == []).
:- end_tests(lot2_suite_isolation).

:- begin_tests(lot2_raisons_declarees).
% positif : les cinq raisons existent comme termes de la forme prescrite (nom et arité du § 2)
test(les_cinq_raisons_ont_la_forme_du_paragraphe_2) :-
    assertion(detecteur(c15, negation_de_modificateur, 1, 'N')),
    assertion(detecteur(c16, genitif_lu_comme_identite, 2, 'G')),
    assertion(detecteur(c17, absolue_lue_comme_apposition, 2, 'A')),
    assertion(detecteur(c18, repere_temporel_perdu, 1, 'T')),
    assertion(detecteur(c19, adversaire_mal_rattache, 2, 'C')).
% négatif : une raison de détecteur n'est pas une note ; sinon elle ne retiendrait pas la ligne (§ 1)
test(une_raison_de_detecteur_n_est_pas_une_note) :-
    forall(detecteur(_, Nom, Ar, _),
           ( length(Args, Ar), maplist(=(x), Args), T =.. [Nom|Args], assertion(\+ analyse_corrigee:note(T)) )).
% cas limite : la même raison avec une autre arité n'est pas une raison du lot (le détecteur bien formé est celui du § 2)
test(la_mauvaise_arite_n_est_pas_bien_formee) :-
    assertion(\+ raison_du_lot_bien_formee(negation_de_modificateur(a, b))),
    assertion(\+ raison_du_lot_bien_formee(repere_temporel_perdu(a, b))),
    assertion(raison_du_lot_bien_formee(genitif_lu_comme_identite(v(e_1_2), v(e_1_4)))),
    assertion(\+ raison_du_lot_bien_formee(coordination_non_resolue(x))).
:- end_tests(lot2_raisons_declarees).

% ================================================================================================================================
% Les exemples réels du diagnostic, ligne par ligne
% ================================================================================================================================

% positif(Detecteur, Notation, Langue) : le diagnostic dit que la ligne est retenue par ce détecteur (DIAGNOSTIC § 3, § 6 ; retenus_conditions.tsv)
positif_reel(c15, '98B(ABDALONYMUS)5', fr).       % « activités non agressives d'Abdalonymus » (le gabarit, 85 lignes)
positif_reel(c15, '11I19', fr).                    % « prophètes non bibliques »
positif_reel(c15, '25D12', fr).                    % « types de pierres non précieuses »
positif_reel(c15, '33C31', fr).                    % « amour non réciproque »
positif_reel(c15, '49D62', fr).                    % « géométries non euclidiennes »
positif_reel(c15, '44G89', fr).                    % « ... une victime de la justice non officielle »
positif_reel(c16, '71E1135', fr).                  % « la mort du Pharaon » (perte jugée P3)
positif_reel(c16, '71O93451', fr).                 % « ... la source miraculeuse du temple » (perte jugée)
positif_reel(c16, '11D121', fr).                   % « croix comme symbole du Christ »
positif_reel(c16, '11D511', fr).                   % « l'Ame comme épouse du Christ »
positif_reel(c17, '73G47', fr).                    % « des harpes à la main »
positif_reel(c17, '11H(MARK)61', fr).              % « St Marc, une corde au cou »
positif_reel(c18, '33C43', en).                    % « after the intercourse »
positif_reel(c18, '33C43', fr).                    % « après l'accouplement »
positif_reel(c18, '45I', en).
positif_reel(c18, '45I', fr).
positif_reel(c18, '45B8', en).                     % « after the completion of service »
positif_reel(c18, '31A5459', fr).                  % « 'après le bain' »
positif_reel(c18, '43C76', fr).                    % « avant et après le jeu »
positif_reel(c18, '47F', fr).
positif_reel(c18, '47F', en).                      % « before and after production »
positif_reel(c18, '71F215', en).                   % « ... selected before the raid » : le libellé français dit « avant »
positif_reel(c19, '71Z21', en).
positif_reel(c19, '71Z25', en).
positif_reel(c19, '71E3262', en).
positif_reel(c19, '91C41', en).
positif_reel(c19, '71K412', fr).

% négatif(Detecteur, Notation, Langue) : le diagnostic dit que le détecteur ne retient PAS cette ligne
negatif_reel(c16, '11I62(ELIJAH)1', fr).           % « l'ordre du Carmel » : la tête « ordre » est dans la liste appositive
negatif_reel(c16, '11Q131', fr).                   % « souffrir au nom du Christ » : « nom » est dans la liste appositive
negatif_reel(c16, '98B(PSAMMETICHUS)5', fr).       % « Psammétique, roi d'Égypte » : une apposition après une virgule, aucun « de » avant Y
negatif_reel(c16, '13B54', fr).                    % « Jean-le-Noir, le diable » : apposition à virgule
negatif_reel(c16, '96B62', fr).                    % « le roi Latinus » : apposition sans « de »
negatif_reel(c16, '94M422', fr).                   % « la truie monstrueuse Phaea de Cromyon »
negatif_reel(c16, '73G47', fr).                    % ponctuation entre X et Y (« de la bête, des harpes »)
negatif_reel(c16, '11H(MARK)61', fr).              % « St Marc, une corde » : une virgule entre X et Y
negatif_reel(c17, '11H(NORBERT)11', fr).           % « foulant aux pieds » : aucune apposition après une virgule
negatif_reel(c17, '92B421', en).                   % « the latter in the guise of » : « guise » n'est pas une partie du corps
negatif_reel(c17, '11H(CHARLES BORROMEO)413', fr). % « la corde des pénitents au cou » : l'analyse rattache autrement
negatif_reel(c17, '96B62', fr).
negatif_reel(c18, '44B1322', en).                  % « kneeling before a ruler » : « before » spatial (le libellé français n'a ni avant ni après)
negatif_reel(c18, '71I3131', en).                  % « before the Ark of the Covenant »
negatif_reel(c18, '71I13', en).                    % « Bathsheba comes before Solomon »
negatif_reel(c18, '73F223362', en).                % « Jews bring Paul before Gallio »
negatif_reel(c18, '71H9111', en).                  % « Bathsheba leads Abishag before David »
negatif_reel(c18, '71C1222', en).                  % « Abraham kneels before the angels »
negatif_reel(c18, '31G1', fr).                     % « l'âme pendant la vie » : la préposition a une forme dans les relation de Q_s
negatif_reel(c18, '31G1', en).                     % « the soul during lifetime »
negatif_reel(c18, '45F6', fr).                     % « discours du général avant la bataille »
negatif_reel(c18, '44G341', fr).                   % « dernières heures avant l'exécution »
negatif_reel(c18, '33C942', fr).                   % « l'embarquement depuis Cythère »
negatif_reel(c19, '71F215', en).                   % « raid against the Midianites » : X a un type (le raid) ; le motif est correct
negatif_reel(c19, '71E3361', fr).                  % « contre » attaché à une tête typée (attaque)
negatif_reel(c19, '71E3361', en).
negatif_reel(c19, '34C4', en).                     % « defending animals against maltreatment » : X a un type
negatif_reel(c19, '94B162', en).                   % « Theseus marches with an army against Creon » : X (army) a un type
negatif_reel(c15, '71Y2(Eccles. 6:3)', en).        % « he does not enjoy life's good things » : la tête de « not » est un verbe, hors type/propriete
negatif_reel(c15, '96B62', fr).

:- begin_tests(lot2_spec_reel, [condition(base_disponible), setup(charger_la_base)]).
% positif : la ligne n'est plus `compilee`, elle est partielle et porte la raison nommée (nom et arité du § 2), dont les arguments sont ceux de Q_s
test(positif_reel, [forall(positif_reel(D, N, L))]) :-
    voisins(N, L, C), c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(a_raison(D, Rs)),
    forall(raison_de(D, Rs, R), ( atomes_du(C, As), assertion(arguments_coherents(D, R, As)) )),
    forall(( member(R, Rs), raison_au_nom_du_lot(R) ), assertion(raison_du_lot_bien_formee(R))).
% négatif : le détecteur ne retient pas la ligne (aucune raison de ce nom)
test(negatif_reel, [forall(negatif_reel(D, N, L))]) :-
    voisins(N, L, C), c_raisons(C, Rs),
    assertion(\+ a_raison(D, Rs)),
    detecteur(D, Nom, _, _),
    assertion(\+ ( member(R, Rs), functor(R, Nom, _) )).

% cas limite : « Psammétique, roi d'Égypte » : la ligne est retenue par C15 (« non agressives ») mais pas par C16
test(psammetique_n_oui_g_non) :-
    voisins('98B(PSAMMETICHUS)5', fr, C), c_raisons(C, Rs),
    assertion(c_statut(C, partielle)), assertion(a_raison(c15, Rs)), assertion(\+ a_raison(c16, Rs)).
% cas limite : 73G47 et 11H(MARK)61 sont retenues par C17 et PAS par C16 (la virgule sépare X de Y)
test(absolue_a_oui_g_non, [forall(member(N, ['73G47', '11H(MARK)61']))]) :-
    voisins(N, fr, C), c_raisons(C, Rs),
    assertion(a_raison(c17, Rs)), assertion(\+ a_raison(c16, Rs)).
% cas limite : 71F215 : la ligne anglaise est retenue par C18 (« before » avec « avant » en français) et PAS par C19 ; la ligne française
% (« avant » ADP, aucune relation `avant`) est déjà partielle (C10 : non_lie) et reçoit la raison C18 (C-1)
test(raid_contre_les_madianites) :-
    voisins('71F215', en, Cen), c_raisons(Cen, Ren),
    assertion(c_statut(Cen, partielle)), assertion(a_raison(c18, Ren)), assertion(\+ a_raison(c19, Ren)),
    voisins('71F215', fr, Cfr), c_raisons(Cfr, Rfr),
    assertion(c_statut(Cfr, partielle)), assertion(a_raison(c18, Rfr)), assertion(\+ a_raison(c19, Rfr)).
% 47F et 43C76 : « avant et après » : les deux prépositions sont des repères perdus ; les arguments sont parmi les formes de la liste fr
test(avant_et_apres_arguments, [forall(member(N, ['47F', '43C76']))]) :-
    voisins(N, fr, C), c_raisons(C, Rs),
    findall(M, ( raison_de(c18, Rs, R), R =.. [_, M0], downcase_atom(M0, M) ), Ms),
    assertion(Ms \== []),
    forall(member(M, Ms), assertion(memberchk(M, [avant, après]))),
    assertion(( memberchk(avant, Ms) ; memberchk(après, Ms) )).
% « before and after production » (en) : « after » est retenu
test(before_and_after_production_en) :-
    voisins('47F', en, C), c_raisons(C, Rs),
    findall(M, ( raison_de(c18, Rs, R), R =.. [_, M0], downcase_atom(M0, M) ), Ms),
    assertion(memberchk(after, Ms)).
% « jusqu' » (forme de surface ; lemme « jusque ») : Q_s de 73B95 et 73D7 contient relation(_, jusque, _) : le repère n'est pas perdu au sens du § 2 (« n'a pas de forme dans les
% relation de Q_s ») SI « forme » s'entend du lemme ; il l'est si « forme » s'entend de la forme de surface (« jusqu' » ≠ « jusque »). SPÉCIFICATION À PRÉCISER : ce test
% retient la lecture « le repère est conservé par la relation du lemme » (sinon la raison dirait qu'un repère est perdu alors que Q_s le contient).
test(c18_jusque_lemme_deja_en_relation, [forall(member(N, ['73B95', '73D7']))]) :-
    voisins(N, fr, C), atomes_du(C, As), c_raisons(C, Rs),
    assertion(memberchk(relation(_, jusque, _), As)),                    % prémisse : Q_s garde le repère sous la forme du lemme
    assertion(\+ a_raison(c18, Rs)).
% P-5 : 98B(JASON)61 fr (« jusque », ADP) est retenue si Q_s n'a pas de relation jusque (le repère n'est alors écrit nulle part)
test(c18_98B_JASON_61_fr_jusque_adp) :-
    voisins('98B(JASON)61', fr, C), atomes_du(C, As), c_raisons(C, Rs),
    (   member(relation(_, R, _), As), memberchk(R, [jusque, 'jusqu\'']) -> assertion(\+ a_raison(c18, Rs))
    ;   assertion(a_raison(c18, Rs)), assertion(c_statut(C, partielle)) ).
% 71Z21 : X (Maccabees) n'a pas de type ; la raison désigne relation(Maccabees, against, Bacchides)
test(adversaire_71Z21_arguments) :-
    voisins('71Z21', en, C), c_raisons(C, Rs), atomes_du(C, As),
    verif(memberchk(relation(X, against, Y), As)),
    assertion(( raison_de(c19, Rs, R), R =.. [_, X1, Y1], meme_variable(X, X1), meme_variable(Y, Y1) )).
% 71E1135 : la raison C16 désigne le meme(mort, PHARAON) de Q_s
test(genitif_71E1135_arguments) :-
    voisins('71E1135', fr, C), c_raisons(C, Rs), atomes_du(C, As),
    verif(memberchk(meme(X, Y), As)),
    assertion(( raison_de(c16, Rs, R), R =.. [_, X1, Y1], meme_variable(X, X1), meme_variable(Y, Y1) )).
:- end_tests(lot2_spec_reel).

% ================================================================================================================================
% Les 183 lignes du TSV du diagnostic (toutes_compilee)
% ================================================================================================================================

:- begin_tests(lot2_spec_reel_tsv, [condition(base_et_tsv), setup(charger_la_base)]).
% les comptes du TSV sont ceux du § 2 (prémisse du groupe : le TSV est la liste de la spécification)
test(comptes_du_tsv_egaux_au_paragraphe_2) :-
    forall(member(D-K, [c15-90, c16-76, c17-2, c18-10, c19-5]),
           ( findall(N-L, tsv_ligne(D, N, L), Ls), length(Ls, K1), assertion(K1 =:= K) )),
    findall(N-L, tsv_ligne(c18, N, L), Ts),
    aggregate_all(count, member(_-fr, Ts), TFr), aggregate_all(count, member(_-en, Ts), TEn),
    assertion(TFr =:= 5), assertion(TEn =:= 5).
% positif : chacune des lignes du TSV est partielle et porte la raison nommée, aux arguments cohérents avec Q_s
test(ligne_du_tsv_retenue, [forall(tsv_ligne(D, N, L))]) :-
    voisins(N, L, C), c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(a_raison(D, Rs)),
    forall(raison_de(D, Rs, R), ( atomes_du(C, As), assertion(arguments_coherents(D, R, As)) )),
    forall(( member(R, Rs), raison_au_nom_du_lot(R) ), assertion(raison_du_lot_bien_formee(R))).
% négatif : un détecteur dont le TSV ne retient pas la ligne ne la retient pas non plus (les 183 lignes ; tous les autres détecteurs)
test(ligne_du_tsv_non_retenue_par_les_autres, [forall(tsv_cle(N-L))]) :-
    voisins(N, L, C), c_raisons(C, Rs), tsv_detecteurs_de(N, L, Ds),
    forall(( detecteur(D, _, _, _), \+ memberchk(D, Ds) ), assertion(\+ a_raison(D, Rs))).
:- end_tests(lot2_spec_reel_tsv).

% ================================================================================================================================
% Les lectures synthétiques : un positif, un négatif et un cas limite par condition
% ================================================================================================================================

% ---- les mots -------------------------------------------------------------------------------------------------------------
w_det_fr(la, H, w(la, le, 'DET', ['Definite'='Def', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], H, det)).
w_det_en(the, H, w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], H, det)).
w_det(fr, H, W) :- w_det_fr(_, H, W).
w_det(en, H, W) :- w_det_en(_, H, W).

% un génitif : « la <Tete> <Prep> [<Inter>] <Y> » (Y apposé à la tête, comme l'analyseur lit « la mort du Pharaon ») ; Punct : none | virgule_apres_tete ;
% Cadre : nu (le groupe seul) | verbe (la tête est le sujet d'un verbe : le libellé est une scène, une virgule n'y sépare pas des variantes)
%   Prep : none | du | des | de | of ; Inter : none | adj | num | det | adv
genitif_mots(L, Tete, Prep, Inter, Punct, Y, Cadre, Ws) :-
    w_det(L, 2, WDet),
    ( Punct == virgule_apres_tete -> Vs = [w(',', ',', 'PUNCT', [], Yi, punct)] ; Vs = [] ),
    prep_mot(Prep, Yi, Ps), inter_mot(Inter, Yi, Is),
    append([Vs, Ps, Is], Mid), length(Mid, K), Yi is 2 + K + 1,
    (   Cadre == verbe
    ->  Vi is Yi + 1, TeteW = w(Tete, Tete, 'NOUN', ['Number'='Sing'], Vi, nsubj), tail_verbe(L, Vi, Tail)
    ;   TeteW = w(Tete, Tete, 'NOUN', ['Number'='Sing'], 0, root), Tail = [] ),
    append([[WDet, TeteW], Mid, [w(Y, Y, 'PROPN', [], 2, appos)], Tail], Ws).
tail_verbe(fr, _, [w(tient, tenir, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root)]).
tail_verbe(en, _, [w(stands, stand, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root)]).
prep_mot(none, _, []).
prep_mot(du, Y, [w(du, du, 'DET', ['Definite'='Ind', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], Y, det)]).
prep_mot(des, Y, [w(des, un, 'DET', ['Definite'='Ind', 'Number'='Plur', 'PronType'='Art'], Y, det)]).
prep_mot(de, Y, [w(de, de, 'ADP', [], Y, case)]).
prep_mot(of, Y, [w(of, of, 'ADP', [], Y, case)]).
inter_mot(none, _, []).
inter_mot(adj, Y, [w(grand, grand, 'ADJ', ['Number'='Sing'], Y, amod)]).
inter_mot(num, Y, [w(deux, deux, 'NUM', ['NumType'='Card'], Y, nummod)]).
inter_mot(det, Y, [w(le, le, 'DET', ['Definite'='Def', 'Number'='Sing', 'PronType'='Art'], Y, det)]).
inter_mot(adv, Y, [w(très, très, 'ADV', [], Y, advmod)]).

genitif(L, Tete, Prep, Inter, Punct, Y, C) :- genitif_mots(L, Tete, Prep, Inter, Punct, Y, nu, Ws), synth(L, Ws, C).
genitif_v(L, Tete, Prep, Inter, Punct, Y, C) :- genitif_mots(L, Tete, Prep, Inter, Punct, Y, verbe, Ws), synth(L, Ws, C).

has_meme(C) :- atomes_du(C, As), memberchk(meme(_, _), As).
est_c16(C) :- c_raisons(C, Rs), a_raison(c16, Rs).
est_c17(C) :- c_raisons(C, Rs), a_raison(c17, Rs).
est_c18(C) :- c_raisons(C, Rs), a_raison(c18, Rs).
est_c19(C) :- c_raisons(C, Rs), a_raison(c19, Rs).
est_c15(C) :- c_raisons(C, Rs), a_raison(c15, Rs).

% une absolue : « Marc, une corde <Prep> <Corps>, tient » (Y = corde, apposé à Marc ; Corps dépend de corde, introduit par Prep ; Marc est le sujet du verbe :
% le libellé est une scène, comme 11H(MARK)61) ; Virgule : oui | non (les deux virgules du libellé réel, ou aucune)
absolue_mots(L, Prep, Corps, Virgule, Ws) :-
    ( Virgule == oui -> KV = 1 ; KV = 0 ),
    Ci is 3 + KV, Oi is Ci + 2, Vi is Oi + KV + 1,            % rangs de « corde », de <Corps> et du verbe : Marc(1) [,] une corde Prep Corps [,] Verbe
    ( KV =:= 1 -> V1 = [w(',', ',', 'PUNCT', [], Ci, punct)], V2 = [w(',', ',', 'PUNCT', [], Ci, punct)] ; V1 = [], V2 = [] ),
    (   L == fr
    ->  Nom = 'Marc', Cord = corde, Une = w(une, un, 'DET', ['Definite'='Ind', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], Ci, det), Tr = ['Gender'='Masc', 'Number'='Sing']
    ;   Nom = 'Mark', Cord = rope, Une = w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], Ci, det), Tr = ['Number'='Sing'] ),
    tail_verbe(L, Vi, Tail),
    append([[w(Nom, Nom, 'PROPN', [], Vi, nsubj)], V1, [Une, w(Cord, Cord, 'NOUN', ['Number'='Sing'], 1, appos), w(Prep, Prep, 'ADP', [], Oi, case), w(Corps, Corps, 'NOUN', Tr, Ci, nmod)], V2, Tail], Ws).

absolue(L, Prep, Corps, Virgule, C) :- absolue_mots(L, Prep, Corps, Virgule, Ws), synth(L, Ws, C).

% un repère : « <Prep> <det> bataille » ; Upos : 'ADP' | 'SCONJ' | 'ADV'
repere_mots(L, Prep, Upos, Ws) :-
    ( Upos == 'ADV' -> Dep = advmod ; Upos == 'SCONJ' -> Dep = mark ; Dep = case ),
    ( L == fr -> N = bataille ; N = battle ),
    w_det(L, 3, D),
    Ws = [w(Prep, Prep, Upos, [], 3, Dep), D, w(N, N, 'NOUN', ['Number'='Sing'], 0, root)].
repere(L, Prep, Upos, C) :- repere_mots(L, Prep, Upos, Ws), synth(L, Ws, C).

% un adversaire : « bataille <de> [the] <X> <Rel> <Y> » (X : tête du complément du génitif ; Y : nom propre rattaché à X, comme dans 71Z21 ; Rel : against | contre | with | avec)
adversaire_mots(L, XForme, XUpos, Rel, Y, Ws) :-
    (   XUpos == 'PROPN' -> XTr = [] ; XTr = ['Number'='Plur'] ),
    (   L == en
    ->  Ws = [ w(battle, battle, 'NOUN', ['Number'='Sing'], 0, root), w(of, of, 'ADP', [], 4, case),
               w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 4, det), w(XForme, XForme, XUpos, XTr, 1, nmod),
               w(Rel, Rel, 'ADP', [], 6, case), w(Y, Y, 'PROPN', [], 4, nmod) ]
    ;   Ws = [ w(bataille, bataille, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root), w(de, de, 'ADP', [], 3, case),
               w(XForme, XForme, XUpos, XTr, 1, nmod), w(Rel, Rel, 'ADP', [], 5, case), w(Y, Y, 'PROPN', [], 3, nmod) ]
    ).

:- begin_tests(lot2_synthetiques, [condition(base_disponible), setup(charger_la_base)]).

% ---------------------------------------------------------------- C15 : negation_de_modificateur(Mot)
% positif (fr, « non » ADV devant un adjectif exigé en propriete) : « pierres non précieuses »
c15_fr_adj(Ws) :-
    Ws = [ w(pierres, pierre, 'NOUN', ['Gender'='Fem', 'Number'='Plur'], 0, root),
           w(non, non, 'ADV', ['Polarity'='Neg'], 3, advmod),
           w(précieuses, précieux, 'ADJ', ['Gender'='Fem', 'Number'='Plur'], 1, amod) ].
test(c15_positif_fr_adjectif) :-
    c15_fr_adj(Ws), synth(fr, Ws, C), c_raisons(C, Rs), atomes_du(C, As),
    assertion(memberchk(propriete(_, précieux), As)),                      % prémisse : le lemme est exigé positivement
    assertion(c_statut(C, partielle)), assertion(a_raison(c15, Rs)),
    forall(raison_de(c15, Rs, R), assertion(arguments_coherents(c15, R, As))).
% positif (fr, « non » devant un nom exigé en type) : « non violence »
test(c15_positif_fr_nom) :-
    Ws = [ w(non, non, 'ADV', ['Polarity'='Neg'], 2, advmod), w(violence, violence, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root) ],
    synth(fr, Ws, C), atomes_du(C, As),
    assertion(memberchk(type(_, violence), As)),
    assertion(partielle_avec(C, c15)).
% positif (en, « not » PART) : « not aggressive activities »
test(c15_positif_en_not_part) :-
    Ws = [ w(not, not, 'PART', ['Polarity'='Neg'], 2, advmod), w(aggressive, aggressive, 'ADJ', [], 3, amod), w(activities, activity, 'NOUN', ['Number'='Plur'], 0, root) ],
    synth(en, Ws, C), atomes_du(C, As),
    assertion(memberchk(propriete(_, aggressive), As)),
    assertion(partielle_avec(C, c15)).
% négatif : la même lecture sans « non » : la ligne n'est pas touchée (aucune raison du lot)
test(c15_negatif_sans_non) :-
    Ws = [ w(pierres, pierre, 'NOUN', ['Gender'='Fem', 'Number'='Plur'], 0, root),
           w(précieuses, précieux, 'ADJ', ['Gender'='Fem', 'Number'='Plur'], 1, amod) ],
    synth(fr, Ws, C), c_raisons(C, Rs),
    assertion(sans_raison_du_lot(Rs)), assertion(c_statut(C, compilee)).
% négatif : la tête de « non » est un verbe (evenement, ni type ni propriete) : « Abraham non priant »
test(c15_negatif_tete_verbe) :-
    Ws = [ w('Abraham', 'Abraham', 'PROPN', [], 3, nsubj), w(non, non, 'ADV', ['Polarity'='Neg'], 3, advmod),
           w(priant, prier, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root) ],
    synth(fr, Ws, C), atomes_du(C, As),
    assertion(\+ memberchk(type(_, prier), As)), assertion(\+ memberchk(propriete(_, prier), As)),
    c_raisons(C, Rs), assertion(\+ a_raison(c15, Rs)).
% négatif : la tête de « non » est un nom propre (nom/2 seulement) : « non Abraham »
test(c15_negatif_tete_nom_propre) :-
    Ws = [ w(non, non, 'ADV', ['Polarity'='Neg'], 2, advmod), w('Abraham', 'Abraham', 'PROPN', [], 0, root) ],
    synth(fr, Ws, C), atomes_du(C, As),
    assertion(\+ memberchk(type(_, 'Abraham'), As)), assertion(\+ memberchk(propriete(_, 'Abraham'), As)),
    c_raisons(C, Rs), assertion(\+ a_raison(c15, Rs)).
% cas limite : l'étiquette compte : « not » étiqueté ADV (et non PART), « non » étiqueté PART (et non ADV) ne retiennent pas (§ 2 : « non » (ADV), « not » (PART))
test(c15_limite_etiquette_ADV_PART, [forall(member(Forme-Tag-L, [not-'ADV'-en, non-'PART'-fr]))]) :-
    ( L == en -> Adj = aggressive, N = activity ; Adj = agressif, N = activité ),
    Ws = [ w(Forme, Forme, Tag, ['Polarity'='Neg'], 2, advmod), w(Adj, Adj, 'ADJ', [], 3, amod), w(N, N, 'NOUN', [], 0, root) ],
    synth(L, Ws, C), atomes_du(C, As),
    assertion(memberchk(propriete(_, Adj), As)),
    c_raisons(C, Rs), assertion(\+ a_raison(c15, Rs)).
% cas limite : « non » dans la lecture du libellé et son lemme exigé seulement par un `type` : le nom « violence » (déjà cité) ; la ligne reste partielle avec la raison
% cas limite (invariant) : la raison est ajoutée, Q_s garde le type et la propriété exigés (rien n'est retiré de la requête)
test(c15_q_s_inchangee_par_la_raison) :-
    c15_fr_adj(Ws), synth(fr, Ws, C), atomes_du(C, As),
    assertion(memberchk(type(_, pierre), As)), assertion(memberchk(propriete(_, précieux), As)).

% ---------------------------------------------------------------- C16 : genitif_lu_comme_identite(X, Y)
% positif : « la mort du Pharaon » (la lecture de 71E1135 : « du » DET, Pharaon apposé)
test(c16_positif_mort_du_pharaon) :-
    genitif(fr, mort, du, none, none, 'Pharaon', C),
    assertion(has_meme(C)),
    assertion(partielle_avec(C, c16)),
    c_raisons(C, Rs), atomes_du(C, As), forall(raison_de(c16, Rs, R), assertion(arguments_coherents(c16, R, As))).
% positif : « de » (ADP), « des » (DET), « of » (en)
test(c16_positif_de_des_of, [forall(member(L-Prep, [fr-de, fr-des, en-of, fr-du]))]) :-
    ( L == en -> Tete = death ; Tete = mort ),
    genitif(L, Tete, Prep, none, none, 'Pharaon', C),
    assertion(has_meme(C)), assertion(partielle_avec(C, c16)).
% positif : on saute les adjectifs, les numéraux et les autres déterminants entre « de » et Y
test(c16_positif_on_saute_adjectif_numeral_determinant, [forall(member(Inter, [adj, num, det]))]) :-
    genitif(fr, mort, de, Inter, none, 'Pharaon', C),
    assertion(has_meme(C)), assertion(partielle_avec(C, c16)).
% négatif : « ville de Rome » et toute la liste appositive fermée du § 2 (français) : aucune raison ; la tête hors liste du même gabarit en a une
test(c16_negatif_liste_appositive_fr, [forall(member(Tete, [ville, cité, île, mont, montagne, royaume, pays, terre, fleuve, rivière, nom, ordre, mois]))]) :-
    genitif(fr, Tete, du, none, none, 'Rome', C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c16, Rs)),
    genitif(fr, mort, du, none, none, 'Rome', C0),                       % le jumeau métamorphique : la seule différence est la tête
    assertion(partielle_avec(C0, c16)).
test(c16_negatif_ville_de_rome_prep_de) :-
    genitif(fr, ville, de, none, none, 'Rome', C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c16, Rs)).
test(c16_negatif_liste_appositive_en, [forall(member(Tete, [city, island, mount, kingdom, land, river, name, order, month]))]) :-
    genitif(en, Tete, of, none, none, 'Rome', C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c16, Rs)),
    genitif(en, death, of, none, none, 'Rome', C0),
    assertion(partielle_avec(C0, c16)).
% cas limite : la liste est FERMÉE : « la fête de Pâques » (DIAGNOSTIC § 3 : « elle bloquerait à tort ») est retenue, comme toute tête hors liste
test(c16_limite_liste_fermee_fete_de_paques, [forall(member(Tete, [fête, partie, allié, symbole]))]) :-
    genitif(fr, Tete, de, none, none, 'Pâques', C),
    assertion(has_meme(C)), assertion(partielle_avec(C, c16)).
% négatif : une apposition sans « de » (« le roi Latinus ») n'est pas un génitif
test(c16_negatif_apposition_sans_de) :-
    genitif(fr, roi, none, none, none, 'Latinus', C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c16, Rs)).
% négatif : une ponctuation entre X et Y (« la mort, du Pharaon, tient ») ; jumeau sans ponctuation, même cadre : retenu
test(c16_negatif_ponctuation_entre_x_et_y) :-
    genitif_v(fr, mort, du, none, virgule_apres_tete, 'Pharaon', C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c16, Rs)),
    genitif_v(fr, mort, du, none, none, 'Pharaon', C0),
    assertion(has_meme(C0)), assertion(partielle_avec(C0, c16)).
% négatif : un mot non sauté (un adverbe) entre « de » et Y : le premier mot avant Y n'est pas « de »
test(c16_negatif_mot_non_saute_adverbe) :-
    genitif(fr, mort, de, adv, none, 'Pharaon', C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c16, Rs)).
% cas limite : « Psammétique, roi d'Égypte » seul (apposition après une virgule, « d' » après le roi, mais aucune identité de génitif) : pas de C16
test(c16_limite_psammetique_roi_d_egypte) :-
    Ws = [ w('Psammétique', 'Psammétique', 'PROPN', [], 0, root), w(',', ',', 'PUNCT', [], 3, punct),
           w(roi, roi, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 1, appos), w(de, de, 'ADP', [], 5, case), w('Égypte', 'Égypte', 'PROPN', [], 3, nmod) ],
    synth(fr, Ws, C), c_raisons(C, Rs),
    assertion(\+ a_raison(c16, Rs)).
% les positions sont celles de la lecture (phrase, rang du mot ; § 2) : le génitif est dans la SECONDE phrase (variables e_2_I) ; la raison désigne ces variables
deux_phrases(Tete, C) :-
    chauffer_hote, hote(N),
    mots_lus([w(le, le, 'DET', ['Definite'='Def', 'Number'='Sing', 'PronType'='Art'], 2, det), w(roi, roi, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 0, root),
              w('.', '.', 'PUNCT', [], 2, punct)], Net1, Ms1),
    genitif_mots(fr, Tete, du, none, none, 'Pharaon', nu, Ws2), mots_lus(Ws2, Net2, Ms2),
    atomic_list_concat([Net1, ' ', Net2], Net),
    P = partie(N, fr, 1, propre, Net, [], [phrase(Ms1), phrase(Ms2)]),
    sous_lectures([P, sans(N, en)], voisins(N, fr, C)).
test(c16_positions_de_la_seconde_phrase) :-
    deux_phrases(mort, C), atomes_du(C, As),
    verif(memberchk(meme(X, Y), As)),
    assertion(pos_var(X, 2-_)), assertion(pos_var(Y, 2-_)),
    assertion(partielle_avec(C, c16)),
    c_raisons(C, Rs), assertion(( raison_de(c16, Rs, R), R =.. [_, X1, Y1], meme_variable(X, X1), meme_variable(Y, Y1) )).
test(c16_seconde_phrase_liste_appositive) :-
    deux_phrases(ville, C), atomes_du(C, As),
    assertion(memberchk(meme(_, _), As)),
    c_raisons(C, Rs), assertion(\+ a_raison(c16, Rs)).
% invariant : la requête garde son meme (rien n'est retiré) et la nécessaire n'a pas de meme
test(c16_q_s_garde_son_meme_q_n_sans_meme) :-
    genitif(fr, mort, du, none, none, 'Pharaon', C),
    atomes_du(C, As), assertion(memberchk(meme(_, _), As)),
    c_nec(C, Ne), atomes_de(Ne, AsN), assertion(\+ memberchk(meme(_, _), AsN)).

% ---------------------------------------------------------------- C17 : absolue_lue_comme_apposition(X, Y)
% positif : la virgule, « à/au/aux » et une partie du corps de la liste fermée (fr) ; « in » (en)
test(c17_positif_corde_au_cou) :-
    absolue(fr, au, cou, oui, C),
    assertion(has_meme(C)), assertion(partielle_avec(C, c17)),
    c_raisons(C, Rs), atomes_du(C, As), forall(raison_de(c17, Rs, R), assertion(arguments_coherents(c17, R, As))).
test(c17_positif_toute_la_liste_fr, [forall(( member(Prep, [à, au, aux]), member(Corps, [main, cou, tête, bras, épaule, pied, dos]) ))]) :-
    absolue(fr, Prep, Corps, oui, C),
    assertion(has_meme(C)), assertion(partielle_avec(C, c17)).
test(c17_positif_toute_la_liste_en, [forall(member(Corps, [hand, neck, head, arm, shoulder, foot, back]))]) :-
    absolue(en, in, Corps, oui, C),
    assertion(has_meme(C)), assertion(partielle_avec(C, c17)).
% négatif : un nom qui n'est pas une partie du corps (« une corde au mur »), même gabarit
test(c17_negatif_pas_une_partie_du_corps, [forall(member(Corps, [mur, jardin, bateau]))]) :-
    absolue(fr, au, Corps, oui, C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c17, Rs)),
    absolue(fr, au, cou, oui, C0), assertion(partielle_avec(C0, c17)).   % le jumeau
% négatif : une autre préposition (« sur », « dans ») que à, au, aux, in
test(c17_negatif_autre_preposition, [forall(member(Prep, [sur, dans, avec]))]) :-
    absolue(fr, Prep, cou, oui, C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c17, Rs)).
% négatif : Y ne suit pas une virgule (« Marc une corde au cou »)
test(c17_negatif_sans_virgule) :-
    absolue(fr, au, cou, non, C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c17, Rs)).
% cas limite : sans la liste du corps, C17 retiendrait à tort « the latter in the guise of » (92B421, DIAGNOSTIC § 3) : un nom hors liste (guise) n'est pas retenu
test(c17_limite_en_in_the_guise_of) :-
    absolue(en, in, guise, oui, C),
    assertion(has_meme(C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c17, Rs)),
    absolue(en, in, hand, oui, C0), assertion(partielle_avec(C0, c17)).

% ---------------------------------------------------------------- C18 : repere_temporel_perdu(Mot)
% positif : chaque préposition de la liste française (ADP) et de la liste anglaise (ADP) sans forme dans les relation de Q_s
test(c18_positif_liste_fr_adp, [forall(member(Prep, [après, avant, pendant, durant, lors, depuis]))]) :-
    repere(fr, Prep, 'ADP', C),
    atomes_du(C, As), assertion(\+ memberchk(relation(_, Prep, _), As)),   % prémisse du cas
    assertion(partielle_avec(C, c18)),
    c_raisons(C, Rs), forall(raison_de(c18, Rs, R), assertion(arguments_coherents(c18, R, As))).
test(c18_positif_liste_en_adp, [forall(member(Prep, [after, during, since, until]))]) :-
    repere(en, Prep, 'ADP', C),
    atomes_du(C, As), assertion(\+ memberchk(relation(_, Prep, _), As)),
    assertion(partielle_avec(C, c18)).
test(c18_positif_sconj, [forall(member(Prep, [while, since, until]))]) :-
    Ws = [ w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(prays, pray, 'VERB', ['Tense'='Pres', 'VerbForm'='Fin'], 0, root),
           w(Prep, Prep, 'SCONJ', [], 5, mark), w('Lot', 'Lot', 'PROPN', [], 5, nsubj), w(sleeps, sleep, 'VERB', ['Tense'='Pres', 'VerbForm'='Fin'], 2, advcl) ],
    synth(en, Ws, C), atomes_du(C, As),
    assertion(\+ memberchk(relation(_, Prep, _), As)),
    assertion(partielle_avec(C, c18)).
% positif : « jusqu' » (forme élidée de la liste française)
test(c18_positif_jusqu) :-
    Ws = [ w('jusqu\'', 'jusque', 'ADP', [], 4, case), w(à, à, 'ADP', [], 4, case), w(la, le, 'DET', ['Definite'='Def', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], 4, det),
           w(fin, fin, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root) ],
    synth(fr, Ws, C), atomes_du(C, As),
    assertion(\+ memberchk(relation(_, 'jusqu\'', _), As)),
    assertion(partielle_avec(C, c18)).
% positif (P-5) : « jusque » écrit en toutes lettres, ADP : la liste est lue par forme OU lemme ; retenu si Q_s n'a pas de relation jusque
test(c18_positif_jusque_forme, [forall(member(Prep, [jusque, 'jusqu\'']))]) :-
    repere_mots(fr, Prep, 'ADP', Ws), synth(fr, Ws, C), atomes_du(C, As),
    (   memberchk(relation(_, R, _), As), memberchk(R, [jusque, 'jusqu\'']) -> c_raisons(C, Rs), assertion(\+ a_raison(c18, Rs))
    ;   assertion(partielle_avec(C, c18)) ).
% négatif (P-5) : « jusque » étiqueté ADV n'est pas retenu (P-2)
test(c18_negatif_jusque_adv) :-
    repere_mots(fr, jusque, 'ADV', Ws), synth(fr, Ws, C), c_raisons(C, Rs), assertion(\+ a_raison(c18, Rs)).
% négatif : la même forme étiquetée ADV (§ 2 : ADP ou SCONJ) ; le jumeau ADP est retenu
test(c18_negatif_etiquette_adv, [forall(member(L-Prep, [fr-après, fr-avant, en-after, en-during]))]) :-
    repere(L, Prep, 'ADV', C), c_raisons(C, Rs), assertion(\+ a_raison(c18, Rs)),
    repere(L, Prep, 'ADP', C0), assertion(partielle_avec(C0, c18)).
% négatif : une préposition hors des listes (« sur », « devant », « on », « behind »)
test(c18_negatif_preposition_hors_liste, [forall(member(L-Prep, [fr-sur, fr-devant, fr-avec, en-on, en-behind, en-with]))]) :-
    repere(L, Prep, 'ADP', C), c_raisons(C, Rs), assertion(\+ a_raison(c18, Rs)).
% négatif : les listes sont par langue : un mot anglais de la liste dans une lecture française n'est pas un repère français, et réciproquement
test(c18_negatif_liste_de_l_autre_langue, [forall(member(L-Prep, [fr-during, fr-after, en-pendant, en-après]))]) :-
    repere(L, Prep, 'ADP', C), c_raisons(C, Rs), assertion(\+ a_raison(c18, Rs)).
% « before » (en) : retenu seulement si le libellé français de la même notation a « avant » ou « après » étiqueté ADP
test(c18_before_avec_avant_adp_fr) :-
    repere_mots(en, before, 'ADP', WsEn), repere_mots(fr, avant, 'ADP', WsFr),
    synth2(WsEn, WsFr, en, C), atomes_du(C, As),
    assertion(\+ memberchk(relation(_, before, _), As)),
    assertion(partielle_avec(C, c18)).
test(c18_before_avec_apres_adp_fr) :-
    repere_mots(en, before, 'ADP', WsEn), repere_mots(fr, après, 'ADP', WsFr),
    synth2(WsEn, WsFr, en, C),
    assertion(partielle_avec(C, c18)).
% négatif : « before » spatial : le libellé français dit « devant »
test(c18_before_spatial_devant_fr) :-
    repere_mots(en, before, 'ADP', WsEn), repere_mots(fr, devant, 'ADP', WsFr),
    synth2(WsEn, WsFr, en, C), c_raisons(C, Rs),
    assertion(\+ a_raison(c18, Rs)).
% négatif : « avant » du libellé français étiqueté autre chose que ADP (le « à l'avant » nom, DIAGNOSTIC § 3) : « before » n'est pas retenu
test(c18_before_avec_avant_non_adp_fr, [forall(member(Tag, ['NOUN', 'ADV']))]) :-
    repere_mots(en, before, 'ADP', WsEn), repere_mots(fr, avant, Tag, WsFr),
    synth2(WsEn, WsFr, en, C), c_raisons(C, Rs),
    assertion(\+ a_raison(c18, Rs)).
% négatif (cas limite) : « before » sans libellé français de la même notation
test(c18_before_sans_libelle_francais) :-
    repere_mots(en, before, 'ADP', WsEn), chauffer_hote, hote(N), partie_synth(N, en, WsEn, [], P),
    sous_lectures([P, sans(N, fr)], voisins(N, en, C)),
    c_raisons(C, Rs), assertion(\+ a_raison(c18, Rs)).
% négatif : le mot français « avant » dans le libellé français n'est pas un repère perdu pour « before » SI le libellé anglais n'a pas « before »
%   (la ligne anglaise « after » est retenue par after seulement : il n'y a pas de before)
test(c18_en_after_independant_du_francais) :-
    repere_mots(en, after, 'ADP', WsEn), repere_mots(fr, devant, 'ADP', WsFr),
    synth2(WsEn, WsFr, en, C), atomes_du(C, As),
    assertion(\+ memberchk(relation(_, after, _), As)),
    assertion(partielle_avec(C, c18)).

% ---------------------------------------------------------------- C19 : adversaire_mal_rattache(X, Y)
% positif : « battle of the Maccabees against Bacchides » (71Z21) et son équivalent français : X (nom propre) n'a ni type ni evenement
test(c19_positif_en) :-
    adversaire_mots(en, 'Maccabees', 'PROPN', against, 'Bacchides', Ws), synth(en, Ws, C), atomes_du(C, As),
    verif(memberchk(relation(X, against, Y), As)), assertion(\+ memberchk(type(X, _), As)),
    assertion(partielle_avec(C, c19)),
    c_raisons(C, Rs), assertion(( raison_de(c19, Rs, R), R =.. [_, X1, Y1], meme_variable(X, X1), meme_variable(Y, Y1) )).
test(c19_positif_fr) :-
    adversaire_mots(fr, 'Maccabées', 'PROPN', contre, 'Bacchides', Ws), synth(fr, Ws, C), atomes_du(C, As),
    verif(memberchk(relation(X, contre, _), As)), assertion(\+ memberchk(type(X, _), As)),
    assertion(partielle_avec(C, c19)).
% positif : le génitif écrit « du » ou « des » (G ∈ {of, de, du, des, 's}, § 2) : « bataille du Pharaon contre Bacchides », « bataille des Maccabées contre Bacchides »
test(c19_positif_genitif_du_des, [forall(member(G-X, [du-'Pharaon', des-'Maccabées']))]) :-
    Ws = [ w(bataille, bataille, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root), w(G, G, 'ADP', [], 3, case),
           w(X, X, 'PROPN', [], 1, nmod), w(contre, contre, 'ADP', [], 5, case), w('Bacchides', 'Bacchides', 'PROPN', [], 3, nmod) ],
    synth(fr, Ws, C), atomes_du(C, As),
    verif(memberchk(relation(H, G, Xv), As)),                                % prémisse : le génitif est dans Q_s sous la forme du ou des
    verif(memberchk(relation(Xv, contre, Yv), As)), assertion(\+ memberchk(type(Xv, _), As)), assertion(\+ memberchk(evenement(Xv, _), As)),
    assertion(precede(H, Xv)),
    assertion(partielle_avec(C, c19)),
    c_raisons(C, Rs), assertion(( raison_de(c19, Rs, R), R =.. [_, X1, Y1], meme_variable(Xv, X1), meme_variable(Yv, Y1) )).
% négatif (jumeau) : « des » déterminant indéfini (lemme « un ») n'est pas un génitif : aucune relation de génitif vers X, la raison n'est pas ajoutée
test(c19_negatif_des_determinant, [forall(member(L, [fr]))]) :-
    Ws = [ w(bataille, bataille, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root), w(des, un, 'DET', ['Definite'='Ind', 'Number'='Plur', 'PronType'='Art'], 3, det),
           w('Maccabées', 'Maccabées', 'PROPN', [], 1, nmod), w(contre, contre, 'ADP', [], 5, case), w('Bacchides', 'Bacchides', 'PROPN', [], 3, nmod) ],
    synth(L, Ws, C), atomes_du(C, As),
    assertion(\+ ( member(relation(_, G, _), As), memberchk(G, [de, du, des, of]) )),
    c_raisons(C, Rs), assertion(\+ a_raison(c19, Rs)).
% négatif (jumeau métamorphique) : X est un nom COMMUN (il a un type : « battle of the armies against Bacchides ») : la raison disparaît
test(c19_negatif_x_a_un_type, [forall(member(L-Rel-XForme, [en-against-armies, fr-contre-armées]))]) :-
    adversaire_mots(L, XForme, 'NOUN', Rel, 'Bacchides', Ws), synth(L, Ws, C), atomes_du(C, As),
    verif(memberchk(relation(X, Rel, _), As)), assertion(memberchk(type(X, _), As)),
    c_raisons(C, Rs), assertion(\+ a_raison(c19, Rs)).
% négatif : « against » attaché directement à la tête typée (« battle against Bacchides ») : X = battle a un type
test(c19_negatif_attache_a_la_tete) :-
    Ws = [ w(battle, battle, 'NOUN', ['Number'='Sing'], 0, root), w(against, against, 'ADP', [], 3, case), w('Bacchides', 'Bacchides', 'PROPN', [], 1, nmod) ],
    synth(en, Ws, C), c_raisons(C, Rs), assertion(\+ a_raison(c19, Rs)).
% négatif : une autre préposition (« with ») : R n'est ni against ni contre
test(c19_negatif_autre_preposition, [forall(member(L-Rel, [en-with, fr-avec]))]) :-
    ( L == en -> Sj = 'Maccabees' ; Sj = 'Maccabées' ),
    adversaire_mots(L, Sj, 'PROPN', Rel, 'Bacchides', Ws), synth(L, Ws, C),
    c_raisons(C, Rs), assertion(\+ a_raison(c19, Rs)).
% cas limite : le génitif possessif « 's » : H (men) suit X (Gideon) dans le libellé : la condition « H précède X » n'est pas remplie
test(c19_limite_h_ne_precede_pas_x) :-
    Ws = [ w('Gideon', 'Gideon', 'PROPN', [], 3, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 1, case), w(men, man, 'NOUN', ['Number'='Plur'], 0, root),
           w(against, against, 'ADP', [], 5, case), w('Bacchides', 'Bacchides', 'PROPN', [], 1, nmod) ],
    synth(en, Ws, C), atomes_du(C, As),
    verif(memberchk(relation(X, against, _), As)), assertion(\+ memberchk(type(X, _), As)),   % prémisse : X = Gideon, sans type, objet d'un génitif 's
    verif(memberchk(relation(H, '\'s', X), As)), assertion(\+ precede(H, X)),
    c_raisons(C, Rs), assertion(\+ a_raison(c19, Rs)).
% cas limite : la même relation avec le génitif AVANT X est retenue (jumeau) : « battle of Gideon against Bacchides »
test(c19_jumeau_h_precede_x) :-
    adversaire_mots(en, 'Gideon', 'PROPN', against, 'Bacchides', Ws), synth(en, Ws, C),
    assertion(partielle_avec(C, c19)).
% invariant : Q_s garde sa relation against/contre (la raison est ajoutée, la requête n'est pas modifiée)
test(c19_q_s_garde_sa_relation) :-
    adversaire_mots(en, 'Maccabees', 'PROPN', against, 'Bacchides', Ws), synth(en, Ws, C), atomes_du(C, As),
    assertion(memberchk(relation(_, against, _), As)).

:- end_tests(lot2_synthetiques).

% ================================================================================================================================
% Les générateurs à graine : C15, C16, C17, C18 ; l'attendu est la condition du § 2 écrite ici
% ================================================================================================================================

% ---- C16 : formule fermée sur les paramètres du gabarit « la <Tete> <Prep> [<Inter>] <Y> » (le meme est une prémisse du gabarit)
pool_tetes(fr, [mort, partie, fête, symbole, allié, vainqueur, ville, cité, île, mont, montagne, royaume, pays, terre, fleuve, rivière, nom, ordre, mois]).
pool_tetes(en, [death, part, feast, symbol, ally, city, island, mount, kingdom, land, river, name, order, month]).
pool_preps(fr, [none, du, des, de]).
pool_preps(en, [none, of]).
pool_inters([none, none, none, adj, num, det, adv]).
pool_puncts([none, none, none, virgule_apres_tete]).
pool_ys(['Pharaon', 'Rome', 'Moïse', 'Latinus']).

% l'attendu de C16 sur un gabarit : retenu ssi un « de » précède Y (en sautant adjectifs, numéraux, déterminants), sans ponctuation, tête hors liste
attendu_c16(Tete, Prep, Inter, Punct) :-
    Prep \== none, Punct == none, Inter \== adv,
    liste_appositive(Liste), \+ memberchk(Tete, Liste).

serie_c16(N) :-
    findall(ok, ( between(1, N, _),
                  random_member(L, [fr, fr, en]),
                  pool_tetes(L, Ts), random_member(Tete, Ts),
                  pool_preps(L, Ps), random_member(Prep, Ps),
                  pool_inters(Is), random_member(Inter, Is),
                  pool_puncts(Pu), random_member(Punct, Pu),
                  pool_ys(Ys), random_member(Y, Ys),
                  verifier_c16(L, Tete, Prep, Inter, Punct, Y) ), Oks),
    length(Oks, K), assertion(K =:= N).
verifier_c16(L, Tete, Prep, Inter, Punct, Y) :-
    genitif_v(L, Tete, Prep, Inter, Punct, Y, C), c_raisons(C, Rs),
    assertion(has_meme(C)),                                                % prémisse du gabarit : l'apposition produit un meme
    (   attendu_c16(Tete, Prep, Inter, Punct) -> Att = oui ; Att = non ),
    (   a_raison(c16, Rs) -> Obt = oui ; Obt = non ),
    (   Att == Obt -> true
    ;   format(user_error, "generateur c16 : ~q attendu ~w obtenu ~w~n", [g(L, Tete, Prep, Inter, Punct, Y), Att, Obt]), fail ),
    (   Att == oui -> assertion(c_statut(C, partielle)) ; true ).

% ---- C17 : « Marc, une corde <Prep> <Corps> » : retenu ssi virgule, préposition à/au/aux/in et partie du corps
pool_preps_abs(fr, [à, au, aux, sur, dans, avec]).
pool_preps_abs(en, [in, on, with, near]).
pool_corps(fr, [main, cou, tête, bras, épaule, pied, dos, mur, jardin, arbre]).
pool_corps(en, [hand, neck, head, arm, shoulder, foot, back, wall, garden, tree]).
attendu_c17(Prep, Corps, Virgule) :-
    Virgule == oui, memberchk(Prep, [à, au, aux, in]),
    corps_fr_en(Cs), memberchk(Corps, Cs).
serie_c17(N) :-
    findall(ok, ( between(1, N, _),
                  random_member(L, [fr, en]),
                  pool_preps_abs(L, Ps), random_member(Prep, Ps),
                  pool_corps(L, Cs), random_member(Corps, Cs),
                  random_member(Virgule, [oui, oui, non]),
                  absolue(L, Prep, Corps, Virgule, C), c_raisons(C, Rs),
                  assertion(has_meme(C)),
                  ( attendu_c17(Prep, Corps, Virgule) -> Att = oui ; Att = non ),
                  ( a_raison(c17, Rs) -> Obt = oui ; Obt = non ),
                  ( Att == Obt -> true ; format(user_error, "generateur c17 : ~q attendu ~w obtenu ~w~n", [a(L, Prep, Corps, Virgule), Att, Obt]), fail ) ), Oks),
    length(Oks, K), assertion(K =:= N).

% ---- C18 : « <Prep> <det> bataille » ; l'attendu est la définition du § 2 sur la lecture et sur Q_s (la forme n'a pas de relation) ;
%      « before » : le libellé français de la même notation (avant ADP, après ADP, devant ADP, avant NOUN, aucun)
pool_reperes(fr, [après, avant, pendant, durant, lors, depuis, sur, devant, avec, selon]).
pool_reperes(en, [after, during, while, since, until, before, on, behind, with, near]).
pool_upos(['ADP', 'ADP', 'ADP', 'SCONJ', 'ADV']).
pool_fr_avant([avant_adp, apres_adp, devant, avant_nom, aucun]).
fr_partenaire(avant_adp, Ws) :- repere_mots(fr, avant, 'ADP', Ws).
fr_partenaire(apres_adp, Ws) :- repere_mots(fr, après, 'ADP', Ws).
fr_partenaire(devant, Ws) :- repere_mots(fr, devant, 'ADP', Ws).
fr_partenaire(avant_nom, Ws) :- repere_mots(fr, avant, 'NOUN', Ws).
fr_partenaire(aucun, none).
attendu_c18(L, Prep, Upos, FrKind, AsRel) :-
    memberchk(Upos, ['ADP', 'SCONJ']),
    (   L == fr -> t_fr(Fr), memberchk(Prep, Fr)
    ;   L == en, ( t_en(En), memberchk(Prep, En) ; Prep == before, memberchk(FrKind, [avant_adp, apres_adp]) )
    ),
    \+ memberchk(Prep, AsRel).
serie_c18(N) :-
    findall(ok, ( between(1, N, _),
                  random_member(L, [fr, en, en]),
                  pool_reperes(L, Ps), random_member(Prep, Ps),
                  pool_upos(Us), random_member(Upos, Us),
                  pool_fr_avant(Ks), random_member(FrKind, Ks),
                  verifier_c18(L, Prep, Upos, FrKind) ), Oks),
    length(Oks, K), assertion(K =:= N).
verifier_c18(L, Prep, Upos, FrKind) :-
    repere_mots(L, Prep, Upos, WsL), hote(N),
    (   L == en, fr_partenaire(FrKind, WsFr), WsFr \== none
    ->  synth2(WsL, WsFr, en, C)
    ;   synth(L, WsL, C) ),
    atomes_du(C, As), findall(R, member(relation(_, R, _), As), AsRel),
    c_raisons(C, Rs),
    (   attendu_c18(L, Prep, Upos, FrKind, AsRel) -> Att = oui ; Att = non ),
    (   a_raison(c18, Rs) -> Obt = oui ; Obt = non ),
    (   Att == Obt -> true
    ;   format(user_error, "generateur c18 : ~q (notation ~w) attendu ~w obtenu ~w~n", [t(L, Prep, Upos, FrKind), N, Att, Obt]), fail ).

% ---- C15 : « non/not » + tête ; l'attendu est la définition du § 2 : (non ADV | not PART) dont la tête a un lemme exigé par type/propriete de Q_s
pool_negateurs(fr, [non-'ADV', non-'ADV', non-'PART', non-'INTJ']).
pool_negateurs(en, [not-'PART', not-'PART', not-'ADV', not-'ADJ']).
pool_tetes_n(fr, adj, [précieux, agressif, officiel, réciproque, biblique]).
pool_tetes_n(fr, nom, [violence, ordre, guerre]).
pool_tetes_n(fr, verbe, [prier, venir, chanter]).
pool_tetes_n(fr, propre, ['Abraham', 'Moïse']).
pool_tetes_n(en, adj, [aggressive, official, mutual, biblical]).
pool_tetes_n(en, nom, [violence, order, war]).
pool_tetes_n(en, verbe, [pray, come, sing]).
pool_tetes_n(en, propre, ['Abraham', 'Moses']).
negation_mots(Genre, Neg-Upos, Lm, Ws) :-
    (   Genre == adj
    ->  Ws = [w(activité, activité, 'NOUN', ['Number'='Sing'], 0, root), w(Neg, Neg, Upos, ['Polarity'='Neg'], 3, advmod), w(Lm, Lm, 'ADJ', ['Number'='Sing'], 1, amod)]
    ;   Genre == nom
    ->  Ws = [w(Neg, Neg, Upos, ['Polarity'='Neg'], 2, advmod), w(Lm, Lm, 'NOUN', ['Number'='Sing'], 0, root)]
    ;   Genre == verbe
    ->  Ws = [w('Abraham', 'Abraham', 'PROPN', [], 3, nsubj), w(Neg, Neg, Upos, ['Polarity'='Neg'], 3, advmod), w(Lm, Lm, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root)]
    ;   Ws = [w(Neg, Neg, Upos, ['Polarity'='Neg'], 2, advmod), w(Lm, Lm, 'PROPN', [], 0, root)]
    ).
serie_c15(N) :-
    findall(ok, ( between(1, N, _),
                  random_member(L, [fr, en]),
                  pool_negateurs(L, Ns), random_member(Neg, Ns),
                  random_member(Genre, [adj, adj, nom, verbe, propre]),
                  pool_tetes_n(L, Genre, Lms), random_member(Lm, Lms),
                  negation_mots(Genre, Neg, Lm, Ws), synth(L, Ws, C),
                  atomes_du(C, As), c_raisons(C, Rs),
                  Neg = Forme-Upos,
                  (   nega(Forme, Upos), ( memberchk(type(_, Lm), As) ; memberchk(propriete(_, Lm), As) ) -> Att = oui ; Att = non ),
                  ( a_raison(c15, Rs) -> Obt = oui ; Obt = non ),
                  ( Att == Obt -> true ; format(user_error, "generateur c15 : ~q attendu ~w obtenu ~w~n", [n(L, Neg, Genre, Lm), Att, Obt]), fail ),
                  ( Att == oui -> assertion(c_statut(C, partielle)) ; true ) ), Oks),
    length(Oks, K), assertion(K =:= N).

% un témoin de non-vacuité : la série de 40 tirages de chaque détecteur contient des cas retenus ET des cas non retenus (calculé sur l'attendu, sans compiler)
non_vacuite(Gen, N) :-
    findall(Att, ( between(1, N, _), attendu_tire(Gen, Att) ), Atts),
    assertion(memberchk(oui, Atts)), assertion(memberchk(non, Atts)).
attendu_tire(c16, Att) :-
    random_member(L, [fr, fr, en]), pool_tetes(L, Ts), random_member(Tete, Ts), pool_preps(L, Ps), random_member(Prep, Ps),
    pool_inters(Is), random_member(Inter, Is), pool_puncts(Pu), random_member(Punct, Pu),
    ( attendu_c16(Tete, Prep, Inter, Punct) -> Att = oui ; Att = non ).
attendu_tire(c17, Att) :-
    random_member(L, [fr, en]), pool_preps_abs(L, Ps), random_member(Prep, Ps), pool_corps(L, Cs), random_member(Corps, Cs),
    random_member(Virgule, [oui, oui, non]),
    ( attendu_c17(Prep, Corps, Virgule) -> Att = oui ; Att = non ).

:- begin_tests(lot2_generateurs, [condition(base_disponible), setup(charger_la_base)]).
test(c16_graine_fixee) :- graine_fixee(S), avec_graine(S, serie_c16(40)).
test(c16_graine_variable) :- graine_variable(S), format(user_error, "generateurs:c16_graine_variable graine ~d~n", [S]), avec_graine(S, serie_c16(40)).
test(c17_graine_fixee) :- graine_fixee(S), avec_graine(S, serie_c17(40)).
test(c17_graine_variable) :- graine_variable(S), format(user_error, "generateurs:c17_graine_variable graine ~d~n", [S]), avec_graine(S, serie_c17(40)).
test(c18_graine_fixee) :- graine_fixee(S), avec_graine(S, serie_c18(40)).
test(c18_graine_variable) :- graine_variable(S), format(user_error, "generateurs:c18_graine_variable graine ~d~n", [S]), avec_graine(S, serie_c18(40)).
test(c15_graine_fixee) :- graine_fixee(S), avec_graine(S, serie_c15(40)).
test(c15_graine_variable) :- graine_variable(S), format(user_error, "generateurs:c15_graine_variable graine ~d~n", [S]), avec_graine(S, serie_c15(40)).
% garde : les générateurs de C16 et C17 produisent des cas retenus ET non retenus (la série n'est jamais vide d'un côté)
test(non_vacuite_c16_c17, [forall(member(Gen, [c16, c17]))]) :-
    graine_fixee(S), avec_graine(S, non_vacuite(Gen, 40)).
:- end_tests(lot2_generateurs).

% ================================================================================================================================
% C-1 et stabilité : une ligne déjà partielle reçoit aussi la raison ; la compilation est déterministe
% ================================================================================================================================

% la lecture réelle (toutes les parties) de la ligne (N, L), avec la marque facultatif("Hesiod 3") ajoutée à la partie 1 (un livre hors liste : parenthese_non_lue, lot 1)
parties_avec_marque_hors_liste(N, L, Parties) :-
    findall(partie(N, L, A, B, C, M, E), libelles_lus:partie(N, L, A, B, C, M, E), Ps0), Ps0 \== [],
    maplist([partie(N0, L0, A, B, C, M, E), partie(N0, L0, A, B, C, M1, E)]>>( A == 1 -> M1 = [facultatif("Hesiod 3")|M] ; M1 = M ), Ps0, Parties).

:- begin_tests(lot2_c1_et_stabilite, [condition(base_disponible), setup(charger_la_base)]).
% C-1 : une ligne déjà partielle (ici par une parenthèse non lue) reçoit aussi la raison du détecteur : tous les détecteurs passent
test(c1_partielle_recoit_aussi_la_raison, [forall(member(D-N-L, [c15-'98B(ABDALONYMUS)5'-fr, c16-'71E1135'-fr, c17-'73G47'-fr, c18-'33C43'-en, c19-'71Z21'-en]))]) :-
    parties_avec_marque_hors_liste(N, L, Ps),
    sous_lectures(Ps, voisins(N, L, C)), c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(memberchk(parenthese_non_lue("Hesiod 3"), Rs)),              % la raison d'avant est là
    assertion(a_raison(D, Rs)).                                            % la raison du lot 2 aussi
% négatif C-1 : la même marque sur une ligne que le détecteur ne retient pas ne lui ajoute pas la raison
test(c1_partielle_sans_raison_du_lot_si_non_retenue, [forall(member(N-L, ['96B62'-fr, '71F215'-en]))]) :-
    (   N == '96B62' -> Ds = [c15, c16, c17, c18, c19] ; Ds = [c15, c16, c17, c19] ),
    parties_avec_marque_hors_liste(N, L, Ps),
    sous_lectures(Ps, voisins(N, L, C)), c_raisons(C, Rs),
    forall(member(D, Ds), assertion(\+ a_raison(D, Rs))).
% la compilation est déterministe : deux compilations donnent le même résultat (raisons et requêtes)
test(compilation_deterministe, [forall(member(N-L, ['71E1135'-fr, '73G47'-fr, '33C43'-en, '71Z21'-en, '98B(ABDALONYMUS)5'-fr, '96B62'-fr]))]) :-
    voisins(N, L, C1), voisins(N, L, C2),
    assertion(C1 == C2).
% invariant : Q_s et Q_n d'une ligne retenue sont celles que produit la même lecture sans la raison : la requête de 71E1135 est celle de l'index (le meme est gardé)
test(q_s_de_71E1135_contient_le_meme) :-
    voisins('71E1135', fr, C), atomes_du(C, As),
    assertion(memberchk(type(_, mort), As)), assertion(memberchk(nom(_, ['PHARAON']), As)), assertion(memberchk(meme(_, _), As)).
:- end_tests(lot2_c1_et_stabilite).

% ================================================================================================================================
% La validité de l'oracle écrit ici : sur l'index d'AVANT, il retient exactement les lignes du TSV du diagnostic
% ================================================================================================================================

% les lignes `compilee` (avant) à Q_s : (N, L, Q_s)
lignes_compilees(Cs, Ls) :- findall(l(N, L, Su), member(compilation(N, L, _, Su, _, compilee, _, _), Cs), Ls).

:- begin_tests(lot2_oracle_diagnostic, [condition(avant_disponible), setup(charger_la_base)]).
% l'oracle de ce fichier (§ 2 écrit en Prolog) retient, sur les lignes compilee de l'index d'avant, les lignes du TSV pour chaque détecteur
test(oracle_ici_egale_le_diagnostic_sur_l_index_d_avant) :-
    tsv_charge, index_lu(avant, Cs), lignes_compilees(Cs, Ls),
    findall(D-N-L, ( member(l(N, L, Su), Ls), orc_ligne(N, L, Su, Ds), member(D, Ds) ), Ob0), sort(Ob0, Ob),
    findall(D-N-L, memo_tsv(D, N, L), At0), sort(At0, At),
    subtract(Ob, At, EnPlus), subtract(At, Ob, EnMoins),
    length(Ob, KO), length(At, KA), length(EnPlus, KP), length(EnMoins, KM),
    format(user_error, "oracle_diagnostic : oracle ici ~d lignes-detecteurs ; TSV ~d ; en plus ~d ; en moins ~d~n", [KO, KA, KP, KM]),
    forall(( member(X, EnPlus), nth1(I, EnPlus, X), I =< 12 ), format(user_error, "  oracle en plus : ~q~n", [X])),
    forall(( member(X, EnMoins), nth1(I, EnMoins, X), I =< 12 ), format(user_error, "  oracle en moins : ~q~n", [X])),
    assertion(EnPlus == []), assertion(EnMoins == []).
:- end_tests(lot2_oracle_diagnostic).

% ================================================================================================================================
% La comparaison avant / après sur les lignes du diagnostic (lecture de l'index d'AVANT)
% ================================================================================================================================

:- begin_tests(lot2_avant_apres_reduit, [condition(avant_disponible), setup(charger_la_base)]).
% I1 : Q_s, Q_n, type et famille de la ligne compilée en direct sont ceux de l'index d'avant ; le statut suit les détecteurs du TSV :
% compilee sans raison propre avant -> partielle ssi le TSV la retient (sinon : la même ligne), jamais l'inverse
test(requetes_et_statut_des_lignes_du_diagnostic, [forall(( tsv_cle(N-L) ; echantillon_cle(N-L) ))]) :-
    index_avant(P), avant_de_la_ligne(P, N, L, Avant),
    voisins(N, L, Apres0),
    % lot 3 suite : la ligne est jugée sur sa vue isolée des effets de la suite (isole_suite/3) ; la fusion ne change que ce que fusion_coherente/2 dit
    assertion(fusion_coherente(Avant, Apres0)), isole_suite(Avant, Apres0, Apres),
    c_requetes(Avant, QA), c_requetes(Apres, QP), assertion(QA == QP),
    c_statut(Avant, StA), c_raisons(Avant, RA), c_raisons(Apres, RP1), c_statut(Apres, StP),
    tsv_detecteurs_de(N, L, Ds),
    % lot 3 : (SPEC_LOT3_DETECTEURS.md §§ 1 à 4) RP1 = les raisons de la compilation en direct (lots 2 et 3) ; RP = celles du lot 2 seules (les raisons C20/C21 en sont retirées,
    % Lot3 = ces raisons). Toutes les raisons restantes sont contrôlées comme avant ; les raisons du lot 3 sont contrôlées à part (bien formées).
    sans_raisons_du_lot3(RP1, Lot3, RP),
    forall(member(R3, Lot3), assertion(raison_du_lot3_bien_formee(R3))),
    (   StA == compilee, propres(RA, [])
    ->  (   Ds \== [] -> assertion(StP == partielle)
        ;   Lot3 == [] -> assertion(StP == compilee)                    % lot 3 : sans raison du lot 3, inchangé : la ligne reste compilee
        ;   assertion(StP == partielle),                                % lot 3 : C20/C21 rendent partielle une ligne que le lot 2 laisse compilee ; le lot 2 n'y ajoute alors AUCUNE raison
            assertion(sans_raison_du_lot(RP))
        )
    ;   StA == partielle -> assertion(StP == partielle)
    ;   true ),
    % aucune raison d'avant n'est perdue (hors le registre des défauts de ressource, que la compilation directe sans registre ne connaît pas)
    % lot 3 suite v4.2 : modulo le préfixe d'aspect (L-16)
    forall(( member(R, RA), \+ functor(R, defaut_de_ressource, _), \+ functor(R, defaut_de_ressource_importe, _) ), assertion(raison_presente(R, RP))),
    % les raisons ajoutées par rapport à l'index d'avant sont des raisons du lot 2 bien formées (lot 3 : hors les raisons C20/C21, contrôlées ci-dessus)
    forall(( member(R, RP), \+ raison_presente(R, RA) ), assertion(( raison_du_lot_bien_formee(R) ; functor(R, defaut_de_ressource, _) ; functor(R, defaut_de_ressource_importe, _) ))).
% les lignes de l'échantillon : retenues par un détecteur ssi le TSV les retient (les 35 lignes du diagnostic, jugées compilee avant)
test(echantillon_du_diagnostic_detecteur_par_detecteur, [forall(( echantillon_cle(N-L), detecteur(D, _, _, _) ))]) :-
    tsv_charge, index_avant(P), avant_de_la_ligne(P, N, L, Avant),
    c_statut(Avant, StA), c_raisons(Avant, RA),
    (   StA == compilee, propres(RA, []) ->
        voisins(N, L, Apres), c_raisons(Apres, RP),
        (   memo_tsv(D, N, L) -> assertion(a_raison(D, RP)) ; assertion(\+ a_raison(D, RP)) )
    ;   true ).                                                         % une ligne déjà partielle avant : C-1, hors de la liste du TSV (les compilee seules)
avant_de_la_ligne(_, N, L, Avant) :-
    index_lu(avant, Cs),
    member(Avant, Cs), Avant = compilation(N, L, _, _, _, _, _, _), !.
:- end_tests(lot2_avant_apres_reduit).

% ================================================================================================================================
% L'index complet : avant et après
% ================================================================================================================================

% transition d'une ligne : la liste des violations de l'invariant (§ 3 : « aucune ligne ne passe de partielle à compilee ; aucune Q_s ni Q_n ne change »)
%
% lot 3 : (SPEC_LOT3_DETECTEURS.md §§ 1 à 4) quand l'index « après » est celui du lot 3, il porte en plus l'effet du lot 3 ; la comparaison du lot 2 l'isole sans rien relâcher :
% (a) les raisons C20/C21 bien formées sont retirées des raisons « après » (raison_du_lot3_bien_formee/1) avant les contrôles du lot 2, dont raison_du_lot_bien_formee/1,
% qui ne les connaît toujours pas : toute autre raison ajoutée, ou une relation_generalisee mal formée, reste une violation ; (b) une ligne compilee qui devient partielle
% sans raison du lot 2 ajoutée est une violation SAUF si elle porte une raison du lot 3 ; (c) une raison du lot 3 sur une ligne restée compilee est une violation ;
% (d) les deux lignes du § 3 du lot 3 (73C72216 en, 43C734 en), les seules dont la Q_s change, sont reconnues par leur clé et vérifiées de près (partielle avant et après,
% seule raison d'avant gerondif_reecrit(_, _), après gerondif_non_reecrit(perte([in|with])) et plus de gerondif_reecrit, même type). Sur un index « après » du lot 2,
% (a) à (d) ne s'appliquent à aucune ligne : le verdict est celui d'avant.
transition_violations(A, P0, Vs) :-
    % lot 3 suite : la transition est jugée sur la vue isolée de l'effet de la suite ; fusion_coherente/2 est contrôlée à part (violation v(fusion_incoherente, N-L))
    isole_suite(A, P0, P),
    (   gerondif_du_lot3(A, P)                    % les deux lignes du § 3 du lot 3 : leur Q_s change par le lot 3 (réécriture abandonnée), vérifiées de près ci-dessous
    ->  Vs = []
    ;   \+ fusion_coherente(A, P0) -> A = compilation(Nf, Lf, _, _, _, _, _, _), Vs = [v(fusion_incoherente, Nf-Lf)]
    ;   P = compilation(N2, L2, Ty, Su, Ne, StP, RP1, Fa),
        partition(raison_du_lot3_bien_formee, RP1, Lot3, RP),
        transition_violations_lot2(A, compilation(N2, L2, Ty, Su, Ne, StP, RP, Fa), Lot3, Vs0),
        (   StP == compilee, Lot3 \== [] -> Vs = [v(raison_du_lot3_sur_compilee, N2-L2, Lot3)|Vs0]
        ;   Vs = Vs0 )
    ).

gerondif_du_lot3(compilation(N, L, Ty, _, _, partielle, [gerondif_reecrit(_, _)], _), compilation(N, L, Ty, _, _, partielle, RP, _)) :-
    memberchk(N-L, ['73C72216'-en, '43C734'-en]),
    memberchk(gerondif_non_reecrit(perte([Prep])), RP), memberchk(Prep, [in, with]),
    \+ memberchk(gerondif_reecrit(_, _), RP).

transition_violations_lot2(A, P, Lot3, Vs) :-
    A = compilation(N, L, _, _, _, StA, RA, _), P = compilation(N2, L2, _, _, _, StP, RP, _),
    findall(V,
            (   N-L \== N2-L2, V = v(cle, N-L, N2-L2)
            ;   c_requetes(A, QA), c_requetes(P, QP), QA \== QP, V = v(requetes_changees, N-L)
            ;   StA == partielle, StP == compilee, V = v(partielle_devenue_compilee, N-L)
            ;   StA == partielle, StP \== partielle, V = v(partielle_changee, N-L, StP)
            ;   memberchk(StA, [non_prise_en_charge, invalide]), StA \== StP, V = v(statut_change, N-L, StA, StP)
            ;   StA == compilee, \+ memberchk(StP, [compilee, partielle]), V = v(compilee_devenue, N-L, StP)
            ;   memberchk(StA, [compilee, partielle, non_prise_en_charge]), member(R, RA), \+ raison_presente(R, RP), V = v(raison_perdue, N-L, R)       % P-7 : non_prise_en_charge aussi
            ;   memberchk(StA, [compilee, partielle, non_prise_en_charge]), member(R, RP), \+ raison_presente(R, RA), \+ raison_du_lot_bien_formee(R), V = v(raison_ajoutee_inattendue, N-L, R)     % lot 3 suite v4.2 : modulo le préfixe d'aspect (L-16)
            ;   StA == compilee, StP == compilee, A \== P, V = v(compilee_inchangee_modifiee, N-L)
            ;   StA == compilee, StP == partielle, Lot3 == [], \+ ( member(R, RP), \+ raison_presente(R, RA), raison_du_lot_bien_formee(R) ), V = v(partielle_sans_raison_du_lot, N-L)   % lot 3 : Lot3 == []
            ;   StA == compilee, StP == compilee, member(R, RP), raison_au_nom_du_lot(R), V = v(compilee_avec_raison_du_lot, N-L, R)
            ;   member(R, RP), raison_au_nom_du_lot(R), \+ raison_du_lot_bien_formee(R), V = v(raison_mal_formee, N-L, R)
            ), Vs).

:- begin_tests(lot2_index_complet, [condition(deux_index_disponibles), setup(charger_la_base)]).
% I1 et statuts, sur TOUTES les lignes des deux index (même base, même ordre) : aucune requête ne change, aucune ligne partielle ne devient compilee,
% une ligne compilee devient partielle seulement par une raison du lot ; le décompte va sur la sortie d'erreur
test(invariant_sur_tout_l_index) :-
    index_lu(avant, As), index_lu(apres, Ps),
    length(As, K), length(Ps, K1), assertion(K =:= K1),
    maplist([A, P, A-P]>>true, As, Ps, Paires),
    findall(V, ( member(A-P, Paires), transition_violations(A, P, Vs), member(V, Vs) ), Viols),
    length(Viols, NV),
    findall(Genre, ( member(A-P, Paires), genre(A, P, Genre) ), Gs0), msort(Gs0, Gs), clumped(Gs, Cl),
    format(user_error, "index_complet : ~d lignes ; transitions (genre-nombre) : ~q ; ~d violations~n", [K, Cl, NV]),
    findall(Inv-F, ( member(V, Viols), V =.. [Inv, _, R|_], ( compound(R) -> functor(R, F, _) ; F = R ) ), IFs0), msort(IFs0, IFs), clumped(IFs, ParKind),
    format(user_error, "index_complet : violations par invariant : ~q~n", [ParKind]),
    forall(( nth1(Ix, Viols, V), Ix =< 12 ), format(user_error, "  violation : ~q~n", [V])),
    assertion(Viols == []).
genre(A, P, G) :-
    c_statut(A, StA), c_statut(P, StP),
    (   A == P -> G = inchangee(StA)
    ;   G = StA-vers-StP ).

assoc_apres(Ass) :-
    (   memo_index(assoc_apres, Ass0) -> Ass = Ass0
    ;   index_lu(apres, Ps), ligne_assoc(Ps, Ass), assertz(memo_index(assoc_apres, Ass))
    ).

% les lignes compilee d'AVANT portant la raison de D après le lot : N-L-StatutApres
lignes_devenues(D, Ls) :-
    index_lu(avant, As), assoc_apres(AssP),
    findall(N-L-StP, ( member(compilation(N, L, _, _, _, compilee, _, _), As),
                       get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, StP, Rs, _), Cs), a_raison(D, Rs) ), Ls0),
    sort(Ls0, Ls).

% les comptes par détecteur sur les lignes compilee d'AVANT (§ 2 : N 90, G 76, A 2, T 10, C 5) ; les lignes sont devenues partielles
test(comptes_par_detecteur_du_paragraphe_2, [forall(member(D-Att, [c15-90, c16-76, c17-2, c18-10, c19-5]))]) :-
    lignes_devenues(D, Ls), length(Ls, K),
    format(user_error, "index_complet : ~w compilee avant -> avec la raison apres : ~d (attendu ~d)~n", [D, K, Att]),
    assertion(K =:= Att),
    % une ligne compilee d'avant portant la raison est partielle après (jamais compilee avec la raison)
    findall(N-L-St, ( member(N-L-St, Ls), St \== partielle ), Mal),
    assertion(Mal == []).
% T : 5 lignes françaises, 5 lignes anglaises (§ 2)
test(c18_cinq_fr_cinq_en) :-
    lignes_devenues(c18, Ls),
    aggregate_all(count, member(_-fr-_, Ls), Fr), aggregate_all(count, member(_-en-_, Ls), En),
    assertion(Fr =:= 5), assertion(En =:= 5).
% les lignes retenues par un détecteur sur les compilee d'avant sont celles du TSV du diagnostic (test différentiel du § 3, en son TSV)
test(ensembles_egaux_au_tsv_du_diagnostic, [forall(detecteur(D, _, _, _))]) :-
    tsv_charge, lignes_devenues(D, Ls0), findall(N-L, member(N-L-_, Ls0), Ob0), sort(Ob0, Ob),
    findall(N-L, memo_tsv(D, N, L), At0), sort(At0, At),
    subtract(Ob, At, EnPlus), subtract(At, Ob, EnMoins),
    length(EnPlus, KP), length(EnMoins, KM),
    format(user_error, "index_complet : ~w : en plus ~d, en moins ~d (~q ~q)~n", [D, KP, KM, EnPlus, EnMoins]),
    assertion(EnPlus == []), assertion(EnMoins == []).
% l'oracle écrit ici (§ 2 sur la lecture et Q_s) égale la sortie du moteur sur TOUTES les lignes compilee ou partielle (C-1 : les partielles aussi) ;
% les écarts sont calculés une fois : ecart(Detecteur, manquante|surplus, N-L)
ecarts_oracle(Es) :-
    (   memo_index(ecarts, Es0) -> Es = Es0
    ;   index_lu(apres, Ps),
        findall(E, ( member(compilation(N, L, _, Su, _, St, Rs, _), Ps),
                     (   memberchk(St, [compilee, partielle]) ; St == non_prise_en_charge, Su = requete(_, _) ),   % P-7
                     orc_ligne(N, L, Su, Ods), detecteurs_de(Rs, Eds),
                     (   member(D, Ods), \+ memberchk(D, Eds), E = ecart(D, manquante, N-L)
                     ;   member(D, Eds), \+ memberchk(D, Ods), E = ecart(D, surplus, N-L) ) ), Es),
        assertz(memo_index(ecarts, Es))
    ).
test(oracle_ici_egale_le_moteur_sur_tout_l_index, [forall(detecteur(D, _, _, _))]) :-
    ecarts_oracle(Es),
    findall(N-L, member(ecart(D, manquante, N-L), Es), Ms), findall(N-L, member(ecart(D, surplus, N-L), Es), Ss),
    length(Ms, KM), length(Ss, KS),
    format(user_error, "index_complet : ~w : oracle ici -> moteur : ~d manquantes, ~d en surplus (manquantes ~q ; surplus ~q)~n", [D, KM, KS, Ms, Ss]),
    assertion(Ms == []), assertion(Ss == []).
% C-1 mesuré : parmi les lignes déjà partielles d'avant, celles qui reçoivent une raison du lot (information ; la propriété est l'oracle ci-dessus)
test(c1_lignes_partielles_d_avant_recevant_une_raison_du_lot) :-
    index_lu(avant, As), assoc_apres(AssP),
    findall(D, ( member(compilation(N, L, _, _, _, partielle, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, _, Rs, _), Cs), detecteur(D, _, _, _), a_raison(D, Rs) ), Ds),
    msort(Ds, S), clumped(S, Cl),
    format(user_error, "index_complet : lignes partielles d'avant recevant une raison du lot (detecteur-nombre) : ~q~n", [Cl]).
% P-7 : les lignes non_prise_en_charge d'avant qui ont une requête reçoivent aussi les raisons (l'oracle ci-dessus l'exige) ; leur statut ne change jamais ;
% le décompte (detecteur-nombre) va sur la sortie d'erreur ; les lignes sans requête (Su = aucune) n'ont jamais de raison du lot
test(p7_non_prise_en_charge_avec_requete) :-
    index_lu(avant, As), assoc_apres(AssP),
    findall(N-L-St, ( member(compilation(N, L, _, _, _, non_prise_en_charge, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, St, _, _), Cs) ), Sts),
    findall(St, member(_-_-St, Sts), St0), sort(St0, StSet), assertion(StSet \== [] -> StSet == [non_prise_en_charge] ; true),
    findall(D, ( member(compilation(N, L, _, _, _, non_prise_en_charge, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, _, Rs, _), Cs),
                 detecteur(D, _, _, _), a_raison(D, Rs) ), Ds),
    msort(Ds, S), clumped(S, Cl),
    format(user_error, "index_complet : lignes non_prise_en_charge d'avant recevant une raison du lot (detecteur-nombre) : ~q~n", [Cl]),
    index_lu(apres, Ps),
    findall(N-L, ( member(compilation(N, L, _, Su, _, non_prise_en_charge, Rs, _), Ps), \+ Su = requete(_, _), detecteur(D, _, _, _), a_raison(D, Rs) ), SansReq),
    assertion(SansReq == []).
% les arguments des raisons sont ceux d'un atome de Q_s (meme pour C16/C17, relation against/contre pour C19), et la partie de la condition lisible dans Q_s tient :
% C16 : aucune relation ni role entre X et Y ; C19 : X sans type ni evenement
test(arguments_des_raisons_sur_tout_l_index) :-
    index_lu(apres, Ps),
    findall(v(D, N-L, R), ( member(compilation(N, L, _, Su, _, St, Rs, _), Ps), memberchk(St, [compilee, partielle]), atomes_de_la_ligne(Su, Rs, As),
                            member(D, [c15, c16, c17, c18, c19]), raison_de(D, Rs, R), \+ arguments_coherents(D, R, As) ), Mal0),
    sort(Mal0, Mal), length(Mal, K), format(user_error, "index_complet : ~d raisons aux arguments incoherents avec Q_s~n", [K]),
    forall(( nth1(I, Mal, M), I =< 12 ), format(user_error, "  ~q~n", [M])),
    assertion(Mal == []),
    findall(N-L, ( member(compilation(N, L, _, Su, _, St, Rs, _), Ps), memberchk(St, [compilee, partielle]), atomes_de_la_ligne(Su, Rs, As),
                   raison_de(c16, Rs, genitif_lu_comme_identite(X, Y)), member(meme(X1, Y1), As), ( meme_variable(X, X1), meme_variable(Y, Y1) ; meme_variable(X, Y1), meme_variable(Y, X1) ),
                   relie(As, X1, Y1) ), Rel0),
    sort(Rel0, Rel), assertion(Rel == []),
    findall(N-L, ( member(compilation(N, L, _, Su, _, St, Rs, _), Ps), memberchk(St, [compilee, partielle]), atomes_de_la_ligne(Su, Rs, As),
                   raison_de(c19, Rs, adversaire_mal_rattache(X, Y)), meme_variable(X, X1), meme_variable(Y, Y1),
                   member(relation(X1, Rel0x, Y1), As), memberchk(Rel0x, [against, contre]),
                   ( member(type(X1, _), As) ; member(evenement(X1, _), As) ) ), Typ0),
    sort(Typ0, Typ), assertion(Typ == []).
:- end_tests(lot2_index_complet).
