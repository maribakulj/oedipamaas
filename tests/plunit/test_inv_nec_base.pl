/*  INV-NEC, niveau C (base locale, OEDIPAMAAS_BASE) : l'invariant « la condition nécessaire compilée Q_n ne fonde ni réfutation ni exclusion d'une notation »
    sur CE22 et sur les lignes de l'index à mots facultatifs (docs/FONDEMENTS_SEMANTIQUES.md, § 2.8 ; docs/INTEGRATION_NOYAU.md, § 8).

    SPÉCIFICATION (les attendus ne viennent d'aucune sortie du moteur : seules les relations d'INV-NEC sont des oracles).
      C-1  CE22 : 11F42122 en, compilé en direct ; le graphe gmin(ce22) (« pas de vertus ») et le témoin plein(ce22), repris tels quels de
           test_compilation_fidelite.pl. R-NI (contre Qn := aucune), R-SRC, R-VOC ; à la sortie, R-JSON, et 11F42122 n'a dans `ecartes` que des
           réfutations de Qs (portée `substitution`). On n'asserte PAS le statut de Qn : il peut être `ecartee` (le défaut A7, objet de `ce22_necessaire`,
           test_compilation_fidelite.pl, qui reste rouge et qu'on ne touche pas : la propriété de l'option (a) de F-5, pas celle-ci).
      C-2  les lignes de l'index à mots facultatifs. Sélection faite par le test sur la base : les (notation, langue) dont le libellé contient un mot de
           M_en = {sometimes, often, occasionally, frequently, usually, possibly, optionally} ou de M_fr = {parfois, souvent, quelquefois, éventuellement,
           généralement, fréquemment, habituellement, peut-être}, et dont la compilation en direct est `compilee` ou `partielle`. Plancher (une entrée de la
           spécification, relevée le 15/12 sur l'index du 07/12 et les libellés d'Iconclass ; pas une sortie à reproduire) : la sélection doit contenir au moins
           ces lignes, sinon le test échoue en les nommant. Une ligne du plancher qui n'a plus de Qn (devenue `non_prise_en_charge` ou `invalide`) est rapportée, pas
           comptée comme un échec : elle ne peut plus réfuter. Pour chaque ligne retenue : les graphes génériques du § 4 ; R-NI, R-SRC, R-VOC, R-JSON.
      C-3  des graphes écrits à la main, tirés du libellé et non de la requête, pour les lignes où Qn exige le facultatif (11F42122 en/fr, 73A14 en/fr,
           11I62(DAVID)33 en, 94N322 en, 96A3431 en) : (i) la partie obligatoire présente et le facultatif NIÉ ; (ii) la partie obligatoire présente et le
           facultatif ABSENT (silence). R-NI, R-SRC, R-VOC ; de plus, sur (ii), le statut de la notation n'est jamais `suffisante_ecartee` ni
           `rejete_par_le_verificateur`, et elle n'a aucune entrée dans `ecartes` (rien n'est nié dans (ii)).
    Ce niveau est SAUTÉ, avec un message sur la sortie d'erreur, quand OEDIPAMAAS_BASE n'est pas une base compilée (comme test_compilation_fidelite.pl).
    Pour 96A3431 en, la règle F-5 (a) vide Qn : l'attendu est Qn = aucune avec ses deux notes (c3_qn_vide/3).
    Les compilations sont faites en direct par le code du dépôt (requetes_iconclass:compiler/3) : l'index stocké dans la base n'est pas lu.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(inv_nec_relations).
:- use_module(adaptation_04, [k04/3]).
:- use_module(connaissances_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

:- set_test_options([output(always)]).        % les comptes et les lignes vacues sont écrits sur la sortie d'erreur, même si les tests réussissent

:- dynamic requetes_index:requete_compilee/8.
:- dynamic base_chargee/0, compilation_memo/3.

% ================================================================================================================================
% La base réelle, chargée une fois ; les compilations en direct
% ================================================================================================================================

base_disponible :-
    (   getenv('OEDIPAMAAS_BASE', B),
        forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( directory_file_path(B, F, P), exists_file(P) )),
        ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
        ( directory_file_path(B, 'definitions_index.qlf', D1), exists_file(D1) ; directory_file_path(B, 'definitions_index.pl', D2), exists_file(D2) )
    ->  true
    ;   format(user_error, "test_inv_nec_base : SAUTÉ (OEDIPAMAAS_BASE absente ou incomplète : iconclass, wordnet, ressources, libelles_lus, definitions_index)~n", []), fail
    ).

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

compilation_de(N, L, C) :-
    (   compilation_memo(N, L, C) -> true
    ;   requetes_iconclass:compiler(N, L, C), assertz(compilation_memo(N, L, C))
    ).

% LE K DES TESTS (celui de test_compilation_fidelite.pl) : chaque mot est son propre type, sans polysémie, dans les deux langues
k_de_test(K) :- k04(connaissances_essai, [en, fr], K).

% ================================================================================================================================
% C-1 : CE22 ; les graphes gmin(ce22) et plein(ce22) de test_compilation_fidelite.pl, tels quels
% ================================================================================================================================

% CE22 : la Madone sur le trône de Salomon ; une assertion niée « pas de vertus » (la Madone est une femme nommée)
gmin_ce22('11F42122', en, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                           e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3),
                           e(e4, virtue), neg(e4)]).
plein_ce22('11F42122', en, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                            e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3),
                            e(e4, virtue), v(v1, surround), r(v1, agent, e4), r(v1, patient, e1), r(v1, patient, e2)]).

% une ligne compilée, son index réduit, un graphe, les relations de la batterie ; Vs : les violations ; Resume : ce que le calcul a donné
sur_un_graphe(Etiq, Comp, L, Items, Resume, Vs) :-
    ligne_depuis(Comp, Ln), Ls = [Ln], k_de_test(K), graphe_valide(L, Items, G),
    battery_graphe(Etiq, Ls, L, G, K, Resume, Vs0),
    executer_complet(Ls, L, G, K, exhaustif, [], R), sortie_de(L, K, "tests", R, sortie(Js, Ec, _, _), _),
    ecartes_de_qs(Comp, Ec, V1),
    ( R = [code(_, S, _, annexe(_, Ne))|_] -> true ; S = aucun_code, Ne = aucune ),
    length(Js, NJ), length(Ec, NE),
    format(user_error, "  ~w : statut ~w, annexe Necessaire ~w, ~d code(s) écrit(s), ~d entrée(s) dans ecartes~n", [Etiq, S, Ne, NJ, NE]),
    append(Vs0, V1, Vs).

% ecartes ne contient, pour la notation, que des réfutations de portée `substitution` (leur fondement dans Qs est contrôlé par R-SRC)
ecartes_de_qs(compilation(N, _, _, _, _, _, _, _), Ec, Vs) :-
    format(string(Id), "~w", [N]),
    findall(ecartes_hors_substitution(E), ( member(E, Ec), get_dict(notation, E, Id), get_dict(portee, E, P), P \== "substitution" ), Vs).

:- begin_tests(c1_ce22, [condition(base_disponible), setup(( charger_la_base, sauver_index )), cleanup(retablir_index)]).

test(c1_ce22_pas_de_vertus) :-
    gmin_ce22(N, L, Items), compilation_de(N, L, Comp), Comp = compilation(_, _, _, _, Ne, _, _, _),
    ( Ne \== aucune -> true ; throw(error(inv_nec_ligne_sans_qn(N, L), _)) ),
    sur_un_graphe(c1_gmin, Comp, L, Items, _, Vs), sans_violation('C-1 gmin(ce22)', Vs).
test(c1_ce22_temoin_plein) :-
    plein_ce22(N, L, Items), compilation_de(N, L, Comp),
    sur_un_graphe(c1_plein, Comp, L, Items, _, Vs), sans_violation('C-1 plein(ce22)', Vs).

:- end_tests(c1_ce22).

% ================================================================================================================================
% C-2 : les lignes à mots facultatifs de l'index
% ================================================================================================================================

m_en([sometimes, often, occasionally, frequently, usually, possibly, optionally]).
m_fr([parfois, souvent, quelquefois, 'éventuellement', 'généralement', 'fréquemment', habituellement, 'peut-être']).

% le libellé contient le mot (le mot entier : ni lettre ni chiffre avant ou après)
contient_un_mot(Mots, Texte) :-
    downcase_atom(Texte, T), member(M, Mots), atom_length(M, LM),
    sub_atom(T, B, LM, A, M),
    ( B =:= 0 -> true ; B1 is B - 1, sub_atom(T, B1, 1, _, C), \+ char_type(C, alnum) ),
    ( A =:= 0 -> true ; P is B + LM, sub_atom(T, P, 1, _, C2), \+ char_type(C2, alnum) ), !.

% la sélection : (notation, langue) dont le libellé contient un mot, de langue en ou fr (celles des listes)
lignes_a_mot_facultatif(Ls) :-
    m_en(ME), m_fr(MF),
    findall(N-L, ( member(L-Ms, [en-ME, fr-MF]), iconclass:libelle(N, L, T), contient_un_mot(Ms, T) ), Ls0), sort(Ls0, Ls).

% le plancher de la spécification (relevé du 15/12) : compilee ; partielle, avec un facultatif exigé par Qn
plancher(compilee, ['11F42122'-en, '11H(BENEDICT)'-en, '11H(BENEDICT)'-fr, '11H(BONAVENTURA)'-en, '11H(BONAVENTURA)'-fr, '11H(HUGH)'-en, '11H(HUGH)'-fr,
                    '11H(ROCH)'-en, '11H(ROCH)'-fr, '11H(RUMBOLD)'-en, '11I62(DAVID)33'-en, '48A987'-fr, '73A14'-fr, '94N322'-en, '96A3431'-en]).
plancher(partielle, ['11F42122'-fr, '73A14'-en]).

:- begin_tests(c2_mots_facultatifs, [condition(base_disponible), setup(( charger_la_base, sauver_index )), cleanup(retablir_index)]).

% le plancher : chaque ligne est dans la sélection (libellé à mot facultatif) ; une ligne qui n'a plus de Qn est rapportée, pas comptée comme un échec
test(c2_le_plancher_est_dans_la_selection) :-
    lignes_a_mot_facultatif(Sel),
    findall(Absent, ( plancher(_, Ps), member(NL, Ps), \+ memberchk(NL, Sel), Absent = NL ), Absents),
    (   Absents == [] -> true ; format(user_error, "C-2 : lignes du plancher absentes de la sélection (libellé sans mot facultatif) : ~q~n", [Absents]), fail ),
    findall(NL-St, ( plancher(_, Ps), member(NL, Ps), NL = N-L, compilation_de(N, L, compilation(_, _, _, _, _, St, _, _)) ), Sts),
    findall(NL-St, ( member(NL-St, Sts), \+ memberchk(St, [compilee, partielle, non_prise_en_charge, invalide]) ), Inattendus),
    (   Inattendus == [] -> true ; format(user_error, "C-2 : lignes du plancher dont la compilation n'est ni compilee, ni partielle, ni non_prise_en_charge, ni invalide : ~q~n", [Inattendus]), fail ),
    forall(( member(NL-St, Sts), memberchk(St, [non_prise_en_charge, invalide]) ),
           format(user_error, "  C-2 : ~q : compilation ~w (plus de Qn : elle ne peut plus réfuter ; rapportée)~n", [NL, St])),
    forall(( plancher(Attendu, Ps), member(NL, Ps), memberchk(NL-St, Sts), memberchk(St, [compilee, partielle]), St \== Attendu ),
           format(user_error, "  C-2 : ~q : compilation ~w (le relevé du 15/12 disait ~w)~n", [NL, St, Attendu])),
    length(Sel, NSel), length(Sts, NP), format(user_error, "  C-2 : sélection de ~d lignes ; plancher de ~d lignes~n", [NSel, NP]).

% la sélection entière : l'invariant sur les graphes génériques de chaque ligne retenue ; les lignes vacues sont comptées et rapportées
test(c2_l_invariant_sur_chaque_ligne_retenue) :-
    k_de_test(K), lignes_a_mot_facultatif(Sel), reinitialiser_annexes,
    findall(Resume-Vs, ( member(N-L, Sel), compilation_de(N, L, Comp), Comp = compilation(_, _, _, _, _, St, _, _),
                         memberchk(St, [compilee, partielle]), verifier_ligne(Comp, K, Resume, Vs) ), Rs),
    foldl(ajouter, Rs, r(0, 0, 0, 0, 0, 0, 0), Total),
    ecrire_resume('test_inv_nec_base (C-2)', Total),
    forall(( member(resume(N, L, vacue, _, _, _)-_, Rs) ), format(user_error, "  C-2 : ~w ~w : Qn = aucune : ligne vacue (comptée)~n", [N, L])),
    Total = r(NL, Vac, _, Graphes, _, _, _),
    Retenues is NL - Vac,
    (   Retenues >= 7 -> true ; format(user_error, "C-2 : ~d ligne(s) non vacue(s) retenue(s) : la spécification en demande au moins 7~n", [Retenues]), fail ),
    (   Graphes > 0 -> true ; format(user_error, "C-2 : aucun graphe : le test ne prouve rien~n", []), fail ),
    findall(V, ( member(_-Vs, Rs), member(V, Vs) ), Violations),
    sans_violation('C-2 (lignes à mots facultatifs)', Violations).

ajouter(R-_, A0, A) :- ajouter_resume(R, A0, A).

:- end_tests(c2_mots_facultatifs).

% ================================================================================================================================
% C-3 : des graphes écrits à la main, tirés du libellé, non de la requête
%   c3(Notation, Langue, Base, Nie, Libelle) : Base, la partie obligatoire du libellé ; Nie, les assertions du facultatif NIÉ (« pas de harpe »)
% ================================================================================================================================

c3('11F42122', en, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2), e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3)],
   [e(e4, virtue), neg(e4)],                                                                    % « pas de vertus »
   'Madonna (or Mary alone) on the throne of Solomon, sometimes surrounded by virtues').
c3('11F42122', fr, [e(e1, femme), n(n1, e1, 'Madone'), e(e2, 'trône'), rel(r1, e1, sur, e2), e(e3, roi), n(n2, e3, 'Salomon'), rel(r2, e2, de, e3), dis(e1, e3)],
   [e(e4, nom_propre), n(n3, e4, 'Vertus'), neg(e4), neg(n3), e(e5, compagnie), neg(e5)],        % « pas de vertus en compagnie »
   'Madone (ou Marie seule) sur le trône de Salomon, parfois en compagnie des Vertus').
c3('73A14', en, [e(e1, birth), e(e2, nom_propre), n(n1, e2, 'John'), n(n3, e2, 'Baptist'), rel(r1, e1, of, e2)],
   [e(e4, nom_propre), n(n2, e4, 'Mary'), neg(e4), neg(n2), dis(e2, e4), dis(e1, e4)],          % « Marie n'est pas là » (ni Jean, ni la naissance)
   'birth of John the Baptist, sometimes Mary present').
c3('73A14', fr, [e(e1, naissance), e(e2, nom_propre), n(n1, e2, 'Jean Baptiste'), rel(r1, e1, de, e2)],
   [e(e3, nom_propre), n(n2, e3, 'Marie'), neg(e3), neg(n2), e(e4, 'présence'), neg(e4)],       % « Marie n'est pas là »
   'naissance de Jean Baptiste, parfois en présence de Marie').
c3('11I62(DAVID)33', en, [e(e1, nom_propre), n(n1, e1, 'David'), e(e2, psalmist), cor(e1, e2), e(e3, author), cor(e1, e3), e(e4, psalm), rel(r1, e3, of, e4)],
   [e(e5, harp), neg(e5)],                                                                      % « pas de harpe »
   'David as psalmist, as author of the psalms, usually playing the harp').
c3('94N322', en, [e(e1, 'wild boar'), v(v1, kill), r(v1, patient, e1)],
   [e(e2, nom_propre), n(n1, e2, 'Meleager'), neg(e2), neg(n1), dis(e1, e2)],                   % « pas par Méléagre » (qui n'est pas le sanglier)
   'the wild boar is killed, usually by Meleager').
c3('96A3431', en, [e(e1, nom_propre), n(n1, e1, 'Mithra'), e(e2, bull), e(e3, dagger), v(v1, stab), r(v1, agent, e1), r(v1, patient, e2), r(v1, instrument, e3)],
   [e(e4, cave), neg(e4)],                                                                      % « pas de grotte »
   'Mithra(s), usually standing in a cave, stabs a bull with a dagger').

% LIGNES DE C-3 DONT LA RÈGLE ÉCRITE VIDE Qn (décision G5 de l'orchestrateur, 31/12). F-5 (a), docs/NECESSAIRE_SEPAREE.md § 2.2 (une racine vidée donne
% Qn = aucune, note necessaire_vide) et § 2.3, R-d (« usually » sans portée certaine : la proposition entière est retirée, note
% portee_modale_incertaine(usually)) ; commit 9c5aa552. La ligne est gardée et ses graphes sont joués ; l'attendu est Qn = aucune AVEC les deux notes.
% Les notes s'ajoutent à la liste des raisons sous la forme limite_necessaire(R) (§ 1).
c3_qn_vide('96A3431', en, [portee_modale_incertaine(usually), necessaire_vide]).

% la précondition sur Qn : pour une ligne de c3_qn_vide/3, Qn = aucune et chaque note est portée ; pour les autres, Qn existe
exiger_qn(N, L, compilation(_, _, _, _, Ne, _, Raisons, _)) :-
    (   c3_qn_vide(N, L, Notes)
    ->  assertion(Ne == aucune),
        forall(member(R, Notes), assertion(memberchk(limite_necessaire(R), Raisons)))
    ;   Ne \== aucune -> true
    ;   throw(error(inv_nec_ligne_sans_qn(N, L), _))
    ).

% le statut d'une notation, et ses entrées dans ecartes, sur (ii) : jamais suffisante_ecartee ni rejete_par_le_verificateur, aucune entrée
violations_silence(Comp, L, Items, Vs) :-
    Comp = compilation(N, _, _, _, _, _, _, _), ligne_depuis(Comp, Ln), Ls = [Ln], k_de_test(K), graphe_valide(L, Items, G),
    executer_complet(Ls, L, G, K, exhaustif, [], R), sortie_de(L, K, "tests", R, sortie(_, Ec, _, _), _),
    format(string(Id), "~w", [N]),
    findall(statut_de_rejet(S), ( member(code(N, S, _, _), R), memberchk(S, [suffisante_ecartee, rejete_par_le_verificateur]) ), V1),
    findall(entree_dans_ecartes(E), ( member(E, Ec), get_dict(notation, E, Id) ), V2),
    append(V1, V2, Vs).

:- begin_tests(c3_graphes_a_la_main, [condition(base_disponible), setup(( charger_la_base, sauver_index )), cleanup(retablir_index)]).

test(c3_le_facultatif_est_nie, [forall(c3(N, L, Base, Nie, _))]) :-
    compilation_de(N, L, Comp),
    exiger_qn(N, L, Comp),
    append(Base, Nie, Items),
    sur_un_graphe(c3(N, L, nie), Comp, L, Items, _, Vs), sans_violation(c3(N, L, nie), Vs).
test(c3_le_facultatif_est_absent_le_silence_ne_refute_pas, [forall(c3(N, L, Base, _, _))]) :-
    compilation_de(N, L, Comp),
    exiger_qn(N, L, Comp),
    sur_un_graphe(c3(N, L, absent), Comp, L, Base, _, Vs0),
    violations_silence(Comp, L, Base, Vs1), append(Vs0, Vs1, Vs), sans_violation(c3(N, L, absent), Vs).

:- end_tests(c3_graphes_a_la_main).
