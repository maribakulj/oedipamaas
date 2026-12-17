/*  La fusion des appositions M1 (décision L3-11) et ses raisons (SPEC_FUSION_M1.md, version 4.1, gelée ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 11).

    Une apposition « le roi Salmanasar » est lue par le compilateur comme DEUX variables jointes par un meme : le nom commun porte le type, le nom propre porte le nom. Selon le guide
    v2.1, § 5.13 (« une figure, un référent »), l'apposition s'écrit avec UNE variable (Phi_app) : le meme est alors un renforcement sans note (F-28 R1). Sur le domaine D_M1, le compilateur
    FUSIONNE les deux variables : la suffisante devient équivalente à Phi_app (sans note de renforcement ni plafond). Hors de D_M1, la paire n'est pas touchée : la ligne reçoit la raison
    identite_hors_domaine(X, Y) (elle n'est plus compilee). Q_n n'est jamais fusionnée.

    corriger_appositions(+Compilations0, -Compilations) : la liste de compilation/8, EN DERNIER, après C1 à C23, F-5 (a) et L3-14 (compiler_tout.pl ; requetes_iconclass:compiler_avec_voisins/3).
    compiler/3 seul ne l'applique pas. Pour toute ligne à suffisante (compilee, partielle, non_prise_en_charge à requête : P-7) :
      1. C23 (fidelite:suffisante_insatisfiable/4) : les raisons suffisante_insatisfiable(X, Y) (sans doublon avec celles que corriger_lot3_suite/2 a déjà posées) ;
      2. identite_hors_domaine(X, Y) pour chaque paire M1 hors de D_M1 (X et Y dans l'ordre du libellé si les deux ont une position e_P_I dans la même phrase, sinon dans l'ordre des arguments) ;
      3. le statut : une compilee qui reçoit une raison devient partielle et perd la note recuperee(_) ; les autres statuts ne changent pas ;
      4. la fusion de chaque paire M1 dans D_M1, quel que soit le statut obtenu en 3 (sauf si D_M1 a échoué ou levé une exception : detecteur_en_echec(d_m1), detecteur_en_erreur(d_m1, E) : la
         ligne est partielle et sa suffisante reste telle quelle) ;
      5. la famille, recalculée par requetes_iconclass:famille/3 sur la suffisante fusionnée.
    Une fusion mal formée est une ERREUR LEVÉE, error(fusion_apposition(Notation-Langue, Erreurs), _) : jamais un repli.

    Ce que fait la fusion d'une paire M1 (X, Y) de D_M1 (SPEC_FUSION_M1_v1.md § 2.2) : la variable gardée G est celle qui porte les type (le nom commun), la retirée R celle qui porte les nom ;
    les atomes de R sont reportés sur G (renommage de v(R) en v(G) dans tous les atomes) ; le meme de la paire est retiré ; dans chaque liste d'un et, un conjoint identique à un précédent est
    retiré ; l'ordre est conservé ; la note apposition_fusionnee(G, R, Deplaces) (analyse_corrigee:note/1 : elle ne change jamais le statut) garde le nom R et la liste Deplaces des atomes de la
    suffisante D'ORIGINE de la ligne (avant toute fusion, v4.1 § 2.9 (a)) et dans leur ordre, où v(R) figure, hors le meme de la paire. Les paires de D_M1 d'une ligne ont des variables disjointes (m2) : elles se fusionnent une
    à une, dans l'ordre de leurs atomes meme dans Q_s ; les notes sont indépendantes de l'ordre. La fusion ne touche ni Q_n, ni le type, ni le statut, ni une autre paire, ni les autres raisons.

    D_M1 (v4 gelée : m0 à m18), SUR LA LECTURE CORRIGÉE de la ligne (la lecture que lit le compilateur, P-8), sans K, sans lemme. Une condition qui ne peut pas s'établir (variable sans position,
    phrase ou mot absents, lecture indisponible) est fausse. L'oracle de la spécification (scripts/domaine_m1_v4.pl) est un contrôle différentiel, non une source de ce code.
      m0  aucune raison gerondif_reecrit(_, _) sur la ligne                     m10 aucun VERB ni AUX entre les termes
      m1  X et Y ont une position e_P_I, même phrase, rangs distincts (I < J)    m11 aucun NOUN, PROPN ni PRON entre les termes, hors un flat de X
      m2  X et Y dans un seul meme                                              m12 forme contiguë : X côté T, tout mot entre les termes dans le sous-arbre de X ;
      m3  Q_s sans ou                                                                forme ponctuée : X n'est pas un complément génitif
      m4  un côté N (nom, sans type), un côté T (type, sans nom), sans nombre     m13 le mot J+1 n'est pas « . » ; fin du second terme (frontière de proposition)
      m5  aucun distincts, relation ni role entre X et Y                         m14 chaque type du côté T est dans L_êtres (liste fermée)
      m6  J a pour tête I, relation appos ; I et J sont NOUN ou PROPN            m15 ni I ni J n'a Number=Plur
      m7  entre les termes : dans le sous-arbre de I ou de J, « , » ou « : »,    m16 forme ponctuée : I n'a aucun conjoint de rang supérieur à J
          sa tête n'est pas une ponctuation, sa forme n'est pas un génitif        m17 forme ponctuée : le premier mot non ponctuation après le sous-arbre de J est dans le sous-arbre
      m8  dépendants directs de J admis (det, punct, nummod, flat, compound,         de la tête de I (si I n'est pas racine)
          amod non participe, nmod génitif, acl:relcl)                           m18 forme contiguë, X complément nominal : le gouverneur de X est un objet connu pour n'être pas un être
      m9  langue fr ou en
*/
:- module(fusion_apposition, [ corriger_appositions/2,
                               paires_m1/2, echecs_d_m1/9, domaine_m1_sur/8, echecs_des_paires/6, decision_d_m1/8,
                               fusionner_paires/4, fusion_de_la_suffisante/4,
                               corriger_divergence_apres_fusion/2, detecteurs_coherents/1, retrogradees_a_l_entree/2, garde_k7/1, raisons_de_la_suite/1,
                               etre/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(fidelite, []).
:- use_module(analyse_corrigee, []).
:- use_module(renforcement, []).
:- use_module(requetes, []).
:- use_module(requetes_iconclass, []).

% --- les paires M1 --------------------------------------------------------------------------------------------------------------------------------------------------

% paires_m1(+Atomes, -Paires) : les atomes meme(v(A), v(B)) de Q_s (à toute profondeur, dans l'ordre de Q_s) qui ne sont pas des paires communes (F-34 § 3.1 : A et B portent un type chacun
% et aucun nom) ; Paires : [A-B, ...] dans l'ordre des arguments de meme
paires_m1(As, Ps) :-
    findall(A-B, ( member(meme(v(A), v(B)), As), \+ paire_commune(As, A, B) ), Ps).

paire_commune(As, A, B) :-
    memberchk(type(v(A), _), As), memberchk(type(v(B), _), As), \+ memberchk(nom(v(A), _), As), \+ memberchk(nom(v(B), _), As).

% --- D_M1 -----------------------------------------------------------------------------------------------------------------------------------------------------------

% la position d'une entité, e_P_I (le préfixe e : une variable d'événement n'est pas une paire M1)
position_e(V, P, I) :- atom(V), sub_atom(V, 0, 1, _, e), fidelite:position_de_variable(V, P, I).

genitif(F0) :- downcase_atom(F0, F), memberchk(F, [de, 'd\'', 'd’', du, des, of]).
possessif(F0) :- downcase_atom(F0, F), memberchk(F, ['\'s', '’s', '\'', '’']).
rel_case(D) :- ( D == case ; sub_atom(D, 0, _, _, 'case:') ).
rel_appos(D) :- ( D == appos ; sub_atom(D, 0, _, _, 'appos:') ).
rel_conj(D) :- ( D == conj ; sub_atom(D, 0, _, _, 'conj:') ).

sous_arbre(_, R, K) :- K == R, !.
sous_arbre(Ts, R, K) :- memberchk(t(K, _, _, H, _), Ts), H \== 0, H \== K, sous_arbre(Ts, R, H).
feuille(Ts, K) :- forall(member(t(_, _, U, K, _), Ts), U == 'PUNCT').

% m8 : les dépendants directs admis du second terme J
dependant_admis(Ts, _, K, _, D) :- memberchk(D, [det, punct, nummod, flat, 'flat:name', compound]), !, feuille(Ts, K),
    \+ ( D == det, memberchk(t(K, Fk, _, _, _), Ts), genitif(Fk) ).
dependant_admis(Ts, Parts, K, 'ADJ', D) :- ( D == amod ; sub_atom(D, 0, _, _, 'amod:') ), !, \+ memberchk(K, Parts), feuille(Ts, K).
dependant_admis(Ts, _, K, U, D) :- memberchk(D, [nmod, 'nmod:poss']), memberchk(U, ['NOUN', 'PROPN']), !,
    findall(Fc, ( member(t(_, Fc, _, K, Dc), Ts), rel_case(Dc) ), Fcs),
    (   Fcs \== [] -> forall(member(Fc, Fcs), ( genitif(Fc) ; possessif(Fc) ))
    ;   member(t(_, Fd, 'DET', K, det), Ts), downcase_atom(Fd, Fdl), memberchk(Fdl, [du, des])
    ).
dependant_admis(_, _, _, U, 'acl:relcl') :- memberchk(U, ['VERB', 'AUX']).

% X est un complément génitif : relation nmod ou nmod:poss, un dépendant case de forme génitive ou possessive, ou un det du ou des
complement_genitif(Ts, I) :- memberchk(t(I, _, _, _, D), Ts), memberchk(D, [nmod, 'nmod:poss']),
    (   member(t(_, Fc, _, I, Dc), Ts), rel_case(Dc), ( genitif(Fc) ; possessif(Fc) ) -> true
    ;   member(t(_, Fd, 'DET', I, det), Ts), downcase_atom(Fd, Fdl), memberchk(Fdl, [du, des]) ).

sous_arbre_tous(Ts, R, K) :- member(t(K, _, _, _, _), Ts), sous_arbre(Ts, R, K).

a_nom(As, V) :- memberchk(nom(v(V), _), As), !.
a_type(As, V) :- memberchk(type(v(V), _), As), !.

% m18 : le gouverneur H de X (rang H, même phrase) a une variable e_P_H qui porte au moins un type, aucun nom, et dont aucun type n'est dans L_êtres. Sinon (racine, pas de variable, un nom,
% un type d'être) la condition échoue.
gouverneur_non_etre(As, X, H) :-
    H \== 0, position_e(X, P, _), atomic_list_concat([e, P, H], '_', G),
    memberchk(type(v(G), _), As), \+ memberchk(nom(v(G), _), As),
    forall(member(type(v(G), T), As), \+ etre(T)).

cote_t(As, X, Y, T) :- ( memberchk(type(v(X), _), As) -> T = X ; T = Y ).

% L_êtres (m14) : les types admis du côté T, dans toutes les formes : personnes (titre, fonction, parenté, âge, état), êtres mythologiques ou divins, animaux. Liste fermée, tirée des paires
% de développement de la spécification (§ 1.2) ; un type absent exclut la paire (un coût de rappel, jamais un risque).
etre(T) :- memberchk(T, [ami, amie, ange, archange, archangel, 'aède', baby, batelier, bride, brother, 'bébé', captain, captive, centaure,
    chasseur, chef, chieftain, 'chèvre', commander, concubine, constable, coursier, daughter, devin, dieu, 'dieu-fleuve', dragon, empereur,
    emperor, enfant, ermite, eunuque, father, favori, favourite, femme, fille, fils, friend, 'frère', gardener, gardien, 'garçon', girl, god,
    gouverneur, governor, 'géant', herdsman, hermit, 'high priest', horse, 'héros', 'hétaïre', incarnation, jardinier, king, maidservant,
    minstrel, monk, mother, 'mère', 'médecin', 'nouveau-né', nurse, nymph, nymphe, oncle, philosophe, philosopher, physician, priest, prince,
    princess, princesse, prophet, 'prophète', 'prêtre', 'père', queen, reine, roi, scribe, seer, servant, servante, serviteur, shepherd,
    sister, soeur, soldat, soldier, son, 'son-in-law', sow, truie, tueur, tyran, uncle, youth, 'épouse']).

% domaine_m1_sur(+Suffisante, +Raisons, +Langue, +Phrases, +A, +B, -X-Y, -Echecs) : X et Y dans l'ordre du libellé (si A et B ont une position e_P_I dans la même phrase, à des rangs distincts ; sinon dans l'ordre
% des arguments) ; Echecs : les conditions en échec, [] si la paire est dans D_M1. Phrases : la lecture, [phrase([mot(K, Forme, Lemme, Etiquette, Traits, Tete, Relation, Debut, Fin), ...]), ...].
domaine_m1_sur(Fo, Rs, L, Ph, A, B, X-Y, Echecs) :- echecs_d_m1(Fo, Rs, L, Ph, A, B, X, Y, Echecs).

echecs_d_m1(Fo, Rs, L, Ph, A, B, X, Y, Echecs) :-
    fidelite:atomes_de_la_formule(Fo, As),
    ( member(R0, Rs), nonvar(R0), R0 = gerondif_reecrit(_, _) -> M0 = [m0_gerondif_reecrit] ; M0 = [] ),
    (   position_e(A, P, Ia), position_e(B, P, Ib), Ia \== Ib
    ->  ( Ia < Ib -> X = A, Y = B, I = Ia, J = Ib ; X = B, Y = A, I = Ib, J = Ia ), M1 = []
    ;   X = A, Y = B, M1 = [m1_positions]
    ),
    ( fidelite:nombre_de_meme(As, X, 1), fidelite:nombre_de_meme(As, Y, 1) -> M2 = [] ; M2 = [m2_unicite] ),
    ( sub_term(ou(_), Fo) -> M3 = [m3_conjonctive] ; M3 = [] ),
    ( ( a_nom(As, X), \+ a_type(As, X), a_type(As, Y), \+ a_nom(As, Y) ; a_nom(As, Y), \+ a_type(As, Y), a_type(As, X), \+ a_nom(As, X) ) -> M4a = [] ; M4a = [m4_sortes] ),
    ( ( memberchk(nombre(v(X), _), As) ; memberchk(nombre(v(Y), _), As) ) -> M4b = [m4_nombre] ; M4b = [] ),
    (   ( member(distincts(v(V1), v(V2)), As) ; member(relation(v(V1), _, v(V2)), As) ; member(role(v(V1), _, v(V2)), As) ),
        ( V1 == X, V2 == Y ; V1 == Y, V2 == X )
    ->  M5 = [m5_compatibles] ; M5 = [] ),
    (   M1 == [], nth1(P, Ph, phrase(Ms)), memberchk(mot(I, _, _, _, _, _, _, _, _), Ms), memberchk(mot(J, _, _, _, _, _, _, _, _), Ms)
    ->  findall(t(K, F, U, H, D), member(mot(K, F, _, U, _, H, D, _, _), Ms), Ts),
        findall(K, ( member(mot(K, _, _, _, Fe, _, _, _, _), Ms), is_list(Fe), memberchk('VerbForm'='Part', Fe) ), Parts),
        % m15 : aucun des deux termes n'est au pluriel (classe plurielle contre un membre)
        (   member(mot(K8, _, _, _, Fe8, _, _, _, _), Ms), ( K8 == I ; K8 == J ), is_list(Fe8), memberchk('Number'='Plur', Fe8) -> M15 = [m15_pluriel] ; M15 = [] ),
        (   memberchk(t(J, _, Uj, I, Dj), Ts), rel_appos(Dj), memberchk(t(I, _, Ui, _, _), Ts), memberchk(Ui, ['NOUN', 'PROPN']), memberchk(Uj, ['NOUN', 'PROPN']) -> M6 = [] ; M6 = [m6_apposition] ),
        (   forall(( member(t(K, F, U, Hk, _), Ts), K > I, K < J ),
                   (   ( sous_arbre(Ts, I, K) ; sous_arbre(Ts, J, K) ),
                       ( U == 'PUNCT' -> memberchk(F, [',', ':']) ; true ),
                       \+ memberchk(t(Hk, _, 'PUNCT', _, _), Ts),
                       \+ genitif(F) )) -> M7 = [] ; M7 = [m7_entre] ),
        (   forall(member(t(K2, _, U2, J, D2), Ts), dependant_admis(Ts, Parts, K2, U2, D2)) -> M8 = [] ; M8 = [m8_second_terme] ),
        % m10 : aucun verbe entre les termes
        (   member(t(K3, _, U3, _, _), Ts), K3 > I, K3 < J, memberchk(U3, ['VERB', 'AUX']) -> M10 = [m10_verbe_entre] ; M10 = [] ),
        % m11 : aucun nom ni pronom entre les termes, hors les flat de X
        (   member(t(K4, _, U4, H4, D4), Ts), K4 > I, K4 < J, memberchk(U4, ['NOUN', 'PROPN', 'PRON']),
            \+ ( H4 == I, memberchk(D4, [flat, 'flat:name']) ) -> M11 = [m11_nom_entre] ; M11 = [] ),
        % m12 : la forme
        (   member(t(K5, _, 'PUNCT', _, _), Ts), K5 > I, K5 < J -> Forme = ponctuee ; Forme = contigue ),
        (   Forme == contigue
        ->  (   a_type(As, X), forall(( member(t(K6, _, _, _, _), Ts), K6 > I, K6 < J ), sous_arbre(Ts, I, K6)) -> M12 = [] ; M12 = [m12_contigue] )
        ;   (   complement_genitif(Ts, I) -> M12 = [m12_genitif_ponctue] ; M12 = [] )
        ),
        % m13 : la fin du second terme
        (   J1 is J + 1, memberchk(t(J1, '.', _, _, _), Ts) -> M13a = [m13_point] ; M13a = [] ),
        findall(K7, sous_arbre_tous(Ts, J, K7), SJ), max_list(SJ, E), W is E + 1,
        (   \+ memberchk(t(W, _, _, _, _), Ts) -> M13b = []
        ;   memberchk(t(W, _, 'PUNCT', _, _), Ts) -> M13b = []
        ;   E > J, memberchk(t(E, _, 'PUNCT', _, _), Ts) -> M13b = []
        ;   Forme == contigue, sous_arbre(Ts, I, W) -> M13b = []
        ;   Forme == contigue, memberchk(t(I, _, _, HI, _), Ts), ( HI == 0 -> true ; sous_arbre(Ts, HI, W) ) -> M13b = []
        ;   M13b = [m13_suite]
        ),
        % m16 : forme ponctuée, aucun conjoint de I après J (énumération)
        (   Forme == ponctuee, member(t(K9, _, _, I, D9), Ts), K9 > J, rel_conj(D9) -> M16 = [m16_enumeration] ; M16 = [] ),
        % m17 : forme ponctuée, I non racine : le premier mot non ponctuation après le sous-arbre de J est dans le sous-arbre de la tête de I
        memberchk(t(I, _, _, HI17, DI), Ts),
        (   Forme == ponctuee, HI17 \== 0,
            findall(K10, ( member(t(K10, _, U10, _, _), Ts), K10 > E, U10 \== 'PUNCT' ), Apres), Apres \== [],
            min_list(Apres, Suite), \+ sous_arbre(Ts, HI17, Suite)
        ->  M17 = [m17_frontiere] ; M17 = []
        ),
        % m18 : forme contiguë, X complément nominal : le gouverneur de X est connu pour n'être pas un être
        (   Forme == contigue, sub_atom(DI, 0, _, _, nmod), \+ gouverneur_non_etre(As, X, HI17) -> M18 = [m18_complement_contigu] ; M18 = [] )
    ;   M1 == []
    ->  % la phrase ou un des mots manque : les conditions qui lisent la lecture ne s'établissent pas
        M6 = [m6_apposition], M7 = [], M8 = [], M10 = [], M11 = [], M12 = [], M13a = [], M13b = [], M15 = [m15_pluriel], M16 = [], M17 = [], M18 = []
    ;   M6 = [], M7 = [], M8 = [], M10 = [], M11 = [], M12 = [], M13a = [], M13b = [], M15 = [], M16 = [], M17 = [], M18 = []
    ),
    ( memberchk(L, [fr, en]) -> M9 = [] ; M9 = [m9_langue] ),
    (   cote_t(As, X, Y, Tv), forall(member(type(v(Tv), Tt), As), etre(Tt)) -> M14 = [] ; M14 = [m14_etre] ),
    append([M0, M1, M2, M3, M4a, M4b, M5, M6, M7, M8, M9, M10, M11, M12, M13a, M13b, M14, M15, M16, M17, M18], Echecs).

% --- la fusion ------------------------------------------------------------------------------------------------------------------------------------------------------

% fusion_de_la_suffisante(+Suffisante0, +Paires, -Suffisante, -Notes) : Paires = [X-Y, ...] (toutes dans D_M1, variables disjointes), fusionnées une à une dans cet ordre ;
% Notes : [apposition_fusionnee(G, R, Deplaces), ...]
fusion_de_la_suffisante(Q0, Paires, Q, Notes) :-
    foldl(fusionner_une_paire, Paires, Q0, Q),
    atomes_de_q(Q0, As0),
    maplist(note_de_la_paire(Q0, As0), Paires, Notes).

% La Q_s fusionnée est celle de la fusion une à une (égale à la substitution simultanée : variables deux à deux distinctes, SPEC_FUSION_M1.md v4.1 § 2.9 (a)).
fusionner_une_paire(X-Y, Q0, Q) :-
    (   sub_term(type(v(X), _), Q0) -> G = X, R = Y ; G = Y, R = X ),
    retirer_meme(Q0, X, Y, Q1), renommer(Q1, R, G, Q2), dedoublonner(Q2, Q).

% La note de la paire : G et R lus, et Deplaces calculée, sur la suffisante D'ORIGINE Q0 (avant toute fusion de la ligne) : elle ne dépend donc pas de l'ordre des paires (v4.1 § 2.9 (a)).
note_de_la_paire(Q0, As0, X-Y, apposition_fusionnee(G, R, Deplaces)) :-
    (   sub_term(type(v(X), _), Q0) -> G = X, R = Y ; G = Y, R = X ),
    findall(A, ( member(A, As0), A \= meme(v(X), v(Y)), A \= meme(v(Y), v(X)), sub_term(v(R), A) ), Deplaces).

% les atomes de la suffisante (hors et, ou, non), dans l'ordre
atomes_de_q(F, []) :- var(F), !.
atomes_de_q(et(Fs), As) :- !, maplist(atomes_de_q, Fs, Ls), append(Ls, As).
atomes_de_q(ou(Fs), As) :- !, maplist(atomes_de_q, Fs, Ls), append(Ls, As).
atomes_de_q(non(F), As) :- !, atomes_de_q(F, As).
atomes_de_q(A, [A]).

retirer_meme(et(As0), X, Y, et(As)) :- !,
    exclude(est_le_meme(X, Y), As0, As1),
    maplist(retirer_meme_de(X, Y), As1, As).
retirer_meme(A, _, _, A).
retirer_meme_de(X, Y, A0, A) :- retirer_meme(A0, X, Y, A).
est_le_meme(X, Y, A) :- ( A == meme(v(X), v(Y)) ; A == meme(v(Y), v(X)) ).

renommer(v(R), R, G, v(G)) :- !.
renommer(T, R, G, T2) :- compound(T), !, T =.. [F|As], maplist(renommer_de(R, G), As, Bs), T2 =.. [F|Bs].
renommer(T, _, _, T).
renommer_de(R, G, A, B) :- renommer(A, R, G, B).

dedoublonner(et(As0), et(As)) :- !, maplist(dedoublonner, As0, As1), sans_doublon(As1, As).
dedoublonner(A, A).
sans_doublon([], []).
sans_doublon([A|As], [A|Bs]) :- exclude(==(A), As, As1), sans_doublon(As1, Bs).

% fusionner_paires(+Compilation0, +Paires, -Compilation, -Notes) : la suffisante et la famille d'une compilation ; une fusion mal formée est une erreur levée.
% K-7 (L3-19, D3) : aucune raison POSÉE PAR LA SUITE (raisons_de_la_suite/1 : C22, C23) ne cite une variable retirée par la fusion : une telle raison est lue avec le renommage de la fusion
% (R devient G, la substitution simultanée des notes de la ligne) ; les raisons des lots précédents restent telles quelles (K-8 : elles se lisent par la note, test L-16). Le contrôle qui suit
% lève une erreur si une raison de la suite cite encore une variable retirée (jamais un repli).
fusionner_paires(compilation(N, L, T, requete(Id, F0), Ne, St, Rs0, Fa0), Paires, compilation(N, L, T, requete(Id, F), Ne, St, Rs1, Fa), Notes) :-
    fusion_de_la_suffisante(F0, Paires, F, Notes),
    requetes:bien_formee(requete(Id, F), Es),
    (   Es == [] -> true
    ;   throw(error(fusion_apposition(N-L, Es), context(fusion_apposition:fusionner_paires/4, 'la suffisante fusionnée n''est pas bien formée')))
    ),
    (   Paires == [] -> Fa = Fa0
    ;   requetes_iconclass:famille(T, F, Fa)
    ),
    maplist(raison_renommee(Notes), Rs0, Rs2), sans_doublon(Rs2, Rs3),
    garde_k7_ligne(N-L, Notes, Rs3),
    append(Rs3, Notes, Rs1).

% raisons_de_la_suite(-Formes) : les raisons que la suite du lot 3 pose sur des variables (C22, C23)
raisons_de_la_suite([genitif_de_nom_d_action(_, _), suffisante_insatisfiable(_, _)]).

raison_renommee(Notes, R0, R) :-
    (   raisons_de_la_suite(Fs), member(F, Fs), subsumes_term(F, R0)
    ->  R0 =.. [Fo|Args], foldl(renommer_note, Notes, Args, Args1), R =.. [Fo|Args1]
    ;   R = R0
    ).
renommer_note(apposition_fusionnee(G, R, _), Args0, Args) :- maplist(nom_renomme(R, G), Args0, Args).
nom_renomme(R, G, A0, A) :- ( A0 == R -> A = G ; A = A0 ).

garde_k7_ligne(Cle, Notes, Rs) :-
    (   member(apposition_fusionnee(_, R, _), Notes), member(Ra, Rs), raisons_de_la_suite(Fs), member(F, Fs), subsumes_term(F, Ra), Ra =.. [_|Args], memberchk(R, Args)
    ->  throw(error(k7_raison_sur_variable_retiree(Cle, Ra, R), context(fusion_apposition:garde_k7/1, 'une raison de la suite cite une variable retirée par la fusion')))
    ;   true
    ).

% garde_k7(+Compilations) : K-7 (SPEC_FUSION_M1.md § 2.4, L3-19 D3). La justesse des lignes qui portent apposition_fusionnee(_, _, _) repose sur H-L_M1, mesurée à part (F-35) : tant que de telles
% lignes existent, aucune famille ne peut être déclarée justifiée (codage:familles_justifiees/1, la levée de F-13) sans stratifier ces lignes ou indexer leur famille par la note. L'état est refusé
% par une erreur, jamais accepté en silence ; et une raison de la suite ne cite aucune variable retirée.
garde_k7(Cs) :-
    must_be(list, Cs),
    (   current_predicate(codage:familles_justifiees/1), codage:familles_justifiees(Fs), Fs \== [],
        member(compilation(N, L, _, _, _, _, Rs, _), Cs), memberchk(apposition_fusionnee(_, _, _), Rs)
    ->  throw(error(k7_levee_de_f13_sans_obligation(N-L, Fs), context(fusion_apposition:garde_k7/1, 'des familles sont déclarées justifiées alors que des lignes fusionnées existent (K-7) : stratifier ces lignes ou indexer leur famille par la note')))
    ;   true
    ),
    forall(( member(compilation(N, L, _, _, _, _, Rs, _), Cs), memberchk(apposition_fusionnee(_, _, _), Rs) ),
           ( findall(apposition_fusionnee(G, R, Ds), member(apposition_fusionnee(G, R, Ds), Rs), Notes), garde_k7_ligne(N-L, Notes, Rs) )).

% detecteurs_coherents(+Compilations) : l'invariant K-10 (L3-21), renforcé par L3-23 (R1) : une ligne compilee ne porte QUE DES NOTES au sens de F-28 R1 (renforcement:note_de_compilation/1 : analyse_corrigee:note/1 ou renforcee(_)) ; en particulier aucune erreur de
% détecteur (detecteur_en_erreur(_, _), detecteur_en_echec(_)), ni nouvelle(_) ni exception(_) ; échoue sinon (la liste des lignes fautives par detecteurs_incoherents/2)
detecteurs_coherents(Cs) :- detecteurs_incoherents(Cs, []).
detecteurs_incoherents(Cs, Ls) :-
    findall(N-L, ( member(compilation(N, L, _, _, _, compilee, Rs, _), Cs), member(R, Rs), raison_qui_n_est_pas_une_note(R) ), Ls0), sort(Ls0, Ls).
% F-28 R1 (décision L3-27 A) : « une note » est renforcement:note_de_compilation/1 (analyse_corrigee:note/1 ou renforcee(_)), jamais la seule liste d'analyse_corrigee : une note renforcee(_) ne change pas le statut
raison_qui_n_est_pas_une_note(R) :- \+ ( nonvar(R), renforcement:note_de_compilation(R) ).

% retrogradees_a_l_entree(+Compilations, -Cles) : les lignes (N-L) compilee qui portent une raison qui n'est pas une note, donc que corriger_appositions/2 rétrograde à partielle dès l'entrée (K-10,
% R1 ; L3-23, R2). Sur l'index, la liste est vide : une rétrogradation d'entrée masquerait un défaut en amont (un détecteur qui pose une erreur sans rétrograder).
retrogradees_a_l_entree(Cs, Ls) :- detecteurs_incoherents(Cs, Ls).
erreur_de_detecteur(R) :- nonvar(R), ( R = detecteur_en_erreur(_, _) ; R = detecteur_en_echec(_) ).
erreur_de_detecteur_d_m1(R) :- nonvar(R), ( R = detecteur_en_erreur(d_m1, _) ; R = detecteur_en_echec(d_m1) ).

% --- C9 après la fusion, sur la forme quotient (SPEC_FUSION_M1.md v4.2, § 2.10 ; décision L3-20) ----------------------------------------------------------------------------

% qsignature_requete(+F, -sig(Genre, NClasses, Rel)) : la signature de la forme quotient d'une suffisante : le genre (ou, et, atome), le NOMBRE DE CLASSES du graphe des meme sur les variables de F
% (une apposition fusionnée et sa jumelle non fusionnée à meme comptent un référent), la présence d'un relation ou d'un role (le meme n'est plus compté comme une relation)
qsignature_requete(F, sig(Genre, NC, Rel)) :-
    (   F = ou(_) -> Genre = ou ; F = et(_) -> Genre = et ; Genre = atome ),
    findall(V, sub_term(v(V), F), Vs0), sort(Vs0, Vs),
    findall(A-B, ( sub_term(meme(v(A), v(B)), F) ), Es0), sort(Es0, Es),
    classes_de_meme(Vs, Es, NC),
    (   sub_term(T, F), compound(T), functor(T, P, _), memberchk(P, [relation, role]) -> Rel = oui ; Rel = non ).

% le nombre de composantes connexes du graphe non orienté (Vs, Es)
classes_de_meme(Vs, Es, NC) :-
    maplist(classe_seule, Vs, C0), foldl(fusionner_classes, Es, C0, C), length(C, NC).
classe_seule(V, [V]).
fusionner_classes(A-B, C0, C) :-
    classe_de_var(A, C0, CA), classe_de_var(B, C0, CB),
    (   CA == CB -> C = C0
    ;   exclude(==(CA), C0, C1), exclude(==(CB), C1, C2), append(CA, CB, CN), C = [CN|C2]
    ).
classe_de_var(V, Cs, C) :- ( member(C0, Cs), memberchk(V, C0) -> C = C0 ; C = [V] ).

% divergent(+Sig1, +Sig2) : le critère de fidelite:divergence/2 (genres ou/et opposés, présence d'un relation|role différente, nombre différent), sur des signatures de la forme quotient
divergent(sig(G1, V1, R1), sig(G2, V2, R2)) :- ( memberchk(G1-G2, [ou-et, et-ou]) ; R1 \== R2 ; V1 =\= V2 ), !.

% corriger_divergence_apres_fusion(+Compilations0, -Compilations) : la règle divergence_des_langues_apres_fusion, une raison bloquante qui n'est pas une note. Elle s'applique APRÈS
% corriger_appositions/2, dans les deux chaînes, aux seules notations N dont une ligne compilee ou partielle porte apposition_fusionnee(_, _, _) et qui ont une suffisante (ligne compilee ou
% partielle) dans les deux langues : si une suffisante en et une suffisante fr de N ont des signatures quotient qui diffèrent, TOUTES les lignes compilee ou partielle de N (en et fr) reçoivent la
% raison ; une compilee devient partielle (P-7, la note recuperee(_) est retirée), une partielle la reçoit sans changer de statut ; une raison déjà présente n'est pas ajoutée (idempotence). Une
% non_prise_en_charge (aucune suffisante) ne la reçoit pas et ne compte pas dans la comparaison. C9 garde sa décision d'avant la fusion ; C8 ne se rejoue pas ; hors de ces notations, rien ne change.
% Une clé (N, L) peut porter plusieurs lignes (l'index en a quatre) : le quotient porte sur TOUTES les lignes de la clé, une divergence entre une ligne en et une ligne fr suffit (décision L3-23, D-1) ;
% le résultat ne dépend donc pas de l'ordre de la liste. C9 (fidelite:c8_c9/2) suit la même règle.
corriger_divergence_apres_fusion(Cs0, Cs) :-
    must_be(list, Cs0),
    findall(N, ( member(compilation(N, _, _, _, _, St, Rs, _), Cs0), memberchk(St, [compilee, partielle]), memberchk(apposition_fusionnee(_, _, _), Rs) ), Ns0),
    sort(Ns0, Ns),
    findall(N, ( member(N, Ns),
                 suffisantes_de_la_notation(Cs0, N, en, Fens), suffisantes_de_la_notation(Cs0, N, fr, Ffrs),
                 member(Fen, Fens), member(Ffr, Ffrs),
                 qsignature_requete(Fen, S1), qsignature_requete(Ffr, S2), divergent(S1, S2) ), Ds0),
    sort(Ds0, Ds),
    (   Ds == [] -> Cs = Cs0
    ;   maplist(raison_apres_fusion(Ds), Cs0, Cs)
    ).

% les notes qui restent les dernières raisons (étape 4) : apposition_fusionnee/3 et, depuis F-28 R1 (L3-27 A), toute note renforcee(_) (renforcement:note_de_renforcement/1) ; les autres notes d'analyse_corrigee
% (limite_necessaire, lemme_corrige…) gardent leur place d'avant la raison : l'ordre des raisons de l'index ne change pas
est_une_note(R) :- nonvar(R), ( R = apposition_fusionnee(_, _, _) ; renforcement:note_de_renforcement(R) ), !.

% les suffisantes (sans doublon) de toutes les lignes compilee ou partielle de la clé (N, L)
suffisantes_de_la_notation(Cs, N, L, Fs) :-
    findall(F, ( member(compilation(N, L, _, requete(_, F), _, St, _, _), Cs), memberchk(St, [compilee, partielle]) ), Fs0), sort(Fs0, Fs).

raison_apres_fusion(Ds, compilation(N, L, T, S, Ne, St, Rs, Fa), C) :-
    memberchk(St, [compilee, partielle]), memberchk(N, Ds), memberchk(L, [en, fr]), !,
    (   memberchk(divergence_des_langues_apres_fusion, Rs) -> C = compilation(N, L, T, S, Ne, St, Rs, Fa)
    ;   % la raison se place AVANT les notes apposition_fusionnee : les notes restent les dernières raisons (SPEC_FUSION_M1.md § 2.1, étape 4 ; la raison n'est pas une note)
        exclude(est_une_note, Rs, Autres), include(est_une_note, Rs, Notes),
        append([Autres, [divergence_des_langues_apres_fusion], Notes], Rs0), fidelite:sans_recuperation(Rs0, Rs1),
        C = compilation(N, L, T, S, Ne, partielle, Rs1, Fa)
    ).
raison_apres_fusion(_, C, C).

% --- la ligne et la liste -------------------------------------------------------------------------------------------------------------------------------------

corriger_appositions(Cs0, Cs) :-
    must_be(list, Cs0),
    % L3-23, R2 : la rétrogradation d'entrée est comptée et dite sur la sortie d'erreur, jamais en silence
    retrogradees_a_l_entree(Cs0, Rg),
    (   Rg == [] -> true
    ;   length(Rg, NRg),
        format(user_error, "K-10 : ~d ligne(s) compilee retrogradee(s) a partielle a l'entree de la fusion (une raison qui n'est pas une note) : ~q~n", [NRg, Rg])
    ),
    maplist(ligne_d_apposition, Cs0, Cs),
    garde_k7(Cs),
    (   detecteurs_incoherents(Cs, []) -> true
    ;   detecteurs_incoherents(Cs, [Cle|_]),
        throw(error(detecteur_en_erreur_sur_une_compilee(Cle), context(fusion_apposition:corriger_appositions/2, 'une ligne compilee porte autre chose que des notes (K-10, L3-23 R1) : état incohérent refusé')))
    ).

ligne_d_apposition(C0, C) :-
    C0 = compilation(N, L, T, requete(Id, F), Ne, St0, Rs00, Fa),
    memberchk(St0, [compilee, partielle, non_prise_en_charge]), !,
    % K-10 (L3-21, R1 et R2 de L3-23) : une compilee qui porte autre chose que des notes (une erreur de détecteur, nouvelle(_), exception(_)…) est un état incohérent : elle devient partielle (la
    % rétrogradation est comptée par corriger_appositions/2, jamais silencieuse). Elle est ensuite traitée comme une partielle : la fusion la laisse passer. SEULE une ligne qui porte déjà
    % detecteur_en_erreur(d_m1, _) ou detecteur_en_echec(d_m1) n'est jamais fusionnée, quel que soit son statut (SPEC_FUSION_M1.md § 2.1, étape 4) ; l'erreur d'un autre détecteur ne l'empêche pas
    (   St0 == compilee, member(R0, Rs00), raison_qui_n_est_pas_une_note(R0)
    ->  St = partielle, fidelite:sans_recuperation(Rs00, Rs)
    ;   St = St0, Rs = Rs00
    ),
    fidelite:atomes_de_la_formule(F, As),
    % 1. C23
    (   catch(fidelite:suffisante_insatisfiable(N, L, F, R23), E23, R23 = [detecteur_en_erreur(c23, E23)]) -> true ; R23 = [detecteur_en_echec(c23)] ),
    % 2. D_M1 : les paires M1 dans et hors du domaine
    paires_m1(As, Ps0),
    (   member(Rk, Rs), erreur_de_detecteur_d_m1(Rk) -> Dans = [], Hors = [], Rd = []
    ;   decision_d_m1(N, L, Rs, F, Ps0, Dans, Hors, Rd)
    ),
    findall(identite_hors_domaine(X, Y), member(X-Y, Hors), Ri0), sort(Ri0, Ri),
    % 3. le statut
    append([R23, Ri, Rd], Rn),
    findall(R, ( member(R, Rn), \+ memberchk(R, Rs) ), Rn1),
    (   Rn1 == [] -> St1 = St, Rs1 = Rs
    ;   append(Rs, Rn1, Rs0),
        (   St == non_prise_en_charge -> St1 = St, Rs1 = Rs0
        ;   St1 = partielle, fidelite:sans_recuperation(Rs0, Rs1)
        )
    ),
    % 4. et 5. la fusion
    (   Dans == [] -> C = compilation(N, L, T, requete(Id, F), Ne, St1, Rs1, Fa)
    ;   fusionner_paires(compilation(N, L, T, requete(Id, F), Ne, St1, Rs1, Fa), Dans, C, _)
    ).
ligne_d_apposition(C, C).

% decision_d_m1(+N, +L, +Rs, +F, +Paires, -Dans, -Hors, -Erreurs) : D_M1 sur les paires M1 de la ligne. Un échec ou une exception de D_M1 est une raison (Erreurs), jamais un repli : ni Dans ni Hors
decision_d_m1(N, L, Rs, F, Ps0, Dans, Hors, Rd) :-
    (   Ps0 == [] -> Dans = [], Hors = [], Rd = []
    ;   catch(  (   decider_d_m1(N, L, Rs, F, Ps0, Dans1, Hors1) -> Rd1 = [], Dans2 = Dans1, Hors2 = Hors1
                ;   Rd1 = [detecteur_en_echec(d_m1)], Dans2 = [], Hors2 = [] ),
                Ed, ( Rd1 = [detecteur_en_erreur(d_m1, Ed)], Dans2 = [], Hors2 = [] )),
        Rd = Rd1, Dans = Dans2, Hors = Hors2
    ).

% decider_d_m1(+N, +L, +Rs, +F, +Paires, -Dans, -Hors) : Dans = [X-Y, ...] (l'ordre des atomes meme de Q_s), Hors = [X-Y, ...] ; la lecture indisponible donne la condition fausse (hors du domaine)
decider_d_m1(N, L, Rs, F, Ps0, Dans, Hors) :-
    echecs_des_paires(N, L, Rs, F, Ps0, Ds),
    findall(X-Y, member(d(X, Y, []), Ds), Dans),
    findall(X-Y, ( member(d(X, Y, Es), Ds), Es \== [] ), Hors).

% echecs_des_paires(+N, +L, +Rs, +F, +Paires, -Decisions) : Decisions = [d(X, Y, Echecs), ...], une par paire M1 ([] : dans D_M1) ; la lecture est la lecture corrigée de la ligne
echecs_des_paires(N, L, Rs, F, Ps0, Ds) :-
    (   catch(requetes_iconclass:lecture_corrigee(N, L, Ph0), error(existence_error(_, _), _), fail) -> Ph = Ph0 ; Ph = [] ),
    % N2 (revue Opus, L3-19) : UNE décision par paire ou l'échec de tout le prédicat (decision_d_m1/8 le dit : detecteur_en_echec(d_m1)) ; un findall effacerait en silence une paire
    % dont echecs_d_m1/9 échoue, et laisserait un meme sur une ligne compilee sans aucune raison (règle R5 : aucun repli silencieux)
    maplist(decision_de_la_paire(F, Rs, L, Ph), Ps0, Ds).

decision_de_la_paire(F, Rs, L, Ph, A-B, d(X, Y, Es)) :- echecs_d_m1(F, Rs, L, Ph, A, B, X, Y, Es).
