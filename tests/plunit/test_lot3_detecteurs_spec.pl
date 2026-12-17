/*  TESTS DE SPÉCIFICATION du lot 3 (chantier A) : les détecteurs C20 et C21 « relation généralisée en rôle » (une préposition réduite au rôle `lieu`
    ou `instrument`), et le masquage de `remplace/2`.

    SPÉCIFICATION. SPEC_LOT3_DETECTEURS.md (copie de référence : /home/user/donnees/etudes/compilation_A_1412/lot3_detecteurs/, SHA-256
    309954d088a39a215b4edfded208039bbd99330ce9ba393ff47ec386d1aa1421), citée par « § n », « C20 », « C21 » ; les listes attendues, les comptes et les
    exemples viennent de lot3_mesures/prepositions_lieu/ (MESURE.md, lignes_compilee_lieu_instrument.tsv, gerondif.tsv), que la spécification cite
    comme source (§ 4). Les attendus viennent de ces textes et de rien d'autre : ni du code testé, ni de ses sorties. Le code n'a servi qu'à lire des
    interfaces (formes de compilation/8, lecture_corrigee/3, remplace/2, pertes_de_contribution/3).

    LES RAISONS (§ 2) : C20 relation_generalisee(Prep, lieu), C21 relation_generalisee(Prep, instrument) ; Prep est le LEMME de la préposition source (atome).
    Une ligne qui porte une raison n'est pas `compilee` (§ 1). Aucun K Iconclass n'est chargé : les détecteurs lisent la lecture corrigée et Q_s (§ 1) ;
    les tests construisent des lignes compilation/8 (Q_s écrite à la main, lecture synthétique) et les passent à l'ENTRÉE DES DÉTECTEURS
    (appliquer_detecteurs/2, le seul point du fichier qui dépend du câblage de l'implémentation).

    CE QUE LE FICHIER TIENT
      lot3_listes_du_lecteur     (sans base) les 14 prépositions de lieu_case, les deux de instrument_case, « à » n'y est pas ; une raison n'est pas une note.
      lot3_c20_synthetiques      (ressources) positifs (14 prépositions, relatif, coordonné, ancêtre), négatifs (gardée sur le même complément, « à Rome »,
                                 préposition introuvable, autre rôle), cas limites (« preaching in the synagogue in Ephesus », casse, forme ou lemme, priorité du
                                 chemin direct, plusieurs atomes).
      lot3_c21_synthetiques      (ressources) « avec », « with » : positifs, négatifs symétriques, interrupteur.
      lot3_invariants            (ressources) Q_s, Q_n, type et famille inchangés ; aucune ligne partielle -> compilee ; P-7 ; lignes sans requête ; déterminisme.
      lot3_generateurs           (ressources) un générateur à graine (C20/C21) ; l'attendu est la condition du § 2 écrite ici.
      lot3_remplace              (ressources) § 3 : remplace/2 et pertes_de_contribution/3.
      lot3_gerondif_reel         (lectures de la base) § 3 : 73C72216 en et 43C734 en perdent la réécriture du gérondif ; les quatre autres lectures non.
      lot3_lignes_reelles        (lectures de la base, index d'AVANT) les lignes citées par la spécification et la mesure, passées aux détecteurs.
      lot3_index_complet         (index d'AVANT et d'APRÈS) § 4 : comptes, test différentiel avec la liste, invariants sur toutes les lignes, oracle écrit ici
                                 (§ 2) contre l'index d'après, compte nul de prépositions introuvables sur les lignes compilee.
    UN INDEX ABSENT FAIT ÉCHOUER LE TEST AVEC UN MESSAGE « EN ATTENTE DE L'INDEX » (jamais de saut silencieux).

    SANS BASE. Sans OEDIPAMAAS_BASE (absente ou vide), les groupes qui demandent la base (tous ceux marqués « ressources » ou « lectures de la base » ci-dessus) sont
    SAUTÉS, chacun avec un message sur la sortie d'erreur (comme la CI, qui n'a pas la base) ; lot3_listes_du_lecteur et lot3_remplace ne demandent rien et tournent.
    Avec OEDIPAMAAS_BASE donnée, rien n'est sauté : une ressource, libelles_lus.pl ou un index manquant, ou un index d'après périmé, fait ÉCHOUER le test.

    VARIABLES D'ENVIRONNEMENT : OEDIPAMAAS_BASE (sans défaut : dossier avec wordnet.qlf, ressources.qlf, libelles_lus.pl ; absente = groupes sautés) ;
    OEDIPAMAAS_INDEX_AVANT_LOT3 (index après lot 2 ; défaut /home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl) ;
    OEDIPAMAAS_INDEX_APRES_LOT3 (index reconstruit ; défaut /home/user/scratch/prolog-engineer_lot3/base_apres/requetes_index.pl) ;
    OEDIPAMAAS_MESURE_LOT3 (dossier lot3_mesures/prepositions_lieu/ ; défaut : celui de l'étude) ;
    OEDIPAMAAS_C21_ATTENDU (oui|non ; défaut oui : C21 branché, 10 725 compilee ; non : C21 non branché, 10 790) ;
    OEDIPAMAAS_GRAINE (graine variable du générateur ; défaut : tirée de l'horloge et écrite sur la sortie d'erreur ; la graine fixée est 20261216).

    LECTURE DES RÉSULTATS. Un test qui échoue contre l'implémentation est un résultat, pas un test à ajuster (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/analyse_corrigee', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(aggregate)).

:- dynamic libelles_lus:partie/7.
:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic ressources_chargees/0, lectures_chargees/0, memo_index/2, memo_liste/1.

% ================================================================================================================================
% L'ENTRÉE DES DÉTECTEURS ET L'INTERRUPTEUR DE C21 : les seuls points qui dépendent du câblage de l'implémentation
% ================================================================================================================================

% appliquer_detecteurs(+Compilations0, -Compilations) : la liste de compilation/8 passe par les détecteurs du lot 2 puis ceux du lot 3, après C14, comme dans
% compiler_avec_voisins/3 (fidelite:corriger_lot2/2 puis fidelite:corriger_lot3/2)
appliquer_detecteurs(Cs0, Cs) :- fidelite:corriger_lot2(Cs0, Cs1), fidelite:corriger_lot3(Cs1, Cs).

% avec_c21(+Etat, :But) : But s'exécute avec C21 branché (oui) ou débranché (non) ; l'état d'avant est rétabli ensuite (l'interrupteur est le fait
% fidelite:interrupteur_detecteur(c21, actif|inactif))
:- meta_predicate avec_c21(+, 0).
avec_c21(Etat, But) :-
    must_be(oneof([oui, non]), Etat),
    ( Etat == oui -> E = actif ; E = inactif ),
    findall(X, fidelite:interrupteur_detecteur(c21, X), Avant),
    setup_call_cleanup(
        ( retractall(fidelite:interrupteur_detecteur(c21, _)), assertz(fidelite:interrupteur_detecteur(c21, E)) ),
        once(But),
        ( retractall(fidelite:interrupteur_detecteur(c21, _)), forall(member(X, Avant), assertz(fidelite:interrupteur_detecteur(c21, X))) )).

% ================================================================================================================================
% Les ressources, les lectures, les index : conditions et chargements
% ================================================================================================================================

% base_dir(-B) : le dossier de la base DONNÉ par l'environnement ; il n'y a pas de défaut (un défaut ferait lire une base locale sans que l'environnement la donne).
% Une variable absente ou vide = « environnement sans base » : les groupes qui demandent la base sont SAUTÉS, avec un message (base_donnee/1).
% Une variable donnée = « base donnée » : une ressource, une lecture ou un index qui manque (ou un index périmé) fait ÉCHOUER le test.
base_dir(B) :- getenv('OEDIPAMAAS_BASE', B0), B0 \== '', B = B0.

% base_donnee(+Groupe) : condition des groupes qui demandent la base. PL-Unit capte la sortie d'une condition et la jette quand elle échoue : le message du saut est
% donc écrit au chargement (annoncer_sauts/0, ci-dessous), jamais ici. Un groupe absent de groupe_avec_base/1 est une erreur (la liste et les begin_tests restent d'accord).
groupe_avec_base(lot3_c20_synthetiques).
groupe_avec_base(lot3_c21_synthetiques).
groupe_avec_base(lot3_invariants).
groupe_avec_base(lot3_generateurs).
groupe_avec_base(lot3_gerondif_reel).
groupe_avec_base(lot3_lignes_reelles).
groupe_avec_base(lot3_index_complet).
base_donnee(Groupe) :-
    (   groupe_avec_base(Groupe) -> true
    ;   throw(error(existence_error(groupe_avec_base, Groupe), context(base_donnee/1, 'groupe absent de groupe_avec_base/1')))
    ),
    base_dir(_).

% annoncer_sauts : sans base donnée, chaque groupe sauté le dit sur la sortie d'erreur (jamais de saut silencieux)
:- initialization(annoncer_sauts).
annoncer_sauts :-
    (   base_dir(_) -> true
    ;   forall(groupe_avec_base(G),
               format(user_error, "test_lot3_detecteurs_spec : groupe ~w SAUTE : OEDIPAMAAS_BASE absente (environnement sans base) ; avec une base donnee, une ressource ou un index manquant fait ECHOUER le test~n", [G]))
    ).
env_ou(Var, Defaut, V) :- ( getenv(Var, V0), V0 \== '' -> V = V0 ; V = Defaut ).

% WordNet, ressources et morphologie : ce que la lecture corrigée exige (aucun K Iconclass : iconclass.qlf n'est jamais chargé)
charger_ressources :-
    (   ressources_chargees -> true
    ;   base_dir(B),
        forall(member(F, ['wordnet.qlf', 'ressources.qlf']),
               ( atomic_list_concat([B, '/', F], P),
                 (   exists_file(P) -> load_files(P, [redefine_module(true)])
                 ;   format(user_error, "test_lot3_detecteurs_spec : ~w absent (OEDIPAMAAS_BASE) : les tests ne peuvent pas lire une lecture~n", [P]), fail ) )),
        dossier_des_tests(Dt), atomic_list_concat([Dt, '/../../oedipamaas/socle/morphologie'], Mo), use_module(Mo, []),
        morphologie:indexer,
        (   current_predicate(iconclass:n/1) -> throw(error(iconclass_charge, context(test_lot3_detecteurs_spec, 'K Iconclass ne doit pas etre charge'))) ; true ),
        graines,
        assertz(ressources_chargees)
    ).
% les lectures réelles de la base (libelles_lus.pl), pour les groupes qui lisent des lignes de l'index
charger_lectures :-
    charger_ressources,
    (   lectures_chargees -> true
    ;   base_dir(B), atomic_list_concat([B, '/libelles_lus.pl'], P),
        (   exists_file(P) -> load_files(P, [])
        ;   format(user_error, "test_lot3_detecteurs_spec : ~w absent~n", [P]), fail ),
        assertz(lectures_chargees)
    ).

index_chemin(avant, P) :- env_ou('OEDIPAMAAS_INDEX_AVANT_LOT3', '/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl', P).
% lot 3 suite : l'index d'APRÈS est celui de la chaîne complète (lot 3, puis la suite du lot 3 : C22, C23, L3-14, fusion M1). Les garanties du lot 3 se vérifient sur
% la VUE ISOLÉE de cet index (isole_lot3/3 : les effets de la suite retirés, un à un, et nommés) ; l'ancien index du lot 3 serait périmé face au code de la suite.
index_chemin(apres, P) :- env_ou('OEDIPAMAAS_INDEX_APRES_LOT3', '/home/user/scratch/prolog-engineer_lot3b/base_apres/requetes_index.pl', P).
% exiger_index(+Nom) : échoue, avec un message, si l'index n'existe pas, ou si l'index d'APRÈS est plus ancien que le code des détecteurs (index périmé : il n'a pas été
% reconstruit avec ce code) ; jamais de saut silencieux
exiger_index(Nom) :-
    index_chemin(Nom, P),
    (   \+ exists_file(P)
    ->  format(user_error, "test_lot3_detecteurs_spec : EN ATTENTE DE L'INDEX (~w) : ~w n'existe pas ; ce test ne peut pas se prononcer et ECHOUE~n", [Nom, P]), fail
    ;   Nom == apres, index_perime(P, Code)
    ->  format(user_error, "test_lot3_detecteurs_spec : EN ATTENTE DE L'INDEX (apres) : ~w est plus ancien que ~w : l'index n'a pas ete reconstruit avec ce code ; ce test ECHOUE~n", [P, Code]), fail
    ;   true
    ).
index_perime(P, Code) :-
    module_property(fidelite, file(Code)), time_file(P, TI), time_file(Code, TC), TI < TC.

mesure_dir(D) :- env_ou('OEDIPAMAAS_MESURE_LOT3', '/home/user/donnees/etudes/compilation_A_1412/lot3_mesures/prepositions_lieu', D).

c21_attendu :- env_ou('OEDIPAMAAS_C21_ATTENDU', oui, V), V \== non.

:- initialization(avertir).
avertir :-
    ( c21_attendu -> C21 = oui ; C21 = non ),
    format(user_error, "test_lot3_detecteurs_spec : avec OEDIPAMAAS_BASE, les groupes lot3_lignes_reelles, lot3_gerondif_reel et lot3_index_complet exigent libelles_lus.pl et les index (absents : le test ECHOUE) ; sans OEDIPAMAAS_BASE ils sont sautes, avec un message ; C21 attendu : ~w~n", [C21]).

% ================================================================================================================================
% Les graines
% ================================================================================================================================

graine_fixee(20261216).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(lot3_graine_tiree, S) -> true
    ;   get_time(T), S is floor(T) mod 100000000, nb_setval(lot3_graine_tiree, S)
    ).
graines :-
    graine_fixee(F), graine_variable(V),
    format(user_error, "test_lot3_detecteurs_spec : graine fixee ~d ; graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [F, V, V]).
:- meta_predicate avec_graine(+, 0).
avec_graine(S, But) :- set_random(seed(S)), call(But).

% ================================================================================================================================
% Les listes de la spécification (§ 1 : 14 prépositions sous `lieu`, deux sous `instrument` ; MESURE.md § 2)
% ================================================================================================================================

lieu_fr([dans, sur, devant, derrière, sous, près]).
lieu_en([in, on, before, behind, under, near, at, beside]).
lieu_ici(P) :- ( lieu_fr(L) ; lieu_en(L) ), memberchk(P, L).
instr_ici(P) :- memberchk(P, [avec, with]).
tous_lieux(Ps) :- lieu_fr(A), lieu_en(B), append(A, B, Ps).

% ================================================================================================================================
% Les lectures synthétiques : un mot w(Forme, Lemme, Upos, Traits, Tete, Dep) ; les positions sont calculées (une espace avant chaque mot sauf la ponctuation)
% ================================================================================================================================

mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F
    ;   memberchk(F, [',', ';', ':', '.', ')']) -> Deb = Prec, Txt = F
    ;   Deb is Prec + 1, atom_concat(' ', F, Txt)
    ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

det_w(fr, H, w(la, le, 'DET', ['Definite'='Def', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], H, det)).
det_w(en, H, w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], H, det)).
nom_w(N, H, D, w(N, N, 'NOUN', ['Number'='Sing'], H, D)).
verbe_w(fr, H, D, w(prie, prier, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], H, D)).
verbe_w(en, H, D, w(prays, pray, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], H, D)).
sujet_w(H, w('Abraham', 'Abraham', 'PROPN', [], H, nsubj)).
lex(fr, maison, prier).
lex(en, house, pray).
lex_roi(fr, roi, de).
lex_roi(en, king, of).
lex_place(fr, place, et).
lex_place(en, square, and).
lex_table(fr, table, laquelle, lequel).
lex_table(en, table, which, which).

% scene(+Langue, +Disposition, +Lemme, +Forme, -sc(Mots, X, E, A, Nom, Verbe)) : X = la variable du complément (mot du rang I de la phrase 1 : e_1_I), E = celle de
% l'événement, A = celle de l'agent ; Disposition : direct | ancetre | coordonne | relatif | aucun ; Lemme/Forme : la préposition source (son lemme et sa forme)
scene(L, direct, P, F, sc(Ws, e_1_5, v_1_2, e_1_1, N, V)) :-       % « Abraham prie dans la maison »
    lex(L, N, V), sujet_w(2, S), verbe_w(L, 0, root, VW), det_w(L, 5, D), nom_w(N, 2, obl, NW),
    Ws = [S, VW, w(F, P, 'ADP', [], 5, case), D, NW].
scene(L, ancetre, P, F, sc(Ws, e_1_8, v_1_2, e_1_1, N, V)) :-       % « Abraham prie dans la maison du roi » : X = roi, la préposition est sur l'ancêtre « maison »
    lex(L, N, V), lex_roi(L, Roi, De), sujet_w(2, S), verbe_w(L, 0, root, VW), det_w(L, 5, D1), nom_w(N, 2, obl, NW), det_w(L, 8, D2), nom_w(Roi, 5, nmod, RW),
    Ws = [S, VW, w(F, P, 'ADP', [], 5, case), D1, NW, w(De, De, 'ADP', [], 8, case), D2, RW].
scene(L, coordonne, P, F, sc(Ws, e_1_4, v_1_2, e_1_1, N, V)) :-     % « Abraham prie la maison et <P> la place » : X = maison (sans préposition), son coordonné « place » a la préposition
    lex(L, N, V), lex_place(L, Pl, Et), sujet_w(2, S), verbe_w(L, 0, root, VW), det_w(L, 4, D1), nom_w(N, 2, obl, NW), det_w(L, 8, D2), nom_w(Pl, 4, conj, PW),
    Ws = [S, VW, D1, NW, w(Et, Et, 'CCONJ', [], 8, cc), w(F, P, 'ADP', [], 8, case), D2, PW].
scene(L, relatif, P, F, sc(Ws, e_1_2, v_1_6, e_1_5, T, V)) :-       % « la table sur laquelle Abraham prie » : X = table, la préposition est celle du pronom relatif
    lex(L, _, V), lex_table(L, T, Pron, PronL), det_w(L, 2, D), verbe_w(L, 2, 'acl:relcl', VW),
    Ws = [D, w(T, T, 'NOUN', ['Number'='Sing'], 0, root), w(F, P, 'ADP', [], 4, case), w(Pron, PronL, 'PRON', ['PronType'='Rel'], 6, obl), w('Abraham', 'Abraham', 'PROPN', [], 6, nsubj), VW].
scene(L, aucun, _, _, sc(Ws, e_1_4, v_1_2, e_1_1, N, V)) :-         % « Abraham prie la maison » : aucune préposition
    lex(L, N, V), sujet_w(2, S), verbe_w(L, 0, root, VW), det_w(L, 4, D), nom_w(N, 2, obj, NW),
    Ws = [S, VW, D, NW].

% les atomes de Q_s d'une scène : l'agent, l'événement, le type du complément, et le rôle Role vers le complément ; Extras s'ajoute
atomes_scene(sc(_, X, E, A, N, V), Role, Extras, Atomes) :-
    append([[nom(v(A), ['ABRAHAM']), type(v(X), N), evenement(v(E), V), role(v(E), agent, v(A)), role(v(E), Role, v(X))], Extras], Atomes).
qn_de(Atomes, et(Ns)) :- findall(A, ( member(A, Atomes), ( A = type(_, _) ; A = nom(_, _) ) ), Ns).

% la compilation d'une ligne synthétique par les détecteurs : synth(+Cle, +Langue, +Mots, +Atomes, +Statut, +Raisons0, -C0, -C) ; C0 est la ligne avant, C après.
% La notation est fabriquée (T3_<Cle>) : aucune notation de l'index n'est touchée ; la partie lue est retirée ensuite.
synth(Cle, L, Ws, Atomes, St, Rs0, C0, C) :-
    format(atom(N), 'T3_~w', [Cle]),
    mots_lus(Ws, Net, Ms),
    P = partie(N, L, 1, propre, Net, [], [phrase(Ms)]),
    qn_de(Atomes, Qn),
    C0 = compilation(N, L, scene, requete(N, et(Atomes)), requete(N, Qn), St, Rs0, scene/1/[[evenement, role, type]]),
    setup_call_cleanup(assertz(libelles_lus:P),
                       once(avec_c21(oui, appliquer_detecteurs([C0], [C]))),
                       retractall(libelles_lus:partie(N, L, _, _, _, _, _))).
% la même, avec l'état de C21 donné
synth_c21(Etat, Cle, L, Ws, Atomes, St, Rs0, C0, C) :-
    format(atom(N), 'T3_~w', [Cle]),
    mots_lus(Ws, Net, Ms),
    P = partie(N, L, 1, propre, Net, [], [phrase(Ms)]),
    qn_de(Atomes, Qn),
    C0 = compilation(N, L, scene, requete(N, et(Atomes)), requete(N, Qn), St, Rs0, scene/1/[[evenement, role, type]]),
    setup_call_cleanup(assertz(libelles_lus:P),
                       once(avec_c21(Etat, appliquer_detecteurs([C0], [C]))),
                       retractall(libelles_lus:partie(N, L, _, _, _, _, _))).

% une scène complète : Lemme/Forme de la préposition, Role du complément, Garde (atomes en plus de Q_s)
ligne(Cle, L, Disp, Prep, Form, Role, Garde, C0, C) :-
    scene(L, Disp, Prep, Form, Sc), Sc = sc(Ws, X, _, A, _, _),
    garde_atomes(Garde, Prep, X, A, Extras),
    atomes_scene(Sc, Role, Extras, Atomes),
    synth(Cle, L, Ws, Atomes, compilee, [], C0, C).
ligne(Cle, L, Disp, Prep, Role, Garde, C0, C) :- ligne(Cle, L, Disp, Prep, Prep, Role, Garde, C0, C).

% ce que Q_s garde de la préposition : rien | sur le même complément | sur un autre complément (relation(X, P, A) : A est visé, non X) | une AUTRE préposition sur X
garde_atomes(rien, _, _, _, []).
garde_atomes(meme, P, X, A, [relation(v(A), P, v(X))]).
garde_atomes(autre, P, X, A, [relation(v(X), P, v(A))]).
garde_atomes(autre_prep, _, X, A, [relation(v(A), sans, v(X))]).
garde_atomes(meme_majuscule, P, X, A, [relation(v(A), Maj, v(X))]) :- upcase_atom(P, U), sub_atom(U, 0, 1, _, C), sub_atom(P, 1, _, 0, R), atom_concat(C, R, Maj).
garde_atomes(meme_forme(Fo), _, X, A, [relation(v(A), Fo, v(X))]).

% ================================================================================================================================
% Lecture des compilations
% ================================================================================================================================

c_type(compilation(_, _, T, _, _, _, _, _), T).
c_suff(compilation(_, _, _, S, _, _, _, _), S).
c_nec(compilation(_, _, _, _, Ne, _, _, _), Ne).
c_statut(compilation(_, _, _, _, _, St, _, _), St).
c_raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).
c_famille(compilation(_, _, _, _, _, _, _, Fa), Fa).
c_requetes(C, t(T, S, Ne, Fa)) :- c_type(C, T), c_suff(C, S), c_nec(C, Ne), c_famille(C, Fa).

% les raisons du lot 3 d'une liste de raisons : Prep-Role, sans doublon, triées
rg(Rs, L) :- findall(P-R, member(relation_generalisee(P, R), Rs), L0), sort(L0, L).
% toute raison au nom du lot 3, quelle que soit son arité
au_nom_du_lot(R) :- functor(R, relation_generalisee, _).
bien_formee(relation_generalisee(P, R)) :- atom(P), memberchk(R, [lieu, instrument]).
% lot 3 suite v4.2 : SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12 (L3-19, D5) : une préposition source introuvable pose la raison bloquante preposition_introuvable(Role), Role valant lieu ou
% instrument. Elle est une raison du lot 3 (sa spécification l'a amendée) : bien formée, et jamais sur une compilee.
bien_formee(preposition_introuvable(R)) :- memberchk(R, [lieu, instrument]).
au_nom_du_lot_ou_introuvable(R) :- ( au_nom_du_lot(R) ; functor(R, preposition_introuvable, _) ), !.
% lot 3 suite v4.2 : L-16 (SPEC_FUSION_M1.md v4.2 § 4.4, K-8) : le préfixe d'aspect (a<k>_) des variables citées par une raison n'est qu'un renommage ; les comparaisons de raisons d'avant se font modulo ce préfixe.
sans_prefixe_aspect(T0, T) :-
    (   atom(T0), atomic_list_concat([P1|Rest], '_', T0), Rest = [E|_], memberchk(E, [e, v]), atom_concat(a, Ds, P1), atom_number(Ds, _) -> atomic_list_concat(Rest, '_', T)
    ;   compound(T0) -> T0 =.. [F|As], maplist(sans_prefixe_aspect, As, Bs), T =.. [F|Bs]
    ;   T = T0 ).
raison_conservee(R, Rs) :- sans_prefixe_aspect(R, Rn), member(X, Rs), sans_prefixe_aspect(X, Xn), Xn == Rn, !.
% lot 3 suite : les effets des lots SUIVANTS (la suite du lot 3), reconnus par leur forme exacte ; ils ne sont pas du lot 3 et le lot 3 ne les juge pas.
%   raisons : C22 genitif_de_nom_d_action/2, C23 suffisante_insatisfiable/2, L3-14 identite_hors_domaine/2 et renforcement_non_inscrit/1 ;
%   note : apposition_fusionnee/3 (la fusion M1 change alors Q_s, jamais Q_n) ; erreurs de leurs détecteurs : detecteur_en_echec/1, detecteur_en_erreur/2 sur c22, c23, d_m1.
raison_de_la_suite(R) :- compound(R), functor(R, F, A), memberchk(F/A, [genitif_de_nom_d_action/2, suffisante_insatisfiable/2, identite_hors_domaine/2,
                                                                          renforcement_non_inscrit/1, apposition_fusionnee/3]).
raison_de_la_suite(detecteur_en_echec(D)) :- memberchk(D, [c22, c23, d_m1]).
raison_de_la_suite(detecteur_en_erreur(D, _)) :- memberchk(D, [c22, c23, d_m1]).
% lot 3 suite v4.2 : C9 rejoué après la fusion sur la forme quotient (SPEC_FUSION_M1.md v4.2 § 2.10, L3-20) : la raison bloquante divergence_des_langues_apres_fusion, une constante, n'est pas une note
raison_de_la_suite(divergence_des_langues_apres_fusion).

% isole_lot3(+Avant, +Apres, -ApresIsole) : « Apres » privé des seuls effets de la suite.
%   (1) les raisons et notes de la suite qui ne sont PAS déjà dans la ligne d'avant sont retirées (une raison déjà présente avant reste : elle n'est pas de la suite) ;
%   (2) si une note apposition_fusionnee/3 était présente, Q_s et la famille sont ceux d'avant (la fusion les a changées ; Q_n et le type restent comparés tels quels) ;
%   (3) si la ligne est passée de compilee à partielle et qu'après ce retrait il ne reste AUCUNE raison nouvelle, la suite est la seule cause : le statut est compilee.
%   Une raison nouvelle d'un autre nom (relation_generalisee/2, ou une raison étrangère) reste, et avec elle le statut : le lot 3 la juge.
raison_bloquante_de_la_suite(R) :- raison_de_la_suite(R), R \= apposition_fusionnee(_, _, _).   % une note ne change jamais le statut
effet_nouveau_de_la_suite(R0, X) :- raison_de_la_suite(X), \+ memberchk(X, R0).
isole_lot3(compilation(_, _, _, S0, _, St0, R0, F0), compilation(N, L, T, S, Ne, St, R, F), compilation(N, L, T, S1, Ne, St1, R1, F1)) :-
    exclude(effet_nouveau_de_la_suite(R0), R, R1),
    (   memberchk(apposition_fusionnee(_, _, _), R) -> S1 = S0, F1 = F0 ; S1 = S, F1 = F ),
    (   St0 == compilee, St == partielle, member(Y, R), raison_bloquante_de_la_suite(Y), \+ memberchk(Y, R0),          % la suite a posé au moins une raison bloquante...
        \+ ( member(X, R1), \+ memberchk(X, R0) )                                                                       % ...et il ne reste aucune autre raison nouvelle
    ->  St1 = compilee ; St1 = St ).
% la ligne ne porte aucune raison du lot 3
rg_vide(C) :- c_raisons(C, Rs), \+ ( member(R, Rs), au_nom_du_lot(R) ).
% lot 3 suite v4.2 : D5 : la compilation C0 devient C par la seule raison preposition_introuvable(Role) (ajoutée à la fin) ; Q_s, Q_n, type et famille inchangés ; un statut compilee devient partielle, tout autre reste
intro_pose(C0, C, Role) :-
    c_requetes(C0, Q0), c_requetes(C, Q), Q0 == Q, c_raisons(C0, R0), c_raisons(C, R), append(R0, [preposition_introuvable(Role)], R),
    c_statut(C0, S0), c_statut(C, S), ( S0 == compilee -> S == partielle ; S == S0 ).

% ================================================================================================================================
% L'oracle écrit ICI, d'après le § 2 de la spécification (sur la lecture corrigée et Q_s ; aucune connaissance K)
%   orc_raisons(+Jetons, +FormuleQ_s, -Raisons) : les raisons relation_generalisee(Lemme, Role) que le § 2 prescrit (C20 et C21), triées sans doublon
% Chemin de la préposition (§ 2, « le même chemin que role_syntaxique/6 ») : le jeton `case` dont le lemme est dans la liste, trouvé
%   (1) sur le mot de X (direct) ; sinon (2) sur un ancêtre de X avant l'événement ; sinon (3) sur un coordonné ; sinon (4) pour un pronom relatif, le `case`
%   du pronom enfant de la relative dont X est la tête.
% ================================================================================================================================

jetons_lus(N, L, Ts) :-
    (   requetes_iconclass:lecture_corrigee(N, L, Ph)
    ->  findall(t(P, I, F, Lm, U, Tr, H, D), ( nth1(P, Ph, phrase(Ms)), member(mot(I, F, Lm, U, Tr, H, D, _, _), Ms) ), Ts)
    ;   Ts = []
    ).
dep_base(D, B) :- ( atom(D), sub_atom(D, Av, _, _, ':') -> sub_atom(D, 0, Av, _, B) ; B = D ).
var_pos(v(V), P, I) :-
    atom(V), atomic_list_concat([K, A, B], '_', V), memberchk(K, [e, v]), atom_number(A, P), atom_number(B, I), integer(P), integer(I).

% le premier jeton `case` (par rang) enfant du mot (P, I) dont le lemme est dans Set
cas_de(Ts, Set, P, I, Tok) :-
    member(Tok, Ts), Tok = t(P, _, _, Lm, _, _, I, D), dep_base(D, case), call(Set, Lm), !.
ancetre_cas(Ts, Set, P, I, Ev, K, Tok) :-
    K < 60,
    member(t(P, I, _, _, _, _, H, _), Ts), !,
    H > 0, P-H \== Ev,
    (   cas_de(Ts, Set, P, H, T) -> Tok = T ; K1 is K + 1, ancetre_cas(Ts, Set, P, H, Ev, K1, Tok) ).
coordonne_cas(Ts, Set, P, I, Tok) :-
    (   member(t(P, J, _, _, _, _, I, D), Ts), dep_base(D, conj), cas_de(Ts, Set, P, J, T) -> Tok = T
    ;   member(t(P, I, _, _, _, _, H, D), Ts), dep_base(D, conj), H > 0, cas_de(Ts, Set, P, H, T) -> Tok = T
    ).
relatif_cas(Ts, Set, P, I, Tok) :-
    member(t(P, R, _, _, _, _, I, D), Ts), dep_base(D, acl),
    member(t(P, Pn, _, _, 'PRON', _, R, _), Ts),
    cas_de(Ts, Set, P, Pn, Tok), !.
trouve_prep(Ts, Set, P, I, Ev, Tok) :-
    (   cas_de(Ts, Set, P, I, T0) -> Tok = T0
    ;   ancetre_cas(Ts, Set, P, I, Ev, 0, T1) -> Tok = T1
    ;   coordonne_cas(Ts, Set, P, I, T2) -> Tok = T2
    ;   relatif_cas(Ts, Set, P, I, T3) -> Tok = T3
    ).

atomes_role(F, Role, As) :-
    findall(role(E, Role, X), ( sub_term(S, F), nonvar(S), S = role(E, Role, X) ), As0), sort(As0, As).
% Q_s garde la préposition sur X lui-même : relation(_, R, X) avec R égal à la forme ou au lemme, casse ignorée
gardee(F, X, Fo, Lm) :-
    sub_term(S, F), nonvar(S), S = relation(_, R, X0), X0 == X, atom(R),
    downcase_atom(R, Rm), downcase_atom(Fo, Fm), downcase_atom(Lm, Lmm), ( Rm == Fm ; Rm == Lmm ), !.

% les atomes (Role, X, prépositions trouvée ou non) d'une ligne : at(Role, X, trouvee(Fo, Lm) | introuvable)
orc_atomes(Ts, F, Ats) :-
    findall(at(Role, X, Res),
            ( member(Role-Set, [lieu-lieu_ici, instrument-instr_ici]),
              atomes_role(F, Role, As), member(role(E, Role, X), As),
              (   var_pos(X, P, I), ( var_pos(E, EP, EI) -> Ev = EP-EI ; Ev = none ),
                  trouve_prep(Ts, Set, P, I, Ev, t(_, _, Fo, Lm, _, _, _, _))
              ->  Res = trouvee(Fo, Lm)
              ;   Res = introuvable ) ), Ats).
orc_raisons(Ts, F, Rs) :-
    orc_atomes(Ts, F, Ats),
    findall(relation_generalisee(Lm, Role), ( member(at(Role, X, trouvee(Fo, Lm)), Ats), \+ gardee(F, X, Fo, Lm) ), Rs0),
    sort(Rs0, Rs1),
    % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : une préposition introuvable pose preposition_introuvable(Role), une fois par rôle, quelle que soit la garde
    findall(preposition_introuvable(Role), member(at(Role, _, introuvable), Ats), Is0), sort(Is0, Is),
    append(Rs1, Is, Rs).

% ================================================================================================================================
% Lecture de la liste de la mesure (le test différentiel du § 4) et de l'index
% ================================================================================================================================

% liste_mesure(?N, ?L, ?Role, ?Preps) : une ligne de lignes_compilee_lieu_instrument.tsv (N, langue, role, prépositions en liste séparée par des virgules)
liste_charge :-
    (   memo_liste(_) -> true
    ;   mesure_dir(D), atomic_list_concat([D, '/lignes_compilee_lieu_instrument.tsv'], P),
        read_file_to_string(P, Str, [encoding(utf8)]), split_string(Str, "\n", "", [_|Ls]),
        findall(r(N, L, Role, Ps),
                ( member(Li, Ls), split_string(Li, "\t", "", [N0, L0, R0, P0|_]), N0 \== "",
                  atom_string(N, N0), atom_string(L, L0), atom_string(Role, R0),
                  split_string(P0, ",", " ", Ps0), findall(Pa, ( member(S, Ps0), S \== "", atom_string(Pa, S) ), Ps1), sort(Ps1, Ps) ), Rows),
        forall(member(R, Rows), assertz(memo_liste(R)))
    ).
liste_mesure(N, L, Role, Ps) :- liste_charge, memo_liste(r(N, L, Role, Ps)).

lire_index_fichier(F, Cs) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_fichier_index(S, Cs), close(S)).
lire_fichier_index(S, Cs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Cs = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)
    ->  Cs = [compilation(N, L, Ty, Su, Ne, St, Rs, Fa)|Cs1], lire_fichier_index(S, Cs1)
    ;   lire_fichier_index(S, Cs)
    ).
index_lu(Nom, Cs) :-
    (   memo_index(Nom, Cs0) -> Cs = Cs0
    ;   index_chemin(Nom, P), lire_index_fichier(P, Cs), assertz(memo_index(Nom, Cs))
    ).
ligne_assoc(Cs, Assoc) :-
    findall((N-L)-C, ( member(C, Cs), C = compilation(N, L, _, _, _, _, _, _) ), Ps),
    keysort(Ps, Sorted), group_pairs_by_key(Sorted, Groups), list_to_assoc(Groups, Assoc).
assoc_de(Nom, Ass) :-
    atom_concat(assoc_, Nom, Cle),
    (   memo_index(Cle, Ass0) -> Ass = Ass0
    ;   index_lu(Nom, Cs), ligne_assoc(Cs, Ass), assertz(memo_index(Cle, Ass))
    ).
ecarts(Ob, At, EnPlus, EnMoins) :- subtract(Ob, At, EnPlus), subtract(At, Ob, EnMoins).
dix_premiers(Xs, Ys) :- length(Xs, K), ( K =< 10 -> Ys = Xs ; length(Ys, 10), append(Ys, _, Xs) ).

% ================================================================================================================================
% Groupe : les listes du lecteur et la forme des raisons
% ================================================================================================================================

% ================================================================================================================================
% lot 3 suite : l'isolation de l'effet des lots suivants (sans base) : ce que la vue isolée retire, et ce qu'elle ne retire pas
% ================================================================================================================================

:- begin_tests(lot3_suite_isolation).

ligne(St, Rs, S, F, compilation('X1', fr, scene, requete(r1, S), requete(n1, nn), St, Rs, F)).

% positif : une ligne compilee que C22 seul fait passer en partielle est, sur la vue isolée, compilee et égale à la ligne d'avant
test(c22_seule_la_ligne_redevient_compilee_et_egale_a_l_avant) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [genitif_de_nom_d_action(e_1_2, e_1_1)], q, f, P),
    isole_lot3(A, P, I), assertion(I == A).
test(identite_hors_domaine_et_renforcement_non_inscrit_retires_de_meme) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [identite_hors_domaine(e_1_1, e_1_3), renforcement_non_inscrit(variantes_virgule)], q, f, P),
    isole_lot3(A, P, I), assertion(I == A).
test(la_fusion_restitue_q_s_et_la_famille_d_avant_mais_pas_q_n) :-
    A = compilation('X1', fr, scene, requete(r1, q0), requete(n1, nn), compilee, [], f0),
    P = compilation('X1', fr, scene, requete(r1, q1), requete(n1, nn2), partielle, [apposition_fusionnee(e_1_2, e_1_1, []), identite_hors_domaine(e_1_1, e_1_5)], f1),
    isole_lot3(A, P, I), I = compilation(_, _, _, S, Ne, St, Rs, F),
    assertion(S == requete(r1, q0)), assertion(F == f0), assertion(Ne == requete(n1, nn2)),     % Q_n fusionnée : visible, jugée par le lot 3
    assertion(St == compilee), assertion(Rs == []).
% négatif : une raison du lot 3 ou une raison étrangère n'est pas retirée, et avec elle le statut partielle
test(compilee_vers_partielle_sans_aucune_raison_reste_partielle) :-          % rien n'explique la perte de compilee : la vue isolée ne l'excuse pas
    ligne(compilee, [], q, f, A), ligne(partielle, [], q, f, P), isole_lot3(A, P, I), I = compilation(_, _, _, _, _, St, _, _), assertion(St == partielle).
test(compilee_vers_partielle_avec_une_note_seule_reste_partielle) :-          % une note ne change jamais le statut
    ligne(compilee, [], q, f, A), ligne(partielle, [apposition_fusionnee(e_1_2, e_1_1, [])], q, f, P), isole_lot3(A, P, I), I = compilation(_, _, _, _, _, St, _, _), assertion(St == partielle).
test(une_raison_du_lot_3_reste_et_le_statut_aussi) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [relation_generalisee(in, lieu), genitif_de_nom_d_action(e_1_2, e_1_1)], q, f, P),
    isole_lot3(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [relation_generalisee(in, lieu)]).
test(une_raison_etrangere_reste) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [genitif_de_nom_d_action(e_1_2, e_1_1), c99(x)], q, f, P),
    isole_lot3(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [c99(x)]).
test(une_raison_de_la_suite_mal_formee_arite_est_etrangere_et_reste) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [genitif_de_nom_d_action(e_1_2)], q, f, P),
    isole_lot3(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [genitif_de_nom_d_action(e_1_2)]).
test(une_erreur_de_detecteur_hors_de_la_suite_reste) :-
    ligne(compilee, [], q, f, A), ligne(partielle, [detecteur_en_erreur(c20, boum)], q, f, P),
    isole_lot3(A, P, I), I = compilation(_, _, _, _, _, St, Rs, _), assertion(St == partielle), assertion(Rs == [detecteur_en_erreur(c20, boum)]).
% cas limites
test(une_raison_de_la_suite_deja_presente_avant_n_est_pas_retiree) :-
    ligne(partielle, [suffisante_insatisfiable(e_1_1, e_1_2)], q, f, A),
    ligne(partielle, [suffisante_insatisfiable(e_1_1, e_1_2), genitif_de_nom_d_action(e_1_3, e_1_1)], q, f, P),
    isole_lot3(A, P, I), assertion(I == A).
test(une_ligne_partielle_reste_partielle_sans_raison_nouvelle) :-
    ligne(partielle, [raison_d_avant], q, f, A), ligne(partielle, [raison_d_avant, identite_hors_domaine(e_1_1, e_1_2)], q, f, P),
    isole_lot3(A, P, I), assertion(I == A).
test(une_ligne_non_prise_en_charge_garde_son_statut) :-
    ligne(non_prise_en_charge, [r0], q, f, A), ligne(non_prise_en_charge, [r0, suffisante_insatisfiable(e_1_1, e_1_2)], q, f, P),
    isole_lot3(A, P, I), assertion(I == A).
test(une_ligne_sans_effet_de_la_suite_est_rendue_telle_quelle) :-
    ligne(compilee, [], q, f, A), isole_lot3(A, A, I), assertion(I == A).
test(la_ligne_compilee_apres_n_est_jamais_rendue_partielle) :-
    ligne(compilee, [], q, f, A), ligne(compilee, [], q2, f, P), isole_lot3(A, P, I), I = compilation(_, _, _, _, _, St, _, _), assertion(St == compilee),
    I = compilation(_, _, _, S, _, _, _, _), assertion(S == requete(r1, q2)).     % sans note de fusion, Q_s n'est pas restituée : un changement de Q_s reste visible

:- end_tests(lot3_suite_isolation).

:- begin_tests(lot3_listes_du_lecteur).
% positif : les 14 prépositions de lieu_case/1 (§ 1) et les deux de instrument_case/1
test(lieu_case_est_la_liste_du_paragraphe_1) :-
    tous_lieux(Ps), length(Ps, 14),
    findall(P, interpretation:lieu_case(P), Ls), msort(Ls, Ls1), msort(Ps, Ps1),
    assertion(Ls1 == Ps1).
test(instrument_case_est_la_liste_du_paragraphe_1) :-
    findall(P, interpretation:instrument_case(P), Ls), msort(Ls, Ls1), assertion(Ls1 == [avec, with]).
% négatif : « à », « au », « en », « de », « par » ne sont ni de lieu ni d'instrument (§ 2 : « à Rome » n'est pas dans lieu_case) ; les deux listes sont disjointes
test(a_n_est_pas_une_preposition_de_lieu, [forall(member(P, [à, au, aux, en, de, par, by, to, of]))]) :-
    assertion(\+ interpretation:lieu_case(P)), assertion(\+ interpretation:instrument_case(P)).
% cas limite : « avec » et « with » ne sont pas de lieu ; les 14 ne sont pas d'instrument
test(les_deux_listes_sont_disjointes) :-
    forall(interpretation:lieu_case(P), assertion(\+ interpretation:instrument_case(P))).
% une raison du lot 3 n'est pas une note : sinon elle ne retiendrait pas la ligne (§ 1)
test(une_raison_de_detecteur_n_est_pas_une_note) :-
    assertion(\+ analyse_corrigee:note(relation_generalisee(in, lieu))),
    assertion(\+ analyse_corrigee:note(relation_generalisee(with, instrument))).
% la raison a la forme prescrite (nom, arité 2, Prep atome, Role lieu ou instrument)
test(forme_de_la_raison) :-
    assertion(bien_formee(relation_generalisee(devant, lieu))),
    assertion(bien_formee(relation_generalisee(with, instrument))),
    assertion(\+ bien_formee(relation_generalisee("devant", lieu))),
    assertion(\+ bien_formee(relation_generalisee(devant, patient))).
:- end_tests(lot3_listes_du_lecteur).

% ================================================================================================================================
% Groupe : C20 sur des lectures écrites à la main
% ================================================================================================================================

:- begin_tests(lot3_c20_synthetiques, [condition(base_donnee(lot3_c20_synthetiques)), setup(charger_ressources)]).

% ---------------------------------------------------------------- positifs
% positif : chacune des 14 prépositions de lieu_case, dans sa langue, lue sur le mot du complément (direct) : la raison exacte, la ligne n'est pas compilee
test(c20_positif_les_14_prepositions, [forall(( member(L-Ps, [fr-[dans, sur, devant, derrière, sous, près], en-[in, on, before, behind, under, near, at, beside]]), member(P, Ps) ))]) :-
    ligne(positif, L, direct, P, lieu, rien, C0, C),
    assertion(c_statut(C0, compilee)),
    c_raisons(C, Rs),
    assertion(rg(Rs, [P-lieu])),
    assertion(memberchk(relation_generalisee(P, lieu), Rs)),
    assertion(c_statut(C, partielle)),
    forall(( member(R, Rs), au_nom_du_lot(R) ), assertion(bien_formee(R))).
% positif : l'exemple de la spécification : « devant », « derrière » (contre-modèle de l'ANALYSE § 5.1) et « sur », « dans », « in », « at », « before »
test(c20_positif_exemples_de_la_specification, [forall(member(L-P, [fr-devant, fr-derrière, fr-sur, fr-dans, en-in, en-at, en-before]))]) :-
    ligne(exemple, L, direct, P, lieu, rien, _, C),
    c_raisons(C, Rs), assertion(memberchk(relation_generalisee(P, lieu), Rs)), assertion(c_statut(C, partielle)).
% positif : la préposition est sur un ancêtre de X avant l'événement (« dans la maison du roi » : X = roi, l'ancêtre « maison » porte « dans »)
test(c20_positif_ancetre, [forall(member(L-P, [fr-dans, fr-devant, en-in, en-at]))]) :-
    ligne(ancetre, L, ancetre, P, lieu, rien, _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [P-lieu])), assertion(c_statut(C, partielle)).
% positif : la préposition est sur un coordonné de X
test(c20_positif_coordonne, [forall(member(L-P, [fr-sur, fr-dans, en-on, en-in]))]) :-
    ligne(coordonne, L, coordonne, P, lieu, rien, _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [P-lieu])), assertion(c_statut(C, partielle)).
% positif : un pronom relatif (« la table sur laquelle Abraham prie », « the table on which Abraham prays »)
test(c20_positif_relatif, [forall(member(L-P, [fr-sur, fr-dans, fr-devant, en-on, en-in, en-at]))]) :-
    ligne(relatif, L, relatif, P, lieu, rien, _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [P-lieu])), assertion(c_statut(C, partielle)).
% positif : « Prep est le lemme de P » : la forme de surface peut différer du lemme (casse) : c'est le lemme qui est dans la raison
test(c20_positif_prep_est_le_lemme, [forall(member(L-P-F, [fr-sur-'Sur', fr-dans-'Dans', en-in-'In', en-on-'ON']))]) :-
    ligne(lemme, L, direct, P, F, lieu, rien, _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [P-lieu])),
    assertion(\+ memberchk(relation_generalisee(F, lieu), Rs)).
% positif : la raison s'ajoute à celles qui existent (l'ordre des raisons d'avant est gardé en tête)
test(c20_positif_s_ajoute_aux_raisons_existantes) :-
    scene(fr, direct, devant, devant, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, lieu, [], At),
    synth(existantes, fr, Ws, At, partielle, [mot_non_couvert(prie), parenthese_non_lue("Hesiod 3")], _, C),
    c_raisons(C, Rs),
    assertion(append([mot_non_couvert(prie), parenthese_non_lue("Hesiod 3")|_], _, Rs)),
    assertion(memberchk(relation_generalisee(devant, lieu), Rs)).
% positif : un chemin plus court l'emporte (le direct, avant l'ancêtre) : une seule raison par atome, la préposition du mot de X
test(c20_positif_direct_avant_ancetre, [forall(member(L-Direct-Anc, [fr-dans-sur, en-in-on]))]) :-
    lex(L, N, V), lex_roi(L, Roi, _), sujet_w(2, S), verbe_w(L, 0, root, VW), det_w(L, 5, D1), nom_w(N, 2, obl, NW), det_w(L, 8, D2), nom_w(Roi, 5, nmod, RW),
    Ws = [S, VW, w(Anc, Anc, 'ADP', [], 5, case), D1, NW, w(Direct, Direct, 'ADP', [], 8, case), D2, RW],
    Sc = sc(Ws, e_1_8, v_1_2, e_1_1, Roi, V), atomes_scene(Sc, lieu, [], At),
    synth(direct_ancetre, L, Ws, At, compilee, [], _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [Direct-lieu])),
    assertion(\+ memberchk(relation_generalisee(Anc, lieu), Rs)).
% positif : plusieurs compléments de lieu, deux prépositions : une raison par préposition perdue
test(c20_positif_deux_atomes_deux_prepositions) :-
    % « Abraham prie dans la maison devant le roi » : deux compléments directs, deux atomes lieu
    Ws = [ w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(prie, prier, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
           w(dans, dans, 'ADP', [], 5, case), w(la, le, 'DET', ['Definite'='Def', 'PronType'='Art'], 5, det), w(maison, maison, 'NOUN', ['Number'='Sing'], 2, obl),
           w(devant, devant, 'ADP', [], 8, case), w(le, le, 'DET', ['Definite'='Def', 'PronType'='Art'], 8, det), w(roi, roi, 'NOUN', ['Number'='Sing'], 2, obl) ],
    At = [ nom(v(e_1_1), ['ABRAHAM']), type(v(e_1_5), maison), type(v(e_1_8), roi), evenement(v(v_1_2), prier), role(v(v_1_2), agent, v(e_1_1)),
           role(v(v_1_2), lieu, v(e_1_5)), role(v(v_1_2), lieu, v(e_1_8)) ],
    synth(deux_atomes, fr, Ws, At, compilee, [], _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [dans-lieu, devant-lieu])), assertion(c_statut(C, partielle)).
% positif : un lieu ET un instrument sur la même ligne (6 lignes de la mesure) : les deux raisons (C21 branché)
test(c20_c21_lieu_et_instrument_sur_la_meme_ligne) :-
    Ws = [ w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(prie, prier, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
           w(dans, dans, 'ADP', [], 5, case), w(la, le, 'DET', ['Definite'='Def', 'PronType'='Art'], 5, det), w(maison, maison, 'NOUN', ['Number'='Sing'], 2, obl),
           w(avec, avec, 'ADP', [], 8, case), w(un, un, 'DET', ['Definite'='Ind', 'PronType'='Art'], 8, det), w(bâton, bâton, 'NOUN', ['Number'='Sing'], 2, obl) ],
    At = [ nom(v(e_1_1), ['ABRAHAM']), type(v(e_1_5), maison), type(v(e_1_8), bâton), evenement(v(v_1_2), prier), role(v(v_1_2), agent, v(e_1_1)),
           role(v(v_1_2), lieu, v(e_1_5)), role(v(v_1_2), instrument, v(e_1_8)) ],
    synth(lieu_instrument, fr, Ws, At, compilee, [], _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [avec-instrument, dans-lieu])), assertion(c_statut(C, partielle)).

% ---------------------------------------------------------------- négatifs
% négatif : la même préposition est gardée sur le même complément (relation(_, P, X) vise X) : aucune raison, la ligne reste compilee, intacte
test(c20_negatif_gardee_sur_le_meme_complement, [forall(( member(L-Ps, [fr-[dans, sur, devant, derrière, sous, près], en-[in, on, before, behind, under, near, at, beside]]), member(P, Ps) ))]) :-
    ligne(gardee, L, direct, P, lieu, meme, C0, C),
    assertion(rg_vide(C)), assertion(C == C0).
% négatif : gardée sur le même complément, quelle que soit la disposition (ancêtre, coordonné, relatif : la préposition trouvée est celle de X ou de son proche)
test(c20_negatif_gardee_toutes_dispositions, [forall(( member(Disp, [direct, ancetre, coordonne, relatif]), member(L-P, [fr-dans, en-in, fr-sur, en-on]) ))]) :-
    ligne(gardee_disp, L, Disp, P, lieu, meme, C0, C), assertion(rg_vide(C)), assertion(C == C0).
% négatif (casse ignorée) : relation(_, 'Sur', X) garde « sur »
test(c20_negatif_casse_ignoree, [forall(member(L-P, [fr-sur, fr-dans, en-in, en-on]))]) :-
    ligne(casse, L, direct, P, P, lieu, meme_majuscule, C0, C), assertion(rg_vide(C)), assertion(C == C0).
% négatif (forme ou lemme) : le jeton a la forme « Sur » et le lemme « sur » ; Q_s garde la FORME (relation(_, 'Sur', X)), puis le LEMME (relation(_, sur, X))
test(c20_negatif_forme_ou_lemme, [forall(member(L-P-F, [fr-sur-'Sur', en-in-'In']))]) :-
    ligne(forme, L, direct, P, F, lieu, meme_forme(F), C0, C1), assertion(rg_vide(C1)), assertion(C1 == C0),
    ligne(lemme, L, direct, P, F, lieu, meme_forme(P), C0b, C2), assertion(rg_vide(C2)), assertion(C2 == C0b).
% négatif : « à Rome » : « à » n'est pas dans lieu_case ; le lecteur garde relation(_, à, Rome) : aucun atome role lieu, aucune raison
test(c20_negatif_a_rome) :-
    Ws = [ w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(prie, prier, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
           w(à, à, 'ADP', [], 4, case), w('Rome', 'Rome', 'PROPN', [], 2, obl) ],
    At = [ nom(v(e_1_1), ['ABRAHAM']), nom(v(e_1_4), ['ROME']), evenement(v(v_1_2), prier), role(v(v_1_2), agent, v(e_1_1)), relation(v(v_1_2), à, v(e_1_4)) ],
    synth(a_rome, fr, Ws, At, compilee, [], C0, C), assertion(rg_vide(C)), assertion(C == C0).
% négatif : un rôle `lieu` dont la seule préposition est « à » (hors lieu_case) : préposition introuvable, aucune raison pour cet atome
test(c20_negatif_role_lieu_avec_a) :-
    Ws = [ w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(prie, prier, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
           w(à, à, 'ADP', [], 5, case), w(la, le, 'DET', ['Definite'='Def', 'PronType'='Art'], 5, det), w(maison, maison, 'NOUN', ['Number'='Sing'], 2, obl) ],
    At = [ nom(v(e_1_1), ['ABRAHAM']), type(v(e_1_5), maison), evenement(v(v_1_2), prier), role(v(v_1_2), agent, v(e_1_1)), role(v(v_1_2), lieu, v(e_1_5)) ],
    % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : « introuvable » pose preposition_introuvable(Role) : aucune relation_generalisee, la ligne est partielle, Q_s et Q_n inchangées.
    synth(lieu_a, fr, Ws, At, compilee, [], C0, C), assertion(rg_vide(C)), assertion(intro_pose(C0, C, lieu)).
% négatif : un rôle `lieu` sans aucune préposition trouvable (aucun `case` dans la lecture) : aucune raison (l'atome est compté à part par compiler_tout.pl)
test(c20_negatif_preposition_introuvable, [forall(member(L, [fr, en]))]) :-
    % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : « introuvable » pose preposition_introuvable(Role) : aucune relation_generalisee, la ligne est partielle, Q_s et Q_n inchangées.
    ligne(introuvable, L, aucun, dans, lieu, rien, C0, C), assertion(rg_vide(C)), assertion(intro_pose(C0, C, lieu)).
% négatif : une préposition de lieu sous un AUTRE rôle (patient, agent) : C20 ne lit que les atomes role(_, lieu, _)
test(c20_negatif_autre_role, [forall(( member(Role, [patient, agent, destinataire]), member(L-P, [fr-sur, en-on]) ))]) :-
    ligne(autre_role, L, direct, P, Role, rien, C0, C), assertion(rg_vide(C)), assertion(C == C0).
% négatif : un rôle `lieu` dont le `case` est « avec » / « with » (instrument_case, pas lieu_case) : pas de raison C20 pour lui
test(c20_negatif_case_d_instrument_sous_role_lieu, [forall(member(L-P, [fr-avec, en-with]))]) :-
    % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : « introuvable » pose preposition_introuvable(Role) : aucune relation_generalisee, la ligne est partielle, Q_s et Q_n inchangées.
    ligne(avec_lieu, L, direct, P, lieu, rien, C0, C), assertion(rg_vide(C)), assertion(intro_pose(C0, C, lieu)).
% négatif : les prépositions d'agent (par, by) et les autres (de, of) ne sont pas de lieu : aucune raison
test(c20_negatif_prepositions_hors_liste, [forall(member(L-P, [fr-par, fr-de, fr-en, fr-à, en-by, en-of, en-to, en-from]))]) :-
    % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : « introuvable » pose preposition_introuvable(Role) : aucune relation_generalisee, la ligne est partielle, Q_s et Q_n inchangées.
    ligne(hors_liste, L, direct, P, lieu, rien, C0, C), assertion(rg_vide(C)), assertion(intro_pose(C0, C, lieu)).

% ---------------------------------------------------------------- cas limites
% cas limite (§ 2 : « preaching in the synagogue in Ephesus ») : « in Ephesus » est gardé, « in the synagogue » est perdu : la raison est émise (la même
% préposition gardée sur un AUTRE complément ne compte pas) ; le jumeau où « in » est gardé sur la synagogue n'a pas de raison
test(c20_limite_preaching_in_the_synagogue_in_ephesus) :-
    synagogue(Ws),
    Base = [ type(v(e_1_5), synagogue), nom(v(e_1_1), ['PAUL']), nom(v(e_1_7), ['EPHESUS']), evenement(v(v_1_2), preach),
             role(v(v_1_2), agent, v(e_1_1)), role(v(v_1_2), lieu, v(e_1_5)) ],
    append(Base, [relation(v(e_1_5), in, v(e_1_7))], At1),
    synth(ephesus, en, Ws, At1, compilee, [], _, C1), c_raisons(C1, Rs1),
    assertion(rg(Rs1, [in-lieu])), assertion(c_statut(C1, partielle)),
    append(Base, [relation(v(e_1_1), in, v(e_1_5))], At2),               % « in » gardé sur la synagogue elle-même : plus de perte
    synth(ephesus_jumeau, en, Ws, At2, compilee, [], C0b, C2), assertion(rg_vide(C2)), assertion(C2 == C0b).
synagogue([ w('Paul', 'Paul', 'PROPN', [], 2, nsubj), w(preaches, preach, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
            w(in, in, 'ADP', [], 5, case), w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 5, det), w(synagogue, synagogue, 'NOUN', ['Number'='Sing'], 2, obl),
            w(in, in, 'ADP', [], 7, case), w('Ephesus', 'Ephesus', 'PROPN', [], 5, nmod) ]).
% cas limite : la préposition gardée sur un autre complément seulement (relation(X, P, A) : X est la tête, le complément visé est A) : la raison est émise
test(c20_limite_gardee_ailleurs_seulement, [forall(member(L-P, [fr-sur, fr-dans, en-in, en-on]))]) :-
    ligne(ailleurs, L, direct, P, lieu, autre, _, C), c_raisons(C, Rs), assertion(rg(Rs, [P-lieu])).
% cas limite : une AUTRE préposition gardée sur X ne couvre pas la préposition source : la raison est émise
test(c20_limite_autre_preposition_gardee, [forall(member(L-P, [fr-sur, en-on]))]) :-
    ligne(autre_prep, L, direct, P, lieu, autre_prep, _, C), c_raisons(C, Rs), assertion(rg(Rs, [P-lieu])).
% cas limite : la raison est la même que la ligne soit compilee, partielle ou non_prise_en_charge (§ 1, P-7) : le statut d'une ligne partielle ne change pas ;
% non_prise_en_charge garde son statut et reçoit la raison
test(c20_limite_p7_partielle_et_non_prise_en_charge) :-
    scene(fr, direct, devant, devant, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, lieu, [], At),
    synth(p7_partielle, fr, Ws, At, partielle, [non_lie([v(e_1_5)])], _, C1),
    assertion(c_statut(C1, partielle)), c_raisons(C1, R1),
    assertion(memberchk(non_lie([v(e_1_5)]), R1)), assertion(rg(R1, [devant-lieu])),
    synth(p7_npc, fr, Ws, At, non_prise_en_charge, [construction_negative(sans)], _, C2),
    assertion(c_statut(C2, non_prise_en_charge)), c_raisons(C2, R2),
    assertion(memberchk(construction_negative(sans), R2)), assertion(rg(R2, [devant-lieu])).
% cas limite : une ligne sans requête (non_prise_en_charge, Su = aucune) n'a jamais de raison du lot 3 : elle est rendue telle quelle
test(c20_limite_ligne_sans_requete) :-
    C0 = compilation('T3_sans_requete', fr, rubrique, aucune, aucune, non_prise_en_charge, [type(rubrique)], rubrique-aucune),
    appliquer_detecteurs([C0], [C]), assertion(C == C0).
% cas limite : une ligne invalide est rendue telle quelle
test(c20_limite_ligne_invalide) :-
    scene(fr, direct, dans, dans, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, lieu, [], At),
    synth(invalide, fr, Ws, At, invalide, [mal_formee([x])], C0, C), assertion(C == C0).
:- end_tests(lot3_c20_synthetiques).

% ================================================================================================================================
% Groupe : C21 et l'interrupteur
% ================================================================================================================================

:- begin_tests(lot3_c21_synthetiques, [condition(base_donnee(lot3_c21_synthetiques)), setup(charger_ressources)]).
% positif : « avec », « with » réduits à `instrument` : la raison exacte, la ligne n'est pas compilee
test(c21_positif_avec_with, [forall(member(L-P, [fr-avec, en-with]))]) :-
    ligne(positif, L, direct, P, instrument, rien, C0, C),
    assertion(c_statut(C0, compilee)), c_raisons(C, Rs),
    assertion(rg(Rs, [P-instrument])), assertion(memberchk(relation_generalisee(P, instrument), Rs)), assertion(c_statut(C, partielle)),
    forall(( member(R, Rs), au_nom_du_lot(R) ), assertion(bien_formee(R))).
% positif : par ancêtre, coordonné, relatif (même définition que C20, § 2)
test(c21_positif_dispositions, [forall(( member(Disp, [ancetre, coordonne, relatif]), member(L-P, [fr-avec, en-with]) ))]) :-
    ligne(dispo, L, Disp, P, instrument, rien, _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [P-instrument])), assertion(c_statut(C, partielle)).
% négatif symétrique : « avec », « with » gardés sur le même complément : aucune raison, ligne intacte
test(c21_negatif_gardee_sur_le_meme_complement, [forall(member(L-P, [fr-avec, en-with]))]) :-
    ligne(gardee, L, direct, P, instrument, meme, C0, C), assertion(rg_vide(C)), assertion(C == C0).
test(c21_negatif_gardee_toutes_dispositions, [forall(( member(Disp, [direct, ancetre, coordonne, relatif]), member(L-P, [fr-avec, en-with]) ))]) :-
    ligne(gardee_disp, L, Disp, P, instrument, meme, C0, C), assertion(rg_vide(C)), assertion(C == C0).
% négatif : casse ignorée
test(c21_negatif_casse_ignoree, [forall(member(L-P, [fr-avec, en-with]))]) :-
    ligne(casse, L, direct, P, P, instrument, meme_majuscule, C0, C), assertion(rg_vide(C)), assertion(C == C0).
% négatif : « avec » gardé sur un autre complément seulement : la raison est émise (« covenant with Moses … with a sacrifice », 71E133)
test(c21_limite_gardee_ailleurs_seulement, [forall(member(L-P, [fr-avec, en-with]))]) :-
    ligne(ailleurs, L, direct, P, instrument, autre, _, C), c_raisons(C, Rs), assertion(rg(Rs, [P-instrument])).
% négatif : préposition introuvable (aucun `case`)
test(c21_negatif_preposition_introuvable, [forall(member(L, [fr, en]))]) :-
    % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : « introuvable » pose preposition_introuvable(Role) : aucune relation_generalisee, la ligne est partielle, Q_s et Q_n inchangées.
    ligne(introuvable, L, aucun, avec, instrument, rien, C0, C), assertion(rg_vide(C)), assertion(intro_pose(C0, C, instrument)).
% négatif : un rôle `instrument` dont le `case` est une préposition de LIEU (instrument_case seul pour C21) : aucune raison C21
test(c21_negatif_case_de_lieu_sous_role_instrument, [forall(member(L-P, [fr-dans, fr-sur, en-in, en-on]))]) :-
    % lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : « introuvable » pose preposition_introuvable(Role) : aucune relation_generalisee, la ligne est partielle, Q_s et Q_n inchangées.
    ligne(lieu_instr, L, direct, P, instrument, rien, C0, C), assertion(rg_vide(C)), assertion(intro_pose(C0, C, instrument)).
% négatif : « avec » sous un autre rôle (patient) : pas de C21
test(c21_negatif_autre_role, [forall(member(L-P, [fr-avec, en-with]))]) :-
    ligne(autre_role, L, direct, P, patient, rien, C0, C), assertion(rg_vide(C)), assertion(C == C0).
% C21 est indépendant de C20 : C21 branché, la raison de lieu ne change pas ; (C20 n'est pas subordonné à C21)
% L'INTERRUPTEUR (§ 2 : « Si la revue ne le confirme pas, C21 reste écrit mais n'est pas branché ») : débranché, aucune raison `instrument`, la ligne reste compilee ;
% C20 n'est pas touché par l'interrupteur
test(c21_interrupteur_debranche_aucune_raison_instrument, [forall(member(L-P, [fr-avec, en-with]))]) :-
    scene(L, direct, P, P, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, instrument, [], At),
    synth_c21(non, interr_instr, L, Ws, At, compilee, [], C0, C),
    c_raisons(C, Rs), assertion(\+ memberchk(relation_generalisee(_, instrument), Rs)), assertion(C == C0).
test(c21_interrupteur_branche_raison_instrument, [forall(member(L-P, [fr-avec, en-with]))]) :-
    scene(L, direct, P, P, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, instrument, [], At),
    synth_c21(oui, interr_instr_oui, L, Ws, At, compilee, [], _, C),
    c_raisons(C, Rs), assertion(memberchk(relation_generalisee(P, instrument), Rs)), assertion(c_statut(C, partielle)).
test(c21_interrupteur_debranche_c20_inchange, [forall(member(L-P, [fr-dans, en-in]))]) :-
    scene(L, direct, P, P, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, lieu, [], At),
    synth_c21(non, interr_lieu, L, Ws, At, compilee, [], _, C),
    c_raisons(C, Rs), assertion(memberchk(relation_generalisee(P, lieu), Rs)), assertion(c_statut(C, partielle)).
% cas limite : l'interrupteur débranché, une ligne qui a lieu ET instrument ne reçoit que la raison de lieu
test(c21_interrupteur_debranche_ligne_lieu_et_instrument) :-
    Ws = [ w('Abraham', 'Abraham', 'PROPN', [], 2, nsubj), w(prie, prier, 'VERB', ['VerbForm'='Fin', 'Tense'='Pres'], 0, root),
           w(dans, dans, 'ADP', [], 5, case), w(la, le, 'DET', ['Definite'='Def', 'PronType'='Art'], 5, det), w(maison, maison, 'NOUN', ['Number'='Sing'], 2, obl),
           w(avec, avec, 'ADP', [], 8, case), w(un, un, 'DET', ['Definite'='Ind', 'PronType'='Art'], 8, det), w(bâton, bâton, 'NOUN', ['Number'='Sing'], 2, obl) ],
    At = [ nom(v(e_1_1), ['ABRAHAM']), type(v(e_1_5), maison), type(v(e_1_8), bâton), evenement(v(v_1_2), prier), role(v(v_1_2), agent, v(e_1_1)),
           role(v(v_1_2), lieu, v(e_1_5)), role(v(v_1_2), instrument, v(e_1_8)) ],
    synth_c21(non, interr_deux, fr, Ws, At, compilee, [], _, C), c_raisons(C, Rs),
    assertion(rg(Rs, [dans-lieu])), assertion(c_statut(C, partielle)).
:- end_tests(lot3_c21_synthetiques).

% ================================================================================================================================
% Groupe : les invariants (§ 1, § 4)
% ================================================================================================================================

:- begin_tests(lot3_invariants, [condition(base_donnee(lot3_invariants)), setup(charger_ressources)]).
% I1 : Q_s, Q_n, type et famille d'une ligne qui reçoit la raison sont inchangés (les détecteurs ne modifient jamais Q_s ni Q_n)
test(q_s_et_q_n_inchangees, [forall(( member(L-P, [fr-devant, fr-sur, en-in, en-at, fr-avec, en-with]), member(Disp, [direct, ancetre, coordonne, relatif]) ))]) :-
    ( instr_ici(P) -> Role = instrument ; Role = lieu ),
    ligne(i1, L, Disp, P, Role, rien, C0, C),
    assertion(\+ rg_vide(C)),
    c_requetes(C0, Q0), c_requetes(C, Q), assertion(Q0 == Q),
    c_type(C0, T0), c_type(C, T), assertion(T0 == T).
% I2 : aucune ligne partielle ne devient compilee (une ligne partielle sans atome de lieu : inchangée ; avec un atome de lieu : reste partielle)
test(aucune_partielle_ne_devient_compilee, [forall(member(Rs0, [[non_lie([v(e_1_5)])], [mot_non_couvert(prie)], [personne_heritee_non_liee]]))]) :-
    ligne(i2_sans, fr, aucun, dans, lieu, rien, _, _),                        % la ligne témoin existe
    scene(fr, direct, dans, dans, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, lieu, [], At),
    synth(i2_avec, fr, Ws, At, partielle, Rs0, _, C), assertion(c_statut(C, partielle)),
    scene(fr, aucun, dans, dans, Sc2), Sc2 = sc(Ws2, _, _, _, _, _), atomes_scene(Sc2, lieu, [], At2),
    synth(i2_sans, fr, Ws2, At2, partielle, Rs0, C0b, C2), assertion(c_statut(C2, partielle)),
    % lot 3 suite v4.2 : la ligne « sans » n'a aucune préposition source (disposition aucun) : D5 lui ajoute preposition_introuvable(lieu), rien d'autre ; elle reste partielle
    assertion(intro_pose(C0b, C2, lieu)).
% I3 : une ligne compilee sans atome de lieu ni d'instrument est rendue strictement telle quelle (aucune raison du lot 3, aucun changement)
test(compilee_sans_role_de_lieu_inchangee) :-
    scene(fr, direct, dans, dans, Sc), Sc = sc(Ws, X, E, A, N, V),
    At = [ nom(v(A), ['ABRAHAM']), type(v(X), N), evenement(v(E), V), role(v(E), agent, v(A)), relation(v(E), dans, v(X)) ],
    synth(i3, fr, Ws, At, compilee, [], C0, C), assertion(C == C0).
% I4 : P-7 : une ligne non_prise_en_charge qui a une requête reçoit la raison, son statut ne change JAMAIS ; une ligne partielle aussi
test(p7_statut_inchange, [forall(member(St-Rs0, [partielle-[non_lie([v(e_1_5)])], non_prise_en_charge-[construction_modale(might)], non_prise_en_charge-[construction_negative(sans)]]))]) :-
    scene(en, direct, in, in, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, lieu, [], At),
    synth(p7, en, Ws, At, St, Rs0, _, C),
    assertion(c_statut(C, St)), c_raisons(C, Rs),
    forall(member(R, Rs0), assertion(memberchk(R, Rs))),
    assertion(rg(Rs, [in-lieu])).
% I5 : déterminisme : deux passages donnent le même résultat
test(determinisme) :-
    ligne(det1, fr, direct, devant, lieu, rien, _, C1), ligne(det1, fr, direct, devant, lieu, rien, _, C2), assertion(C1 == C2).
% I6 : une raison déjà présente n'est pas dupliquée si la ligne passe deux fois (idempotence des détecteurs sur leur propre sortie)
test(idempotence_sur_la_propre_sortie) :-
    scene(fr, direct, sur, sur, Sc), Sc = sc(Ws, _, _, _, _, _), atomes_scene(Sc, lieu, [], At),
    synth(idem, fr, Ws, At, compilee, [], C0, C1),
    format(atom(N), 'T3_~w', [idem]), mots_lus(Ws, Net, Ms), P = partie(N, fr, 1, propre, Net, [], [phrase(Ms)]),
    setup_call_cleanup(assertz(libelles_lus:P), ( once(avec_c21(oui, appliquer_detecteurs([C1], [C2]))) ), retractall(libelles_lus:partie(N, fr, _, _, _, _, _))),
    assertion(c_requetes(C0, _)),
    c_raisons(C2, Rs2), c_raisons(C1, Rs1),
    findall(R, ( member(R, Rs2), au_nom_du_lot(R) ), L2), findall(R, ( member(R, Rs1), au_nom_du_lot(R) ), L1),
    assertion(L1 == L2).
:- end_tests(lot3_invariants).

% ================================================================================================================================
% Groupe : un générateur à graine (C20 et C21) ; l'attendu est la condition du § 2 écrite ici
% ================================================================================================================================

% l'attendu : une raison exactement quand (1) le rôle est lieu ou instrument, (2) la disposition donne une préposition source dont le lemme est dans la liste
% du rôle (la préposition est la source qu'on cherche : elle est dans lieu_case pour lieu, instrument_case pour instrument), (3) Q_s ne garde pas la
% préposition sur X lui-même
attendu_gen(Role, Prep, Disp, Garde) :-
    Disp \== aucun, Garde \== meme,
    (   Role == lieu, lieu_ici(Prep) ; Role == instrument, instr_ici(Prep) ), !.
pool_prepositions(fr, [dans, sur, devant, derrière, sous, près, avec, de, à, par, en, sans]).
pool_prepositions(en, [in, on, before, behind, under, near, at, beside, with, of, to, by, from]).
% « sans » sert de préposition gardée AUTRE (autre_prep) : on l'écarte du tirage de la préposition source pour ne pas la confondre
pool_gen(L, Ps) :- pool_prepositions(L, Ps0), exclude(==(sans), Ps0, Ps).
% lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : pour un atome lieu ou instrument, une préposition source INTROUVABLE (aucune disposition, ou une préposition source qui
% n'est pas dans la liste du rôle) pose preposition_introuvable(Role), quelle que soit la garde ; elle n'est pas posée quand la source est trouvée (gardée ou perdue)
attendu_introuvable(Role, Prep, Disp) :-
    memberchk(Role, [lieu, instrument]),
    \+ ( Disp \== aucun, ( Role == lieu, lieu_ici(Prep) ; Role == instrument, instr_ici(Prep) ) ).
verifier_gen(L, Disp, Role, Prep, Garde) :-
    ligne(gen, L, Disp, Prep, Role, Garde, C0, C),
    c_raisons(C, Rs), rg(Rs, Obt),
    (   attendu_gen(Role, Prep, Disp, Garde) -> Att = [Prep-Role] ; Att = [] ),
    (   attendu_introuvable(Role, Prep, Disp) -> AttI = [preposition_introuvable(Role)] ; AttI = [] ),
    findall(Ri, ( member(Ri, Rs), Ri = preposition_introuvable(_) ), ObtI),
    (   Att == Obt, AttI == ObtI -> true
    ;   format(user_error, "generateur c20/c21 : ~q attendu ~q + ~q obtenu ~q + ~q~n", [g(L, Disp, Role, Prep, Garde), Att, AttI, Obt, ObtI]), fail ),
    (   Att == [], AttI == [] -> ( C == C0 -> true ; format(user_error, "generateur c20/c21 : ~q la ligne sans raison a change~n", [g(L, Disp, Role, Prep, Garde)]), fail )
    ;   c_statut(C, partielle) -> true
    ;   format(user_error, "generateur c20/c21 : ~q la ligne avec raison n'est pas partielle~n", [g(L, Disp, Role, Prep, Garde)]), fail ).
serie_gen(N) :-
    findall(ok, ( between(1, N, _),
                  random_member(L, [fr, en]),
                  random_member(Disp, [direct, direct, ancetre, coordonne, relatif, aucun]),
                  random_member(Role, [lieu, lieu, instrument, patient]),
                  pool_gen(L, Ps), random_member(Prep, Ps),
                  random_member(Garde, [rien, rien, meme, autre, autre_prep]),
                  verifier_gen(L, Disp, Role, Prep, Garde) ), Oks),
    length(Oks, K), assertion(K =:= N).
attendu_tire(Att) :-
    random_member(L, [fr, en]), random_member(Disp, [direct, direct, ancetre, coordonne, relatif, aucun]),
    random_member(Role, [lieu, lieu, instrument, patient]), pool_gen(L, Ps), random_member(Prep, Ps), random_member(Garde, [rien, rien, meme, autre, autre_prep]),
    ( attendu_gen(Role, Prep, Disp, Garde) -> Att = oui ; Att = non ).

:- begin_tests(lot3_generateurs, [condition(base_donnee(lot3_generateurs)), setup(charger_ressources)]).
test(graine_fixee) :- graine_fixee(S), avec_graine(S, serie_gen(60)).
test(graine_variable) :- graine_variable(S), format(user_error, "generateurs:graine_variable graine ~d~n", [S]), avec_graine(S, serie_gen(60)).
% garde de non-vacuité : le tirage donne des cas retenus ET des cas non retenus
test(non_vacuite) :-
    graine_fixee(S), avec_graine(S, ( findall(A, ( between(1, 60, _), attendu_tire(A) ), As), assertion(memberchk(oui, As)), assertion(memberchk(non, As)) )).
% lot 3 suite v4.2 : garde de non-vacuité de D5 : le tirage donne des cas introuvables ET des cas trouvés
test(non_vacuite_introuvable) :-
    graine_fixee(S), avec_graine(S, ( findall(A, ( between(1, 60, _), random_member(Role, [lieu, lieu, instrument, patient]), random_member(Disp, [direct, ancetre, aucun]),
                                                   random_member(L, [fr, en]), pool_gen(L, Ps), random_member(Prep, Ps),
                                                   ( attendu_introuvable(Role, Prep, Disp) -> A = oui ; A = non ) ), As),
                                      assertion(memberchk(oui, As)), assertion(memberchk(non, As)) )).
:- end_tests(lot3_generateurs).

% ================================================================================================================================
% Groupe : § 3, remplace/2 et pertes_de_contribution/3
% ================================================================================================================================

:- begin_tests(lot3_remplace).
% négatif (le masquage supprimé) : une préposition de lieu_case n'est plus tenue pour couverte par un rôle `lieu` sur le même complément
test(lieu_case_n_est_plus_couverte, [forall(( tous_lieux(Ps), member(P, Ps) ))]) :-
    assertion(\+ requetes_iconclass:remplace(r(P, e_1_5), [ro(lieu, e_1_5)-lieu])).
% négatif : « avec », « with » (instrument_case) non plus
test(instrument_case_n_est_plus_couverte, [forall(member(P, [avec, with]))]) :-
    assertion(\+ requetes_iconclass:remplace(r(P, e_1_5), [ro(instrument, e_1_5)-instrument])).
% positif : une AUTRE préposition garde le comportement actuel : « par », « by » (agent_case) sont couvertes par un rôle `agent` sur le même complément
test(agent_case_garde_le_comportement_actuel, [forall(member(P, [par, by]))]) :-
    assertion(requetes_iconclass:remplace(r(P, e_1_5), [ro(agent, e_1_5)-agent])).
% cas limite : le comportement actuel pour les autres prépositions : « de » n'est couverte par aucun rôle
test(autre_preposition_non_couverte, [forall(member(P, [de, of, à, to]))]) :-
    assertion(\+ requetes_iconclass:remplace(r(P, e_1_5), [ro(lieu, e_1_5)-lieu])),
    assertion(\+ requetes_iconclass:remplace(r(P, e_1_5), [ro(agent, e_1_5)-agent])).
% cas limite : un rôle sur un AUTRE complément ne couvre jamais (avant et après le lot)
test(role_sur_un_autre_complement_ne_couvre_pas, [forall(member(P, [par, by, dans, in, avec, with]))]) :-
    assertion(\+ requetes_iconclass:remplace(r(P, e_1_5), [ro(agent, e_1_9)-agent])),
    assertion(\+ requetes_iconclass:remplace(r(P, e_1_5), [ro(lieu, e_1_9)-lieu])).
% pertes_de_contribution/3 : la perte d'une préposition de lieu (relation -> rôle lieu) est maintenant une perte ; celle d'une préposition d'agent ne l'est pas
test(pertes_lieu_et_instrument_visibles, [forall(member(P-Ro, [in-lieu, dans-lieu, devant-lieu, at-lieu, with-instrument, avec-instrument]))]) :-
    requetes_iconclass:pertes_de_contribution([r(P, e_1_5)-P], [ro(Ro, e_1_5)-Ro], Pertes), assertion(Pertes == [P]).
test(pertes_agent_non_visible, [forall(member(P, [by, par]))]) :-
    requetes_iconclass:pertes_de_contribution([r(P, e_1_5)-P], [ro(agent, e_1_5)-agent], Pertes), assertion(Pertes == []).
% cas limite : une contribution qui subsiste telle quelle (la relation est encore là) n'est pas une perte, pour toute préposition
test(contribution_qui_subsiste_n_est_pas_une_perte, [forall(member(P, [in, dans, with, by, de]))]) :-
    requetes_iconclass:pertes_de_contribution([r(P, e_1_5)-P], [r(P, e_1_5)-P], Pertes), assertion(Pertes == []).
% cas limite : deux contributions, l'une de lieu (perdue), l'autre d'agent (couverte) : seule la première est une perte
test(une_perte_parmi_deux) :-
    requetes_iconclass:pertes_de_contribution([r(in, e_1_5)-in, r(by, e_1_7)-by], [ro(lieu, e_1_5)-lieu, ro(agent, e_1_7)-agent], Pertes), assertion(Pertes == [in]).
:- end_tests(lot3_remplace).

% ================================================================================================================================
% Groupe : § 3, les deux lignes dont le gérondif n'est plus réécrit (lectures réelles de la base)
% ================================================================================================================================

% les traits NonReecrit=perte(Liste) d'une lecture
perte_nonreecrit(Ph, Liste) :-
    member(phrase(Ms), Ph), member(mot(_, _, _, _, Tr, _, _, _, _), Ms), memberchk('NonReecrit'=perte(Liste), Tr), !.

:- begin_tests(lot3_gerondif_reel, [condition(base_donnee(lot3_gerondif_reel)), setup(charger_lectures)]).
% positif : 73C72216 en (« Christ preaching in Sychar ») : « in » n'est plus couvert par le rôle lieu : la réécriture du gérondif est abandonnée, avec la trace
test(t_73C72216_en_perd_la_reecriture) :-
    requetes_iconclass:lecture_corrigee('73C72216', en, Ph),
    assertion(\+ analyse_corrigee:gerondifs_reecrits(Ph)),
    assertion(( perte_nonreecrit(Ph, Liste), memberchk(in, Liste) )).
% positif : 43C734 en (« child playing with animals ») : « with » non plus (instrument_case)
test(t_43C734_en_perd_la_reecriture) :-
    requetes_iconclass:lecture_corrigee('43C734', en, Ph),
    assertion(\+ analyse_corrigee:gerondifs_reecrits(Ph)),
    assertion(( perte_nonreecrit(Ph, Liste), memberchk(with, Liste) )).
% négatif : les quatre autres lectures à gérondif réécrit (gerondif.tsv) ne changent pas : 42D213 (calling, for), 73C133 (during), 73D16 (over) sont déjà non
% réécrites avec la même perte ; 11H(NICHOLAS)55 reste réécrite (aucune perte)
test(autres_lectures_inchangees, [forall(member(N-Perte, ['42D213'-[calling, for], '73C133'-[during], '73D16'-[over]]))]) :-
    requetes_iconclass:lecture_corrigee(N, en, Ph),
    assertion(\+ analyse_corrigee:gerondifs_reecrits(Ph)),
    assertion(( perte_nonreecrit(Ph, Liste), msort(Liste, S1), msort(Perte, S2), S1 == S2 )).
test(t_11H_NICHOLAS_55_reste_reecrite) :-
    requetes_iconclass:lecture_corrigee('11H(NICHOLAS)55', en, Ph),
    assertion(analyse_corrigee:gerondifs_reecrits(Ph)),
    assertion(\+ perte_nonreecrit(Ph, _)).
% cas limite : la perte de « in » n'est pas la seule : la liste ne contient pas la préposition d'une AUTRE ligne (73C72216 ne perd ni « with » ni « during »)
test(t_73C72216_la_perte_est_in_seulement) :-
    requetes_iconclass:lecture_corrigee('73C72216', en, Ph), perte_nonreecrit(Ph, Liste),
    assertion(\+ memberchk(with, Liste)), assertion(\+ memberchk(during, Liste)).
:- end_tests(lot3_gerondif_reel).

% ================================================================================================================================
% Groupe : les lignes réelles citées par la spécification et la mesure, passées aux détecteurs avec la Q_s de l'index d'AVANT
% ================================================================================================================================

% la ligne (N, L) de l'index d'avant, passée aux détecteurs : compilation avant et après
ligne_reelle(N, L, C0, C) :-
    exiger_index(avant),
    index_lu(avant, Cs), member(C0, Cs), C0 = compilation(N, L, _, _, _, _, _, _), !,
    once(avec_c21(oui, appliquer_detecteurs([C0], [C]))).

:- begin_tests(lot3_lignes_reelles, [condition(base_donnee(lot3_lignes_reelles)), setup(charger_lectures)]).
% positif : 73F223421 en (« preaching in the synagogue in Ephesus », § 2) : « in » est gardé sur Ephesus, perdu sur la synagogue : la raison est émise
test(t_73F223421_en_preaching_in_the_synagogue_in_ephesus) :-
    ligne_reelle('73F223421', en, C0, C), assertion(c_statut(C0, compilee)),
    c_raisons(C, Rs), assertion(rg(Rs, [in-lieu])), assertion(c_statut(C, partielle)),
    c_requetes(C0, Q0), c_requetes(C, Q), assertion(Q0 == Q).
% positif : 71O7831 en (« persist in idolatry », MESURE § 2) : un autre « in » est gardé, pas sur ce complément : la raison est émise
test(t_71O7831_en_in_idolatry) :-
    ligne_reelle('71O7831', en, _, C), c_raisons(C, Rs), assertion(memberchk(relation_generalisee(in, lieu), Rs)), assertion(c_statut(C, partielle)).
% positif : 71E133 en (« covenant with Moses … with a sacrifice », MESURE § 2) : « with Moses » est gardé, « with a sacrifice » est perdu : la raison est émise
test(t_71E133_en_with_a_sacrifice) :-
    ligne_reelle('71E133', en, _, C), c_raisons(C, Rs), assertion(memberchk(relation_generalisee(with, instrument), Rs)), assertion(c_statut(C, partielle)).
% positif : les lignes de la tête de la liste (MESURE) : 11H(GEORGE)66 fr (avec), 12L13(THOR)41 en (with), 26C6 en (with)
test(lignes_de_la_liste_instrument, [forall(member(N-L-P, ['11H(GEORGE)66'-fr-avec, '12L13(THOR)41'-en-with, '26C6'-en-with]))]) :-
    ligne_reelle(N, L, C0, C),
    (   c_statut(C0, compilee) -> assertion(c_statut(C, partielle)) ; true ),
    c_raisons(C, Rs), assertion(memberchk(relation_generalisee(P, instrument), Rs)).
% négatif : 73F223421 fr, ou toute ligne de l'index d'avant dont Q_s n'a pas de rôle lieu : aucune raison de lieu (le français de 73F223421 n'est pas dans la liste)
test(ligne_sans_role_de_lieu_n_a_pas_de_raison) :-
    exiger_index(avant), index_lu(avant, Cs),
    once(( member(C0, Cs), C0 = compilation(N, L, _, Su, _, compilee, _, _), Su = requete(_, F), \+ ( sub_term(S, F), nonvar(S), S = role(_, R, _), memberchk(R, [lieu, instrument]) ) )),
    ligne_reelle(N, L, C0b, C), assertion(C0b == C0),
    c_raisons(C, Rs), assertion(\+ ( member(R, Rs), au_nom_du_lot(R) )).
:- end_tests(lot3_lignes_reelles).

% ================================================================================================================================
% Groupe : l'index complet (§ 4)
% ================================================================================================================================

% les lignes de l'index d'avant, compilee et à requête, portant un atome role lieu ou instrument
compilee_avec_role(Cs, Ls) :-
    findall(c(N, L, F, C), ( member(C, Cs), C = compilation(N, L, _, requete(_, F), _, compilee, _, _),
                             sub_term(S, F), nonvar(S), S = role(_, R, _), memberchk(R, [lieu, instrument]) ), Ls0),
    sort(Ls0, Ls).
% les lignes de l'index d'après qui portent une raison du lot : N-L-Role-Preps (Preps : liste triée sans doublon) ; chaque ligne une fois par rôle
raisons_apres(Apres, Rows) :-
    findall(N-L-Role-Ps,
            ( member(compilation(N, L, _, _, _, _, Rs, _), Apres), member(Role, [lieu, instrument]),
              findall(P, member(relation_generalisee(P, Role), Rs), Ps0), Ps0 \== [], sort(Ps0, Ps) ), Rows0),
    sort(Rows0, Rows).

:- begin_tests(lot3_index_complet, [condition(base_donnee(lot3_index_complet)), setup(charger_lectures)]).

% § 4 : « compilee 11 048 -> 10 725 (-323 : 258 avec lieu, 71 avec instrument, 6 avec les deux) si C21 est activé ; sinon 11 048 - 258 = 10 790 »
test(comptes_compilee_avant_apres) :-
    exiger_index(avant), exiger_index(apres),
    index_lu(avant, As), index_lu(apres, Ps0),
    % lot 3 suite : le compte du lot 3 se lit sur la vue isolée (les lignes que la suite seule fait sortir de compilee y sont comptées compilee) ; le compte
    % de l'index complet et l'écart dû à la suite sont rapportés (jamais cachés)
    maplist(isole_lot3, As, Ps0, Ps),
    aggregate_all(count, ( member(C, As), c_suff(C, requete(_, _)), c_statut(C, compilee) ), KA),
    aggregate_all(count, ( member(C, Ps), c_suff(C, requete(_, _)), c_statut(C, compilee) ), KP),
    aggregate_all(count, ( member(C, As), c_statut(C, compilee) ), KA2), aggregate_all(count, ( member(C, Ps), c_statut(C, compilee) ), KP2),
    aggregate_all(count, ( member(C, Ps0), c_statut(C, compilee) ), KP0),
    Ecart is KP2 - KP0,
    format(user_error, "index_complet : compilee avant ~d (~d avec requete) ; apres (vue isolee du lot 3) ~d (~d avec requete) ; index complet de la suite ~d (ecart de la suite ~d)~n", [KA2, KA, KP2, KP, KP0, Ecart]),
    assertion(KA2 =:= 11048),                                              % la prémisse : l'index d'avant est celui de la spécification
    (   c21_attendu -> Att = 10725 ; Att = 10790 ),
    assertion(KP2 =:= Att),
    assertion(KP0 =< KP2).
% § 4 : par langue : lieu en 152, fr 106 ; instrument en 41, fr 30 (les lignes compilee d'avant qui reçoivent chaque raison)
test(comptes_par_langue_et_par_role) :-
    exiger_index(avant), exiger_index(apres),
    index_lu(avant, As), assoc_de(apres, AssP),
    findall(N-L-Role, ( member(compilation(N, L, _, _, _, compilee, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, _, Rs, _), Cs),
                        member(relation_generalisee(_, Role), Rs) ), Ts0), sort(Ts0, Ts),
    forall(member(Role, [lieu, instrument]),
           ( aggregate_all(count, member(_-en-Role, Ts), En), aggregate_all(count, member(_-fr-Role, Ts), Fr),
             format(user_error, "index_complet : ~w : en ~d, fr ~d~n", [Role, En, Fr]) )),
    aggregate_all(count, member(_-en-lieu, Ts), LEn), aggregate_all(count, member(_-fr-lieu, Ts), LFr),
    assertion(LEn =:= 152), assertion(LFr =:= 106),
    aggregate_all(count, member(_-en-instrument, Ts), IEn), aggregate_all(count, member(_-fr-instrument, Ts), IFr),
    (   c21_attendu -> assertion(IEn =:= 41), assertion(IFr =:= 30)
    ;   assertion(IEn =:= 0), assertion(IFr =:= 0) ).
% § 4 : le test différentiel : l'ensemble (notation, langue, détecteur) des lignes compilee d'AVANT qui reçoivent C20/C21 dans l'index d'APRÈS égale la liste de la
% mesure ; les prépositions aussi. Tout écart est rapporté, jamais ajusté.
test(differentiel_index_apres_contre_la_liste) :-
    exiger_index(avant), exiger_index(apres),
    index_lu(avant, As), assoc_de(apres, AssP),
    findall(N-L-Role-Ps,
            ( member(compilation(N, L, _, _, _, compilee, _, _), As), get_assoc(N-L, AssP, Cs), member(Role, [lieu, instrument]),
              findall(P, ( member(compilation(_, _, _, _, _, _, Rs, _), Cs), member(relation_generalisee(P, Role), Rs) ), Ps0), Ps0 \== [], sort(Ps0, Ps) ), Ob0),
    sort(Ob0, Ob),
    findall(N-L-Role-Ps, ( liste_mesure(N, L, Role, Ps), ( c21_attendu -> true ; Role == lieu ) ), At0), sort(At0, At),
    ecarts(Ob, At, EnPlus, EnMoins),
    length(Ob, KO), length(At, KA), length(EnPlus, KP), length(EnMoins, KM),
    format(user_error, "index_complet : differentiel : observe ~d lignes-detecteurs ; liste ~d ; en plus ~d ; en moins ~d~n", [KO, KA, KP, KM]),
    dix_premiers(EnPlus, P10), dix_premiers(EnMoins, M10),
    forall(member(X, P10), format(user_error, "  en plus (index, hors liste) : ~q~n", [X])),
    forall(member(X, M10), format(user_error, "  en moins (dans la liste, pas dans l'index) : ~q~n", [X])),
    assertion(EnPlus == []), assertion(EnMoins == []).
% les mêmes ensembles, sans les prépositions (si seules les prépositions divergent, le test précédent le dit et celui-ci localise)
test(differentiel_ensemble_notation_langue_role) :-
    exiger_index(avant), exiger_index(apres),
    index_lu(avant, As), assoc_de(apres, AssP),
    findall(N-L-Role, ( member(compilation(N, L, _, _, _, compilee, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, _, Rs, _), Cs),
                        member(relation_generalisee(_, Role), Rs) ), Ob0), sort(Ob0, Ob),
    findall(N-L-Role, ( liste_mesure(N, L, Role, _), ( c21_attendu -> true ; Role == lieu ) ), At0), sort(At0, At),
    ecarts(Ob, At, EnPlus, EnMoins), assertion(EnPlus == []), assertion(EnMoins == []).
% le même test différentiel, sans passer par l'index : les lignes compilee d'avant (lectures de la base, Q_s de l'index d'avant) passées aux détecteurs
test(differentiel_moteur_sur_les_lignes_d_avant) :-
    exiger_index(avant),
    index_lu(avant, As), compilee_avec_role(As, Ls),
    findall(N-L-Role-Ps,
            ( member(c(N, L, _, C0), Ls),
              once(avec_c21(oui, appliquer_detecteurs([C0], [C]))), c_raisons(C, Rs), member(Role, [lieu, instrument]),
              findall(P, member(relation_generalisee(P, Role), Rs), Ps0), Ps0 \== [], sort(Ps0, Ps) ), Ob0), sort(Ob0, Ob),
    findall(N-L-Role-Ps, liste_mesure(N, L, Role, Ps), At0), sort(At0, At),
    ecarts(Ob, At, EnPlus, EnMoins),
    length(Ob, KO), length(At, KA), length(EnPlus, KP), length(EnMoins, KM),
    format(user_error, "index_complet : moteur sur l'index d'avant : observe ~d ; liste ~d ; en plus ~d ; en moins ~d~n", [KO, KA, KP, KM]),
    dix_premiers(EnPlus, P10), dix_premiers(EnMoins, M10),
    forall(member(X, P10), format(user_error, "  en plus : ~q~n", [X])), forall(member(X, M10), format(user_error, "  en moins : ~q~n", [X])),
    assertion(EnPlus == []), assertion(EnMoins == []),
    % aucune ligne compilee d'avant sans raison parmi celles de la liste : elles passent toutes en partielle
    forall(( member(c(N, L, _, C0), Ls), liste_mesure(N, L, _, _) ),
           ( once(avec_c21(oui, appliquer_detecteurs([C0], [C]))), assertion(c_statut(C, partielle)) )).
% § 2 : aucune ligne compilee de l'index d'avant n'a de préposition introuvable (le test garde ce compte) : l'oracle écrit ici trouve la préposition de
% chaque atome lieu et instrument des lignes compilee ; et le compte des atomes de lieu introuvables sur les lignes partielle est celui de la spécification (558)
test(aucune_preposition_introuvable_sur_les_lignes_compilee) :-
    exiger_index(avant), index_lu(avant, As), compilee_avec_role(As, Ls),
    findall(N-L-Role-X, ( member(c(N, L, F, _), Ls), jetons_lus(N, L, Ts), orc_atomes(Ts, F, Ats), member(at(Role, X, introuvable), Ats) ), Intro),
    length(Intro, K), format(user_error, "index_complet : atomes de lieu ou d'instrument sans preposition trouvee sur les lignes compilee : ~d~n", [K]),
    dix_premiers(Intro, I10), forall(member(X, I10), format(user_error, "  introuvable : ~q~n", [X])),
    assertion(Intro == []).
test(atomes_de_lieu_introuvables_sur_les_lignes_partielle) :-
    exiger_index(avant), index_lu(avant, As),
    findall(N-L-F, ( member(compilation(N, L, _, requete(_, F), _, partielle, _, _), As), sub_term(S, F), nonvar(S), S = role(_, lieu, _) ), Ls0), sort(Ls0, Ls),
    aggregate_all(count, ( member(N-L-F, Ls), jetons_lus(N, L, Ts), orc_atomes(Ts, F, Ats), member(at(lieu, _, introuvable), Ats) ), K0),
    findall(a(N, L, X), ( member(N-L-F, Ls), jetons_lus(N, L, Ts), orc_atomes(Ts, F, Ats), member(at(lieu, X, introuvable), Ats) ), Atomes0), sort(Atomes0, Atomes),
    length(Atomes, K),
    format(user_error, "index_complet : atomes de lieu sans preposition trouvee sur les lignes partielle : ~d (lignes-atomes ~d) ; la specification dit 558~n", [K, K0]),
    assertion(K =:= 558).
% invariants sur TOUTES les lignes (§ 4 : « aucune ligne ne passe de partielle à compilee ; aucune Q_s ni Q_n ne change, sauf les deux lignes du § 3 ») ;
% les raisons ajoutées sont des raisons du lot 3 bien formées ; aucune raison d'avant n'est perdue (hors les deux lignes du § 3, dont la réécriture change)
deux_lignes_du_paragraphe_3(['73C72216'-en, '43C734'-en]).
transition_violations(A, P, Vs) :-
    A = compilation(N, L, _, _, _, StA, RA, _), P = compilation(N2, L2, _, _, _, StP, RP, _),
    deux_lignes_du_paragraphe_3(Exc), ( memberchk(N-L, Exc) -> Excep = oui ; Excep = non ),
    findall(V,
            (   N-L \== N2-L2, V = v(cle, N-L, N2-L2)
            ;   Excep == non, c_requetes(A, QA), c_requetes(P, QP), QA \== QP, V = v(requetes_changees, N-L)
            ;   StA == partielle, StP == compilee, V = v(partielle_devenue_compilee, N-L)
            ;   StA == partielle, StP \== partielle, V = v(partielle_changee, N-L, StP)
            ;   memberchk(StA, [non_prise_en_charge, invalide]), StA \== StP, V = v(statut_change, N-L, StA, StP)
            ;   StA == compilee, \+ memberchk(StP, [compilee, partielle]), V = v(compilee_devenue, N-L, StP)
            ;   Excep == non, memberchk(StA, [compilee, partielle, non_prise_en_charge]), member(R, RA), \+ raison_conservee(R, RP), V = v(raison_perdue, N-L, R)         % lot 3 suite v4.2 : modulo le préfixe d'aspect (L-16)
            ;   Excep == non, member(R, RP), \+ raison_conservee(R, RA), \+ bien_formee(R), V = v(raison_ajoutee_inattendue, N-L, R)         % lot 3 suite v4.2 : modulo le préfixe d'aspect (L-16)
            ;   Excep == non, StA == compilee, StP == compilee, A \== P, V = v(compilee_inchangee_modifiee, N-L)
            ;   StA == compilee, StP == partielle, Excep == non, \+ ( member(R, RP), \+ memberchk(R, RA), bien_formee(R) ), V = v(partielle_sans_raison_du_lot, N-L)
            ;   StP == compilee, member(R, RP), au_nom_du_lot_ou_introuvable(R), V = v(compilee_avec_raison_du_lot, N-L, R)         % lot 3 suite v4.2 : D5 comprise
            ;   member(R, RP), au_nom_du_lot_ou_introuvable(R), \+ bien_formee(R), V = v(raison_mal_formee, N-L, R)
            ), Vs).
test(invariants_sur_toutes_les_lignes) :-
    exiger_index(avant), exiger_index(apres),
    index_lu(avant, As), index_lu(apres, Ps0),
    length(As, K), length(Ps0, K1), format(user_error, "index_complet : ~d lignes avant, ~d apres~n", [K, K1]),
    assertion(K =:= K1),
    % lot 3 suite : chaque invariant du lot 3 est jugé sur la vue isolée (isole_lot3/3), ligne à ligne, sans en relâcher aucun
    maplist(isole_lot3, As, Ps0, Ps),
    maplist([A, P, A-P]>>true, As, Ps, Paires),
    findall(V, ( member(A-P, Paires), transition_violations(A, P, Vs), member(V, Vs) ), Viols),
    length(Viols, NV),
    findall(Inv, ( member(V, Viols), functor(V, Inv, _) ), Is0), msort(Is0, Is), clumped(Is, ParInv),
    format(user_error, "index_complet : ~d violations ; par invariant : ~q~n", [NV, ParInv]),
    dix_premiers(Viols, V10), forall(member(V, V10), format(user_error, "  violation : ~q~n", [V])),
    assertion(Viols == []).
% § 3 : les deux lignes dont la réécriture change : leur nouvelle Q_s et leur statut sont MESURÉS et RAPPORTÉS (aucune attente fixée) ; elles ne deviennent pas compilee
test(les_deux_lignes_du_paragraphe_3_mesurees_et_rapportees) :-
    exiger_index(avant), exiger_index(apres),
    assoc_de(avant, AssA), assoc_de(apres, AssP),
    forall(member(N-L, ['73C72216'-en, '43C734'-en]),
           ( get_assoc(N-L, AssA, [A|_]), get_assoc(N-L, AssP, [P|_]),
             c_statut(A, StA), c_statut(P, StP), c_suff(A, SA), c_suff(P, SP),
             ( SA == SP -> Qs = 'Q_s inchangee' ; Qs = 'Q_s CHANGEE' ),
             format(user_error, "index_complet : paragraphe 3 : ~w ~w : statut ~w -> ~w ; ~w~n", [N, L, StA, StP, Qs]),
             ( SA == SP -> true ; format(user_error, "  Q_s avant : ~q~n  Q_s apres : ~q~n", [SA, SP]) ),
             c_raisons(P, RP), ( member(R, RP), R = gerondif_non_reecrit(_) -> format(user_error, "  trace : ~q~n", [R]) ; format(user_error, "  pas de trace gerondif_non_reecrit dans les raisons~n", []) ),
             assertion(StA == partielle),
             assertion(StP \== compilee) )).
% aucune ligne compilee de l'index d'après ne porte de raison du lot 3 ; chaque raison du lot est sur une ligne partielle ou non_prise_en_charge
test(aucune_compilee_avec_raison_du_lot) :-
    exiger_index(apres), index_lu(apres, Ps),
    findall(N-L, ( member(compilation(N, L, _, _, _, compilee, Rs, _), Ps), member(R, Rs), au_nom_du_lot_ou_introuvable(R) ), Mal),         % lot 3 suite v4.2 : D5 comprise
    assertion(Mal == []),
    findall(N-L-R, ( member(compilation(N, L, _, _, _, St, Rs, _), Ps), member(R, Rs), au_nom_du_lot_ou_introuvable(R), \+ memberchk(St, [partielle, non_prise_en_charge]) ), Mal2),
    assertion(Mal2 == []).
% lot 3 suite v4.2 : D5 (SPEC_LOT3_DETECTEURS.md § 2, amendement du 17/12) : « La mesure du 17/12 la trouve sur 744 lignes, dont aucune compilee. » Une raison par rôle et par ligne, sur une ligne
% qui a un atome de ce rôle ; le différentiel avec l'oracle écrit ici (orc_raisons/3) est fait par oracle_ici_egale_l_index_d_apres
test(d5_744_lignes_aucune_compilee_une_seule_raison_par_role_et_sur_un_atome_de_ce_role) :-
    exiger_index(apres), index_lu(apres, Ps),
    findall(N-L, ( member(compilation(N, L, _, _, _, _, Rs, _), Ps), member(preposition_introuvable(_), Rs) ), Ls0), sort(Ls0, Ls), length(Ls, K),
    format(user_error, "index_complet : D5 : ~d lignes portent preposition_introuvable~n", [K]),
    assertion(K =:= 744),
    findall(N-L, ( member(compilation(N, L, _, _, _, compilee, Rs, _), Ps), member(preposition_introuvable(_), Rs) ), MalC), assertion(MalC == []),
    findall(N-L-Role, ( member(compilation(N, L, _, _, _, _, Rs, _), Ps), member(preposition_introuvable(Role), Rs), aggregate_all(count, member(preposition_introuvable(Role), Rs), Kr), Kr > 1 ), Dbl),
    assertion(Dbl == []),
    findall(N-L-Role, ( member(compilation(N, L, _, Su, _, _, Rs, _), Ps), member(preposition_introuvable(Role), Rs),
                        \+ ( Su = requete(_, F), sub_term(S, F), nonvar(S), S = role(_, Role, _) ) ), SansAtome),
    assertion(SansAtome == []),
    findall(N-L-R, ( member(compilation(N, L, _, _, _, _, Rs, _), Ps), member(preposition_introuvable(R), Rs), \+ memberchk(R, [lieu, instrument]) ), MalF), assertion(MalF == []).
test(d5_aucune_ligne_compilee_d_avant_ne_perd_son_statut_pour_une_preposition_introuvable_seule) :-
    exiger_index(avant), exiger_index(apres), index_lu(avant, As), assoc_de(apres, AssP),
    findall(N-L, ( member(compilation(N, L, _, _, _, compilee, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, _, Rs, _), Cs),
                   member(preposition_introuvable(_), Rs) ), Mal),
    assertion(Mal == []).
% l'oracle écrit ici (§ 2, sur la lecture corrigée et Q_s) égale les raisons du lot 3 de l'index d'après, sur TOUTES les lignes à requête (compilee, partielle,
% non_prise_en_charge : P-7) ; C21 débranché : seules les raisons de lieu sont attendues
test(oracle_ici_egale_l_index_d_apres) :-
    exiger_index(apres), index_lu(apres, Ps),
    findall(E, ( member(compilation(N, L, _, requete(_, F), _, St, Rs, _), Ps), memberchk(St, [compilee, partielle, non_prise_en_charge]),
                 sub_term(S, F), nonvar(S), S = role(_, R, _), memberchk(R, [lieu, instrument]),
                 jetons_lus(N, L, Ts), orc_raisons(Ts, F, Or0),
                 ( c21_attendu -> Or = Or0 ; include([Rx]>>( Rx = relation_generalisee(_, lieu) ; Rx = preposition_introuvable(lieu) ), Or0, Or) ),
                 findall(Re, ( member(Re, Rs), au_nom_du_lot_ou_introuvable(Re) ), Eng0), sort(Eng0, Eng),         % lot 3 suite v4.2 : D5 comprise (orc_raisons/3 la pose aussi)
                 (   member(Ra, Or), \+ memberchk(Ra, Eng), E = ecart(manquante, N-L, Ra)
                 ;   member(Ra, Eng), \+ memberchk(Ra, Or), E = ecart(surplus, N-L, Ra) ) ), Es0),
    sort(Es0, Es),
    % les lignes à raison du lot sans atome de lieu ou d'instrument : un surplus aussi
    findall(ecart(surplus_sans_role, N-L, R), ( member(compilation(N, L, _, Su, _, _, Rs, _), Ps), member(R, Rs), au_nom_du_lot_ou_introuvable(R),
                                              \+ ( Su = requete(_, F), sub_term(S, F), nonvar(S), S = role(_, Ro, _), memberchk(Ro, [lieu, instrument]) ) ), Es1),
    append(Es, Es1, EsT), length(EsT, K),
    findall(Ty, member(ecart(Ty, _, _), EsT), Tys0), msort(Tys0, Tys), clumped(Tys, ParType),
    format(user_error, "index_complet : oracle ici -> index d'apres : ~d ecarts ; par type ~q~n", [K, ParType]),
    dix_premiers(EsT, E10), forall(member(E, E10), format(user_error, "  ~q~n", [E])),
    assertion(EsT == []).
% rapport, sans effet sur la détection (§ 4) : les comptes par préposition et par classe, sur les lignes compilee d'avant ; les valeurs de la mesure sont
% rappelées (MESURE § 2, 5.1) ; ce test échoue si l'écart avec elles est non nul, car les comptes de la mesure sont ceux de la liste
test(comptes_par_preposition_rapportes) :-
    exiger_index(apres),
    findall(P-Role-L, ( liste_mesure(_, L, Role, Ps), member(P, Ps) ), T0), msort(T0, T), clumped(T, Cl),
    format(user_error, "index_complet : comptes par preposition (liste de la mesure) : ~q~n", [Cl]),
    aggregate_all(count, ( liste_mesure(_, _, lieu, _) ), KLieu), aggregate_all(count, ( liste_mesure(_, _, instrument, _) ), KInstr),
    assertion(KLieu =:= 258), assertion(KInstr =:= 71),
    % observé dans l'index d'après sur les lignes compilee d'avant : le même décompte par préposition que la liste
    index_lu(avant, As), assoc_de(apres, AssP),
    findall(P-Role-L, ( member(compilation(N, L, _, _, _, compilee, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, _, Rs, _), Cs),
                        member(relation_generalisee(P, Role), Rs) ), O0), sort(O0, _),
    findall(P-Role-L-N, ( member(compilation(N, L, _, _, _, compilee, _, _), As), get_assoc(N-L, AssP, Cs), member(compilation(_, _, _, _, _, _, Rs, _), Cs),
                          member(relation_generalisee(P, Role), Rs) ), O1), sort(O1, O2), findall(P-Role-L, member(P-Role-L-_, O2), O3), msort(O3, O4), clumped(O4, ClO),
    (   c21_attendu -> Att = Cl ; findall(C1, ( member(C1, Cl), C1 = ((_-lieu-_)-_) ), Att) ),
    format(user_error, "index_complet : comptes par preposition (index d'apres) : ~q~n", [ClO]),
    ecarts(ClO, Att, EnPlus, EnMoins),
    forall(member(X, EnPlus), format(user_error, "  en plus (index) : ~q~n", [X])), forall(member(X, EnMoins), format(user_error, "  en moins (index) : ~q~n", [X])),
    assertion(EnPlus == []), assertion(EnMoins == []).
:- end_tests(lot3_index_complet).
