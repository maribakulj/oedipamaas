/*  Une coordination « and » / « et » (ou une apposition) d'un libellé de classe ou de genre exige tous ses segments : tests d'acceptation.

    SPÉCIFICATION. SPEC_COORD_CLASSES v0.1 du 25/12 (étude coord_classes_2512, « D1, étape 0 ») : R1 (les segments reliés par une conjonction ou
    juxtaposés en apposition deviennent des groupes distincts, tous exigés ; une disjonction reste une alternative d'un même groupe), R2 (la
    suffisante implique les deux lectures ; note renforcee(coordination_de_classe), inscrite au registre, plafond etablissable ; un seul segment :
    rien ne change), R3 (la nécessaire reste l'union), R4 (parenthèses et marques facultatives inchangées), § 3 (toute suffisante qui change
    implique l'ancienne, inclusion.pl, K d30, indetermine = échec ; scènes, individus, récits, gabarits, rubriques inchangés).
    docs/RENFORCEMENT_SUFFISANTE.md, § 2 (R1 à R4, R4 bis). Les attendus viennent de ces documents et des libellés, jamais du code testé.

    L'ANCIENNE VALEUR (« avant »). « Ne change pas » et « implique l'ancienne » se comparent aux index compilés AVANT le changement :
    definitions_index.pl et requetes_index.pl de la base de référence (base_ref_2412b, construite sur main avant la règle), lus comme des termes,
    jamais chargés comme modules. OEDIPAMAAS_BASE donne la base ; OEDIPAMAAS_BASE_AVANT (défaut : la même) donne le dossier de ces deux index
    quand la base a été reconstruite avec le code nouveau. Le groupe coord_reference échoue si ces index ne sont pas ceux d'avant.

    SANS BASE (OEDIPAMAAS_BASE absente ou incomplète) : seuls les tests du registre tournent ; les autres sont sautés, avec un avertissement.

    ÉCHANTILLONS. Graine : OEDIPAMAAS_GRAINE_COORD (défaut 25122601, volontairement distincte de la graine 20261225 de la mesure du § 4, pour que
    les tests ne soient pas écrits sur le tirage de mesure). Taille par langue et par tirage : OEDIPAMAAS_N_COORD (défaut 150). Graine et taille
    sont écrites sur la sortie d'erreur.

    NON IMPOSÉ PAR LA SPÉCIFICATION, DONC NON TESTÉ (à décider) :
      - « X, Y or Z » (et « X, Y ou Z ») : la virgule est-elle une apposition (X exigé, Y ou Z) ou le séparateur d'une liste disjonctive
        (X ou Y ou Z) ? Seul ce qui vaut dans les deux lectures est testé (groupe coord_liste_ou).
      - le contexte avant « : » d'une classe (que la lecture actuelle abandonne) : exigé ou non ? Aucun attendu.
      - le statut (compilee ou partielle) d'une ligne renforcée : aucun attendu.

    GROUPES (préfixe coord_) : registre ; reference ; definition (R1, R2, R4) ; liste_ou ; requete (R1, R2, R3) ; plafond (F-28 R4) ;
    inchanges (§ 3) ; metamorphique (§ 3, propriété à graine) ; determinisme.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

:- dynamic base_chargee/0, avant_definition/3, avant_requete/6, avant_lu/1, echantillon_memo/3.
:- dynamic requetes_index:requete_compilee/8.

% ================================================================================================================================
% La base
% ================================================================================================================================

dossier_avant(D) :- ( getenv('OEDIPAMAAS_BASE_AVANT', D0), D0 \== '' -> D = D0 ; getenv('OEDIPAMAAS_BASE', D) ).

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    dossier_avant(A),
    directory_file_path(A, 'definitions_index.pl', Df), exists_file(Df),
    directory_file_path(A, 'requetes_index.pl', Rf), exists_file(Rf), !.

:- initialization(avertir).
avertir :-
    (   base_disponible -> true
    ;   format(user_error, "AVERTISSEMENT test_coord_classes_spec : base absente ou incomplète (OEDIPAMAAS_BASE : iconclass, wordnet, ressources, libelles_lus, definitions_index.pl, requetes_index.pl) ; les tests sur libellés réels sont SAUTÉS.~n", [])
    ).

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% --- L'ancienne valeur : une seule passe sur chaque index, pour les notations demandées -------------------------------

lire_avant(Ns0) :-
    sort(Ns0, Ns), exclude(avant_lu, Ns, Manquantes),
    (   Manquantes == [] -> true
    ;   empty_assoc_(Manquantes, A),
        dossier_avant(D),
        directory_file_path(D, 'definitions_index.pl', Df), lire_termes(Df, garder_definition(A)),
        directory_file_path(D, 'requetes_index.pl', Rf), lire_termes(Rf, garder_requete(A)),
        forall(member(N, Manquantes), assertz(avant_lu(N)))
    ).
empty_assoc_(Ns, A) :- findall(N-t, member(N, Ns), Ps), list_to_assoc(Ps, A).
:- use_module(library(assoc)).
lire_termes(F, But) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, But), close(S)).
lire_(S, But) :-
    read_term(S, T, []),
    (   T == end_of_file -> true ; ignore(call(But, T)), lire_(S, But) ).
garder_definition(A, definition(N, L, D)) :- get_assoc(N, A, _), assertz(avant_definition(N, L, D)).
garder_requete(A, requete_compilee(N, L, _, S, Ne, St, Rs, _)) :- get_assoc(N, A, _), assertz(avant_requete(N, L, S, Ne, St, Rs)).

% --- Les valeurs courantes (le code testé) : un échec ou une exception n'est jamais avalé -----------------------------

definition_de(N, L, D) :-
    (   definitions:definition(N, L, D0) -> D = D0 ; throw(error(definition_echoue(N, L), _)) ).
compilation_de(N, L, C) :-
    (   requetes_iconclass:compiler(N, L, C0) -> C = C0 ; throw(error(compiler_echoue(N, L), _)) ).
suffisante(N, L, S, Ne, St, Rs) :- compilation_de(N, L, compilation(N, L, _, S, Ne, St, Rs, _)).

note_coord(renforcee(coordination_de_classe)).
nombre_de_notes(Rs, K) :- aggregate_all(count, ( member(R, Rs), R = renforcee(_) ), K).

% --- K d30 (l'inclusion, § 3) et le K d'essai (satisfaction, codage) --------------------------------------------------

k_d30(K) :- oedipamaas:choisir_k(o{k: historique, k_convention: d30}, KInfo), get_dict(module, KInfo, K).
k_essai(K) :- k04(connaissances_essai, [en, fr], K).

incluse(L, Q1, Q2, R) :- k_d30(K), once(inclusion:inclusion(K, aucune, Q1, Q2, [langue_requete(L)], R0)), R = R0.
% incluse_essai/4 : la même inclusion avec le K d'essai, où chaque mot est son propre type. Les cas écrits à la main l'emploient : ils portent sur la
% FORME logique de la requête, sans synonymie ni hyponymie (physician / doctor sont un même synset de WordNet ; panorama / cyclorama rendent
% « indetermine(negation_non_transmise) » un atome pourtant écrit dans la conjonction). Le § 3 (implique l'ancienne) reste jugé avec K d30.
incluse_essai(L, Q1, Q2, R) :- k_essai(K), once(inclusion:inclusion(K, aucune, Q1, Q2, [langue_requete(L)], R0)), R = R0.
implique(L, Q, Atome) :- incluse_essai(L, Q, requete(ref, Atome), R), R == oui.
% un « non » démontré (contre-exemple), jamais un indéterminé
n_implique_pas(L, Q, Atome) :- incluse_essai(L, Q, requete(ref, Atome), R), R = non(_).
equivalentes(L, Q1, Q2) :-
    (   Q1 =@= Q2 -> true ; incluse_essai(L, Q1, Q2, R1), R1 == oui, incluse_essai(L, Q2, Q1, R2), R2 == oui ).

% un graphe : une entité affirmée et représentée par mot
graphe(L, Mots, [texte("x"), doc(L, inconnu)|Fs]) :- graphe_(Mots, 1, Fs).
graphe_([], _, []).
graphe_([W|Ws], I, Fs) :-
    atom_concat(e, I, E), atom_concat(p_, I, P), I1 is I + 1,
    Fs = [entite(E, W, P), polarite(E, pos), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur), passage(P, 0, 1)|R],
    graphe_(Ws, I1, R).

etablie(L, Q, Mots) :-
    graphe(L, Mots, G), k_essai(K),
    satisfaction:satisfaire(K, G, Q, [langue_requete(L)], resultat(St, _, _)), St == etablie.

% ================================================================================================================================
% Le registre (R2 ; F-28 R2) : tourne sans base
% ================================================================================================================================

racine(R) :- source_file(racine(_), F), file_directory_name(F, D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

:- begin_tests(coord_registre).

test(la_regle_coordination_de_classe_est_inscrite_une_seule_fois) :-
    findall(P-V, renforcement:regle_de_renforcement(coordination_de_classe, P, V), Ps),
    assertion(Ps = [_]).
test(sa_preuve_existe_dans_le_depot_et_sa_revue_n_est_pas_vide, [nondet]) :-
    renforcement:regle_de_renforcement(coordination_de_classe, Preuve, Revue),
    racine(R), directory_file_path(R, Preuve, F), assertion(exists_file(F)),
    assertion(( atomic(Revue), Revue \== '', Revue \== "" )).
test(le_controle_du_registre_reussit) :- renforcement:controler_registre.
test(la_note_est_acceptee) :- note_coord(N), renforcement:controler_raisons([N]).
test(un_nom_voisin_reste_hors_registre, [error(renforcement(regle_hors_registre(coordination_de_classes)), _)]) :-
    renforcement:controler_raisons([renforcee(coordination_de_classes)]).
test(la_note_ne_rend_pas_la_compilation_partielle) :-          % R1 de F-28
    note_coord(N), renforcement:note_de_compilation(N).

:- end_tests(coord_registre).

% ================================================================================================================================
% La référence « avant » est bien celle d'avant (sinon toutes les comparaisons seraient vides)
% ================================================================================================================================

:- begin_tests(coord_reference, [condition(base_disponible)]).

test(les_index_de_reference_lisent_encore_la_classe_comme_l_une_de_ses_tetes) :-
    lire_avant(['49B24', '43C743']),
    once(avant_definition('49B24', en, def(classe, E1, _, _, _))),
    assertion(E1 == [un_de([[mot(teacher)], [mot(pupil)]])]),
    once(avant_definition('43C743', en, def(classe, E2, _, _, _))),
    assertion(E2 == [un_de([[mot(child)], [mot(art)]])]).

:- end_tests(coord_reference).

% ================================================================================================================================
% definitions:definition/3 (R1, R2, R4). Les groupes de la partie propre sont écrits ici d'après le libellé ; les autres groupes
% (gabarits « ~ », parenthèses, héritage) sont ceux d'avant : la spécification les dit inchangés.
% ================================================================================================================================

% conj(Notation, Langue, Type, Groupes) : libellés à conjonction ou apposition, chaque segment avec ses unités
conj('49B24', en, classe, [[[mot(teacher)]], [[mot(pupil)]]]).                                  % teacher and pupil
conj('43C743', en, classe, [[[mot(child)]], [[mot(art)]]]).                                     % child and art (exemple du § 1)
conj('43C743', fr, classe, [[[mot(enfant)]], [[mot(art)]]]).                                    % l'enfant et l'art
conj('46B49', en, classe, [[[mot(import)]], [[mot(export)]]]).
conj('46B49', fr, classe, [[[mot(importation)]], [[mot(exportation)]]]).
conj('42D', fr, classe, [[[mot(fiançailles)]], [[mot(mariage)]]]).                              % fiançailles et mariage
conj('48C9101', en, classe, [[[mot(poet)]], [[mot(muse)]]]).                                    % the poet and his muse
conj('25G49', fr, classe, [[[mot(fleur), mot(artificiel)]], [[mot(plante), mot(artificiel)]]]). % fleurs et plantes artificielles
conj('71K25', en, classe, [[[nom(['ZIMRI']), mot(story)]], [[nom(['ISRAEL']), mot(king)]]]).    % story of Zimri, king of Israel (§ 1)
conj('71K25', fr, classe, [[[nom(['ZIMRI']), mot(histoire)]], [[nom(['ISRAEL']), mot(roi)]]]).
conj('49G1', en, classe, [[[mot(physician)]], [[mot(doctor)]]]).                                % physician, doctor (apposition)
conj('25I1411', en, classe, [[[mot(lane)]], [[mot(alley)]]]).                                   % lane, alley
conj('48C5111', en, classe, [[[mot(workshop)]], [[mot(studio)]]]).                              % workshop, studio (+ gabarit inchangé)
conj('46C381', en, classe, [[[mot(structure)]], [[mot(building)]]]).                            % (+ gabarit « airfield, airport » : alternative)
conj('23D623', fr, classe, [[[mot(avril)]], [[mot(mai)]]]).                                     % (+ parenthèse inchangée)
conj('23A3', fr, classe, [[[mot(passé)]], [[mot(présent)]], [[mot(futur)]]]).                   % le passé, le présent et le future
conj('43A343', en, genre, [[[genre(panorama)]], [[mot(cyclorama)]]]).                           % panorama, cyclorama (genre)
conj('43A343', fr, genre, [[[genre(panorama)]], [[mot(cyclorama)]]]).

% inchange(Notation, Langue) : disjonction, un seul segment, coordinateur seulement entre parenthèses
inchange_cas('41C19', en).       % insatiable hunger or thirst
inchange_cas('41C19', fr).       % faim ou soif insatiable
inchange_cas('31A5349', en).     % false beard or moustache
inchange_cas('31A5349', fr).
inchange_cas('43C78621', fr).    % cuisinière ou four (+ gabarit)
inchange_cas('49E32', en).       % inorganic chemistry (un segment)
inchange_cas('49E32', fr).
inchange_cas('25I1411', fr).     % ruelle (un segment ; l'anglais en a deux)
inchange_cas('11C13', en).       % tetragram (in Roman or Hebrew script) : « or » entre parenthèses seulement
inchange_cas('11C13', fr).
inchange_cas('11D353', fr).      % le Christ triomphant (avec la tête couronnée et ...) : « et » entre parenthèses seulement

groupe_trie(un_de(As0), un_de(As)) :- sort(As0, As).
groupes_tries(Gs0, Gs) :- maplist(groupe_trie, Gs0, Gs1), msort(Gs1, Gs).

controle_conj(N, L, Type, Propres) :-
    lire_avant([N]),
    once(avant_definition(N, L, def(Type, [un_de(Anciennes)|Reste], Comp, Contr, Ms))),
    append(Propres, Attendues0), sort(Attendues0, Attendues), sort(Anciennes, Anc),
    assertion(Anc == Attendues),                     % témoin : les segments sont ceux d'avant, seul le groupement change
    definition_de(N, L, def(Type1, Exige, Comp1, Contr1, Ms1)),
    maplist([As, un_de(As)]>>true, Propres, Gp), append(Gp, Reste, Voulus),
    groupes_tries(Exige, E), groupes_tries(Voulus, V),
    assertion(E == V),
    assertion(Type1-Comp1-Contr1-Ms1 =@= Type-Comp-Contr-Ms).

controle_inchange(N, L) :-
    lire_avant([N]),
    once(avant_definition(N, L, D0)),
    definition_de(N, L, D), assertion(D =@= D0).

:- begin_tests(coord_definition, [condition(base_disponible), setup(charger_la_base)]).

test(conjonction_ou_apposition_un_groupe_exige_par_segment, [forall(conj(N, L, T, G))]) :-
    controle_conj(N, L, T, G).
% négatif : aucun groupe ne propose plus deux segments en alternative
test(aucun_groupe_ne_reunit_deux_segments, [forall(conj(N, L, _, Propres))]) :-
    append(Propres, Segments),
    definition_de(N, L, def(_, Exige, _, _, _)),
    forall(member(un_de(As), Exige),
           assertion(\+ ( member(S1, Segments), member(S2, Segments), S1 \== S2, memberchk(S1, As), memberchk(S2, As) ))).
% disjonction, un seul segment, parenthèses : la définition ne change pas
test(disjonction_segment_unique_et_parentheses_inchanges, [forall(inchange_cas(N, L))]) :-
    controle_inchange(N, L).

:- end_tests(coord_definition).

% ================================================================================================================================
% « X, Y or Z » : la spécification ne tranche pas (voir l'en-tête). Ce qui vaut dans les deux lectures :
%   avec X et l'un de Y, Z la définition est satisfaite ; sans rien, non ; jamais Y ni Z exigé seul ; la suffisante implique l'ancienne.
% ================================================================================================================================

liste_ou('44G321', en, [mot('instrument of torture')], [mot('instrument of execution')], [mot('instrument of punishment')]).
liste_ou('43C39641', fr, [mot(combat), mot(lance)], [mot(behort)], [mot(bouhourd)]).

satisfait(Exige, Unites) :- forall(member(un_de(As), Exige), ( member(A, As), subset(A, Unites) )).

:- begin_tests(coord_liste_ou, [condition(base_disponible), setup(charger_la_base)]).

test(x_et_y_ou_x_et_z_satisfont, [forall(liste_ou(N, L, X, Y, Z))]) :-
    definition_de(N, L, def(_, E, _, _, _)),
    append(X, Y, XY), append(X, Z, XZ),
    assertion(satisfait(E, XY)), assertion(satisfait(E, XZ)), assertion(\+ satisfait(E, [])).
test(ni_y_ni_z_n_est_exige_seul, [forall(liste_ou(N, L, X, Y, Z))]) :-
    definition_de(N, L, def(_, E, _, _, _)),
    append(X, Z, XZ), append(X, Y, XY),
    % satisfaite sans Y, et satisfaite sans Z
    assertion(satisfait(E, XZ)), assertion(satisfait(E, XY)).
test(la_suffisante_implique_l_ancienne, [forall(liste_ou(N, L, _, _, _))]) :-
    lire_avant([N]), once(avant_requete(N, L, S0, _, _, _)),
    suffisante(N, L, S, _, _, _),
    (   S0 = requete(_, _) -> assertion(S = requete(_, _)), ( S =@= S0 -> true ; incluse(L, S, S0, R), assertion(R == oui) )
    ;   assertion(S == aucune) ).
test(behort_et_bouhourd_ne_sont_pas_exiges) :-
    suffisante('43C39641', fr, S, _, _, _),
    assertion(n_implique_pas(fr, S, type(v(z), behort))),
    assertion(n_implique_pas(fr, S, type(v(z), bouhourd))).

:- end_tests(coord_liste_ou).

% ================================================================================================================================
% La requête compilée (R1, R2, R3)
% ================================================================================================================================

% exige(Notation, Langue, Atomes) : chaque atome est impliqué par la suffisante nouvelle
exige('49B24', en, [type(v(z), teacher), type(v(z), pupil)]).
exige('43C743', en, [type(v(z), child), type(v(z), art)]).
exige('43C743', fr, [type(v(z), enfant), type(v(z), art)]).
exige('46B49', en, [type(v(z), import), type(v(z), export)]).
exige('46B49', fr, [type(v(z), importation), type(v(z), exportation)]).
exige('48C9101', en, [type(v(z), poet), type(v(z), muse)]).
exige('49G1', en, [type(v(z), physician), type(v(z), doctor)]).
exige('25I1411', en, [type(v(z), lane), type(v(z), alley)]).
exige('48C5111', en, [type(v(z), workshop), type(v(z), studio), type(v(z), painter)]).
exige('23D623', fr, [type(v(z), avril), type(v(z), mai)]).
exige('71K25', en, [nom(v(z), ['ZIMRI']), type(v(z), king), nom(v(z), ['ISRAEL'])]).
exige('43A343', en, [genre(panorama), genre(cyclorama)]).
exige('43A343', fr, [genre(panorama), genre(cyclorama)]).
exige('48C90111', en, [genre(allegory), genre(emblem)]).       % symbolic representations, allegories and emblems (genre)

% satisfaction(Notation, Langue, X, Y) : deux mots simples, sans lien ni propriété
paire('49B24', en, teacher, pupil).
paire('43C743', en, child, art).
paire('43C743', fr, enfant, art).
paire('46B49', fr, importation, exportation).
paire('48C9101', en, poet, muse).
paire('49G1', en, physician, doctor).
paire('25I1411', en, lane, alley).

:- begin_tests(coord_requete, [condition(base_disponible), setup(charger_la_base)]).

test(la_suffisante_exige_chaque_segment, [forall(exige(N, L, Atomes))]) :-
    suffisante(N, L, S, _, _, _),
    assertion(S = requete(_, _)),
    forall(member(A, Atomes), ( implique(L, S, A) -> true ; format(user_error, "~w ~w : ~q n'implique pas ~q~n", [N, L, S, A]), fail )).
test(la_suffisante_porte_la_note_et_aucune_autre_regle, [forall(exige(N, L, _))]) :-
    suffisante(N, L, _, _, St, Rs), note_coord(Note),
    format(user_error, "coord_requete : ~w ~w : statut ~w, raisons ~q~n", [N, L, St, Rs]),
    assertion(memberchk(Note, Rs)),
    assertion(\+ ( member(renforcee(R), Rs), R \== coordination_de_classe )).
test(la_suffisante_implique_l_ancienne_et_est_plus_forte, [forall(paire(N, L, _, _))]) :-
    lire_avant([N]), once(avant_requete(N, L, S0, _, _, _)), suffisante(N, L, S, _, _, _),
    incluse(L, S, S0, R1), assertion(R1 == oui),                 % § 3 : K d30
    incluse_essai(L, S0, S, R2), assertion(R2 = non(_)).         % plus forte : contre-exemple avec le K d'essai
test(les_deux_segments_presents_etablissent, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, S, _, _, _), assertion(etablie(L, S, [X, Y])).
test(un_seul_segment_n_etablit_pas, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, S, _, _, _),
    assertion(\+ etablie(L, S, [X])), assertion(\+ etablie(L, S, [Y])).
test(l_aspect_reste_exige_avec_les_deux_segments) :-             % limite : segments + gabarit
    suffisante('48C5111', en, S, _, _, _),
    assertion(etablie(en, S, [workshop, studio, painter])),
    assertion(\+ etablie(en, S, [workshop, painter])),
    assertion(\+ etablie(en, S, [workshop, studio])).

% R3 : la nécessaire reste l'union
test(la_necessaire_est_satisfaite_par_un_seul_segment, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, _, Ne, _, _),
    assertion(etablie(L, Ne, [X])), assertion(etablie(L, Ne, [Y])).
test(la_necessaire_n_est_pas_satisfaite_sans_segment, [forall(paire(N, L, _, _))]) :-
    suffisante(N, L, _, Ne, _, _), assertion(\+ etablie(L, Ne, [pierre_de_touche])).
test(la_necessaire_equivaut_a_l_ancienne, [forall(exige(N, L, _))]) :-
    lire_avant([N]), once(avant_requete(N, L, _, Ne0, _, _)), suffisante(N, L, _, Ne, _, _),
    (   Ne0 = requete(_, _) -> assertion(Ne = requete(_, _)), assertion(equivalentes(L, Ne, Ne0))
    ;   assertion(Ne == aucune) ).

% disjonction et segment unique : la requête ne change pas et ne porte pas la note
test(disjonction_et_segment_unique_sans_note_ni_changement, [forall(inchange_cas(N, L))]) :-
    lire_avant([N]), once(avant_requete(N, L, S0, Ne0, _, _)), suffisante(N, L, S, Ne, _, Rs),
    assertion(S-Ne =@= S0-Ne0), nombre_de_notes(Rs, K), assertion(K == 0).
test(une_disjonction_reste_etablie_par_un_seul_terme) :-
    suffisante('31A5349', en, S, _, _, _), assertion(etablie(en, S, [moustache])).

:- end_tests(coord_requete).

% ================================================================================================================================
% F-28 R4 : une ligne qui porte la note est au plus etablissable au codage, même famille justifiée
% ================================================================================================================================

avec_ligne(Ligne, But) :-
    setup_call_cleanup(
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          assertz(requetes_index:Ligne), codage:reindexer ),
        But,
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer )).

avec_familles(Fs, But) :-
    findall(F, clause(codage:familles_justifiees(F), true), Avant),
    setup_call_cleanup(
        ( retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees(Fs)) ),
        But,
        ( retractall(codage:familles_justifiees(_)), forall(member(F, Avant), assertz(codage:familles_justifiees(F))) )).

% code_de(+Ligne, +Langue, +Mots, -Statut)
code_de(Ligne, L, Mots, Statut) :-
    Ligne = requete_compilee(N, _, _, _, _, _, _, Fa),
    graphe(L, Mots, G), k_essai(K),
    avec_familles([Fa], avec_ligne(Ligne, coder(L, G, exhaustif, [k(K), normaliser(non)], R))),
    (   memberchk(code(N, S, _, _), R) -> Statut = S ; Statut = aucun_code ).

ligne(N, L, St, Rs, requete_compilee(N, L, Ty, S, Ne, St, Rs, Fa)) :-
    compilation_de(N, L, compilation(N, L, Ty, S, Ne, _, _, Fa)).

:- begin_tests(coord_plafond, [condition(base_disponible), setup(charger_la_base)]).

test(compilee_avec_la_note_donne_etablissable_jamais_etabli, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, _, _, _, Rs), note_coord(Note), assertion(memberchk(Note, Rs)),
    ligne(N, L, compilee, Rs, Ligne),                    % statut forcé à compilee : le plafond ne doit dépendre que de la note
    code_de(Ligne, L, [X, Y], S), assertion(S == etablissable).
test(la_meme_ligne_sans_la_note_donne_etabli, [forall(paire(N, L, X, Y))]) :-   % témoin : la famille est bien justifiée
    suffisante(N, L, _, _, _, Rs), exclude([R]>>(R = renforcee(_)), Rs, Rs1),
    ligne(N, L, compilee, Rs1, Ligne),
    code_de(Ligne, L, [X, Y], S), assertion(S == etabli).
test(la_ligne_telle_que_compilee_n_est_jamais_etablie, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, _, _, St, Rs), ligne(N, L, St, Rs, Ligne),
    code_de(Ligne, L, [X, Y], S), assertion(S \== etabli).
test(un_segment_seul_ne_donne_pas_un_code_etabli_ni_etablissable, [forall(paire(N, L, X, _))]) :-
    suffisante(N, L, _, _, _, Rs), ligne(N, L, compilee, Rs, Ligne),
    code_de(Ligne, L, [X], S), assertion(S \== etabli), assertion(S \== etablissable).
test(un_libelle_a_un_segment_n_est_pas_plafonne) :-               % limite
    suffisante('49E32', en, _, _, compilee, Rs), ligne('49E32', en, compilee, Rs, Ligne),
    code_de(Ligne, en, ['inorganic chemistry'], S), assertion(S == etabli).

:- end_tests(coord_plafond).

% ================================================================================================================================
% Les échantillons à graine
% ================================================================================================================================

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_COORD', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 25122601 ).
taille(N) :- ( getenv('OEDIPAMAAS_N_COORD', T), atom_number(T, N0), integer(N0), N0 > 0 -> N = N0 ; N = 150 ).

jetons(N, L, Js) :-
    once(libelles_lus:partie(N, L, 1, _, _, _, Ph)),
    Ph = [phrase(Ms)|_],
    findall(W, ( member(mot(_, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, W) ), Js).
coordinateur(W) :- memberchk(W, [and, et, or, ou, ',', ';', ':', '&']).

forme_notation(sans_parenthese, N) :- \+ sub_atom(N, _, _, _, '('), \+ lettres_doublees(N).
forme_notation(quelconque, _).
forme_notation(nom_sur_gabarit, N) :- sub_atom(N, _, 1, 0, ')'), \+ sub_atom(N, _, _, _, '(+'), \+ sub_atom(N, _, _, _, '(...)').
lettres_doublees(N) :- atom_codes(N, Cs), append(_, [A, A|_], Cs), code_type(A, upper), !.

% echantillon(+Cle, -Paires) : Cle = Forme-Types ; Paires : N-L à au moins un coordinateur, tirés avec la graine, par langue
echantillon(Forme-Types, Paires) :-
    (   echantillon_memo(Forme, Types, Paires) -> true
    ;   graine(G), taille(T),
        format(user_error, "coord : échantillon ~w ~w, graine ~d, taille ~d par langue (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_COORD)~n", [Forme, Types, G, T]),
        findall(P, ( member(L, [en, fr]), tirer(Forme, Types, L, G, T, Ps), member(P, Ps) ), Paires),
        assertz(echantillon_memo(Forme, Types, Paires))
    ).
tirer(Forme, Types, L, G, T, Ps) :-
    findall(N, ( libelles_lus:partie(N, L, 1, _, _, _, _), forme_notation(Forme, N),
                 jetons(N, L, Js), once(( member(W, Js), coordinateur(W) )) ), Ns0),
    sort(Ns0, Ns), set_random(seed(G)), random_permutation(Ns, Melange),
    prendre(Melange, Types, L, T, Ps).
prendre(_, _, _, 0, []) :- !.
prendre([], _, _, _, []).
prendre([N|Ns], Types, L, T, Ps) :-
    (   definitions:type_libelle(N, Ty), memberchk(Ty, Types) -> Ps = [N-L|Ps1], T1 is T - 1 ; Ps = Ps1, T1 = T ),
    prendre(Ns, Types, L, T1, Ps1).

classes(Ps) :- echantillon(sans_parenthese-[classe, genre], Ps).
preparer_classes(Ps) :- classes(Ps), pairs_keys(Ps, Ns), lire_avant(Ns).

% ================================================================================================================================
% § 3 : scènes, individus, récits, rubriques et notations à nom sur gabarit : inchangés
% ================================================================================================================================

inchangee_requete(N-L) :-
    (   once(avant_requete(N, L, S0, Ne0, _, _))
    ->  suffisante(N, L, S, Ne, _, Rs),
        (   S-Ne =@= S0-Ne0, nombre_de_notes(Rs, 0) -> true
        ;   format(user_error, "coord_inchanges : ~w ~w : avant ~q, après ~q, raisons ~q~n", [N, L, S0-Ne0, S-Ne, Rs]), fail )
    ;   true ).
inchangee_definition(N-L) :-
    (   once(avant_definition(N, L, D0))
    ->  definition_de(N, L, D),
        (   D =@= D0 -> true ; format(user_error, "coord_inchanges : ~w ~w : définition avant ~q, après ~q~n", [N, L, D0, D]), fail )
    ;   true ).

preparer_autres(Cle, Ps) :- echantillon(Cle, Ps), pairs_keys(Ps, Ns), lire_avant(Ns).

:- begin_tests(coord_inchanges, [condition(base_disponible), setup(charger_la_base)]).

test(definitions_des_scenes_individus_recits_rubriques) :-
    preparer_autres(quelconque-[scene, individu, recit, rubrique], Ps),
    assertion(Ps \== []),
    exclude(inchangee_definition, Ps, Faux), assertion(Faux == []).
test(requetes_des_scenes_individus_recits_rubriques) :-
    preparer_autres(quelconque-[scene, individu, recit, rubrique], Ps),
    exclude(inchangee_requete, Ps, Faux), assertion(Faux == []).
test(requetes_des_noms_sur_gabarit) :-                   % la compilation par gabarit ne lit pas la partie propre
    preparer_autres(nom_sur_gabarit-[classe, genre], Ps0),
    include(est_nom_sur_gabarit, Ps0, Ps), assertion(Ps \== []),
    exclude(inchangee_requete, Ps, Faux), assertion(Faux == []).

:- end_tests(coord_inchanges).

est_nom_sur_gabarit(N-_) :-
    \+ libelles_iconclass:gabarit_de_personnes(N),
    sub_atom(N, B, 1, _, '('), !, sub_atom(N, 0, B, _, Racine), atom_concat(Racine, '(...)', G), iconclass:n(G).

% ================================================================================================================================
% § 3 : propriétés métamorphiques sur un échantillon de classes et de genres à coordination
% ================================================================================================================================

% les libellés où une marque facultative ou un « and/or » rendrait la lecture du coordinateur discutable
marque_discutable(N, L) :-
    once(libelles_lus:partie(N, L, 1, _, Net, _, _)), downcase_atom(Net, B),
    member(M, ['and/or', 'et/ou', 'sometimes', 'usually', 'possibly', 'often', 'generally', 'parfois', 'souvent', 'généralement', 'éventuellement', 'e.g', 'p.ex', 'par ex']),
    sub_atom(B, _, _, _, M), !.

a(Js, Liste) :- member(J, Js), memberchk(J, Liste), !.
sans_coordinateur(Js) :- \+ a(Js, [and, et, or, ou, ',', ';', ':', '&']).
disjonction_seule(Js) :- a(Js, [or, ou]), \+ a(Js, [and, et, ',', ';', ':', '&']).
sans_disjonction(Js) :- \+ a(Js, [or, ou]), \+ a(Js, [':']).

% defaut_definition(+N-L, -Defaut)
defaut_definition(N-L, Defaut) :-
    once(avant_definition(N, L, def(T, E0, C0, K0, M0))),
    definition_de(N, L, def(T1, E, C, K, M)),
    jetons(N, L, Js),
    E0 = [un_de(Propres)|Reste],
    (   \+ def(T1, C, K, M) =@= def(T, C0, K0, M0) -> Defaut = autre_champ_change
    ;   \+ forall(member(un_de(O), E0), ( member(un_de(G), E), subset(G, O) )) -> Defaut = n_implique_pas(E0, E)
    ;   \+ forall(member(un_de(O), Reste), ( member(un_de(G), E), msort(G, S), msort(O, S) )) -> Defaut = autre_groupe_perdu(E0, E)
    ;   disjonction_seule(Js), E \== E0 -> Defaut = disjonction_changee(E0, E)
    ;   sans_coordinateur(Js), E \== E0 -> Defaut = segment_unique_change(E0, E)
    ;   sans_disjonction(Js), \+ marque_discutable(N, L),
        member(A, Propres), \+ ( member(un_de([B]), E), msort(B, S2), msort(A, S2) ) -> Defaut = segment_non_exige(A, E0, E)
    ).

% defaut_requete(+N-L, -Defaut, -Forte) : Forte = 1 si la suffisante est strictement plus forte
defaut_requete(N-L, Defaut, Forte) :-
    once(avant_requete(N, L, S0, Ne0, _, _)),
    suffisante(N, L, S, Ne, _, Rs),
    Forte-Defaut = F-D, juger_suffisante(N-L, S0, S, Rs, F, D0), juger_necessaire(L, Ne0, Ne, D0, D).

juger_suffisante(_, aucune, S, _, 0, D) :- !, ( S == aucune -> D = aucun ; D = suffisante_apparue(S) ).
juger_suffisante(_, _, aucune, _, 0, aucun) :- !.          % aucune requête n'implique toute requête
juger_suffisante(N-L, S0, S, Rs, 0, D) :- S =@= S0, !,
    % un libellé sans coordinateur n'a qu'un segment : pas de note. Avec coordinateur, la spécification ne dit rien d'une requête inchangée
    ( jetons(N, L, Js), sans_coordinateur(Js), nombre_de_notes(Rs, K), K > 0 -> D = note_sur_segment_unique ; D = aucun ).
juger_suffisante(_-L, S0, S, Rs, Forte, D) :-
    (   incluse(L, S, S0, R), R == oui
    ->  (   incluse(L, S0, S, R2), R2 == oui
        ->  Forte = 0, D = aucun
        ;   Forte = 1,
            ( note_coord(Note), memberchk(Note, Rs) -> D = aucun ; D = plus_forte_sans_la_note(S0, S, Rs) )
        )
    ;   Forte = 0, ( incluse(L, S, S0, V) -> true ; V = echec ),
        % toujours un défaut (§ 3 : indetermine = échec) ; le nom distingue une cause connue, antérieure à la règle
        ( contradictoire(S) -> D = indetermine_suffisante_contradictoire(S0, S, V) ; D = n_implique_pas_l_ancienne(S0, S, V) )
    ).

% un meme(X, Y) et un distincts(X, Y) dans la même conjonction : la requête ne peut jamais être établie, et inclusion.pl rend indetermine
contradictoire(requete(_, F)) :- conjoints(F, Cs), member(meme(X, Y), Cs), member(distincts(A, B), Cs), ( A-B == X-Y ; A-B == Y-X ), !.
conjoints(et(Fs), Cs) :- !, maplist(conjoints, Fs, Css), append(Css, Cs).
conjoints(ou(_), []) :- !.
conjoints(A, [A]).

juger_necessaire(_, _, _, D0, D0) :- D0 \== aucun, !.
juger_necessaire(_, aucune, Ne, _, D) :- !, ( Ne == aucune -> D = aucun ; D = necessaire_apparue(Ne) ).
juger_necessaire(_, Ne0, aucune, _, necessaire_disparue(Ne0)) :- !.
juger_necessaire(L, Ne0, Ne, _, D) :- ( equivalentes(L, Ne, Ne0) -> D = aucun ; D = necessaire_changee(Ne0, Ne) ).

afficher_defauts(Titre, Ds) :-
    length(Ds, K), format(user_error, "~w : ~d défaut(s)~n", [Titre, K]),
    forall(limit(15, member(D, Ds)), format(user_error, "  ~q~n", [D])).

:- use_module(library(solution_sequences)).

:- begin_tests(coord_metamorphique, [condition(base_disponible), setup(charger_la_base)]).

test(definitions_implication_disjonction_et_segments) :-
    preparer_classes(Ps), assertion(Ps \== []),
    findall(P-D, ( member(P, Ps), P = N-L, once(avant_definition(N, L, _)), defaut_definition(P, D) ), Ds),
    ( Ds == [] -> true ; afficher_defauts(definitions, Ds) ),
    assertion(Ds == []).
test(suffisante_implique_l_ancienne_note_et_necessaire) :-
    preparer_classes(Ps),
    findall(P-D-F, ( member(P, Ps), P = N-L, once(avant_requete(N, L, _, _, _, _)), defaut_requete(P, D, F) ), Rs),
    findall(P-D, ( member(P-D-_, Rs), D \== aucun ), Ds),
    aggregate_all(sum(F), member(_-_-F, Rs), Fortes), length(Rs, Total),
    format(user_error, "coord_metamorphique : ~d lignes comparées, ~d suffisantes strictement plus fortes~n", [Total, Fortes]),
    ( Ds == [] -> true ; afficher_defauts(requetes, Ds) ),
    assertion(Fortes > 0),                                   % non vacueux : la règle est là et la référence est celle d'avant
    assertion(Ds == []).

:- end_tests(coord_metamorphique).

% ================================================================================================================================
% Déterminisme
% ================================================================================================================================

deterministe(N-L) :-
    findall(D, definitions:definition(N, L, D), Ds), Ds = [D1|_], forall(member(D2, Ds), D2 =@= D1),
    compilation_de(N, L, C1), abolish_all_tables, compilation_de(N, L, C2), C1 =@= C2.

:- begin_tests(coord_determinisme, [condition(base_disponible), setup(charger_la_base)]).

test(cas_explicites, [forall(conj(N, L, _, _))]) :- assertion(deterministe(N-L)).
test(echantillon) :-
    preparer_classes(Ps),
    include([N-L]>>once(avant_definition(N, L, _)), Ps, Qs0), length(Qs0, K),
    ( K > 40 -> length(Qs, 40), append(Qs, _, Qs0) ; Qs = Qs0 ),
    exclude(deterministe, Qs, Faux), assertion(Faux == []).

:- end_tests(coord_determinisme).
