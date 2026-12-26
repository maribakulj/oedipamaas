/*  Une coordination « and » / « et » d'un libellé de classe ou de genre exige ses termes : tests d'acceptation.

    SPÉCIFICATION. SPEC_COORD_CLASSES v0.2 du 25/12 (étude coord_classes_2512), et ses amendements v0.3 (AMENDEMENTS_v03.md, 25/12, après la
    revue ciblée), qui priment la v0.2 là où ils diffèrent.
      R1  coordination conjonctive (chaîne UD conj d'une même tête, coordinateur cc de lemme and, et, &) : un groupe exigé par terme ;
          « X, Y and Z » exige X, Y et Z.
      R2  coordination disjonctive (or, ou, and/or, et/ou) : inchangée ; « X, Y or Z » = X ou Y ou Z.
      R3  abstention : la ligne passe partielle, raison nommée : (a) coordinateurs conjonctif et disjonctif dans une même chaîne, hors and/or
          (portee_coordination_ambigue) ; (b) coordination sous un marqueur d'exception ou de comparaison : than, except, but, que, sauf,
          excepté, hormis, et « à part » (A5) (coordination_sous_exception) ; (c) « X and Y » entrée lexicale composée de la ressource
          chargée (coordination_figee ; A5 : l'exemple « flint and steel » est retiré, la règle reste celle de la ressource).
      R4  juxtaposition sans coordinateur (virgule, point-virgule, apposition) : inchangée.
      R5  une ligne compilee dont la suffisante change reste compilee avec la note renforcee(coordination_de_classe), plafond etablissable
          (F-28, docs/RENFORCEMENT_SUFFISANTE.md) ; une ligne partielle le reste : aucune ligne ne gagne compilee.
      R6  nécessaire inchangée (union des termes) ; pour un genre, nécessaire et suffisante deviennent deux termes distincts.
      R7  typage K : typage/adaptateur_iconclass.pl produit exactement le même résultat qu'avant.
      A1  une ligne dont la suffisante mêle des segments juxtaposés ou un sous-segment rattaché sous un conjoint à une coordination
          conjonctive ne garde pas compilee : partielle, raison coordination_incomplete ; la lecture conjonctive est celle du libellé.
      A2  un coordinateur conjonctif (and, et, &, jeton du segment) sans chaîne conj qui couvre ses deux côtés : partielle, raison
          coordination_non_analysee.
      A3  les régions marquées par une fréquence ou une possibilité (limite_necessaire, F-5 a) sont hors domaine : leur coordination ne
          change pas.
      A4  les aspects d'un genre à gabarit sont hors domaine : inchangés (lu ici, d'après le contrat de la tâche : 48C30 reste inchangé).
      A6  aucune note sur une ligne non_prise_en_charge.      A7  pas de marqueur coordination_de_classe/2 dans Contraintes.
    Compléments du 26/12 (AMENDEMENTS_v03.md, après REVUE_v03.md) :
      A11 un genre dont la définition a des unités hors des termes coordonnés (aspects de gabarit, parenthèses, héritage) est
          entièrement hors domaine : ligne inchangée, ni conjonction ni note (48C30, 48C90111 ; contre-exemple N9).
      A12 un segment retiré d'une chaîne par A3 est traité comme juxtaposé, quel que soit son rattachement UD :
          sanctuaire ou (Deucalion et Pyrrha) (91E73 fr).
      A13 « X and sometimes Y » (coordinateur conjonctif dont un conjoint est sous une marque de fréquence ou de possibilité) :
          partielle, raison coordination_sous_frequence (retrait seulement). Marques : les tables de F-5 a.
      A14 le montage A2 anglais « punct_verbe » sortait du domaine (lu en scène) : corrigé.
        A16 une chaîne qui porte plusieurs coordinateurs conjonctifs est une juxtaposition de coordinations : chaque coordinateur ferme un
          groupe, la virgule qui suit un groupe fermé sépare deux alternatives (« father and child, man and child » = ou([et([father, child]),
          et([man, child])])), quel que soit le rattachement UD ; partielle selon A1. R1 ne vaut que pour une liste à un seul coordinateur,
          placé avant son dernier terme.
    § 1 domaine : classe et genre, partie propre ; le reste (contexte avant « : », parenthèses, marques de fréquence, facultatif, gabarits,
          scènes, individus, récits, rubriques) ne change pas. § 4 : toute suffisante changée implique l'ancienne (inclusion.pl, K d30) ;
          indetermine est signalé ligne par ligne ; une suffisante devenue insatisfaisable est sûre mais signalée comme défaut antérieur.
    Les attendus viennent de ces documents, des libellés et de leur analyse UD (libelles_lus, entrée que le changement ne touche pas), jamais
    du code testé.

    L'ANCIENNE VALEUR (« avant »).
      - Définitions : definitions_index.pl compilé AVANT le changement, lu comme des termes, jamais chargé comme module. OEDIPAMAAS_BASE donne
        la base ; OEDIPAMAAS_BASE_AVANT (défaut : la même) donne le dossier de cet index quand la base a été reconstruite avec le code nouveau.
        Le groupe coord_reference échoue s'il n'est pas d'avant.
      - Requêtes, statuts et raisons : compiler/3 du code d'AVANT, exécuté dans un sous-processus (aide_coord_classes.pl). Le code d'avant est
        OEDIPAMAAS_CODE_AVANT (un dossier qui contient oedipamaas/), sinon « git archive 7148226b oedipamaas » du dépôt. L'index
        requetes_index.pl ne convient pas : ses statuts viennent aussi des étapes d'ensemble (divergence_des_langues, ...), que compiler/3
        n'applique pas. Les statuts après les étapes d'ensemble relèvent de la mesure (§ 5), pas de ces tests.

    REGISTRE. Le registre de production reste vide jusqu'à la revue : les tests injectent une règle d'essai coordination_de_classe (ajoutée
    seulement si elle n'y est pas, retirée ensuite).

    SANS BASE (OEDIPAMAAS_BASE absente ou incomplète) : seuls les tests du registre qui ne compilent rien tournent ; les autres sont sautés,
    avec un avertissement.

    ÉCHANTILLONS. Graine : OEDIPAMAAS_GRAINE_COORD (défaut 25122601 ; les graines 20261225 et 20261226 sont celles des mesures et ne sont pas
    employées). Tailles : OEDIPAMAAS_N_COORD (libellés réels tirés, par langue, défaut 150), OEDIPAMAAS_N_SYNTH (lectures synthétiques, défaut
    60). Graine et tailles sont écrites sur la sortie d'erreur.

    NON TRANCHÉ PAR LA SPÉCIFICATION, DONC SANS ATTENDU : la suffisante d'une ligne qui s'abstient (R3, A1, A2), hors « elle implique
    l'ancienne » et la forme d'A12 ; A13 pour un segment retiré qu'UD rattache par conj à la chaîne (91E73 fr : A12 le dit juxtaposé) ;
    après A12, l'exigence conjointe des termes restants quand le coordinateur est parti avec le segment retiré (« horse, lion and
    sometimes eagle » : le cheval seul) ; la definitions:definition/3 des notations à nom sur gabarit ; un marqueur de (b) qui porte sur une disjonction ; les mots
    de possibilité absents des tables de F-5 a (maybe, perhaps, possibly : 11P117 en, 73A36 en, 92L122 en) ; la note sur une ligne partielle ;
    une chaîne conj qui couvre les deux côtés d'un « et » que l'analyse n'étiquette pas cc.

    GROUPES (préfixe coord_) : registre, registre_compile ; reference ; definition (R1, R2, R4, § 1) ; disjonction (R2) ; requete (R1, R5, R6) ;
    genre (R6) ; hors_termes (A11) ; retire (A12) ; sous_frequence (A13) ; juxtaposition (A16) ; abstention (R3, A1, A2, A5) ; synthetique (R1 à R4, A5, lectures écrites par le test, générateur) ; incomplete (A1,
    générateur) ; non_analysee (A2, générateur) ; frequence (A3, générateur) ; gabarit_de_genre (A4) ; balayage (A1, A2, A6, A7, exhaustif
    sur les classes et genres à « and » / « et » / « & ») ; forme (R1, R5, exhaustif) ; plafond (R5, F-28 R4) ; 11l61 (§ 4) ; inchanges
    (§ 1) ; metamorphique (R3, R4, R5, R6, § 4) ; typage (R7) ; determinisme.  */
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
:- use_module(library(assoc)).
:- use_module(library(aggregate)).
:- use_module(library(solution_sequences)).
:- use_module(library(prolog_wrap)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- encoding(utf8).

:- dynamic base_chargee/0, avant_definition/3, avant_requete/6, avant_lu/1, avant_compile/1, echantillon_memo/3, synth_injecte/7,
           essai_ajoute/1, typage_memo/1, code_avant_memo/1, dossier_temporaire/1.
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
    directory_file_path(A, 'definitions_index.pl', Df), exists_file(Df), !.

:- initialization(avertir).
avertir :-
    (   base_disponible -> true
    ;   format(user_error, "AVERTISSEMENT test_coord_classes_spec : base absente ou incomplète (OEDIPAMAAS_BASE : iconclass, wordnet, ressources, libelles_lus, definitions_index.pl) ; les tests sur libellés sont SAUTÉS.~n", [])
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

% --- Le registre d'essai ----------------------------------------------------------------------------------------------

regle_d_essai(renforcement:regle_de_renforcement(coordination_de_classe, 'docs/RENFORCEMENT_SUFFISANTE.md', 'revue d''essai du test')).

injecter_registre :-
    (   renforcement:regle_de_renforcement(coordination_de_classe, _, _) -> true
    ;   regle_d_essai(R), assertz(R, Ref), assertz(essai_ajoute(Ref))
    ).
retirer_registre :- forall(retract(essai_ajoute(Ref)), erase(Ref)).

preparer_la_base :- charger_la_base, injecter_registre, lire_les_cas.
% les anciennes valeurs de tous les cas écrits, lues en une passe (les index sont gros)
lire_les_cas :-
    findall(N, ( conj(N, _, _, _) ; inchange_cas(N, _, _) ; liste_ou(N, _, _, _, _) ; exige(N, _, _) ; paire(N, _, _, _)
               ; genre_coord(N, _, _) ; abstention(N, _, _) ; sans_abstention(N, _)
               ; frequence_entiere(N, _) ; non_exige_sous_frequence(N, _, _) ; aspect_de(N, _, _)
               ; sous_frequence_reelle(N, _)
               ; memberchk(N, ['43A343', '43C743', '49E32', '11L61', '91E73']) ), Ns),
    lire_avant(Ns).

% un registre SANS la règle de coordination, pour la durée du but ; l'état d'avant est restauré
:- meta_predicate sans_la_regle(0).
sans_la_regle(But) :-
    findall(renforcement:regle_de_renforcement(coordination_de_classe, P, V),
            clause(renforcement:regle_de_renforcement(coordination_de_classe, P, V), true), Avant),
    setup_call_cleanup(
        retractall(renforcement:regle_de_renforcement(coordination_de_classe, _, _)),
        But,
        forall(member(F, Avant), assertz(F))).

% --- Le code d'avant et l'ancienne valeur -----------------------------------------------------------------------------

racine(R) :- source_file(racine(_), F), file_directory_name(F, D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

code_avant(Dir) :-
    (   getenv('OEDIPAMAAS_CODE_AVANT', Dir), Dir \== '' -> true
    ;   code_avant_memo(Dir) -> true
    ;   racine(R), tmp_file(coord_code_avant, Dir), make_directory(Dir), assertz(dossier_temporaire(Dir)),
        atom_concat(Dir, '/avant.tar', Tar),
        process_create(path(git), ['-C', R, archive, '-o', Tar, '7148226b', 'oedipamaas'], []),
        process_create(path(tar), ['-xf', Tar, '-C', Dir], []),
        assertz(code_avant_memo(Dir))
    ).
:- at_halt(( forall(user:dossier_temporaire(D), delete_directory_and_contents(D)) )).

% aide(+Arguments, -Pid) : le script d'aide, en sous-processus
aide(Args, Pid) :-
    racine(R), atom_concat(R, '/tests/plunit/aide_coord_classes.pl', Aide),
    process_create(path(swipl), [Aide|Args], [process(Pid), stdout(null)]).

lire_resultat(F, T) :- setup_call_cleanup(open(F, read, S, [type(binary)]), fast_read(S, T), close(S)).

% définitions d'avant : une passe sur l'index, pour les notations demandées
lire_definitions_avant(Ns0) :-
    sort(Ns0, Ns), exclude(avant_lu, Ns, Manquantes),
    (   Manquantes == [] -> true
    ;   findall(N-t, member(N, Manquantes), Paires), list_to_assoc(Paires, A),
        dossier_avant(D),
        directory_file_path(D, 'definitions_index.pl', Df),
        setup_call_cleanup(open(Df, read, S, [encoding(utf8)]), lire_(S, A), close(S)),
        forall(member(N, Manquantes), assertz(avant_lu(N)))
    ).
lire_(S, A) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = definition(N, L, D), get_assoc(N, A, _) -> assertz(avant_definition(N, L, D)) ; true ),
        lire_(S, A) ).

% requêtes d'avant : le compiler/3 du code d'avant, pour chaque langue dont la partie propre est lue
compiler_avant(Ns0) :-
    sort(Ns0, Ns), exclude(avant_compile, Ns, Manquantes),
    (   Manquantes == [] -> true
    ;   charger_la_base,
        findall(N-L, ( member(N, Manquantes), member(L, [en, fr]), once(libelles_lus:partie(N, L, 1, _, _, _, _)) ), Paires),
        code_avant(Code), getenv('OEDIPAMAAS_BASE', Base),
        tmp_file(coord_paires, FP), tmp_file(coord_avant, FS),
        setup_call_cleanup(open(FP, write, W, [type(binary)]), fast_write(W, Paires), close(W)),
        aide([Code, Base, FP, FS, compiler], Pid), process_wait(Pid, St),
        ( St == exit(0) -> true ; throw(error(compilation_d_avant_en_echec(St), _)) ),
        lire_resultat(FS, Compilations),
        forall(member(compilation(N, L, _, S, Ne, Statut, Rs, _), Compilations), assertz(avant_requete(N, L, S, Ne, Statut, Rs))),
        delete_file(FP), delete_file(FS),
        forall(member(N, Manquantes), assertz(avant_compile(N)))
    ).

lire_avant(Ns) :- lire_definitions_avant(Ns), compiler_avant(Ns).

avant(N, L, S, Ne, St, Rs) :- compiler_avant([N]), once(avant_requete(N, L, S, Ne, St, Rs)).
avant_def(N, L, D) :- lire_definitions_avant([N]), once(avant_definition(N, L, D)).

% --- Les valeurs courantes (le code testé) : un échec ou une exception n'est jamais avalé -----------------------------

definition_de(N, L, D) :-
    (   definitions:definition(N, L, D0) -> D = D0 ; throw(error(definition_echoue(N, L), _)) ).
compilation_de(N, L, C) :-
    (   requetes_iconclass:compiler(N, L, C0) -> C = C0 ; throw(error(compiler_echoue(N, L), _)) ).
suffisante(N, L, S, Ne, St, Rs) :- compilation_de(N, L, compilation(N, L, _, S, Ne, St, Rs, _)).

note_coord(renforcee(coordination_de_classe)).
porte_la_note(Rs) :- note_coord(N), memberchk(N, Rs).
nombre_de_notes(Rs, K) :- aggregate_all(count, ( member(R, Rs), R = renforcee(_) ), K).

% les raisons de retrait : R3 (a, b, c), A1, A2, A13
raisons_de_retrait([portee_coordination_ambigue, coordination_sous_exception, coordination_figee,
                    coordination_incomplete, coordination_non_analysee, coordination_sous_frequence]).
raison_nommee(Nom, Rs) :- member(R, Rs), nonvar(R), functor(R, Nom, _), !.
une_raison_de_retrait(Rs) :- raisons_de_retrait(Ns), member(Nom, Ns), raison_nommee(Nom, Rs), !.

% --- K d30 (l'inclusion, § 4) et le K d'essai (satisfaction, codage) --------------------------------------------------

k_d30(K) :- oedipamaas:choisir_k(o{k: historique, k_convention: d30}, KInfo), get_dict(module, KInfo, K).
k_essai(K) :- k04(connaissances_essai, [en, fr], K).

incluse(L, Q1, Q2, R) :- k_d30(K), once(inclusion:inclusion(K, aucune, Q1, Q2, [langue_requete(L)], R0)), R = R0.
% incluse_essai/4 : le K d'essai, où chaque mot est son propre type : les cas écrits à la main portent sur la FORME logique, sans synonymie
% (physician / doctor sont un même synset de WordNet). Le § 4 (implique l'ancienne) reste jugé avec K d30.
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
% Le registre (R5 ; F-28 R2, R3) : le premier groupe tourne sans base
% ================================================================================================================================

:- begin_tests(coord_registre, [setup(injecter_registre), cleanup(retirer_registre)]).

% § 3 : « document de preuve à écrire par l'implémenteur »
test(le_document_de_preuve_existe) :-
    racine(R), directory_file_path(R, 'docs/preuves/COORDINATION_DE_CLASSE.md', F), assertion(exists_file(F)).
test(le_registre_d_essai_est_bien_forme) :- renforcement:controler_registre.
test(la_note_est_acceptee_avec_la_regle) :- note_coord(N), renforcement:controler_raisons([N]).
test(un_nom_voisin_reste_hors_registre, [error(renforcement(regle_hors_registre(coordination_de_classes)), _)]) :-
    renforcement:controler_raisons([renforcee(coordination_de_classes)]).
test(la_note_ne_rend_pas_la_compilation_partielle) :-          % R1 de F-28
    note_coord(N), renforcement:note_de_compilation(N).

:- end_tests(coord_registre).

% sans la règle : une ligne renforcée ne passe jamais en silence (ni compilee sans note, ni note acceptée)
compile_et_controle(N, L, Verdict) :-
    catch(( abolish_all_tables, compilation_de(N, L, C), renforcement:controler_compilations([C]), Verdict = accepte(C) ),
          error(renforcement(regle_hors_registre(R)), _), Verdict = refuse(R)).

:- begin_tests(coord_registre_compile, [condition(base_disponible), setup(charger_la_base)]).

test(sans_la_regle_une_ligne_renforcee_est_refusee) :-
    sans_la_regle(compile_et_controle('43C743', en, V)),
    assertion(V = refuse(coordination_de_classe)).
test(sans_la_regle_une_ligne_non_touchee_passe) :-                % limite
    sans_la_regle(compile_et_controle('49E32', en, V)),
    assertion(V = accepte(_)).

:- end_tests(coord_registre_compile).

% ================================================================================================================================
% La référence « avant » est bien celle d'avant (sinon toutes les comparaisons seraient vides)
% ================================================================================================================================

:- begin_tests(coord_reference, [condition(base_disponible)]).

test(les_index_de_reference_lisent_encore_la_classe_comme_l_une_de_ses_tetes) :-
    avant_def('49B24', en, def(classe, E1, _, _, _)), assertion(E1 == [un_de([[mot(teacher)], [mot(pupil)]])]),
    avant_def('43C743', en, def(classe, E2, _, _, _)), assertion(E2 == [un_de([[mot(child)], [mot(art)]])]).

:- end_tests(coord_reference).

% ================================================================================================================================
% definitions:definition/3 (R1, R2, R4, § 1)
% ================================================================================================================================

% conj(Notation, Langue, Type, K) : le libellé coordonne K termes par « and » / « et » (analyse UD : chaîne conj, cc and / et) ; avant, la partie
% propre était un groupe de K alternatives (témoin) : chacune devient un groupe exigé, les autres groupes ne changent pas.
conj('49B24', en, classe, 2).           % teacher and pupil
conj('43C743', en, classe, 2).          % child and art
conj('43C743', fr, classe, 2).          % l'enfant et l'art
conj('46B49', en, classe, 2).           % import and export
conj('46B49', fr, classe, 2).           % importation et exportation
conj('42D', fr, classe, 2).             % fiançailles et mariage
conj('48C9101', en, classe, 2).         % the poet and his muse
conj('25G49', fr, classe, 2).           % fleurs et plantes artificielles
conj('23A3', fr, classe, 3).            % le passé, le présent et le future : X, Y and Z
conj('23D623', fr, classe, 2).          % avril et mai (+ parenthèse inchangée)
conj('11P3152', en, classe, 2).         % monks and nuns
conj('23R', en, classe, 2).             % day and night
conj('23R', fr, classe, 2).
conj('25A15', en, classe, 2).           % latitude and longitude
conj('25A15', fr, classe, 2).
conj('25G4', en, classe, 2).            % plants and herbs
conj('25G4', fr, classe, 2).
conj('11T', en, classe, 2).             % hell and purgatory
conj('11T', fr, classe, 2).             % Enfer et Purgatoire
conj('11B22', en, genre, 3).            % representation of the Trinity: hand, cross and dove
conj('11B23', en, genre, 3).            % representation of the Trinity: hand, chalice and dove

% inchange_cas(Notation, Langue, Motif)
inchange_cas('41C19', en, disjonction).              % insatiable hunger or thirst
inchange_cas('41C19', fr, disjonction).
inchange_cas('31A5349', en, disjonction).            % false beard or moustache
inchange_cas('31A5349', fr, disjonction).
inchange_cas('43C78621', fr, disjonction).           % cuisinière ou four (+ gabarit)
inchange_cas('44G321', en, liste_ou).                % instruments of torture, execution or punishment
inchange_cas('44G321', fr, liste_ou).
inchange_cas('43C39641', fr, liste_ou).              % combat à la lance, behort ou bouhourd
inchange_cas('45B54', en, et_ou).                    % meeting of soldiers and/or officers
inchange_cas('23M11', en, et_ou).                    % flowers and/or fruits (genre)
inchange_cas('49G1', en, juxtaposition).             % physician, doctor
inchange_cas('25I1411', en, juxtaposition).          % lane, alley
inchange_cas('48C5111', en, juxtaposition).          % workshop, studio : chaîne conj SANS cc
inchange_cas('46C381', en, juxtaposition).           % structures, buildings (+ gabarit « airfield, airport »)
inchange_cas('71K25', en, apposition).               % story of Zimri, king of Israel
inchange_cas('71K25', fr, apposition).
inchange_cas('43A343', en, apposition).              % panorama, cyclorama (genre)
inchange_cas('43A343', fr, apposition).
inchange_cas('12I12', en, juxtaposition).            % Allah (supreme being, creator, etc.
inchange_cas('49E32', en, un_segment).               % inorganic chemistry
inchange_cas('49E32', fr, un_segment).
inchange_cas('25I1411', fr, un_segment).             % ruelle
inchange_cas('11C13', en, parentheses).              % tetragram (in Roman or Hebrew script)
inchange_cas('11C13', fr, parentheses).
inchange_cas('11D353', fr, parentheses).             % (avec la tête couronnée et ...)
inchange_cas('94L3331', en, frequence).              % Hercules in Hades, sometimes with Minerva and Mercury
inchange_cas('94L3331', fr, frequence).
inchange_cas('11G186(URIEL)', en, contexte).         % other archangels than Michael, Gabriel and Raphael: Uriel
inchange_cas('45C15(BOW AND ARROW)', en, gabarit).   % archer's weapons: bow and arrow
inchange_cas('84(ONE THOUSAND AND ONE NIGHTS)', en, gabarit).
inchange_cas('48C30', en, gabarit_de_genre).         % A4 : symbolic representations, allegories and emblems ~ applied arts
inchange_cas('48C30', fr, gabarit_de_genre).
inchange_cas('48C90111', en, gabarit_de_genre).      % A4 : ~ heroic poetry
inchange_cas('48C90111', fr, gabarit_de_genre).

groupe_trie(un_de(As0), un_de(As)) :- sort(As0, As).
groupes_tries(Gs0, Gs) :- maplist(groupe_trie, Gs0, Gs1), msort(Gs1, Gs).

% groupes attendus : un groupe par alternative de l'ancien premier groupe, le reste inchangé
attendus([un_de(As)|Reste], Attendus) :- findall(un_de([A]), member(A, As), Gs), append(Gs, Reste, Attendus).

controle_conj(N, L, Type, K) :-
    avant_def(N, L, def(Type, E0, Comp, Contr, Ms)),
    E0 = [un_de(As)|_], length(As, Na), assertion(Na == K),        % témoin : les K termes sont ceux d'avant
    definition_de(N, L, def(Type1, E, Comp1, Contr1, Ms1)),
    attendus(E0, V0), groupes_tries(V0, V), groupes_tries(E, Obtenus),
    assertion(Obtenus == V),
    assertion(Type1-Comp1-Contr1-Ms1 =@= Type-Comp-Contr-Ms).

% une notation sans définition avant n'en a pas davantage après
controle_inchange(N, L) :-
    (   avant_def(N, L, D0) -> definition_de(N, L, D), assertion(D =@= D0)
    ;   assertion(\+ definitions:definition(N, L, _)) ).

:- begin_tests(coord_definition, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(coordination_conjonctive_un_groupe_exige_par_terme, [forall(conj(N, L, T, K))]) :- controle_conj(N, L, T, K).
% négatif : aucun groupe ne propose plus deux termes en alternative
test(aucun_groupe_ne_reunit_deux_termes, [forall(conj(N, L, _, _))]) :-
    avant_def(N, L, def(_, [un_de(Termes)|_], _, _, _)),
    definition_de(N, L, def(_, E, _, _, _)),
    forall(member(un_de(As), E),
           assertion(\+ ( member(T1, Termes), member(T2, Termes), T1 \== T2, memberchk(T1, As), memberchk(T2, As) ))).
% disjonction, juxtaposition, un segment, parenthèses, fréquence, contexte, gabarit : définition inchangée
% (les notations à nom sur gabarit ne sont jugées que sur la requête : leur compilation ne lit pas la partie propre, et la spécification ne
% dit pas si leur definitions:definition/3 est du domaine)
test(hors_coordination_conjonctive_inchange, [forall(( inchange_cas(N, L, Motif), Motif \== gabarit ))]) :- controle_inchange(N, L).

:- end_tests(coord_definition).

% ================================================================================================================================
% R2 : « X, Y or Z » = X ou Y ou Z
% ================================================================================================================================

% liste_ou(Notation, Langue, X, Y, Z) : les unités de chacune des trois alternatives du libellé
liste_ou('44G321', en, [mot('instrument of torture')], [mot('instrument of execution')], [mot('instrument of punishment')]).
liste_ou('44G321', fr, [mot(instrument), mot(torture)], [mot('exécution')], [mot(punition)]).
liste_ou('43C39641', fr, [mot(combat), mot(lance)], [mot(behort)], [mot(bouhourd)]).

satisfait(Exige, Unites) :- forall(member(un_de(As), Exige), ( member(A, As), subset(A, Unites) )).

:- begin_tests(coord_disjonction, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(chacun_des_trois_termes_suffit, [forall(liste_ou(N, L, X, Y, Z))]) :-
    definition_de(N, L, def(_, E, _, _, _)),
    assertion(satisfait(E, X)), assertion(satisfait(E, Y)), assertion(satisfait(E, Z)).
test(aucun_terme_ne_suffit_pas, [forall(liste_ou(N, L, _, _, _))]) :-
    definition_de(N, L, def(_, E, _, _, _)), assertion(\+ satisfait(E, [mot(pierre_de_touche)])).
test(la_requete_compilee_est_inchangee, [forall(liste_ou(N, L, _, _, _))]) :-
    avant(N, L, S0, Ne0, St0, _), suffisante(N, L, S, Ne, St, Rs),
    assertion(S-Ne =@= S0-Ne0), assertion(St == St0), nombre_de_notes(Rs, K), assertion(K == 0).
test(behort_seul_et_bouhourd_seul_etablissent) :-
    suffisante('43C39641', fr, S, _, _, _),
    assertion(etablie(fr, S, [behort])), assertion(etablie(fr, S, [bouhourd])),
    assertion(n_implique_pas(fr, S, type(v(z), behort))).

:- end_tests(coord_disjonction).

% ================================================================================================================================
% La requête compilée (R1, R5, R6)
% ================================================================================================================================

% exige(Notation, Langue, Atomes) : chaque atome est impliqué par la suffisante nouvelle
exige('49B24', en, [type(v(z), teacher), type(v(z), pupil)]).
exige('43C743', en, [type(v(z), child), type(v(z), art)]).
exige('43C743', fr, [type(v(z), enfant), type(v(z), art)]).
exige('46B49', en, [type(v(z), import), type(v(z), export)]).
exige('46B49', fr, [type(v(z), importation), type(v(z), exportation)]).
exige('48C9101', en, [type(v(z), poet), type(v(z), muse)]).
exige('25G49', fr, [type(v(z), fleur), type(v(z), plante)]).
exige('23A3', fr, [type(v(z), 'passé'), type(v(z), 'présent'), type(v(z), futur)]).
exige('23D623', fr, [type(v(z), avril), type(v(z), mai)]).
exige('11P3152', en, [type(v(z), monk), type(v(z), nun)]).
exige('23R', en, [type(v(z), day), type(v(z), night)]).
exige('23R', fr, [type(v(z), jour), type(v(z), nuit)]).
exige('25A15', en, [type(v(z), latitude), type(v(z), longitude)]).
exige('25A15', fr, [type(v(z), latitude), type(v(z), longitude)]).
exige('25G4', en, [type(v(z), plant), type(v(z), herb)]).
exige('25G4', fr, [type(v(z), plante), type(v(z), herbe)]).
exige('11T', en, [type(v(z), hell), type(v(z), purgatory)]).
exige('11T', fr, [type(v(z), enfer), nom(v(z), ['PURGATOIRE'])]).
exige('11B22', en, [genre(hand), genre(cross), genre(dove)]).
exige('11B23', en, [genre(hand), genre(chalice), genre(dove)]).

% paire(Notation, Langue, X, Y) : deux mots simples, sans lien ni propriété ; lignes compilee avant le changement
paire('43C743', en, child, art).
paire('43C743', fr, enfant, art).
paire('46B49', en, import, export).
paire('46B49', fr, importation, exportation).
paire('11P3152', en, monk, nun).
paire('23R', en, day, night).
paire('23R', fr, jour, nuit).
paire('25A15', en, latitude, longitude).
paire('25G4', en, plant, herb).
paire('25G4', fr, plante, herbe).

:- begin_tests(coord_requete, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(la_suffisante_exige_chaque_terme, [forall(exige(N, L, Atomes))]) :-
    suffisante(N, L, S, _, _, _),
    assertion(S = requete(_, _)),
    forall(member(A, Atomes), ( implique(L, S, A) -> true ; format(user_error, "~w ~w : ~q n'implique pas ~q~n", [N, L, S, A]), fail )).
% R5 : une ligne compilee le reste et porte la note ; une ligne partielle le reste
test(statut_et_note, [forall(exige(N, L, _))]) :-
    avant(N, L, _, _, St0, _), suffisante(N, L, _, _, St, Rs),
    format(user_error, "coord_requete : ~w ~w : statut ~w -> ~w, raisons ~q~n", [N, L, St0, St, Rs]),
    (   St0 == compilee -> assertion(St == compilee), assertion(porte_la_note(Rs))
    ;   assertion(St \== compilee) ),
    assertion(\+ ( member(renforcee(R), Rs), R \== coordination_de_classe )),
    assertion(\+ une_raison_de_retrait(Rs)).
test(la_suffisante_implique_l_ancienne_et_est_plus_forte, [forall(paire(N, L, _, _))]) :-
    avant(N, L, S0, _, _, _), suffisante(N, L, S, _, _, _),
    incluse(L, S, S0, R1), assertion(R1 == oui),                 % § 4 : K d30
    incluse_essai(L, S0, S, R2), assertion(R2 = non(_)).         % plus forte : contre-exemple avec le K d'essai
test(les_deux_termes_presents_etablissent, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, S, _, _, _), assertion(etablie(L, S, [X, Y])).
test(un_seul_terme_n_etablit_pas, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, S, _, _, _),
    assertion(\+ etablie(L, S, [X])), assertion(\+ etablie(L, S, [Y])).
test(trois_termes_les_trois_exiges) :-                           % limite : X, Y and Z
    suffisante('23A3', fr, S, _, _, _),
    assertion(etablie(fr, S, ['passé', 'présent', futur])),
    assertion(\+ etablie(fr, S, ['passé', 'présent'])),
    assertion(\+ etablie(fr, S, ['passé', futur])),
    assertion(\+ etablie(fr, S, ['présent', futur])).
test(la_necessaire_est_satisfaite_par_un_seul_terme, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, _, Ne, _, _),
    assertion(etablie(L, Ne, [X])), assertion(etablie(L, Ne, [Y])).
test(la_necessaire_n_est_pas_satisfaite_sans_terme, [forall(paire(N, L, _, _))]) :-
    suffisante(N, L, _, Ne, _, _), assertion(\+ etablie(L, Ne, [pierre_de_touche])).
test(la_necessaire_equivaut_a_l_ancienne, [forall(exige(N, L, _))]) :-
    avant(N, L, _, Ne0, _, _), suffisante(N, L, _, Ne, _, _),
    (   Ne0 = requete(_, _) -> assertion(Ne = requete(_, _)), assertion(equivalentes(L, Ne, Ne0))
    ;   assertion(Ne == aucune) ).
test(sans_coordination_conjonctive_sans_note_ni_changement, [forall(inchange_cas(N, L, _))]) :-
    avant(N, L, S0, Ne0, St0, _), suffisante(N, L, S, Ne, St, Rs),
    assertion(S-Ne =@= S0-Ne0), assertion(St == St0), nombre_de_notes(Rs, K), assertion(K == 0).
test(une_disjonction_reste_etablie_par_un_seul_terme) :-
    suffisante('31A5349', en, S, _, _, _), assertion(etablie(en, S, [moustache])).

:- end_tests(coord_requete).

% ================================================================================================================================
% R6 : pour un genre, nécessaire et suffisante sont deux termes distincts
% ================================================================================================================================

genre_coord('11B22', en, genre(hand)).
genre_coord('11B23', en, genre(chalice)).

:- begin_tests(coord_genre, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(la_necessaire_et_la_suffisante_sont_distinctes, [forall(genre_coord(N, L, _))]) :-
    suffisante(N, L, S, Ne, _, _),
    assertion(S \=@= Ne),
    incluse_essai(L, Ne, S, R), assertion(R = non(_)).           % la nécessaire n'exige pas la coordination
test(la_necessaire_garde_l_union, [forall(genre_coord(N, L, _))]) :-
    avant(N, L, _, Ne0, _, _), suffisante(N, L, _, Ne, _, _), assertion(equivalentes(L, Ne, Ne0)).
test(la_suffisante_implique_la_necessaire, [forall(genre_coord(N, L, _))]) :-
    suffisante(N, L, S, Ne, _, _), incluse_essai(L, S, Ne, R), assertion(R == oui).
test(un_terme_seul_ne_donne_pas_la_suffisante, [forall(genre_coord(N, L, A))]) :-
    suffisante(N, L, S, _, _, _), incluse_essai(L, requete(ref, A), S, R), assertion(R = non(_)).
test(un_genre_juxtapose_ne_change_pas) :-                        % limite : « panorama, cyclorama »
    forall(member(L, [en, fr]),
           ( avant('43A343', L, S0, Ne0, _, _), suffisante('43A343', L, S, Ne, _, _), assertion(S-Ne =@= S0-Ne0) )).

:- end_tests(coord_genre).

% ================================================================================================================================
% R3 : abstention
% ================================================================================================================================

% abstention(Notation, Langue, Raison)
abstention('42A3', en, portee_coordination_ambigue).           % mother and baby or young child
abstention('11P162', fr, portee_coordination_ambigue).         % l'Église ou la Religion ... et l'incroyance (ou et et sous la même tête)
abstention('11G186', en, coordination_sous_exception).         % other archangels than Michael, Gabriel and Raphael
abstention('34B121', en, coordination_figee).                  % cat and mouse (WordNet)
abstention('41C331', en, coordination_figee).                  % cup and saucer
abstention('46B47', en, coordination_figee).                   % profit and loss
abstention('11C16', en, coordination_figee).                   % alpha and omega
abstention('11G186', fr, coordination_sous_exception).         % A5 : autres archanges à part Michel, Gabriel et Raphaël
abstention('11L5', fr, coordination_incomplete).               % A1 : le Droit Canon, l'éthique et les sciences théologiques
abstention('31A4', en, coordination_incomplete).               % A1 : disabilities, deformations and monstrosities; diseases
abstention('45A232', en, coordination_incomplete).             % A1 : peace and prosperity, 'Pax et Abundantia'
abstention('41A5', en, coordination_incomplete).               % A1 : annexes and outbuildings; fencing; gate
abstention('12A73', fr, coordination_non_analysee).            % A2 : mariage et divorce (« et » en punct, sans conj)

% sans_abstention(Notation, Langue) : aucune des trois raisons
sans_abstention('44G321', en).          % « X, Y or Z » : une seule sorte de coordinateur
sans_abstention('43C39641', fr).
sans_abstention('31A5349', en).
sans_abstention('45B54', en).           % and/or : hors (a)
sans_abstention('23M11', en).
sans_abstention('11C2', en).            % or, or, and/or : aucune conjonction
sans_abstention('43C743', en).          % child and art : ni marqueur, ni entrée lexicale
sans_abstention('46B49', en).
sans_abstention('25A15', en).
sans_abstention('23R', en).
sans_abstention('48C5111', en).         % juxtaposition
sans_abstention('12A73', en).           % marriage and divorce : chaîne conj bien formée
sans_abstention('11L5', en).            % Canon Law, ethics, and theological sciences : chaîne complète
sans_abstention('41B2', en).
sans_abstention('41B2', fr).
sans_abstention('73C9', fr).

:- begin_tests(coord_abstention, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(la_ligne_passe_partielle_avec_la_raison_nommee, [forall(abstention(N, L, Raison))]) :-          % R3, A1, A2, A5
    suffisante(N, L, _, _, St, Rs),
    format(user_error, "coord_abstention : ~w ~w : ~w ~q~n", [N, L, St, Rs]),
    assertion(St == partielle), assertion(raison_nommee(Raison, Rs)).
test(les_autres_lignes_n_ont_aucune_raison_de_retrait, [forall(sans_abstention(N, L))]) :-
    suffisante(N, L, _, _, _, Rs), assertion(\+ une_raison_de_retrait(Rs)).
test(une_abstention_n_affaiblit_pas_la_suffisante, [forall(abstention(N, L, _))]) :-
    avant(N, L, S0, _, _, _), suffisante(N, L, S, _, _, _),
    (   S =@= S0 -> true
    ;   assertion(S0 = requete(_, _)), incluse(L, S, S0, R), assertion(R == oui) ).

:- end_tests(coord_abstention).

% ================================================================================================================================
% Lectures synthétiques (R1 à R4) : la lecture de 43C743 (la partie propre) est remplacée, le temps du test, par une phrase et son analyse UD
% écrites ici. C'est la seule façon de couvrir chaque marqueur de la liste fermée, « & », les deux formes « and/or » et le français, que le
% corpus n'offre pas. Hypothèse du montage : le compilateur lit la partie propre dans libelles_lus:partie/7.
% ================================================================================================================================

hote('43C743').

% analyse(+Jetons, -Net, -Phrases) : Jetons = j(Forme, Lemme, UPOS, Tete, Relation) ; les décalages sont calculés, les virgules collées à
% gauche, la barre de « and/or » collée des deux côtés (comme dans les libellés)
analyse(Js, Net, [phrase(Ms)]) :- decaler(Js, debut, 1, 0, Ms, Net0), atom_string(Net, Net0).
decaler([], _, _, _, [], "").
decaler([j(F, Lm, U, H, D)|Js], Avant, I, Pos, [mot(I, F, Lm, U, [], H, D, B, E)|Ms], Net) :-
    ( ( Avant == debut ; Avant == '/' ; F == ',' ; F == '/' ) -> Sep = "", B = Pos ; Sep = " ", B is Pos + 1 ),
    atom_length(F, Len), E is B + Len, I1 is I + 1,
    decaler(Js, F, I1, E, Ms, Reste),
    format(string(Net), "~w~w~s", [Sep, F, Reste]).

% coordination(+Langue, +Liens, +Termes, -Jetons) : « T1 lien2 T2 lien3 T3 ... » ; T1 est la tête, les autres lui sont conj ; lien : et, ou,
% esperluette, et_ou, virgule. Forme UD : le coordinateur est cc du conjoint qu'il précède.
coordination(L, Liens, [T|Ts], Base, Tete, Js) :-
    I is Base + 1,
    Js = [j(T, T, 'NOUN', Tete, root)|Reste],
    suite(L, Liens, Ts, I, I, Reste).
suite(_, [], [], _, _, []).
suite(L, [Lien|Liens], [T|Ts], Racine, Dernier, Js) :-
    lien(L, Lien, Mots), length(Mots, K), Conj is Dernier + K + 1,
    findall(j(F, F, U, Conj, D), member(j0(F, U, D), Mots), Avant),
    append(Avant, [j(T, T, 'NOUN', Racine, conj)|Reste], Js),
    suite(L, Liens, Ts, Racine, Conj, Reste).
lien(en, et, [j0(and, 'CCONJ', cc)]).
lien(fr, et, [j0(et, 'CCONJ', cc)]).
lien(en, ou, [j0(or, 'CCONJ', cc)]).
lien(fr, ou, [j0(ou, 'CCONJ', cc)]).
lien(_, esperluette, [j0('&', 'CCONJ', cc)]).
lien(en, et_ou, [j0(and, 'CCONJ', cc), j0('/', 'PUNCT', punct), j0(or, 'CCONJ', cc)]).
lien(fr, et_ou, [j0(et, 'CCONJ', cc), j0('/', 'PUNCT', punct), j0(ou, 'CCONJ', cc)]).
lien(_, virgule, [j0(',', 'PUNCT', punct)]).

simple(L, Liens, Termes, Js) :- once(coordination(L, Liens, Termes, 0, 0, Js)).

% sous_marqueur(+Langue, +Marqueur, +Termes, -Jetons) : « <en-tête> <marqueur> X and Y » ; la coordination est sous le marqueur
sous_marqueur(en, than, [X, Y], [j(other, other, 'ADJ', 2, amod), j(animals, animal, 'NOUN', 0, root), j(than, than, 'ADP', 4, case),
                                 j(X, X, 'NOUN', 2, nmod), j(and, and, 'CCONJ', 6, cc), j(Y, Y, 'NOUN', 4, conj)]).
sous_marqueur(en, except, [X, Y], [j(animals, animal, 'NOUN', 0, root), j(except, except, 'ADP', 3, case), j(X, X, 'NOUN', 1, nmod),
                                   j(and, and, 'CCONJ', 5, cc), j(Y, Y, 'NOUN', 3, conj)]).
sous_marqueur(en, but, [X, Y], [j(all, all, 'DET', 2, det), j(animals, animal, 'NOUN', 0, root), j(but, but, 'ADP', 4, case),
                                j(X, X, 'NOUN', 2, nmod), j(and, and, 'CCONJ', 6, cc), j(Y, Y, 'NOUN', 4, conj)]).
sous_marqueur(fr, que, [X, Y], [j(autres, autre, 'ADJ', 2, amod), j(animaux, animal, 'NOUN', 0, root), j(que, que, 'SCONJ', 4, mark),
                                j(X, X, 'NOUN', 2, nmod), j(et, et, 'CCONJ', 6, cc), j(Y, Y, 'NOUN', 4, conj)]).
sous_marqueur(fr, Marqueur, [X, Y], [j(animaux, animal, 'NOUN', 0, root), j(Marqueur, Marqueur, 'ADP', 3, case), j(X, X, 'NOUN', 1, nmod),
                                     j(et, et, 'CCONJ', 5, cc), j(Y, Y, 'NOUN', 3, conj)]) :-
    memberchk(Marqueur, [sauf, 'excepté', hormis]).

% A5 : « à part » ; deux analyses, celle de 11G186 fr (« à » case de « part », la liste en apposition de « part ») et « à part » figé
sous_marqueur(fr, 'à part', [X, Y], [j(animaux, animal, 'NOUN', 0, root), j('à', 'à', 'ADP', 3, case), j(part, part, 'NOUN', 1, nmod),
                                     j(X, X, 'NOUN', 3, appos), j(et, et, 'CCONJ', 6, cc), j(Y, Y, 'NOUN', 4, conj)]).
sous_marqueur(fr, 'à part', [X, Y], [j(animaux, animal, 'NOUN', 0, root), j('à', 'à', 'ADP', 4, case), j(part, part, 'NOUN', 2, fixed),
                                     j(X, X, 'NOUN', 1, nmod), j(et, et, 'CCONJ', 6, cc), j(Y, Y, 'NOUN', 4, conj)]).

marqueur(en, than). marqueur(en, except). marqueur(en, but).
marqueur(fr, que). marqueur(fr, sauf). marqueur(fr, 'excepté'). marqueur(fr, hormis). marqueur(fr, 'à part').

% lecture_synthetique(+Langue, +Jetons, :But) : la partie propre de l'hôte est la phrase synthétique pendant But
% lectures_synthetiques(+[Langue-Jetons, ...], :But) : de même pour plusieurs langues à la fois
% lectures_de_parties(+Notation, +Parties, :But) : Parties = partie(Langue, Rang, Genre, Marques, Jetons) ; elles remplacent toutes les
% parties de (Notation, Langue) pendant But
:- meta_predicate lecture_synthetique(+, +, 0), lectures_synthetiques(+, 0), lectures_de_parties(+, +, 0).
lecture_synthetique(L, Js, But) :- lectures_synthetiques([L-Js], But).
lectures_synthetiques(LJs, But) :-
    hote(N),
    findall(partie(L, 1, propre, [], Js), member(L-Js, LJs), Parties),
    lectures_de_parties(N, Parties, But).
lectures_de_parties(N, Parties, But) :-
    parties_lues(Parties, Ps),
    setup_call_cleanup(
        ( forall(member(p(L, R, G, Net, Ms, Ph), Ps), assertz(synth_injecte(N, L, R, G, Net, Ms, Ph))),
          wrap_predicate(libelles_lus:partie(N1, L1, R1, G1, Net1, Ms1, Ph1), coord_synthetique, Reel,
                         (   nonvar(N1), nonvar(L1), user:synth_injecte(N1, L1, _, _, _, _, _)
                         ->  user:synth_injecte(N1, L1, R1, G1, Net1, Ms1, Ph1)
                         ;   Reel )),
          abolish_all_tables ),
        once(But),
        ( unwrap_predicate(libelles_lus:partie/7, coord_synthetique), retractall(synth_injecte(_, _, _, _, _, _, _)), abolish_all_tables )).
parties_lues(Parties, Ps) :-
    findall(p(L, R, G, Net, Ms, Ph), ( member(partie(L, R, G, Ms, Js), Parties), analyse(Js, Net, Ph) ), Ps).

% la valeur d'AVANT de lectures synthétiques, en un seul sous-processus : avant_synthetique(+[cas(Id, N, L, Parties)], -[avant(Id, C, D)])
avant_synthetique(Cas0, Avants) :-
    findall(cas(Id, N, L, Ps), ( member(cas(Id, N, L, Parties), Cas0), parties_lues(Parties, Ps) ), Cas),
    length(Cas, K), assertion(K > 0),
    code_avant(Code), getenv('OEDIPAMAAS_BASE', Base),
    tmp_file(coord_synth_cas, FC), tmp_file(coord_synth_avant, FS),
    setup_call_cleanup(open(FC, write, W, [type(binary)]), fast_write(W, Cas), close(W)),
    aide([Code, Base, FC, FS, synthetique], Pid), process_wait(Pid, St),
    ( St == exit(0) -> true ; throw(error(compilation_synthetique_d_avant_en_echec(St), _)) ),
    lire_resultat(FS, Avants),
    delete_file(FC), delete_file(FS),
    length(Avants, K1), assertion(K1 == K).

termes_de(Js, Termes) :- findall(T, member(j(T, T, 'NOUN', _, _), Js), Termes).

% verifie_exiges(+Langue, +Jetons, +Termes) : un groupe exigé par terme, la suffisante exige chaque terme, aucune raison R3
verifie_exiges(L, Js, Termes) :-
    hote(N),
    lecture_synthetique(L, Js, ( definition_de(N, L, def(_, E, _, _, _)), suffisante(N, L, S, Ne, St, Rs) )),
    forall(member(T, Termes), assertion(memberchk(un_de([[mot(T)]]), E))),
    assertion(\+ ( member(un_de(As), E), member([mot(T1)], As), member([mot(T2)], As), T1 \== T2, memberchk(T1, Termes), memberchk(T2, Termes) )),
    assertion(S = requete(_, _)), assertion(Ne = requete(_, _)),
    forall(member(T, Termes), assertion(implique(L, S, type(v(z), T)))),
    forall(member(T, Termes), assertion(etablie(L, Ne, [T]))),
    assertion(\+ une_raison_de_retrait(Rs)),
    assertion(memberchk(St, [compilee, partielle])),
    ( St == compilee -> assertion(porte_la_note(Rs)) ; true ).

% verifie_union(+Langue, +Jetons, +Termes) : un seul groupe, chaque terme suffit, pas de note, aucune raison R3
verifie_union(L, Js, Termes) :-
    hote(N),
    lecture_synthetique(L, Js, ( definition_de(N, L, def(_, E, _, _, _)), suffisante(N, L, S, _, _, Rs) )),
    assertion(E = [un_de(_)]),
    forall(member(T, Termes), assertion(satisfait(E, [mot(T)]))),
    forall(member(T, Termes), assertion(etablie(L, S, [T]))),
    nombre_de_notes(Rs, K), assertion(K == 0),
    assertion(\+ une_raison_de_retrait(Rs)).

% verifie_abstention(+Langue, +Jetons, +Raison)
verifie_abstention(L, Js, Raison) :-
    hote(N),
    lecture_synthetique(L, Js, suffisante(N, L, _, _, St, Rs)),
    ( St == partielle, raison_nommee(Raison, Rs) -> true ; format(user_error, "synthetique ~w ~q : ~w ~q (attendu ~w)~n", [L, Js, St, Rs, Raison]) ),
    assertion(St == partielle), assertion(raison_nommee(Raison, Rs)).

% des noms simples dont aucune paire ne forme un lemme multimot « X Y » ou « X and Y » (témoin dans le groupe) : le compilateur réunit
% déjà « bird, dog » en « bird dog », à travers la virgule
vocabulaire(en, [horse, lion, eagle, bear, tree, violin, hat, ladder]).
vocabulaire(fr, [chien, cheval, oiseau, arbre, lion, aigle, ours, violon]).

paire_reunie(en, X, Y) :- member(Sep, [' ', ' and ']), atomic_list_concat([X, Sep, Y], W), wordnet:s(_, _, W, _, _, _), !.
paire_reunie(fr, X, Y) :- member(Sep, [' ', ' et ']), atomic_list_concat([X, Sep, Y], W), ressources:wolf(_, W), !.

% l'oracle du test pour (c) : lemme multimot « X and Y » / « X et Y » de la ressource chargée (WordNet, WOLF), casse ignorée
:- dynamic multimot/2, multimots_lus/1.
lemme_multimot(L, W) :- charger_multimots(L), multimot(L, W), !.
charger_multimots(L) :-
    (   multimots_lus(L) -> true
    ;   findall(W, ( lemme_de_la_ressource(L, W0), downcase_atom(W0, W) ), Ws0), sort(Ws0, Ws),
        forall(member(W, Ws), assertz(multimot(L, W))), assertz(multimots_lus(L)) ).
lemme_de_la_ressource(en, W) :- wordnet:s(_, _, W, _, _, _), sub_atom(W, _, _, _, ' and ').
lemme_de_la_ressource(fr, W) :- ressources:wolf(_, W), sub_atom(W, _, _, _, ' et ').
entree_lexicale(L, X, Y) :- ( L == en -> C = ' and ' ; C = ' et ' ), atomic_list_concat([X, C, Y], W), lemme_multimot(L, W).

test_cas_synthetique(en, et).
test_cas_synthetique(fr, et).
test_cas_synthetique(en, esperluette).
test_cas_synthetique(fr, esperluette).

% deux des termes forment une entrée composée de la ressource : le cas relève de R3 c, les générateurs l'écartent
lexicale(L, Termes) :- member(X, Termes), member(Y, Termes), X \== Y, entree_lexicale(L, X, Y), !.

:- begin_tests(coord_synthetique, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(temoin_le_vocabulaire_ne_forme_aucun_mot_compose) :-
    findall(L-X-Y, ( vocabulaire(L, V), member(X, V), member(Y, V), X \== Y, paire_reunie(L, X, Y) ), Ps),
    assertion(Ps == []).
test(temoin_la_lecture_synthetique_est_bien_lue) :-              % sinon le reste du groupe ne prouverait rien
    simple(en, [ou], [dog, horse], Js), hote(N),
    lecture_synthetique(en, Js, definition_de(N, en, def(_, E, _, _, _))),
    assertion(E == [un_de([[mot(dog)], [mot(horse)]])]),
    definition_de(N, en, def(_, E2, _, _, _)), assertion(E2 \== E).           % retirée après

test(et_et_esperluette_exigent_les_deux_termes, [forall(test_cas_synthetique(L, Lien))]) :-
    vocabulaire(L, [X, Y|_]), simple(L, [Lien], [X, Y], Js), verifie_exiges(L, Js, [X, Y]).
test(x_virgule_y_et_z_exige_les_trois, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y, Z|_]), simple(L, [virgule, et], [X, Y, Z], Js), verifie_exiges(L, Js, [X, Y, Z]).
test(x_virgule_y_ou_z_reste_une_union, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y, Z|_]), simple(L, [virgule, ou], [X, Y, Z], Js), verifie_union(L, Js, [X, Y, Z]).
test(et_ou_reste_une_union, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y|_]), simple(L, [et_ou], [X, Y], Js), verifie_union(L, Js, [X, Y]).
test(la_virgule_seule_ne_change_rien, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y, Z|_]), simple(L, [virgule, virgule], [X, Y, Z], Js), verifie_union(L, Js, [X, Y, Z]).
test(et_mele_a_ou_abstient, [forall(( member(L, [en, fr]), member(Liens, [[et, ou], [ou, et]]) ))]) :-
    vocabulaire(L, [X, Y, Z|_]), simple(L, Liens, [X, Y, Z], Js), verifie_abstention(L, Js, portee_coordination_ambigue).
test(sous_marqueur_abstient, [forall(( marqueur(L, M), vocabulaire(L, [X, Y|_]), sous_marqueur(L, M, [X, Y], Js) ))]) :-
    verifie_abstention(L, Js, coordination_sous_exception).
% négatif de A5 : « part » sans « à », « à » sans « part » : aucune abstention pour exception
test(part_sans_a_n_est_pas_un_marqueur) :-
    simple(fr, [et], [part, lion], Js), hote(N), lecture_synthetique(fr, Js, suffisante(N, fr, _, _, _, Rs)),
    assertion(\+ raison_nommee(coordination_sous_exception, Rs)).
test(a_sans_part_n_est_pas_un_marqueur) :-
    Js = [j(chien, chien, 'NOUN', 0, root), j(et, et, 'CCONJ', 3, cc), j(cheval, cheval, 'NOUN', 1, conj),
          j('à', 'à', 'ADP', 5, case), j(table, table, 'NOUN', 3, nmod)],
    hote(N), lecture_synthetique(fr, Js, suffisante(N, fr, _, _, _, Rs)),
    assertion(\+ raison_nommee(coordination_sous_exception, Rs)).
test(entree_lexicale_abstient, [forall(member(L-X-Y, [en-cat-mouse, fr-'échec'-mat]))]) :-
    assertion(entree_lexicale(L, X, Y)),                          % témoin : la ressource a bien l'entrée
    simple(L, [et], [X, Y], Js), verifie_abstention(L, Js, coordination_figee).

% propriété générale : des coordinations tirées au hasard ; la classe attendue vient des règles
tirer_cas(L, Genre, Liens, Termes) :-
    random_member(L, [en, fr]),
    random_member(Genre, [conjonction, conjonction, disjonction, juxtaposition, melange]),
    ( Genre == melange -> K = 3 ; random_between(2, 4, K) ),
    vocabulaire(L, V), random_permutation(V, P), length(Termes, K), append(Termes, _, P),
    M is K - 1,
    liens(Genre, M, Liens).
liens(conjonction, M, Liens) :- random_member(C, [et, et, esperluette]), M1 is M - 1, liens_virgules(M1, Vs), append(Vs, [C], Liens).
liens(disjonction, M, Liens) :- random_member(C, [ou, ou, et_ou]), M1 is M - 1, liens_virgules(M1, Vs), append(Vs, [C], Liens).
liens(juxtaposition, M, Liens) :- liens_virgules(M, Liens).
liens(melange, 2, Liens) :- random_member(Liens, [[et, ou], [ou, et]]).
liens_virgules(M, Vs) :- length(Vs, M), maplist(=(virgule), Vs).


test(coordinations_tirees_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_synthetique : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(c(L, Genre, Liens, Termes), ( between(1, K, _), tirer_cas(L, Genre, Liens, Termes) ), Cas),
    forall(( member(c(L, Genre, Liens, Termes), Cas), \+ lexicale(L, Termes) ),
           ( simple(L, Liens, Termes, Js),
             format(user_error, "  ~w ~w ~w ~w~n", [L, Genre, Liens, Termes]),
             (   Genre == conjonction -> verifie_exiges(L, Js, Termes)
             ;   Genre == melange -> verifie_abstention(L, Js, portee_coordination_ambigue)
             ;   verifie_union(L, Js, Termes) ) )).

:- end_tests(coord_synthetique).

% ================================================================================================================================
% A1 : un terme de la liste hors de la chaîne conj (juxtaposé, ou rattaché sous un conjoint) : partielle, coordination_incomplete ; la
% lecture conjonctive est celle du libellé. CE5 et CE6 de la revue (REVUE_v02.md, Q1.b), plus un générateur.
% Chaque terme est décrit par s(Forme, Separateur, Tete, Relation) : Separateur = debut, virgule, pointvirgule, et, esperluette ; Tete =
% rang du terme dont il dépend (0 = racine). La langue qui n'est pas cassée porte la même liste en chaîne complète (comme CE5 et CE6).
% ================================================================================================================================

construire(L, Specs, Js) :- positions(Specs, 0, Ps), construire_(Specs, L, Ps, 0, Js).
positions([], _, []).
positions([s(_, Sep, _, _)|Ss], P0, [P|Ps]) :- ( Sep == debut -> P is P0 + 1 ; P is P0 + 2 ), positions(Ss, P, Ps).
construire_([], _, _, _, []).
construire_([s(T, Sep, H, Rel)|Ss], L, Ps, K, Js) :-
    K1 is K + 1, nth1(K1, Ps, Pos),
    ( H == 0 -> Tete = 0 ; nth1(H, Ps, Tete) ),
    separateur(L, Sep, Pos, Avant),
    append(Avant, [j(T, T, 'NOUN', Tete, Rel)|Reste], Js),
    construire_(Ss, L, Ps, K1, Reste).
separateur(_, debut, _, []).
separateur(_, virgule, P, [j(',', ',', 'PUNCT', P, punct)]).
separateur(_, pointvirgule, P, [j(';', ';', 'PUNCT', P, punct)]).
separateur(L, Sep, P, [j(F, F, 'CCONJ', P, cc)]) :- coordinateur_conjonctif(L, Sep, F).
coordinateur_conjonctif(en, et, and).
coordinateur_conjonctif(fr, et, et).
coordinateur_conjonctif(_, esperluette, '&').

% chaîne complète : T1 tête, les autres conj ; Coord précède le dernier
chaine_complete(Termes, Coord, Specs) :-
    Termes = [T1|Ts], length(Ts, M),
    findall(s(T, Sep, 1, conj), ( nth1(I, Ts, T), ( I =:= M -> Sep = Coord ; Sep = virgule ) ), Ss),
    Specs = [s(T1, debut, 0, root)|Ss].
% casse(+Type, +Termes, +Coord, +Pos, -Specs, -Hors) : Hors = le terme que la chaîne n'a pas
casse(appos, Termes, Coord, I, Specs, Hors) :-                % CE5 : le I-ième terme en apposition du précédent
    chaine_complete(Termes, Coord, S0), nth1(I, Termes, Hors), I1 is I - 1,
    nth1(I, S0, s(Hors, Sep, _, _), Autres), nth1(I, Specs, s(Hors, Sep, I1, appos), Autres).
casse(hors, [T1, T2|Ts], Coord, _, Specs, T1) :-              % CE6 : le premier terme hors de la chaîne
    Ts \== [], length(Ts, M),
    findall(s(T, Sep, 2, conj), ( nth1(I, Ts, T), ( I =:= M -> Sep = Coord ; Sep = virgule ) ), Ss),
    Specs = [s(T1, debut, 0, root), s(T2, virgule, 0, root)|Ss].
casse(apres, Termes, Coord, _, Specs, Dernier) :-             % 31A4 : « X and Y; Z », Z en parataxe
    append(Debut, [Dernier], Termes), Debut = [_, _|_],
    chaine_complete(Debut, Coord, S0), append(S0, [s(Dernier, pointvirgule, 1, parataxis)], Specs).

autre_langue(en, fr).
autre_langue(fr, en).

% les images qui n'établissent pas la lecture du libellé : chaque terme seul, et toutes les images privées d'un terme
image_incomplete(Termes, [T]) :- member(T, Termes).
image_incomplete(Termes, Mots) :- length(Termes, K), K > 2, select(_, Termes, Mots).

controle_retrait(L, Specs, Termes, Raison) :-
    construire(L, Specs, Js), controle_retrait_jetons(L, Js, Termes, Raison).
controle_retrait_jetons(L, Js, Termes, Raison) :-
    autre_langue(L, A), length(Termes, K), vocabulaire(A, V), length(TA, K), append(TA, _, V),
    chaine_complete(TA, et, SA), construire(A, SA, JA), hote(N),
    lectures_synthetiques([L-Js, A-JA],
        ( suffisante(N, L, _, _, St, Rs),
          ligne(N, L, St, Rs, Ligne),
          findall(M-S, ( image_incomplete(Termes, M), code_de(Ligne, L, M, S) ), Codes) )),
    (   St == partielle, raison_nommee(Raison, Rs) -> true
    ;   format(user_error, "synthetique ~w ~q : ~w ~q (attendu partielle, ~w)~n", [L, Js, St, Rs, Raison]) ),
    assertion(St == partielle), assertion(raison_nommee(Raison, Rs)),
    findall(M-S, ( member(M-S, Codes), memberchk(S, [etabli, etablissable]) ), Faux),
    assertion(Faux == []).

cas_a1(L, Type, Termes, Specs) :-
    member(L-Type-Pos, [en-appos-2, fr-appos-2, en-hors-0, fr-hors-0, en-apres-0, fr-apres-0]),
    vocabulaire(L, [X, Y, Z|_]), Termes = [X, Y, Z],
    once(casse(Type, Termes, et, Pos, Specs, _)).

:- begin_tests(coord_incomplete, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% témoin du montage : la forme de CE5 et CE6 (positions des têtes)
test(le_montage_reproduit_CE5_et_CE6) :-
    once(casse(appos, [horse, lion, eagle], et, 2, S5, _)), construire(en, S5, J5),
    assertion(J5 == [j(horse, horse, 'NOUN', 0, root), j(',', ',', 'PUNCT', 3, punct), j(lion, lion, 'NOUN', 1, appos),
                     j(and, and, 'CCONJ', 5, cc), j(eagle, eagle, 'NOUN', 1, conj)]),
    once(casse(hors, [horse, lion, eagle], et, 0, S6, _)), construire(en, S6, J6),
    assertion(J6 == [j(horse, horse, 'NOUN', 0, root), j(',', ',', 'PUNCT', 3, punct), j(lion, lion, 'NOUN', 0, root),
                     j(and, and, 'CCONJ', 5, cc), j(eagle, eagle, 'NOUN', 3, conj)]).
test(terme_hors_de_la_chaine, [forall(cas_a1(L, _, Termes, Specs))]) :-
    controle_retrait(L, Specs, Termes, coordination_incomplete).
% négatif : un complément à l'intérieur d'un terme (« a lion of war ») n'est pas un segment de la liste
test(un_complement_dans_un_terme_n_est_pas_incomplet) :-
    Js = [j(horse, horse, 'NOUN', 0, root), j(and, and, 'CCONJ', 3, cc), j(lion, lion, 'NOUN', 1, conj),
          j(of, of, 'ADP', 5, case), j(war, war, 'NOUN', 3, nmod)],
    hote(N), lecture_synthetique(en, Js, ( suffisante(N, en, S, _, _, Rs) )),
    assertion(\+ raison_nommee(coordination_incomplete, Rs)),
    assertion(implique(en, S, type(v(z), horse))), assertion(implique(en, S, type(v(z), lion))).
% propriété : une liste de 3 ou 4 termes, un terme hors de la chaîne, tiré au hasard
test(listes_cassees_tirees_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_incomplete : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(c(L, Type, Coord, Termes, Pos), ( between(1, K, _), tirer_casse(L, Type, Coord, Termes, Pos) ), Cas),
    forall(( member(c(L, Type, Coord, Termes, Pos), Cas), \+ lexicale(L, Termes) ),
           ( once(casse(Type, Termes, Coord, Pos, Specs, _)),
             format(user_error, "  ~w ~w ~w ~w ~w~n", [L, Type, Coord, Termes, Pos]),
             controle_retrait(L, Specs, Termes, coordination_incomplete) )).

:- end_tests(coord_incomplete).

tirer_casse(L, Type, Coord, Termes, Pos) :-
    random_member(L, [en, fr]), random_member(Type, [appos, hors, apres]), random_member(Coord, [et, et, esperluette]),
    random_between(3, 4, K), vocabulaire(L, V), random_permutation(V, P), length(Termes, K), append(Termes, _, P),
    Max is K - 1, random_between(2, Max, Pos).

% ================================================================================================================================
% A2 : un coordinateur conjonctif (and, et, &) sans chaîne conj qui couvre ses deux côtés : partielle, coordination_non_analysee.
% Formes : CE7 (X nmod de Y), 12A73 fr (« et » en punct, second terme verbe), apposition, dépendance quelconque ; limite : une chaîne
% couvre X et Y, pas le troisième terme.
% ================================================================================================================================

% sans_conj(+Langue, +Forme, +Coordinateur, ?Termes, -Jetons)
sans_conj(_, nmod, C, [X, Y], [j(X, X, 'NOUN', 3, nmod), j(C, C, 'CCONJ', 3, cc), j(Y, Y, 'NOUN', 0, root)]).
% A14 : la forme de 12A73 fr (« et » en punct, second terme lu comme un verbe). En anglais, un VERB fait du libellé une scène, hors du
% domaine (§ 1) : le second terme reste un nom, le « and » reste en punct et aucune chaîne conj n'existe
sans_conj(fr, punct_verbe, C, [X, Y], [j(X, X, 'NOUN', 3, nsubj), j(C, C, 'CCONJ', 1, punct), j(Y, Y, 'VERB', 0, root)]).
sans_conj(en, punct_verbe, C, [X, Y], [j(X, X, 'NOUN', 3, nsubj), j(C, C, 'CCONJ', 1, punct), j(Y, Y, 'NOUN', 0, root)]).
sans_conj(_, appos, C, [X, Y], [j(X, X, 'NOUN', 0, root), j(C, C, 'CCONJ', 3, cc), j(Y, Y, 'NOUN', 1, appos)]).
sans_conj(_, dep, C, [X, Y], [j(X, X, 'NOUN', 0, root), j(C, C, 'CCONJ', 3, cc), j(Y, Y, 'NOUN', 1, dep)]).
sans_conj(_, chaine_partielle, C, [X, Y, Z], [j(X, X, 'NOUN', 0, root), j(',', ',', 'PUNCT', 3, punct), j(Y, Y, 'NOUN', 1, conj),
                                              j(C, C, 'CCONJ', 5, cc), j(Z, Z, 'NOUN', 1, dep)]).

cas_a2(L, Forme, Termes, Js) :-
    member(L-Forme-Coord, [en-nmod-et, fr-nmod-et, en-punct_verbe-et, fr-punct_verbe-et, en-appos-et, fr-appos-et, en-dep-et, fr-dep-et,
                           en-chaine_partielle-et, fr-chaine_partielle-et, en-nmod-esperluette, fr-dep-esperluette]),
    coordinateur_conjonctif(L, Coord, C), vocabulaire(L, V),
    once(sans_conj(L, Forme, C, Termes, Js)), append(Termes, _, V).

% témoin de domaine (§ 1) : le montage est une classe ou un genre ; sinon la raison n'est pas due et le test ne prouverait rien
dans_le_domaine(L, Js) :-
    hote(N), lecture_synthetique(L, Js, definitions:type_libelle(N, T)),
    ( memberchk(T, [classe, genre]) -> true ; format(user_error, "montage hors domaine (~w) : ~w ~q~n", [T, L, Js]), fail ).

:- begin_tests(coord_non_analysee, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(le_montage_reste_dans_le_domaine, [forall(cas_a2(L, _, _, Js))]) :- assertion(dans_le_domaine(L, Js)).
test(et_sans_chaine_conj, [forall(cas_a2(L, _, Termes, Js))]) :-
    controle_retrait_jetons(L, Js, Termes, coordination_non_analysee).
% négatif : « sand » contient « and » sans être un coordinateur
test(un_mot_qui_contient_and_n_est_pas_un_coordinateur) :-
    Js = [j(sand, sand, 'NOUN', 2, compound), j(horse, horse, 'NOUN', 0, root)],
    hote(N), lecture_synthetique(en, Js, suffisante(N, en, _, _, _, Rs)),
    assertion(\+ raison_nommee(coordination_non_analysee, Rs)).
% propriété : forme, langue, coordinateur et mots tirés au hasard
test(et_non_analyses_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_non_analysee : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(c(L, Forme, Termes, Js), ( between(1, K, _), tirer_sans_conj(L, Forme, Termes, Js) ), Cas),
    forall(( member(c(L, Forme, Termes, Js), Cas), \+ lexicale(L, Termes) ),
           ( format(user_error, "  ~w ~w ~w~n", [L, Forme, Termes]),
             assertion(dans_le_domaine(L, Js)),
             controle_retrait_jetons(L, Js, Termes, coordination_non_analysee) )).

:- end_tests(coord_non_analysee).

tirer_sans_conj(L, Forme, Termes, Js) :-
    random_member(L, [en, fr]), random_member(Forme, [nmod, punct_verbe, appos, dep, chaine_partielle]),
    random_member(Coord, [et, et, esperluette]), coordinateur_conjonctif(L, Coord, C),
    vocabulaire(L, V), random_permutation(V, P), once(sans_conj(L, Forme, C, Termes, Js)), append(Termes, _, P).

% ================================================================================================================================
% A3 : les régions marquées par une fréquence (F-5 a, docs/NECESSAIRE_SEPAREE.md, § 2.3) sont hors domaine : leur coordination ne change
% pas. 94L3331 est aussi dans inchange_cas. Marqueurs : la liste fermée du § 2.3.
% ================================================================================================================================

% la coordination est tout entière dans la région : définition et requête inchangées
frequence_entiere('94L3331', en).       % R-b : ..., sometimes with Minerva and Mercury
frequence_entiere('94L3331', fr).       % R-b : ..., parfois en compagnie de Minerve et de Mercure
frequence_entiere('11P117', fr).        % R-b : ..., éventuellement avec Moïse et Paul
frequence_entiere('92L122', fr).        % R-d : « Érigone et Bacchus, celui-ci éventuellement ... » : toute la proposition
% un conjoint de la région n'est pas exigé
non_exige_sous_frequence('73A36', fr, nom(v(z), ['DIEU'])).            % ... et parfois de Dieu le Père
non_exige_sous_frequence('91E73', en, type(v(z), shrine)).             % ..., usually at the shrine of Gaea-Themis
non_exige_sous_frequence('91E73', fr, type(v(z), sanctuaire)).         % ..., généralement à un sanctuaire

mot_de_frequence(en, M) :- member(M, [sometimes, occasionally, usually, often, generally, mostly, frequently]).
mot_de_frequence(fr, M) :- member(M, [parfois, occasionnellement, 'généralement', habituellement, souvent, 'éventuellement']).

prep_avec(en, with).
prep_avec(fr, avec).
% « X, <marqueur> with Y and Z » (la forme de 94L3331) et « <marqueur> Y and Z »
sous_frequence(apres_virgule, L, M, [X, Y, Z], [j(X, X, 'NOUN', 0, root), j(',', ',', 'PUNCT', 5, punct), j(M, M, 'ADV', 5, advmod),
                                               j(P, P, 'ADP', 5, case), j(Y, Y, 'NOUN', 1, conj), j(C, C, 'CCONJ', 7, cc),
                                               j(Z, Z, 'NOUN', 5, conj)], [Y, Z]) :-
    prep_avec(L, P), coordinateur_conjonctif(L, et, C).
sous_frequence(en_tete, L, M, [Y, Z], [j(M, M, 'ADV', 2, advmod), j(Y, Y, 'NOUN', 0, root), j(C, C, 'CCONJ', 4, cc),
                                         j(Z, Z, 'NOUN', 2, conj)], [Y, Z]) :-
    coordinateur_conjonctif(L, et, C).

controle_non_exige(L, Js, Marques) :-
    hote(N), lecture_synthetique(L, Js, suffisante(N, L, S, _, _, Rs)),
    nombre_de_notes(Rs, K), assertion(K == 0),
    forall(member(T, Marques), assertion(\+ implique(L, S, type(v(z), T)))).

:- begin_tests(coord_frequence, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(coordination_dans_la_region_inchangee, [forall(frequence_entiere(N, L))]) :-
    lire_avant([N]), controle_inchange(N, L),
    avant(N, L, S0, Ne0, _, _), suffisante(N, L, S, Ne, _, Rs),
    assertion(S-Ne =@= S0-Ne0), nombre_de_notes(Rs, K), assertion(K == 0).
test(conjoint_de_la_region_non_exige, [forall(non_exige_sous_frequence(N, L, A))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, _, _, _),
    assertion(\+ implique(L, S0, A)),                        % témoin : il ne l'était pas avant
    assertion(\+ implique(L, S, A)).
test(chaque_marqueur_de_frequence, [forall(( member(L, [en, fr]), mot_de_frequence(L, M), member(Forme, [apres_virgule, en_tete]) ))]) :-
    vocabulaire(L, V), once(sous_frequence(Forme, L, M, Termes, Js, Marques)), append(Termes, _, V),
    controle_non_exige(L, Js, Marques).
% limite : sans marqueur, la même coordination est exigée (le témoin que le montage ne s'abstient pas pour une autre raison)
test(sans_marqueur_la_coordination_est_exigee, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [Y, Z|_]), simple(L, [et], [Y, Z], Js), verifie_exiges(L, Js, [Y, Z]).

:- end_tests(coord_frequence).

% ================================================================================================================================
% A4, A11 : les genres à gabarit. 48C30 et 48C90111 restent inchangés (aussi dans inchange_cas) : suffisante, nécessaire, statut et
% raisons. Et chaque aspect vaut ce qu'il valait avant.
% ================================================================================================================================

aspect_de('48C30', en, genre(arts)).
aspect_de('48C30', en, genre(apply)).
aspect_de('48C30', fr, genre(art)).
aspect_de('48C30', fr, genre(appliquer)).
aspect_de('48C90111', en, genre('heroic poetry')).

classe_d_inclusion(L, Q1, Q2, C) :- incluse_essai(L, Q1, Q2, R), functor(R, C, _).

:- begin_tests(coord_gabarit_de_genre, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(le_genre_a_gabarit_est_inchange, [forall(member(N-L, ['48C30'-en, '48C30'-fr, '48C90111'-en, '48C90111'-fr]))]) :-
    lire_avant([N]), controle_inchange(N, L),
    avant(N, L, S0, Ne0, St0, Rs0), suffisante(N, L, S, Ne, St, Rs),
    assertion(S-Ne =@= S0-Ne0), assertion(St == St0), assertion(Rs =@= Rs0), nombre_de_notes(Rs, K), assertion(K == 0).
test(l_aspect_vaut_ce_qu_il_valait, [forall(aspect_de(N, L, A))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, _, _, _),
    classe_d_inclusion(L, requete(ref, A), S0, C0), classe_d_inclusion(L, requete(ref, A), S, C),
    assertion(C == C0).

:- end_tests(coord_gabarit_de_genre).

% ================================================================================================================================
% A11 : un genre dont la définition a des unités hors des termes coordonnés (aspects de gabarit, parenthèses, héritage) est entièrement
% hors domaine : ligne inchangée (définition, suffisante, nécessaire, statut, raisons), ni conjonction ni note. Contre-exemple N9 de
% REVUE_v03.md : « landscapes and seascapes » avec l'aspect « portraits ».
% ================================================================================================================================

lignes_hors_termes(Ls) :-
    findall(N-L, ( libelles_lus:partie(N, L, 1, _, _, _, _), definitions:type_libelle(N, genre), a_un_coordinateur_conjonctif(N, L) ), Ps0),
    sort(Ps0, Ps), pairs_keys(Ps, Ns), lire_avant(Ns),
    findall(N-L, ( member(N-L, Ps), genre_hors_termes(N, L) ), Ls).

ligne_inchangee(N-L) :-
    avant_def(N, L, D0), definition_de(N, L, D),
    avant(N, L, S0, Ne0, St0, Rs0), suffisante(N, L, S, Ne, St, Rs),
    (   D =@= D0, q(S, Ne, St, Rs) =@= q(S0, Ne0, St0, Rs0), nombre_de_notes(Rs, 0) -> true
    ;   format(user_error, "coord_hors_termes : ~w ~w : avant ~q~n  après ~q~n", [N, L, q(D0, S0, Ne0, St0, Rs0), q(D, S, Ne, St, Rs)]), fail ).

% hors_termes(+Source, +Langue, +W1, +W2, +A, -Hote, -Parties) : « W1 and W2 » et une unité A hors des termes
hors_termes(aspect, L, W1, W2, A, '48C30', [partie(L, 1, propre, [], J), partie(L, 2, gabarit, [], [j(A, A, 'NOUN', 0, root)])]) :-
    simple(L, [et], [W1, W2], J).
hors_termes(parenthese, L, W1, W2, A, '48C30', [partie(L, 1, propre, [facultatif(T)], J)]) :- atom_string(A, T), simple(L, [et], [W1, W2], J).
% héritage : 91B1112 (« love-affairs of Saturn ») hérite de la personne de Saturne. Le type se lit sur la partie anglaise : pour le
% français, la même coordination est aussi placée en anglais
hors_termes(heritage, en, W1, W2, _, '91B1112', [partie(en, 1, propre, [], J)]) :- simple(en, [et], [W1, W2], J).
hors_termes(heritage, fr, W1, W2, _, '91B1112', [partie(en, 1, propre, [], Je), partie(fr, 1, propre, [], J)]) :-
    simple(en, [et], [landscape, seascape], Je), simple(fr, [et], [W1, W2], J).
% le témoin : la même coordination sans rien hors des termes
hors_termes(rien, L, W1, W2, _, '48C30', [partie(L, 1, propre, [], J)]) :- simple(L, [et], [W1, W2], J).

mots_de_genre(en, [landscape, seascape, portrait, view, cityscape, townscape, panorama]).
mots_de_genre(fr, [paysage, marine, vue, 'représentation', portraiture]).

% controle_hors_termes(+[h(Source, Langue, W1, W2, A)]) : l'avant en un seul sous-processus, puis chaque cas
controle_hors_termes(Hs) :-
    findall(cas(I, N, L, P), ( nth1(I, Hs, h(S, L, W1, W2, A)), once(hors_termes(S, L, W1, W2, A, N, P)) ), Cas),
    avant_synthetique(Cas, Avants),
    forall(nth1(I, Hs, H), ( memberchk(avant(I, C0, D0), Avants), memberchk(cas(I, N, L, P), Cas), juger_hors_termes(H, N, L, P, C0, D0) )).

% (le domaine est celui de la définition d'avant, def(genre, …))
juger_hors_termes(h(Source, L, W1, W2, A), N, L, Parties, compilation(_, _, _, S0, Ne0, St0, Rs0, _), D0) :-
    lectures_de_parties(N, Parties, ( definition_de(N, L, D), suffisante(N, L, S, Ne, St, Rs) )),
    format(user_error, "  ~w ~w ~w ~w ~w : avant ~w, après ~w ~q~n", [Source, L, W1, W2, A, St0, St, Rs]),
    assertion(D0 = def(genre, _, _, _, _)), D0 = def(_, E0, _, _, _), length(E0, K0),
    (   Source == rien                                                 % témoin : sans unité hors des termes, la conjonction et la note
    ->  assertion(K0 == 1),
        assertion(porte_la_note(Rs)),
        forall(member(W, [W1, W2]), assertion(n_implique_pas_formule(L, N, genre(W), S)))
    ;   assertion(K0 >= 2),                                            % témoin : il y a bien une unité hors des termes
        assertion(D =@= D0),
        assertion(q(S, Ne, St, Rs) =@= q(S0, Ne0, St0, Rs0)),
        nombre_de_notes(Rs, K), assertion(K == 0),
        forall(member(W, [W1, W2]), assertion(implique_formule(L, N, genre(W), S))),      % ni conjonction
        (   memberchk(Source, [aspect, parenthese]) -> assertion(implique_formule(L, N, genre(A), S)) ; true )
    ).

implique_formule(L, N, F, Q) :- incluse_essai(L, requete(N, F), Q, R), R == oui.
n_implique_pas_formule(L, N, F, Q) :- incluse_essai(L, requete(N, F), Q, R), R = non(_).

tirer_hors_termes(h(Source, L, W1, W2, A)) :-
    random_member(L, [en, fr]), random_member(Source, [aspect, parenthese, heritage]),
    mots_de_genre(L, V), random_permutation(V, [W1, W2, A|_]).

:- begin_tests(coord_hors_termes, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(temoin_les_mots_de_genre_ne_forment_aucun_mot_compose) :-
    findall(L-X-Y, ( mots_de_genre(L, V), member(X, V), member(Y, V), X \== Y, paire_reunie(L, X, Y) ), Ps),
    assertion(Ps == []).
% exhaustif sur la base : tous les genres à « and » / « et » dont la définition a des unités hors des termes
test(les_genres_reels_hors_termes_sont_inchanges) :-
    lignes_hors_termes(Ls), length(Ls, K), format(user_error, "coord_hors_termes : ~d lignes~n", [K]),
    assertion(K >= 50), assertion(memberchk('48C30'-en, Ls)), assertion(memberchk('11B21'-en, Ls)),     % aspects et parenthèses
    exclude(ligne_inchangee, Ls, Faux), assertion(Faux == []).
test(n9_genre_a_aspect_inchange) :-
    controle_hors_termes([h(aspect, en, landscape, seascape, portrait), h(aspect, fr, paysage, marine, vue)]).
test(genre_a_parenthese_inchange) :-
    controle_hors_termes([h(parenthese, en, landscape, seascape, portrait), h(parenthese, fr, paysage, marine, vue)]).
test(genre_a_heritage_inchange) :-
    controle_hors_termes([h(heritage, en, landscape, seascape, aucun), h(heritage, fr, paysage, marine, aucun)]).
% négatif (N10) : sans unité hors des termes, le genre est bien du domaine
test(genre_sans_unite_hors_des_termes_est_conjoint) :-
    controle_hors_termes([h(rien, en, landscape, seascape, aucun), h(rien, fr, paysage, marine, aucun)]).
test(genres_hors_termes_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_hors_termes : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(H, ( between(1, K, _), tirer_hors_termes(H) ), Hs),
    controle_hors_termes(Hs).

:- end_tests(coord_hors_termes).

% ================================================================================================================================
% A12 : un segment retiré d'une chaîne par A3 est traité comme juxtaposé, quel que soit son rattachement UD : Z ou (X et Y).
% L'attendu est composé des disjoints de la suffisante d'AVANT (l'union), jamais d'une sortie du code testé.
% ================================================================================================================================

% le disjoint de l'union d'avant qui porte le terme ; l'union a exactement trois disjoints
disjoint_de(requete(_, ou(Ds)), Atome, D) :-
    length(Ds, 3), include({Atome}/[X]>>porte(X, Atome), Ds, [D]).
porte(D, type(W)) :- sub_term(type(_, W1), D), W1 == W, !.
porte(D, nom(K)) :- sub_term(nom(_, Ks), D), memberchk(K, Ks), !.

forme_retiree(S0, Id, AX, AY, AZ, requete(Id, ou([DZ, et([DX, DY])])), DX, DY, DZ) :-
    disjoint_de(S0, AX, DX), disjoint_de(S0, AY, DY), disjoint_de(S0, AZ, DZ).

controle_retire(L, N, S0, AX, AY, AZ, S, St, Rs) :-
    (   forme_retiree(S0, N, AX, AY, AZ, Attendu, DX, DY, DZ) -> true
    ;   format(user_error, "montage A12 : l'union d'avant n'a pas la forme attendue : ~q~n", [S0]), fail ),
    format(user_error, "  ~w : ~w ~q~n    S = ~q~n", [L, St, Rs, S]),
    assertion(St == partielle), assertion(raison_nommee(coordination_incomplete, Rs)),
    assertion(equivalentes(L, S, Attendu)),
    assertion(implique_formule(L, N, DZ, S)),                      % le segment retiré suffit seul
    assertion(implique_formule(L, N, et([DX, DY]), S)),            % la conjonction des deux autres aussi
    assertion(n_implique_pas_formule(L, N, DX, S)),                % ni l'un
    assertion(n_implique_pas_formule(L, N, DY, S)).                % ni l'autre

retire_reel('91E73', fr, sanctuaire).
retire_reel('91E73', en, shrine).

% attache(Forme, Tete, Relation) : où UD accroche le segment retiré Z (X en 1, Y en 3)
attache(conj_tete, 1, conj).                   % 91E73 fr
attache(conj_dernier, 3, conj).
attache(nmod_tete, 1, nmod).
attache(list_tete, 1, list).                   % 91E73 en
attache(appos_dernier, 3, appos).
attache(parataxis_tete, 1, parataxis).

% « X and Y, <marqueur> Z » : la virgule puis le marqueur, sans virgule ensuite (R-b : de la marque à la fin)
retire_jetons(L, M, H, Rel, [X, Y, Z], [j(X, X, 'NOUN', 0, root), j(C, C, 'CCONJ', 3, cc), j(Y, Y, 'NOUN', 1, conj),
                                        j(',', ',', 'PUNCT', 6, punct), j(M, M, 'ADV', 6, advmod), j(Z, Z, 'NOUN', H, Rel)]) :-
    coordinateur_conjonctif(L, et, C).

controle_retire_synth(Rs0) :-
    findall(cas(I, N, L, [partie(L, 1, propre, [], Js)]),
            ( nth1(I, Rs0, r(L, F, M, Ts)), hote(N), attache(F, H, Rel), once(retire_jetons(L, M, H, Rel, Ts, Js)) ), Cas),
    avant_synthetique(Cas, Avants),
    forall(nth1(I, Rs0, r(L, F, M, [X, Y, Z])),
           ( memberchk(avant(I, compilation(_, _, _, S0, _, _, _, _), _), Avants), memberchk(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas),
             format(user_error, "  ~w ~w ~w ~w~n", [L, F, M, [X, Y, Z]]),
             lecture_synthetique(L, Js, suffisante(N, L, S, _, St, Rs)),
             controle_retire(L, N, S0, type(X), type(Y), type(Z), S, St, Rs),
             ( F == conj_tete -> true ; F == conj_dernier -> true
             ; assertion(raison_nommee(coordination_sous_frequence, Rs)) ) )).        % A15 : quel que soit le rattachement

tirer_retire(r(L, F, M, Ts)) :-
    random_member(L, [en, fr]), findall(F0, attache(F0, _, _), Fs), random_member(F, Fs),
    findall(M0, mot_de_frequence(L, M0), Ms), random_member(M, Ms),
    vocabulaire(L, V), random_permutation(V, P), length(Ts, 3), append(Ts, _, P).

:- begin_tests(coord_retire, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(la_91E73_dit_sanctuaire_ou_deucalion_et_pyrrha, [forall(retire_reel(N, L, Lieu))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, _, St, Rs),
    controle_retire(L, N, S0, nom('DEUCALION'), nom('PYRRHA'), type(Lieu), S, St, Rs),
    assertion(raison_nommee(coordination_sous_frequence, Rs)).    % A15 : aussi après une simple virgule (« shrine »)
test(quel_que_soit_le_rattachement, [forall(( member(L, [en, fr]) ))]) :-
    vocabulaire(L, [X, Y, Z|_]), ( L == en -> M = usually ; M = 'généralement' ),
    findall(r(L, F, M, [X, Y, Z]), attache(F, _, _), Rs), controle_retire_synth(Rs).
% A17 : sans marque de fréquence, « X et Y, Z » : le coordinateur ferme le groupe (X et Y) ; Z, juxtaposé, est une alternative
test(sans_marque_le_terme_apres_le_groupe_ferme_est_une_alternative, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y, Z|_]), once(coordinateur_conjonctif(L, et, C)), hote(N),
    Js = [j(X, X, 'NOUN', 0, root), j(C, C, 'CCONJ', 3, cc), j(Y, Y, 'NOUN', 1, conj), j(',', ',', 'PUNCT', 5, punct), j(Z, Z, 'NOUN', 1, conj)],
    lecture_synthetique(L, Js, suffisante(N, L, S, _, _, Rs)),
    assertion(\+ raison_nommee(coordination_sous_frequence, Rs)),
    assertion(implique_formule(L, N, type(v(z), Z), S)),                                   % Z seul suffit
    assertion(implique_formule(L, N, et([type(v(x), X), type(v(y), Y)]), S)),             % le groupe fermé aussi
    assertion(n_implique_pas_formule(L, N, type(v(x), X), S)).                             % X seul, non
test(segments_retires_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_retire : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(R, ( between(1, K, _), tirer_retire(R) ), Rs0),
    exclude([r(L, _, _, Ts)]>>lexicale(L, Ts), Rs0, Rs), controle_retire_synth(Rs).

:- end_tests(coord_retire).

% ================================================================================================================================
% A13 : un coordinateur conjonctif dont un conjoint est sous une marque de fréquence : partielle, coordination_sous_frequence ; retrait
% seulement (aucune note ; la suffisante, quand rien n'est retiré d'une chaîne restée à deux termes, est celle d'avant).
% ================================================================================================================================

% les cinq lignes citées par REVUE_v03.md (§ 3.2) ; toutes partielles avant
sous_frequence_reelle('11P117', fr).        % ..., éventuellement avec Moïse et Paul
sous_frequence_reelle('73A36', fr).         % ... et parfois de Dieu le Père
sous_frequence_reelle('92L122', fr).        % Érigone et Bacchus, celui-ci éventuellement ...
sous_frequence_reelle('94L3331', en).       % ..., sometimes with Minerva and Mercury
sous_frequence_reelle('94L3331', fr).       % ..., parfois en compagnie de Minerve et de Mercure

% forme_frequence(Attendu, Forme, Langue, Marqueur, Mots, Jetons)
forme_frequence(oui, et_marque, L, M, [X, Y], [j(X, X, 'NOUN', 0, root), j(C, C, 'CCONJ', 4, cc), j(M, M, 'ADV', 4, advmod),
                                               j(Y, Y, 'NOUN', 1, conj)]) :- coordinateur_conjonctif(L, et, C).          % N12
forme_frequence(oui, en_tete, L, M, [Y, Z], Js) :- once(sous_frequence(en_tete, L, M, [Y, Z], Js, _)).
forme_frequence(oui, avec, L, M, [X, Y, Z], Js) :- once(sous_frequence(apres_virgule, L, M, [X, Y, Z], Js, _)).        % 94L3331
forme_frequence(liste, liste_et_marque, L, M, [X, Z, Y], [j(X, X, 'NOUN', 0, root), j(',', ',', 'PUNCT', 3, punct), j(Z, Z, 'NOUN', 1, conj),
                                                          j(C, C, 'CCONJ', 6, cc), j(M, M, 'ADV', 6, advmod), j(Y, Y, 'NOUN', 1, conj)]) :-
    coordinateur_conjonctif(L, et, C).                                                                                  % N1
% négatifs : disjonction sous la marque ; pas de marque ; marque sans coordinateur ; marque après une coordination close
forme_frequence(non, ou_marque, L, M, [X, Y], [j(X, X, 'NOUN', 0, root), j(C, C, 'CCONJ', 4, cc), j(M, M, 'ADV', 4, advmod),
                                               j(Y, Y, 'NOUN', 1, conj)]) :- lien(L, ou, [j0(C, _, _)]).
forme_frequence(non, sans_marque, L, _, [X, Y], Js) :- once(simple(L, [et], [X, Y], Js)).
forme_frequence(non, marque_sans_coordinateur, _, M, [X, Y], [j(X, X, 'NOUN', 0, root), j(',', ',', 'PUNCT', 4, punct),
                                                              j(M, M, 'ADV', 4, advmod), j(Y, Y, 'NOUN', 1, appos)]).
forme_frequence(raison, marque_apres_la_coordination, L, M, [X, Y, Z], Js) :-
    once(retire_jetons(L, M, 1, appos, [X, Y, Z], Js)).

controle_frequence_synth(Fs) :-
    findall(cas(I, N, L, [partie(L, 1, propre, [], Js)]),
            ( nth1(I, Fs, f(L, F, M, Ts)), hote(N), once(forme_frequence(_, F, L, M, Ts, Js)) ), Cas),
    avant_synthetique(Cas, Avants),
    forall(nth1(I, Fs, f(L, F, M, Ts)),
           ( memberchk(avant(I, compilation(_, _, _, S0, Ne0, St0, _, _), _), Avants), memberchk(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas),
             once(forme_frequence(Attendu, F, L, M, Ts, _)),
             lecture_synthetique(L, Js, suffisante(N, L, S, Ne, St, Rs)),
             format(user_error, "  ~w ~w ~w ~w : ~w -> ~w ~q~n", [L, F, M, Ts, St0, St, Rs]),
             juger_frequence(Attendu, L, N, Ts, S0-Ne0-St0, S-Ne-St, Rs) )).

juger_frequence(oui, _, _, _, S0-Ne0-_, S-Ne-St, Rs) :-
    assertion(St == partielle), assertion(raison_nommee(coordination_sous_frequence, Rs)),
    nombre_de_notes(Rs, K), assertion(K == 0),
    assertion(S-Ne =@= S0-Ne0).                                          % retrait seulement
% N1 : le segment retiré est juxtaposé (A12) ; les deux autres restent ensemble une lecture suffisante
juger_frequence(liste, L, N, [X, Z, Y], S0-_-_, S-_-St, Rs) :-
    assertion(St == partielle), assertion(raison_nommee(coordination_sous_frequence, Rs)),
    assertion(raison_nommee(coordination_incomplete, Rs)),
    (   disjoint_de(S0, type(X), DX), disjoint_de(S0, type(Z), DZ), disjoint_de(S0, type(Y), DY) -> true
    ;   format(user_error, "montage A13 : union d'avant inattendue ~q~n", [S0]), fail ),
    assertion(implique_formule(L, N, DY, S)), assertion(implique_formule(L, N, et([DX, DZ]), S)).
juger_frequence(non, _, _, _, _, _, Rs) :- assertion(\+ raison_nommee(coordination_sous_frequence, Rs)).
% A15 : un segment marqué qui suit une coordination conjonctive donne la raison, retrait seulement
juger_frequence(raison, _, _, _, _, _-_-St, Rs) :-
    assertion(St == partielle), assertion(raison_nommee(coordination_sous_frequence, Rs)).

tirer_frequence(f(L, F, M, Ts)) :-
    random_member(L, [en, fr]),
    random_member(F, [et_marque, en_tete, avec, liste_et_marque, ou_marque, sans_marque, marque_sans_coordinateur, marque_apres_la_coordination]),
    findall(M0, mot_de_frequence(L, M0), Ms), random_member(M, Ms),
    vocabulaire(L, V), random_permutation(V, P), once(forme_frequence(_, F, L, M, Ts, _)), append(Ts, _, P).

:- begin_tests(coord_sous_frequence, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(les_lignes_reelles_sont_partielles_avec_la_raison, [forall(sous_frequence_reelle(N, L))]) :-
    lire_avant([N]), avant(N, L, S0, Ne0, St0, Rs0), suffisante(N, L, S, Ne, St, Rs),
    format(user_error, "coord_sous_frequence : ~w ~w : ~w ~q~n", [N, L, St, Rs]),
    assertion(St0 == partielle),                                         % témoin
    assertion(St == partielle), assertion(raison_nommee(coordination_sous_frequence, Rs)),
    assertion(S-Ne =@= S0-Ne0), nombre_de_notes(Rs, K), assertion(K == 0),
    assertion(forall(member(R, Rs0), memberchk(R, Rs))).                 % aucune raison retirée
test(les_lignes_sans_marque_n_ont_pas_la_raison, [forall(paire(N, L, _, _))]) :-
    suffisante(N, L, _, _, _, Rs), assertion(\+ raison_nommee(coordination_sous_frequence, Rs)).
test(chaque_marqueur_et_chaque_forme) :-
    findall(f(L, F, M, Ts),
            ( member(L, [en, fr]), mot_de_frequence(L, M), member(F, [et_marque, en_tete, avec, liste_et_marque]),
              vocabulaire(L, V), once(forme_frequence(_, F, L, M, Ts, _)), append(Ts, _, V) ), Fs),
    controle_frequence_synth(Fs).
test(les_formes_hors_de_la_regle, [forall(member(L, [en, fr]))]) :-
    ( L == en -> M = sometimes ; M = parfois ),
    findall(f(L, F, M, Ts),
            ( member(F, [ou_marque, sans_marque, marque_sans_coordinateur, marque_apres_la_coordination]),
              vocabulaire(L, V), once(forme_frequence(_, F, L, M, Ts, _)), append(Ts, _, V) ), Fs),
    controle_frequence_synth(Fs).
test(formes_tirees_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_sous_frequence : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(F, ( between(1, K, _), tirer_frequence(F) ), Fs0),
    exclude([f(L, _, _, Ts)]>>lexicale(L, Ts), Fs0, Fs), controle_frequence_synth(Fs).

:- end_tests(coord_sous_frequence).

% ================================================================================================================================
% A16 : une chaîne qui porte plusieurs coordinateurs conjonctifs est une juxtaposition de coordinations. Chaque coordinateur ferme un
% groupe, la virgule qui suit un groupe fermé sépare deux alternatives, quel que soit le rattachement UD : « father and child(ren), man and
% child(ren) » = ou([et([father, child]), et([man, child])]), ligne partielle (A1 : juxtaposition, raison coordination_incomplete).
% R1 reste la règle d'une liste à un seul coordinateur placé avant son dernier terme (« X, Y and Z » : témoin négatif).
% L'attendu est composé des disjoints de la suffisante d'AVANT (l'union), désignés par le rang de leur jeton dans l'analyse UD
% (variable e_1_Rang) ; jamais d'une sortie du code testé.
% ================================================================================================================================

% juxtapose_reel(Notation, Langue, Groupes) : Groupes = un par alternative, chacun la liste des a(Rang, Mot) ; Mot = - : le disjoint d'avant
% n'est pas un terme nu (42B741 fr, « le père avec son enfant » : déjà une conjonction avec relation avant le changement)
% 42B741 fr n'a qu'UN « et » (le premier groupe est lié par « avec ») : A17 le range sous R1 (conjonction de tous les termes, trop
% forte : limite écrite, le parallélisme des groupes n'est pas lu) ; il n'est donc pas dans cette liste
juxtapose_reel('42B741', en, [[a(1, father), a(3, child)], [a(5, man), a(7, child)]]).
juxtapose_reel('42B742', en, [[a(1, mother), a(3, child)], [a(5, woman), a(7, child)]]).
juxtapose_reel('42B742', fr, [[a(1, 'mère'), a(3, enfant)], [a(5, femme), a(7, enfant)]]).

% les unités de définition de chaque groupe, et les mots isolés qui ne doivent pas suffire (lus dans les libellés)
unites_reelles('42B741', en, [[father, child], [man, child]], [father, man, child]).
unites_reelles('42B742', en, [[mother, child], [woman, child]], [mother, woman, child]).
unites_reelles('42B742', fr, [['mère', enfant], [femme, enfant]], ['mère', femme, enfant]).

disjoint_au_rang(requete(_, ou(Ds)), Rang, D) :-
    atom_concat('e_1_', Rang, E), include({E}/[X]>>(sub_term(T, X), T == v(E)), Ds, [D]).

atome_de(S0, a(Rang, W), x(W, D)) :- disjoint_au_rang(S0, Rang, D).

formule([D], D) :- !.
formule(Ds, et(Ds)).

% l'union d'avant a un disjoint par terme désigné, et aucun autre
groupes_d_avant(S0, Groupes, Gs) :-
    S0 = requete(_, ou(Ds)),
    maplist({S0}/[G0, G]>>maplist(atome_de(S0), G0, G), Groupes, Gs),
    append(Groupes, Termes), length(Termes, K), length(Ds, K), !.
groupes_d_avant(S0, Groupes, _) :-
    format(user_error, "montage A16 : union d'avant inattendue pour ~q : ~q~n", [Groupes, S0]), fail.

mots_du_groupe(G, Ws) :- findall(W, member(x(W, _), G), Ws0), sort(Ws0, Ws).

% aucun groupe complet : de chaque groupe, on retire un terme ; les couples croisés (« father, man ») en font partie
groupes_amputes(Gs, Atomes) :-
    maplist([G, R]>>( G = [_] -> R = [] ; select(_, G, R) ), Gs, Rs), append(Rs, Restes),
    Restes \== [], mots_du_groupe(Restes, Ws),
    \+ ( member(G1, Gs), G1 = [_, _|_], mots_du_groupe(G1, W1), ord_subset(W1, Ws) ),
    findall(D, member(x(_, D), Restes), Atomes).

controle_juxtaposes(L, N, S0, Ne0, Groupes, S, Ne, St, Rs) :-
    groupes_d_avant(S0, Groupes, Gs),
    maplist([G, F]>>( findall(D, member(x(_, D), G), Ds), formule(Ds, F) ), Gs, Fs),
    format(user_error, "  ~w : ~w ~q~n    S = ~q~n", [L, St, Rs, S]),
    assertion(St == partielle), assertion(raison_nommee(coordination_incomplete, Rs)),
    assertion(S = requete(_, _)),
    assertion(equivalentes(L, S, requete(N, ou(Fs)))),
    forall(member(F, Fs), assertion(implique_formule(L, N, F, S))),                  % chaque groupe seul l'établit
    forall(( member(G, Gs), G = [_, _|_], member(x(_, D), G) ),
           assertion(n_implique_pas_formule(L, N, D, S))),                           % un terme isolé ne l'établit pas
    forall(groupes_amputes(Gs, As),
           ( formule(As, FA), assertion(n_implique_pas_formule(L, N, FA, S)) )),
    incluse(L, S, S0, R), assertion(R == oui),                                       % § 4 : K d30
    (   Ne0 = requete(_, _) -> assertion(Ne = requete(_, _)), assertion(equivalentes(L, Ne, Ne0))       % R6
    ;   assertion(Ne == aucune) ).

% la définition : chaque groupe d'unités la satisfait, aucun mot isolé ni aucun couple hors groupe (indépendant de sa représentation)
controle_definition_juxtaposee(E, Groupes, Mots, Extras) :-
    forall(member(G, Groupes),
           ( findall(mot(W), member(W, G), Us0), append(Us0, Extras, Us), assertion(satisfait(E, Us)) )),
    forall(member(W, Mots), assertion(\+ satisfait(E, [mot(W)|Extras]))),
    forall(( member(W1, Mots), member(W2, Mots), W1 @< W2, \+ groupe_inclus(Groupes, [W1, W2]) ),
           assertion(\+ satisfait(E, [mot(W1), mot(W2)|Extras]))).
groupe_inclus(Groupes, Mots0) :- sort(Mots0, Mots), member(G0, Groupes), sort(G0, G), ord_subset(G, Mots), !.

% 11B22, 11B23 : la liste du libellé (« hand, cross and dove » ; « main, croix et colombe ») a UN coordinateur, avant son dernier terme :
% la phrase d'A16 sur R1 s'applique (les trois termes), bien que la liste des cas réels d'A16 les cite (voir le rapport)
un_seul_reel('11B22', en, [a(6, hand), a(8, cross), a(10, dove)]).
un_seul_reel('11B22', fr, [a(6, main), a(8, croix), a(10, colombe)]).
un_seul_reel('11B23', en, [a(6, hand), a(8, chalice), a(10, dove)]).
un_seul_reel('11B23', fr, [a(6, main), a(8, calice), a(10, colombe)]).

% le disjoint d'avant d'un genre : genre(Lemme), Lemme lu dans l'analyse UD au rang dit (l'union d'un genre n'a pas de variables)
disjoint_de_genre(N, L, requete(_, ou(Ds)), a(Rang, _), genre(Lm)) :-
    once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)])),
    memberchk(mot(Rang, _, Lm, _, _, _, _, _, _), Ms),
    memberchk(genre(Lm), Ds).

% La tête d'avant les deux-points (« representation ») fait partie de chaque ancienne alternative (§ 1, inchangée) : elle est donnée dans
% les images positives comme dans les négatives, pour qu'un refus ne vienne que d'un terme de la liste qui manque.
tete_du_genre(en, genre(representation)).
tete_du_genre(fr, genre('représentation')).

controle_trois_exiges(N, L, Termes, S0, S, St) :-
    tete_du_genre(L, R), S0 = requete(_, ou(Ds)),
    (   memberchk(R, Ds), maplist(disjoint_de_genre(N, L, S0), Termes, [X, Y, Z]) -> true
    ;   format(user_error, "montage A16 : union d'avant inattendue pour ~w ~w : ~q~n", [N, L, S0]), fail ),
    format(user_error, "  ~w ~w : ~w S = ~q~n", [N, L, St, S]),
    assertion(St \== compilee),                                                      % R5 : partielle avant, le reste
    assertion(implique_formule(L, N, et([R, X, Y, Z]), S)),
    forall(member(F, [et([R, X]), et([R, Y]), et([R, Z]), et([R, X, Y]), et([R, X, Z]), et([R, Y, Z])]),
           assertion(n_implique_pas_formule(L, N, F, S))),
    incluse(L, S, S0, Inclusion), assertion(Inclusion == oui).

% --- montages synthétiques : montage_a16(+Rattachement, +Langue, +Groupes, +Coordinateurs, -Jetons, -Rangs) ----------------------------
% Groupes : une liste de mots par alternative ; Coordinateurs : un par groupe (et, esperluette), placé avant son dernier terme
rattachement(chaine_unique).          % une seule chaîne conj qui porte tous les termes (la forme de 42B741 en)
rattachement(chaines_liees).          % la tête de chaque groupe conj de la première, ses termes conj d'elle
rattachement(appos).                  % deux chaînes séparées : la tête du groupe suivant en apposition
rattachement(parataxis).
rattachement(list).
rattachement(dep).
rattachement(racines).                % deux chaînes sans lien
rattachement(cascade).                % chaque terme conj du précédent

montage_a16(Ratt, L, Groupes, Coords, Js, Rangs) :-
    specs_a16(Groupes, Coords, Ratt, 1, Specs),
    construire(L, Specs, Js), positions(Specs, 0, Ps),
    rangs_par_groupe(Groupes, Ps, Rangs).
rangs_par_groupe([], [], []).
rangs_par_groupe([G|Gs], Ps, [Ag|As]) :-
    length(G, K), length(Pg, K), append(Pg, Reste, Ps),
    maplist([W, P, a(P, W)]>>true, G, Pg, Ag), rangs_par_groupe(Gs, Reste, As).
specs_a16([], [], _, _, []).
specs_a16([G|Gs], [C|Cs], Ratt, I0, Specs) :-
    length(G, K),
    findall(s(W, Sep, H, Rel),
            ( nth1(J, G, W), I is I0 + J - 1,
              separateur_a16(I0, J, K, C, Sep), lien_a16(Ratt, I0, J, I, H, Rel) ),
            Ss),
    I1 is I0 + K, specs_a16(Gs, Cs, Ratt, I1, Reste), append(Ss, Reste, Specs).
separateur_a16(1, 1, _, _, debut) :- !.
separateur_a16(_, 1, _, _, virgule) :- !.          % la virgule qui suit un groupe fermé
separateur_a16(_, K, K, C, C) :- !.
separateur_a16(_, _, _, _, virgule).
lien_a16(racines, _, 1, _, 0, root) :- !.
lien_a16(_, 1, 1, _, 0, root) :- !.
lien_a16(chaine_unique, _, _, _, 1, conj) :- !.
lien_a16(cascade, _, _, I, H, conj) :- !, H is I - 1.
lien_a16(chaines_liees, _, 1, _, 1, conj) :- !.
lien_a16(Ratt, _, 1, _, 1, Ratt) :- !.
lien_a16(_, I0, _, _, I0, conj).

% controle_a16(+[m(Ratt, Langue, Groupes, Coordinateurs)]) : l'avant en un seul sous-processus, puis chaque montage
controle_a16(Ms) :-
    findall(cas(I, N, L, [partie(L, 1, propre, [], Js)]),
            ( nth1(I, Ms, m(F, L, Gs, Cs)), hote(N), once(montage_a16(F, L, Gs, Cs, Js, _)) ), Cas),
    avant_synthetique(Cas, Avants),
    forall(nth1(I, Ms, m(F, L, Gs, Cs)),
           ( memberchk(avant(I, compilation(_, _, _, S0, Ne0, _, _, _), _), Avants), memberchk(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas),
             once(montage_a16(F, L, Gs, Cs, _, Rangs)),
             format(user_error, "  ~w ~w ~w ~w~n", [L, F, Gs, Cs]),
             assertion(dans_le_domaine(L, Js)),
             lecture_synthetique(L, Js, ( definition_de(N, L, def(_, E, _, _, _)), suffisante(N, L, S, Ne, St, Rs) )),
             controle_juxtaposes(L, N, S0, Ne0, Rangs, S, Ne, St, Rs),
             append(Gs, Mots0), sort(Mots0, Mots),
             controle_definition_juxtaposee(E, Gs, Mots, []) )).

% tirage : 2 ou 3 groupes de 2 ou 3 termes (8 mots distincts au plus) ; une fois sur trois, le second groupe reprend le dernier terme du
% premier (« father and child, man and child »)
tirer_a16(m(F, L, Gs, Cs)) :-
    random_member(L, [en, fr]), findall(F0, rattachement(F0), Fs), random_member(F, Fs),
    tailles_a16(Ks),
    vocabulaire(L, V), random_permutation(V, P), groupes_de_tailles(Ks, P, Gs0),
    ( random_between(1, 3, 1) -> reprise(Gs0, Gs) ; Gs = Gs0 ),
    maplist([_, C]>>random_member(C, [et, et, esperluette]), Ks, Cs).
tailles_a16(Ks) :-
    random_between(2, 3, G), length(Ks0, G), maplist([K]>>random_between(2, 3, K), Ks0),
    sum_list(Ks0, Total), ( Total =< 8 -> Ks = Ks0 ; tailles_a16(Ks) ).
groupes_de_tailles([], _, []).
groupes_de_tailles([K|Ks], P, [G|Gs]) :- length(G, K), append(G, Reste, P), groupes_de_tailles(Ks, Reste, Gs).
reprise([G1, G2|Gs], [G1, G2b|Gs]) :- last(G1, W), append(Debut, [_], G2), append(Debut, [W], G2b).

paires_a16(L, [[X, Y], [Z, W]]) :- vocabulaire(L, [X, Y, Z, W|_]).

:- begin_tests(coord_juxtaposition, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% --- lignes réelles ---------------------------------------------------------------------------------------------------------------
test(les_lignes_reelles_sont_une_disjonction_de_conjonctions, [forall(juxtapose_reel(N, L, Groupes))]) :-
    lire_avant([N]), avant(N, L, S0, Ne0, _, _), suffisante(N, L, S, Ne, St, Rs),
    controle_juxtaposes(L, N, S0, Ne0, Groupes, S, Ne, St, Rs).
test(chaque_groupe_present_etablit_la_ligne_reelle, [forall(unites_reelles(N, L, Groupes, Mots))]) :-
    suffisante(N, L, S, _, _, _),
    forall(( member(G, Groupes), \+ ( N == '42B741', L == fr, memberchk('père', G) ) ),     % « avec » : une relation, hors du graphe d'essai
           assertion(etablie(L, S, G))),
    forall(member(W, Mots), assertion(\+ etablie(L, S, [W]))).
test(la_definition_reelle_a_une_alternative_par_groupe, [forall(unites_reelles(N, L, Groupes, Mots))]) :-
    avant_def(N, L, def(T, [_|Reste], C, K, M)),
    definition_de(N, L, def(T1, E, C1, K1, M1)),
    findall(U, ( member(un_de(As), Reste), member(A, As), member(U, A) ), Extras),          % les parenthèses, inchangées
    controle_definition_juxtaposee(E, Groupes, Mots, Extras),
    assertion(def(T1, C1, K1, M1) =@= def(T, C, K, M)).
test(les_listes_reelles_a_un_coordinateur_exigent_les_trois_termes, [forall(un_seul_reel(N, L, Termes))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, _, St, _),
    controle_trois_exiges(N, L, Termes, S0, S, St).

% --- montages ---------------------------------------------------------------------------------------------------------------------
test(chaque_rattachement_de_deux_groupes, [forall(( member(L, [en, fr]), rattachement(F) ))]) :-
    paires_a16(L, Gs), controle_a16([m(F, L, Gs, [et, et])]).
% limite : le terme repris (« child » dans les deux groupes)
test(limite_terme_repris, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y, Z|_]),
    findall(m(F, L, [[X, Y], [Z, Y]], [et, et]), rattachement(F), Ms), controle_a16(Ms).
% limite : groupes inégaux ; dans un groupe, la virgule prend son coordinateur (« X, Y and Z, V and W ») ; et trois groupes
test(limite_groupes_de_trois_termes_et_trois_groupes, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y, Z, V, W, U|_]),
    findall(m(F, L, Gs, Cs),
            ( member(F, [chaine_unique, chaines_liees, appos]),
              member(Gs-Cs, [ [[X, Y, Z], [V, W]]-[et, et], [[X, Y], [Z, V, W]]-[et, et], [[X, Y], [Z, V], [W, U]]-[et, et, et] ]) ),
            Ms),
    controle_a16(Ms).
test(limite_esperluette, [forall(member(L, [en, fr]))]) :-
    paires_a16(L, Gs),
    controle_a16([m(chaine_unique, L, Gs, [esperluette, esperluette]), m(chaine_unique, L, Gs, [et, esperluette]),
                  m(appos, L, Gs, [esperluette, et])]).
test(juxtapositions_de_coordinations_tirees_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_juxtaposition : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(M, ( between(1, K, _), tirer_a16(M) ), Ms0),
    exclude([m(_, L, Gs, _)]>>( append(Gs, Ws), lexicale(L, Ws) ), Ms0, Ms),
    controle_a16(Ms).

% --- témoin négatif : un seul coordinateur avant le dernier terme reste la conjonction de tous (R1) ---------------------------------
test(x_virgule_y_et_z_reste_la_conjonction_des_trois, [forall(( member(L, [en, fr]), member(C, [et, esperluette]) ))]) :-
    vocabulaire(L, [X, Y, Z|_]), hote(N), simple(L, [virgule, C], [X, Y, Z], Js),
    avant_synthetique([cas(1, N, L, [partie(L, 1, propre, [], Js)])], [avant(1, compilation(_, _, _, S0, _, St0, _, _), _)]),
    lecture_synthetique(L, Js, ( definition_de(N, L, def(_, E, _, _, _)), suffisante(N, L, S, _, St, Rs) )),
    once(( maplist(disjoint_au_rang(S0), [1, 3, 5], [DX, DY, DZ]) )),
    assertion(\+ une_raison_de_retrait(Rs)),
    ( St0 == compilee -> assertion(St == compilee), assertion(porte_la_note(Rs)) ; assertion(St == St0) ),
    assertion(equivalentes(L, S, requete(N, et([DX, DY, DZ])))),
    forall(member(F, [DX, DY, DZ, et([DX, DY]), et([DX, DZ]), et([DY, DZ])]), assertion(n_implique_pas_formule(L, N, F, S))),
    assertion(etablie(L, S, [X, Y, Z])),
    controle_definition_juxtaposee(E, [[X, Y, Z]], [X, Y, Z], []).

:- end_tests(coord_juxtaposition).

% ================================================================================================================================
% Balayage : toutes les lignes de classe et de genre dont la partie propre a un « and », « et » ou « & ».
%   A6 : aucune note sur une ligne non_prise_en_charge.   A7 : aucun coordination_de_classe/2 dans la définition.
%   A2 : quand aucune chaîne conj n'encadre le « et », il ne reste jamais une union certifiée, et la ligne partielle le dit.
%   A1 / R1 : une ligne compilee qui porte la note n'a aucun groupe exigé qui réunisse deux des anciennes alternatives.
%   A1 et A2 : les notations compilées par gabarit (le nom sur gabarit) sont hors domaine (§ 1) et écartées.
% ================================================================================================================================

:- dynamic balayee/6, balayage_fait/0.

a_un_coordinateur_conjonctif(N, L) :-
    jetons(N, L, Js), a(Js, [and, et, '&']), \+ et_ou_du_libelle(N, L).

balayer :-
    (   balayage_fait -> true
    ;   findall(N-L, ( libelles_lus:partie(N, L, 1, _, _, _, _), a_un_coordinateur_conjonctif(N, L),
                       definitions:type_libelle(N, T), memberchk(T, [classe, genre]) ), Ps0),
        sort(Ps0, Ps), pairs_keys(Ps, Ns), lire_definitions_avant(Ns),
        forall(member(N-L, Ps),
               ( compilation_de(N, L, compilation(_, _, Ty, _, _, St, Rs, _)),
                 ( definitions:definition(N, L, D) -> true ; D = aucune ),
                 assertz(balayee(N, L, Ty, St, Rs, D)) )),
        assertz(balayage_fait),
        length(Ps, K), format(user_error, "coord_balayage : ~d lignes~n", [K])
    ).

% un « and » / « et » / « & » de la partie propre qu'aucune chaîne conj (une tête et ses conj) n'encadre : des membres de la chaîne de part
% et d'autre. Condition suffisante, et prudente, de « sans chaîne conj qui couvre ses deux côtés »
et_non_couvert(N, L) :-
    once(libelles_lus:partie(N, L, 1, _, _, _, Ph)),
    member(phrase(Ms), Ph), member(mot(I, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, Fd), memberchk(Fd, [and, et, '&']),
    \+ ( member(mot(_, _, _, _, _, H, conj, _, _), Ms),
           findall(D, member(mot(D, _, _, _, _, H, conj, _, _), Ms), Ds),
           min_member(Min, [H|Ds]), max_member(Max, [H|Ds]), Min < I, I < Max ),
    !.
ancienne_union(N, L, As) :- avant_definition(N, L, def(_, [un_de(As)|_], _, _, _)), As = [_, _|_].

afficher(Titre, Ds) :- ( Ds == [] -> true ; afficher_defauts(Titre, Ds) ).

:- begin_tests(coord_balayage, [condition(base_disponible), setup((preparer_la_base, balayer)), cleanup(retirer_registre)]).

test(aucune_note_sur_non_prise_en_charge) :-
    aggregate_all(count, balayee(_, _, _, non_prise_en_charge, _, _), K), assertion(K > 0),
    findall(N-L-Rs, ( balayee(N, L, _, non_prise_en_charge, Rs, _), nombre_de_notes(Rs, Kn), Kn > 0 ), Ds),
    afficher(a6, Ds), assertion(Ds == []).
test(aucun_marqueur_dans_les_definitions) :-
    findall(N-L, ( balayee(N, L, _, _, _, D), sub_term(M, D), nonvar(M), M = coordination_de_classe(_, _) ), Ds0), sort(Ds0, Ds),
    afficher(a7, Ds), assertion(Ds == []).
test(un_et_sans_conj_n_est_jamais_une_union_certifiee) :-
    findall(N-L-St-Rs, ( balayee(N, L, Ty, St, Rs, _), Ty \== gabarit, et_non_couvert(N, L), ancienne_union(N, L, _), \+ a_une_entree_lexicale(N, L),
                         \+ genre_hors_termes(N, L) ), Ls),                                                          % A11
    length(Ls, K), format(user_error, "coord_balayage : ~d lignes à union et « et » hors de toute chaîne conj~n", [K]), assertion(K >= 8),      % témoin de non-vacuité
    findall(N-L-compilee-Rs, member(N-L-compilee-Rs, Ls), Certifiees),
    afficher(a2_certifiees, Certifiees), assertion(Certifiees == []),
    findall(N-L-Rs, ( member(N-L-partielle-Rs, Ls), \+ une_raison_de_retrait(Rs) ), Muettes),
    afficher(a2_sans_raison, Muettes), assertion(Muettes == []).
test(une_ligne_compilee_renforcee_exige_chaque_ancienne_alternative) :-
    findall(N-L-E, ( balayee(N, L, Ty, compilee, Rs, def(_, E, _, _, _)), Ty \== gabarit, porte_la_note(Rs), ancienne_union(N, L, As),
                     member(un_de(G), E), aggregate_all(count, ( member(A, As), memberchk(A, G) ), Kg), Kg >= 2 ), Ds0),
    sort(Ds0, Ds),
    aggregate_all(count, ( balayee(_, _, _, compilee, Rs1, _), porte_la_note(Rs1) ), Kr), assertion(Kr >= 20),
    afficher(a1_groupe_reuni, Ds), assertion(Ds == []).
% A13, retrait seulement : la raison n'apparaît que sur une ligne partielle qui a une marque de fréquence
test(la_raison_de_frequence_n_est_que_sur_une_ligne_marquee_et_partielle) :-
    findall(N-L-St, ( balayee(N, L, _, St, Rs, _), raison_nommee(coordination_sous_frequence, Rs),
                      ( St \== partielle ; \+ a_une_marque_de_frequence(N, L) ) ), Ds),
    afficher(a13, Ds), assertion(Ds == []).

:- end_tests(coord_balayage).

a_une_marque_de_frequence(N, L) :- jetons(N, L, Js), mot_de_frequence(L, M), memberchk(M, Js), !.

% ================================================================================================================================
% Les échantillons à graine
% ================================================================================================================================

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_COORD', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 25122601 ).
taille(N) :- ( getenv('OEDIPAMAAS_N_COORD', T), atom_number(T, N0), integer(N0), N0 > 0 -> N = N0 ; N = 150 ).

% les mots (en minuscules) de la partie propre
mots_propres(N, L, Ms) :- once(libelles_lus:partie(N, L, 1, _, _, _, Ph)), Ph = [phrase(Ms)|_].
jetons(N, L, Js) :- mots_propres(N, L, Ms), findall(W, ( member(mot(_, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, W) ), Js).
coordinateur(W) :- memberchk(W, [and, et, or, ou, ',', ';', ':', '&']).

a(Js, Liste) :- member(J, Js), memberchk(J, Liste), !.
a_une_conjonction(N, L) :- jetons(N, L, Js), a(Js, [and, et, '&']).
a_une_disjonction(Js) :- a(Js, [or, ou]).
a_un_marqueur(N, L) :- jetons(N, L, Js), a(Js, [than, except, but, que, 'qu''', sauf, 'excepté', hormis]).
a_un_marqueur(N, L) :- jetons(N, L, Js), append(_, ['à', part|_], Js).                                    % A5
% « and/or » : une disjonction, malgré son « and »
et_ou_du_libelle(N, L) :-
    once(libelles_lus:partie(N, L, 1, _, Net, _, _)), downcase_atom(Net, B),
    ( sub_atom(B, _, _, _, 'and/or') ; sub_atom(B, _, _, _, 'et/ou') ), !.
disjonction_ou_rien(N, L) :- ( et_ou_du_libelle(N, L), jetons(N, L, Js), \+ sans_et_ou(Js) -> true ; \+ a_une_conjonction(N, L) ).
sans_et_ou(Js) :- member(C, [and, et, '&']), nth0(I, Js, C), J is I + 1, \+ nth0(J, Js, '/'), !.

% la ressource a-t-elle un lemme multimot « … and/et … » présent dans la partie propre (formes ou lemmes) ?
a_une_entree_lexicale(N, L) :-
    mots_propres(N, L, Ms),
    findall(F, ( member(mot(_, F0, _, _, _, _, _, _, _), Ms), downcase_atom(F0, F) ), Formes),
    findall(Lm, ( member(mot(_, _, Lm0, _, _, _, _, _, _), Ms), downcase_atom(Lm0, Lm) ), Lemmes),
    member(Suite, [Formes, Lemmes]),
    append(_, Reste, Suite), append(Pref, _, Reste), length(Pref, K), K >= 3, K =< 7,
    atomic_list_concat(Pref, ' ', W), lemme_multimot(L, W), !.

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
% R1 et R5, exhaustif : tous les libellés de classe et de genre faits de noms seuls coordonnés par « and » / « et » (et virgules), sans « or »,
% sans entrée lexicale composée, sans marqueur. La forme est lue dans l'analyse UD, pas dans le code testé.
% ================================================================================================================================

noms_coordonnes(Ms, K) :-
    \+ plusieurs_coordinateurs(Ms),                                       % A16 : R1 ne vaut que pour un seul coordinateur
    include([mot(_, _, _, U, _, _, _, _, _)]>>(U \== 'DET', U \== 'CCONJ', U \== 'PUNCT'), Ms, [mot(I, _, _, 'NOUN', _, 0, _, _, _)|Ts]),
    Ts \== [],
    forall(member(mot(_, _, _, U, _, H, D, _, _), Ts), ( U == 'NOUN', H == I, D == conj )),
    once(( member(mot(_, F, _, 'CCONJ', _, _, cc, _, _), Ms), downcase_atom(F, Fd), memberchk(Fd, [and, et, '&']) )),
    \+ ( member(mot(_, O, _, _, _, _, _, _, _), Ms), downcase_atom(O, Od), memberchk(Od, [or, ou, '/']) ),
    length(Ts, K0), K is K0 + 1.

plusieurs_coordinateurs(Ms) :-
    findall(x, ( member(mot(_, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, Fd), memberchk(Fd, [and, et, '&']) ), [_, _|_]).

% A4, A11 : un genre dont la définition a des unités hors des termes de sa partie propre (aspects de gabarit, parenthèses, héritage :
% un groupe de plus que celui de la partie propre, dans la définition d'avant) est entièrement hors domaine
genre_hors_termes(N, L) :- avant_def(N, L, def(genre, [_, _|_], _, _, _)).

lignes_de_forme(Ls) :-
    findall(Forme, ( libelles_lus:partie(Forme, _, 1, _, _, [], [phrase(Ms)]), noms_coordonnes(Ms, _) ), Ns0),
    sort(Ns0, Ns), lire_avant(Ns),
    findall(N-L-K, ( member(N, Ns), member(L, [en, fr]),
                     libelles_lus:partie(N, L, 1, _, _, [], [phrase(Ms)]), noms_coordonnes(Ms, K),
                     definitions:type_libelle(N, T), memberchk(T, [classe, genre]),
                     avant_definition(N, L, def(T, [un_de(As)|_], _, _, _)), length(As, K),
                     avant_requete(N, L, _, _, _, _),
                     \+ a_une_entree_lexicale(N, L), \+ a_un_marqueur(N, L), \+ genre_hors_termes(N, L) ), Ls0),
    sort(Ls0, Ls).

defaut_forme(N-L-_, D) :-
    avant_definition(N, L, def(_, E0, _, _, _)),
    definition_de(N, L, def(_, E, _, _, _)),
    attendus(E0, A0), groupes_tries(A0, A), groupes_tries(E, O),
    avant_requete(N, L, S0, _, St0, _),
    suffisante(N, L, S, _, St, Rs),
    (   O \== A -> D = definition(A, O)
    ;   une_raison_de_retrait(Rs) -> D = raison_de_retrait(Rs)
    ;   St0 == compilee, St \== compilee -> D = compilee_perdue(St, Rs)
    ;   St0 \== compilee, St == compilee -> D = compilee_gagnee(St0)
    ;   St0 == compilee, S \=@= S0, \+ porte_la_note(Rs) -> D = renforcee_sans_note(S0, S)
    ;   S0 = requete(_, _), S \= requete(_, _) -> D = suffisante_disparue(S)
    ;   S0 = requete(_, _), S \=@= S0, ( incluse(L, S, S0, R) -> true ; R = echec ), R \== oui
    ->  D = n_implique_pas_l_ancienne(S0, S, R)
    ).

afficher_defauts(Titre, Ds) :-
    length(Ds, K), format(user_error, "~w : ~d défaut(s)~n", [Titre, K]),
    forall(limit(15, member(D, Ds)), format(user_error, "  ~q~n", [D])).

:- begin_tests(coord_forme, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(chaque_terme_exige_statut_note_et_implication) :-
    lignes_de_forme(Ls), length(Ls, K),
    aggregate_all(count, ( member(N-L-_, Ls), avant_requete(N, L, _, _, compilee, _) ), Kc),
    format(user_error, "coord_forme : ~d lignes, dont ~d compilee avant~n", [K, Kc]),
    assertion(K >= 100), assertion(Kc >= 20),                        % non vacueux
    findall(N-L-D, ( member(P, Ls), P = N-L-_, defaut_forme(P, D) ), Ds),
    ( Ds == [] -> true ; afficher_defauts(forme, Ds) ),
    assertion(Ds == []).

:- end_tests(coord_forme).

% ================================================================================================================================
% R5 ; F-28 R4 : une ligne qui porte la note est au plus etablissable au codage, même famille justifiée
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

:- begin_tests(coord_plafond, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(la_ligne_renforcee_donne_etablissable_jamais_etabli, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, _, _, St, Rs), assertion(St == compilee), assertion(porte_la_note(Rs)),
    ligne(N, L, St, Rs, Ligne),
    code_de(Ligne, L, [X, Y], S), assertion(S == etablissable).
test(la_meme_ligne_sans_la_note_donne_etabli, [forall(paire(N, L, X, Y))]) :-   % témoin : la famille est bien justifiée
    suffisante(N, L, _, _, _, Rs), exclude([R]>>(R = renforcee(_)), Rs, Rs1),
    ligne(N, L, compilee, Rs1, Ligne),
    code_de(Ligne, L, [X, Y], S), assertion(S == etabli).
test(un_terme_seul_ne_donne_pas_un_code_etabli_ni_etablissable, [forall(paire(N, L, X, _))]) :-
    suffisante(N, L, _, _, St, Rs), ligne(N, L, St, Rs, Ligne),
    code_de(Ligne, L, [X], S), assertion(S \== etabli), assertion(S \== etablissable).
test(un_libelle_a_un_segment_n_est_pas_plafonne) :-               % limite
    suffisante('49E32', en, _, _, compilee, Rs), ligne('49E32', en, compilee, Rs, Ligne),
    code_de(Ligne, en, ['inorganic chemistry'], S), assertion(S == etabli).

:- end_tests(coord_plafond).

% ================================================================================================================================
% § 4 : le cas 11L61 fr, « 'De Civitate Dei', la Cité de Dieu de St Augustin »
%
% Deux termes juxtaposés (virgule, apposition : aucun cc) : R4, rien ne change. Mais DÉFAUT ANTÉRIEUR : le second terme compile en une
% conjonction contradictoire, meme(X, Y) et distincts(Y, X), déjà dans l'index d'avant ; inclusion.pl rend alors indetermine, même de la
% requête d'avant dans elle-même. Sous la v0.1 (apposition conjonctive), la règle propageait la contradiction à toute la suffisante ; sous la
% v0.2 la ligne ne doit pas changer. Le test d'implication est gardé strict et reste ROUGE tant que le défaut de lecture existe (§ 4 : « signalé
% comme défaut de lecture antérieur ») ; il ne s'exempte pas.
% ================================================================================================================================

contradictoire(requete(_, F)) :- contradictoire_(F).
contradictoire_(ou(Fs)) :- !, member(F, Fs), contradictoire_(F), !.
contradictoire_(F) :- conjoints(F, Cs), member(meme(X, Y), Cs), member(distincts(A, B), Cs), ( A-B == X-Y ; A-B == Y-X ), !.
conjoints(et(Fs), Cs) :- !, maplist(conjoints, Fs, Css), append(Css, Cs).
conjoints(ou(_), []) :- !.
conjoints(A, [A]).

:- begin_tests(coord_11l61, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(r4_la_ligne_11L61_fr_ne_change_pas) :-
    avant_def('11L61', fr, D0), definition_de('11L61', fr, D), assertion(D =@= D0),
    avant('11L61', fr, S0, Ne0, St0, _), suffisante('11L61', fr, S, Ne, St, Rs),
    assertion(S-Ne =@= S0-Ne0), assertion(St == St0), nombre_de_notes(Rs, K), assertion(K == 0).
test(temoin_la_contradiction_est_deja_dans_l_index_d_avant) :-
    avant('11L61', fr, S0, _, _, _), assertion(contradictoire(S0)),
    incluse(fr, S0, S0, R), assertion(R = indetermine(_)).
test(defaut_anterieur_la_suffisante_de_11L61_fr_implique_l_ancienne) :-
    avant('11L61', fr, S0, _, _, _), suffisante('11L61', fr, S, _, _, _),
    incluse(fr, S, S0, R),
    ( R == oui -> true ; format(user_error, "coord_11l61 : défaut de lecture antérieur, ~q~n", [R]) ),
    assertion(R == oui).

:- end_tests(coord_11l61).

% ================================================================================================================================
% § 1 : scènes, individus, récits, rubriques et notations à nom sur gabarit : inchangés
% ================================================================================================================================

inchangee_requete(N-L) :-
    (   once(avant_requete(N, L, S0, Ne0, _, _))
    ->  suffisante(N, L, S, Ne, _, Rs),
        (   S-Ne =@= S0-Ne0, nombre_de_notes(Rs, 0), \+ une_raison_de_retrait(Rs) -> true
        ;   format(user_error, "coord_inchanges : ~w ~w : avant ~q, après ~q, raisons ~q~n", [N, L, S0-Ne0, S-Ne, Rs]), fail )
    ;   true ).
inchangee_definition(N-L) :-
    (   once(avant_definition(N, L, D0))
    ->  definition_de(N, L, D),
        (   D =@= D0 -> true ; format(user_error, "coord_inchanges : ~w ~w : définition avant ~q, après ~q~n", [N, L, D0, D]), fail )
    ;   true ).

preparer_autres(Cle, Ps) :- echantillon(Cle, Ps), pairs_keys(Ps, Ns), lire_avant(Ns).

:- begin_tests(coord_inchanges, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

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
% Propriétés métamorphiques sur un échantillon de classes et de genres à coordination (R3, R4, R5, R6, § 4)
% ================================================================================================================================

% defaut_definition(+N-L, -Defaut)
defaut_definition(N-L, Defaut) :-
    once(avant_definition(N, L, def(T, E0, C0, K0, M0))),
    definition_de(N, L, def(T1, E, C, K, M)),
    E0 = [_|Reste],
    (   \+ def(T1, C, K, M) =@= def(T, C0, K0, M0) -> Defaut = autre_champ_change
    ;   \+ forall(member(un_de(O), E0), ( member(un_de(G), E), sous_groupe(N-L, G, O) )) -> Defaut = n_implique_pas(E0, E)
    ;   \+ forall(member(un_de(O), Reste), ( member(un_de(G), E), msort(G, S), msort(O, S) )) -> Defaut = autre_groupe_perdu(E0, E)
    ;   disjonction_ou_rien(N, L), E \== E0 -> Defaut = change_sans_conjonction(E0, E)         % R2, R4
    ).

% sous_groupe(+N-L, +Nouveau, +Ancien) : le groupe nouveau implique l'ancien. A16 : à plusieurs coordinateurs, une alternative nouvelle est
% la conjonction d'un groupe ; elle doit contenir une alternative ancienne. Ailleurs, chaque alternative nouvelle est une ancienne.
sous_groupe(N-L, G, O) :-
    (   once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)|_])), plusieurs_coordinateurs(Ms)
    ->  forall(member(A, G), ( member(B, O), subset(B, A) ))
    ;   subset(G, O) ).

% defaut_requete(+N-L, -Defaut, -Forte) : Forte = 1 si la suffisante est strictement plus forte
defaut_requete(N-L, Defaut, Forte) :-
    once(avant_requete(N, L, S0, Ne0, St0, _)),
    suffisante(N, L, S, Ne, St, Rs),
    juger_suffisante(N-L, S0, S, Forte, D1),
    premier_defaut([D1, statut(N-L, S0, S, St0, St, Rs), r3(N-L, Rs), necessaire(L, Ne0, Ne), inchangee(N-L, S0-Ne0, S-Ne, Rs),
                    hors_termes(N-L, S0-Ne0-St0, S-Ne-St, Rs)], Defaut).

premier_defaut([], aucun).
premier_defaut([C|Cs], D) :-
    ( controle(C, D0), D0 \== aucun -> D = D0 ; premier_defaut(Cs, D) ).

controle(statut(_, S0, S, St0, St, Rs), D) :-
    (   St0 \== compilee, St == compilee -> D = compilee_gagnee(St0)
    ;   St0 == compilee, St \== compilee, \+ une_raison_de_retrait(Rs) -> D = compilee_perdue_sans_raison_de_retrait(St, Rs)
    ;   St0 == compilee, St == compilee, S \=@= S0, \+ porte_la_note(Rs) -> D = renforcee_sans_note(S0, S)
    ;   D = aucun ).
controle(r3(N-L, Rs), D) :-
    jetons(N, L, Js),
    (   raison_nommee(portee_coordination_ambigue, Rs), \+ a_une_disjonction(Js) -> D = portee_ambigue_sans_disjonction
    ;   raison_nommee(coordination_sous_exception, Rs), \+ a_un_marqueur(N, L) -> D = sous_exception_sans_marqueur
    ;   raison_nommee(coordination_figee, Rs), \+ a_une_entree_lexicale(N, L) -> D = figee_sans_entree_lexicale
    ;   raison_nommee(coordination_incomplete, Rs), \+ a_une_conjonction(N, L) -> D = incomplete_sans_conjonction
    ;   raison_nommee(coordination_non_analysee, Rs), \+ a_une_conjonction(N, L) -> D = non_analysee_sans_conjonction
    ;   raison_nommee(coordination_sous_frequence, Rs), \+ a_une_marque_de_frequence(N, L) -> D = sous_frequence_sans_marque
    ;   D = aucun ).
controle(hors_termes(N-L, A, B, Rs), D) :-                % A11
    (   genre_hors_termes(N, L)
    ->  ( B =@= A, nombre_de_notes(Rs, 0), \+ une_raison_de_retrait(Rs) -> D = aucun ; D = genre_hors_termes_change(A, B, Rs) )
    ;   D = aucun ).
controle(necessaire(L, Ne0, Ne), D) :-                  % R6
    (   Ne0 == aucune -> ( Ne == aucune -> D = aucun ; D = necessaire_apparue(Ne) )
    ;   Ne == aucune -> D = necessaire_disparue(Ne0)
    ;   equivalentes(L, Ne, Ne0) -> D = aucun
    ;   D = necessaire_changee(Ne0, Ne) ).
controle(inchangee(N-L, A, B, Rs), D) :-                % R2, R4 : sans coordination conjonctive, rien ne change
    (   disjonction_ou_rien(N, L)
    ->  ( B =@= A, nombre_de_notes(Rs, 0) -> D = aucun ; D = change_sans_conjonction(A, B, Rs) )
    ;   D = aucun ).
controle(D, D) :- \+ functor(D, statut, _), \+ functor(D, r3, _), \+ functor(D, necessaire, _), \+ functor(D, inchangee, _),
    \+ functor(D, hors_termes, _).

juger_suffisante(_, aucune, S, 0, D) :- !, ( S == aucune -> D = aucun ; D = suffisante_apparue(S) ).
juger_suffisante(_, _, aucune, 0, aucun) :- !.          % aucune requête n'implique toute requête
juger_suffisante(_, S0, S, 0, aucun) :- S =@= S0, !.
juger_suffisante(_-L, S0, S, Forte, D) :-
    (   incluse(L, S, S0, R), R == oui
    ->  ( incluse(L, S0, S, R2), R2 == oui -> Forte = 0 ; Forte = 1 ), D = aucun
    ;   Forte = 0, ( incluse(L, S, S0, V) -> true ; V = echec ),
        % toujours un défaut ; le nom distingue une cause antérieure à la règle (§ 4)
        ( contradictoire(S) -> D = indetermine_suffisante_contradictoire(S0, S, V) ; D = n_implique_pas_l_ancienne(S0, S, V) )
    ).

:- begin_tests(coord_metamorphique, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(definitions_implication_et_inchangees_sans_conjonction) :-
    preparer_classes(Ps), assertion(Ps \== []),
    findall(P-D, ( member(P, Ps), P = N-L, once(avant_definition(N, L, _)), defaut_definition(P, D) ), Ds),
    ( Ds == [] -> true ; afficher_defauts(definitions, Ds) ),
    assertion(Ds == []).
test(suffisante_statut_raisons_et_necessaire) :-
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
% R7 : le typage K est identique. Trois calculs en parallèle (sous-processus, aide_coord_classes.pl) : avant (code d'avant, définitions de
% l'index d'avant), après (code courant, définitions recalculées), et un contrôle de sensibilité (code d'avant, groupes coupés).
% ================================================================================================================================

calcul_typage(Code, Mode, Sortie, Pid) :-
    getenv('OEDIPAMAAS_BASE', Base), dossier_avant(Avant),
    tmp_file(coord_typage, Sortie),
    aide([Code, Base, Avant, Sortie, Mode], Pid).

typage(Resultats) :-
    (   typage_memo(Resultats) -> true
    ;   racine(R), code_avant(CodeAvant),
        calcul_typage(CodeAvant, index, F1, P1),
        calcul_typage(R, vif, F2, P2),
        calcul_typage(CodeAvant, coupe, F3, P3),
        maplist([P, St]>>process_wait(P, St), [P1, P2, P3], Sts),
        ( Sts == [exit(0), exit(0), exit(0)] -> true ; throw(error(calcul_du_typage_en_echec(Sts), _)) ),
        maplist(lire_resultat, [F1, F2, F3], Resultats),
        maplist(delete_file, [F1, F2, F3]),
        assertz(typage_memo(Resultats))
    ).

:- begin_tests(coord_typage, [condition(base_disponible)]).

% le résumé (nombre de définitions à plusieurs têtes) décrit l'ENTRÉE, que la règle peut changer : seul le résultat du typage est comparé
test(le_typage_est_exactement_celui_d_avant) :-
    typage([resultat(R1, U1, E1), resultat(R2, U2, E2), _]),
    format(user_error, "coord_typage : avant ~w, après ~w (en-têtes, en-têtes à plusieurs têtes, unités)~n", [R1, R2]),
    R1 = resume(NP1, _, NU1), R2 = resume(NP2, _, NU2),
    assertion(NP1-NU1 == NP2-NU2), assertion(resultat(U1, E1) =@= resultat(U2, E2)).
test(temoin_le_calcul_n_est_pas_vide_et_l_union_compte) :-       % limite : des en-têtes à plusieurs têtes
    typage([resultat(resume(NP, NPl, NU), _, _)|_]),
    assertion(NP > 0), assertion(NPl > 0), assertion(NU > 0).
test(la_comparaison_voit_une_union_perdue) :-                    % négatif : des groupes coupés changent le résultat
    typage([resultat(_, U1, E1), _, resultat(_, U3, E3)]),
    assertion(resultat(U1, E1) \=@= resultat(U3, E3)).

:- end_tests(coord_typage).

% ================================================================================================================================
% Déterminisme
% ================================================================================================================================

deterministe(N-L) :-
    findall(D, definitions:definition(N, L, D), Ds), Ds = [D1|_], forall(member(D2, Ds), D2 =@= D1),
    compilation_de(N, L, C1), abolish_all_tables, compilation_de(N, L, C2), C1 =@= C2.

:- begin_tests(coord_determinisme, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(cas_explicites, [forall(conj(N, L, _, _))]) :- assertion(deterministe(N-L)).
test(echantillon) :-
    preparer_classes(Ps),
    include([N-L]>>once(avant_definition(N, L, _)), Ps, Qs0), length(Qs0, K),
    ( K > 40 -> length(Qs, 40), append(Qs, _, Qs0) ; Qs = Qs0 ),
    exclude(deterministe, Qs, Faux), assertion(Faux == []).

:- end_tests(coord_determinisme).
