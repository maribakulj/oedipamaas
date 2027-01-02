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
      A19 un dépendant (amod, nmod, acl, complément prépositionnel) placé hors de l'étendue d'une coordination conjonctive (avant le premier
          terme ou après le dernier) et rattaché à un seul terme : la suffisante prend la lecture distribuée (le dépendant sur chaque terme),
          qui implique la lecture locale ; entre deux termes il reste local ; une disjonction ne distribue rien. Les lignes compilee gardent
          leur statut, avec la note. L'attendu « le dépendant sur le terme T » est la requête que le code d'AVANT produit pour la lecture
          réduite à « T et le dépendant » ; la lecture locale est l'union d'avant.
      A20 (b) pas de distribution vers un terme qui porte déjà un dépendant de même relation UD (73C841 fr, 11P911) ; (c) l'inclusion se juge
          contre main (definitions, requetes_iconclass, inclusion et satisfaction sont identiques entre 7148226b, le code d'avant, et
          origin/main b5d2d087) ; (d) 91E73 fr : « en prière » est distribué selon A19.
      A21 (remplace A18 et A20 a) une classe qui porte à la fois un comitatif (« with », « avec ») et une coordination est ambiguë : abstention
          nommée coordination_portee_comitative, partielle, lecture de main (union) gardée, aucun renforcement, quel que soit le rattachement UD.
          A20 b précisé : même relation = étiquette UD entière (nmod:poss n'est pas nmod) ; « porte déjà » = dépendant direct du conjoint qui
          recevrait le dépendant partagé.
      A22 (26/12 au soir ; restreint A21, précise A19 et A20 b). D1 : l'abstention comitative n'est posée que si, après le comitatif, une
          virgule ou un point-virgule que ne suit aucun coordinateur ouvre un autre segment de la coordination ; la condition se lit sur le
          texte, jamais sur le rattachement UD. Sinon R1 puis A19 : tous les termes sont exigés. D2 : un partage bloqué par A20 (b) reçoit la
          raison partage_non_distribue ; aucun mot de métalangage n'est traité à part. C1 : la condition distribuée reprend le terme tel
          qu'il est compilé (mêmes listes de noms, synonymes compris). C2 : quand un terme est une disjonction, elle est posée dans chaque
          branche.
      A23 (27/12, précise A22). (1) retiré par A24. (2) « ouvre un autre segment » : au moins un mot suit le séparateur libre (une ponctuation
          n'est pas un mot). (3) « X with Y and Z » : le comitatif porte sur la coordination entière, rien n'est redit. (4) 11I4262 en reçoit la
          raison de partage : voulu. (5) la définition de 42B113 en (non sa suffisante ni sa nécessaire) ne nomme pas « son » : défaut antérieur
          de main, limite connue, constatée par un test. (6) C2, dépendant du porteur à côté d'une disjonction (7 lignes) : limite, condition
          plus faible et sûre.
      A24 (27/12, retire A23 (1)). Une ligne dont un partage est bloqué n'a pas une suffisante qui implique la lecture partagée :
          partage_non_distribue reste une raison bloquante, la ligne est au plus partielle, jamais compilee. La limite (6) est complétée par 19
          lignes (1 en, 18 fr) où l'alternative du porteur est ou contient le dépendant et ne reçoit rien, et par 31E113 en (« last » fondu dans
          « last word ») ; listes au document de mesures.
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

    NON TRANCHÉ PAR A19 À A22 : un dépendant hors étendue d'une juxtaposition de coordinations (A16) ; les possessifs pronominaux comme
    dépendants à distribuer et les noms composés (compound) ; la raison comitative sous une disjonction, sur une ligne non_prise_en_charge ou
    à notation à parenthèse (compilation par gabarit), et l'effet des autres règles de retrait sur la même ligne ; la formule qu'une ligne des
    limites d'A23 (6) et d'A24 devrait avoir (les listes viennent d'une mesure du moteur : seuls « partielle » et « sûre » sont jugés) ; une branche d'un terme disjonctif qui ne contient pas le nom du terme et suffit seule
    (lue juxtaposée, A1) ; ce qu'est le « comitatif » quand « with » est instrumental (lu ici : même règle).

    GROUPES (préfixe coord_) : registre, registre_compile ; reference ; definition (R1, R2, R4, § 1) ; disjonction (R2) ; requete (R1, R5, R6) ;
    genre (R6) ; hors_termes (A11) ; retire (A12) ; sous_frequence (A13) ; juxtaposition (A16) ; comitatif_reel, comitatif, comitatif_metamorphique
    (A21, A22 D1) ; distribution, distribution_reelle (A19, A20 b) ; partage (A22 D2, A24) ; limites (A23 (6), A24) ; noms (A22 C1) ; terme_disjonctif (A22 C2) ; abstention (R3, A1, A2, A5) ; synthetique (R1 à R4, A5, lectures écrites par le test, générateur) ; incomplete (A1,
    générateur) ; non_analysee (A2, générateur) ; frequence (A3, générateur) ; gabarit_de_genre (A4) ; balayage (A1, A2, A6, A7, exhaustif
    sur les classes et genres à « and » / « et » / « & ») ; forme (R1, R5, exhaustif) ; plafond (R5, F-28 R4) ; 11l61 (§ 4) ; inchanges
    (§ 1) ; metamorphique (R3, R4, R5, R6, § 4) ; typage (R7) ; determinisme.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(activation_coord_classes, []).   % la règle est une option désactivée par défaut
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module(connaissances_essai, []).
:- use_module(familles_d_essai, []).
:- use_module(subsomption_d_essai, [subsume_requete/2]).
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

% ---- Lecture de la base : attendus écrits sur la lecture UDPipe ------------------------------------------------------------------
% L'analyseur est celui que la base DÉCLARE (libelles_lus.code.empreinte, paramètre analyseur/1 : udpipe1 ou stanza) ; absent ou
% inconnu : erreur, aucun repli. Certains attendus de ce fichier décrivent l'arbre d'UDPipe (D18 bis : la base courante est lue par
% Stanza). Ils se jouent sur une base UDPipe déclarée et sont annoncés sautés sinon ; chacun porte son motif (udpipe_seul/3).
analyseur_de_la_base(A) :-
    getenv('OEDIPAMAAS_BASE', B),
    directory_file_path(B, 'libelles_lus.code.empreinte', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, code_produit(_, _, _, _, _, _, Ps), []), close(S)),
    (   memberchk(analyseur(A0), Ps), memberchk(A0, [udpipe1, stanza]) -> A = A0 ; domain_error(analyseur_de_la_base, Ps) ).
lecture_udpipe :-
    analyseur_de_la_base(A),
    (   A == udpipe1 -> true
    ;   format(user_error, "SAUTÉ : attendu écrit sur la lecture UDPipe ; base lue par ~w~n", [A]), fail ).
lecture_stanza :- analyseur_de_la_base(stanza).
% l'instance ne porte pas d'attendu écrit sur une autre lecture que celle de la base
applicable(Test, Instance) :- \+ udpipe_seul(Test, Instance, _) -> true ; analyseur_de_la_base(udpipe1).
% un témoin d'entrée qui ne vaut que sur la lecture UDPipe : vérifié sur une base UDPipe, annoncé sauté sinon
temoin_udpipe(Motif, But) :-
    (   analyseur_de_la_base(udpipe1) -> assertion(But)
    ;   format(user_error, "SAUTÉ : témoin de lecture UDPipe (~w)~n", [Motif]) ).

% udpipe_seul(Test, Instance, Motif)
udpipe_seul(exige, '11T'-fr, 'Stanza lit Enfer et Purgatoire NOUN : l\'attendu nom(PURGATOIRE) est celui du PROPN d\'UDPipe ; voir exige_stanza/3').
udpipe_seul(abstention, '12A73'-fr, 'Stanza lit « mariage et divorce » en chaîne conj bien formée (A2 sans objet) ; voir sans_abstention_stanza/2').
udpipe_seul(abstention, '11L5'-fr, 'Stanza lit la chaîne complète (Droit, éthique, sciences en conj), comme en anglais ; voir sans_abstention_stanza/2').
udpipe_seul(abstention, '11P162'-fr, 'Stanza lit deux chaînes, « ou » et « et », sous vs : l\'attendu suppose une seule chaîne ; aucun attendu spécifié').
udpipe_seul(frequence, '91E73'-en, 'Stanza lit « pray » VERB racine et « shrine » en obl : la région n\'est pas un conjoint').
udpipe_seul(frequence, '91E73'-fr, 'Stanza lit « sanctuaire » en nmod de Deucalion : la région n\'est pas un conjoint').
udpipe_seul(sous_frequence, '73A36'-fr, 'Stanza rattache « parfois de Dieu » à « anges » (dépendant) et non à la liste définie').
udpipe_seul(comitatif_abstention, '71F512'-en, 'Stanza lit « departs » VERB racine : scène, hors de la règle (classe et genre)').
udpipe_seul(comitatif_abstention, '71D178'-en, 'Stanza lit « empty » VERB racine : scène, hors de la règle').
udpipe_seul(comitatif_abstention, '73B83211'-en, 'Stanza lit « present » VERB racine : scène, hors de la règle').

% la référence « sans la règle » pour les attendus qui reprennent le terme tel que le moteur le compile (A22, « tel qu'il est déjà
% compilé » ; § 1, « inchangés ») : le code courant, option de coordination désactivée. L'héritage des noms (E-H,
% docs/mesures/HERITAGE_NOMS_2612.md) a changé ces lectures depuis le code 7148226b. Les mémos de la
% référence 7148226b sont mis de côté puis restaurés : les deux références ne se mélangent pas.
memo_de_reference(avant_requete(_, _, _, _, _, _)).
memo_de_reference(avant_compile(_)).
memo_de_reference(jugees_memo(_)).
:- meta_predicate avec_reference_sans_option(0).
avec_reference_sans_option(But) :-
    racine(R),
    findall(M, ( memo_de_reference(M), predicate_property(M, dynamic), call(M) ), Memos),
    (   getenv('OEDIPAMAAS_CODE_AVANT', Ancien) -> true ; Ancien = '' ),
    setup_call_cleanup(
        ( oublier_memos, setenv('OEDIPAMAAS_CODE_AVANT', R), setenv('OEDIPAMAAS_AIDE_SANS_OPTION', '1') ),
        But,
        ( setenv('OEDIPAMAAS_CODE_AVANT', Ancien), unsetenv('OEDIPAMAAS_AIDE_SANS_OPTION'),
          oublier_memos, maplist([M]>>assertz(M), Memos) )).
oublier_memos :- forall(memo_de_reference(M), retractall(M)).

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

% les raisons de retrait : R3 (a, b, c), A1, A2, A13, A21, A22 (D2) confirmée bloquante par A24
raisons_de_retrait([portee_coordination_ambigue, coordination_sous_exception, coordination_figee,
                    coordination_incomplete, coordination_non_analysee, coordination_sous_frequence,
                    coordination_portee_comitative, partage_non_distribue]).
raison_nommee(Nom, Rs) :- member(R, Rs), nonvar(R), functor(R, Nom, _), !.
une_raison_de_retrait(Rs) :- raisons_de_retrait(Ns), member(Nom, Ns), raison_nommee(Nom, Rs), !.

% --- K d30 (l'inclusion, § 4) et le K d'essai (satisfaction, codage) --------------------------------------------------

k_d30(K) :- oedipamaas:choisir_k(o{k: historique, k_convention: d30}, KInfo), get_dict(module, KInfo, K).
k_essai(K) :- k04(connaissances_essai, [en, fr], K).

incluse(L, Q1, Q2, R) :- k_d30(K), once(inclusion:inclusion(K, aucune, Q1, Q2, [langue_requete(L)], R0)), R = R0.
% incluse_essai/4 : le K d'essai, où chaque mot est son propre type : les cas écrits à la main portent sur la FORME logique, sans synonymie
% (physician / doctor sont un même synset de WordNet). Le § 4 (implique l'ancienne) reste jugé avec K d30.
incluse_essai(L, Q1, Q2, R) :- k_essai(K), once(inclusion:inclusion(K, aucune, Q1, Q2, [langue_requete(L)], R0)), R = R0.
% « pas de gain » : S implique S0. Deux preuves admises : (a) l'inclusion du noyau répond oui ; (b) seulement quand elle répond
% indetermine (le noyau en a le droit, sur « meme » par exemple), la θ-subsomption de subsomption_d_essai.pl, sans code du moteur.
% Un « non » reste un échec, comme un indetermine sans subsomption ; les deux formules sont alors affichées.
sans_gain(L, S, S0) :-
    incluse(L, S, S0, R),
    (   preuve_sans_gain(R, S, S0) -> true
    ;   format(user_error, "sans_gain non prouvé (inclusion : ~q)~n    S  = ~q~n    S0 = ~q~n", [R, S, S0]), fail ).
preuve_sans_gain(R, _, _) :- R == oui, !.
preuve_sans_gain(R, S, S0) :- nonvar(R), R = indetermine(_), subsume_requete(S, S0).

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

% ================================================================================================================================
% La preuve de « pas de gain » par θ-subsomption (aide subsomption_d_essai.pl). Sans base. Chaque requête porte la notation t.
% ================================================================================================================================

q_meme(requete(t, et([nom(v(x), ['JOHN']), nom(v(y), ['BAPTIST']), meme(v(x), v(y))]))).

% (S, S0, attendu) : attendu oui quand la subsomption doit prouver que S implique S0
cas_subsomption(renommage, et([nom(v(x), ['A']), relation(v(x), with, v(y))]),
                et([relation(v(a), with, v(b)), nom(v(a), ['A'])]), oui).
cas_subsomption(conjoint_de_plus, et([nom(v(x), ['A']), type(v(y), b), relation(v(x), with, v(y))]),
                et([nom(v(x), ['A']), type(v(y), b)]), oui).
cas_subsomption(distincts_exige_absent, et([nom(v(x), ['A']), nom(v(y), ['B'])]),
                et([nom(v(x), ['A']), nom(v(y), ['B']), distincts(v(x), v(y))]), non).          % gain réel
cas_subsomption(branche_non_couverte, ou([nom(v(x), ['A']), nom(v(x), ['B'])]), nom(v(z), ['A']), non).
cas_subsomption(chaque_branche_couverte, ou([nom(v(x), ['A']), nom(v(x), ['B'])]), ou([nom(v(z), ['B']), nom(v(z), ['A'])]), oui).
cas_subsomption(une_branche_de_s0_suffit, nom(v(x), ['A']), ou([nom(v(z), ['B']), nom(v(z), ['A'])]), oui).
cas_subsomption(disjonction_sous_conjonction, et([type(v(y), c), ou([nom(v(x), ['A']), nom(v(x), ['B'])])]),
                et([type(v(y), c), nom(v(x), ['A'])]), non).
cas_subsomption(liste_de_noms_plus_large_dans_s0, nom(v(x), ['A']), nom(v(x), ['A', 'AA']), non).    % aucune inclusion de listes
cas_subsomption(liste_de_noms_plus_large_dans_s, nom(v(x), ['A', 'AA']), nom(v(x), ['A']), non).
cas_subsomption(meme_variable_deux_types, et([type(v(x), a), type(v(y), b)]), et([type(v(z), a), type(v(z), b)]), non).
cas_subsomption(distincts_ordre_strict, et([distincts(v(x), v(y)), nom(v(x), ['A']), nom(v(y), ['B'])]),
                et([distincts(v(y), v(x)), nom(v(x), ['A']), nom(v(y), ['B'])]), non).
cas_subsomption(arite, relation(v(x), with, v(y)), relation(v(x), on, v(y)), non).

% une conjonction tirée au hasard, sans « meme »
atome_tire(A) :-
    random_member(X, [v(x), v(y), v(z)]), random_member(Y, [v(x), v(y), v(z)]), random_member(T, [a, b, c]),
    random_member(A, [type(X, T), nom(X, [T]), propriete(X, T), relation(X, T, Y)]).
renommer(v(x), v(m)). renommer(v(y), v(n)). renommer(v(z), v(o)).
atome_renomme(type(X, T), type(X1, T)) :- renommer(X, X1).
atome_renomme(nom(X, K), nom(X1, K)) :- renommer(X, X1).
atome_renomme(propriete(X, T), propriete(X1, T)) :- renommer(X, X1).
atome_renomme(relation(X, T, Y), relation(X1, T, Y1)) :- renommer(X, X1), renommer(Y, Y1).

controle_subsomption_tiree(_) :-
    random_between(1, 5, N), length(As, N), maplist(atome_tire, As),
    random_permutation(As, Ps), random_between(1, N, K), length(Pris, K), append(Pris, _, Ps),
    maplist(atome_renomme, Pris, Pris1),
    S = requete(t, et(As)), S0 = requete(t, et(Pris1)),
    assertion(subsume_requete(S, S0)),                                        % un sous-ensemble renommé est impliqué
    assertion(\+ subsume_requete(S, requete(t, et([type(v(m), absent)|Pris1])))),   % un atome que S n'a pas : refus
    % sûreté de l'aide, contre le noyau : ce qu'elle prouve n'est jamais réfuté par un contre-exemple
    incluse_essai(en, S, S0, R), assertion(R \= non(_)).

:- begin_tests(coord_subsomption).

test(q_dans_q_avec_meme) :-
    q_meme(Q), assertion(subsume_requete(Q, Q)),
    incluse_essai(en, Q, Q, R), assertion(preuve_sans_gain(R, Q, Q)).     % le noyau répond oui ou indetermine
test(table, [forall(cas_subsomption(_, F, F0, Attendu))]) :-
    ( subsume_requete(requete(t, F), requete(t, F0)) -> Obtenu = oui ; Obtenu = non ),
    assertion(Obtenu == Attendu).
test(un_indetermine_sans_subsomption_est_un_echec, [fail]) :-
    preuve_sans_gain(indetermine(essai), requete(t, nom(v(x), ['A'])), requete(t, nom(v(x), ['B']))).
test(un_non_reste_un_echec_meme_subsume, [fail]) :-
    q_meme(Q), preuve_sans_gain(non(essai), Q, Q).
test(un_terme_inconnu_du_langage_est_une_erreur, [error(domain_error(atome_de_requete, _), _)]) :-
    subsume_requete(requete(t, nom(v(x), ['A'])), requete(t, non(nom(v(x), ['A'])))).
test(requetes_tirees_au_hasard, [forall(member(Source, [fixe, variable]))]) :-
    ( Source == fixe -> G = 20270101 ; graine(G) ),
    format(user_error, "coord_subsomption : graine ~d (OEDIPAMAAS_GRAINE_COORD)~n", [G]),
    set_random(seed(G)),
    numlist(1, 100, Is), maplist(controle_subsomption_tiree, Is).

:- end_tests(coord_subsomption).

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
% SPEC_GENRE v0.2, G5 : « hand », « cross », « chalice », « dove » ne sont pas des mots de genre ; une alternative d'un terme exigé n'est
% dicible que si tous ses mots sont de genre : aucun terme n'est dicible, la ligne n'a pas de requête (G2). g2 : rien à exiger
exige('11B22', en, g2).
exige('11B23', en, g2).
% la lecture Stanza de 11T fr : deux noms communs (NOUN), donc deux types (comme en anglais, hell et purgatory)
exige_stanza('11T', fr, [type(v(z), enfer), type(v(z), purgatoire)]).

genre_sans_requete_v02(N) :- memberchk(N, ['11B22', '11B23']).
juger_g2_v02(N, L) :-
    suffisante(N, L, S, Ne, St, Rs),
    assertion(S-Ne-St-Rs == aucune-aucune-non_prise_en_charge-[genre_sans_mot_de_genre]).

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

% les instances écartées d'un groupe « forall » ne laissent aucune trace : elles sont annoncées ici, avec leur motif
:- begin_tests(coord_lecture, [condition(base_disponible)]).

test(instances_ecartees_de_cette_lecture_annoncees) :-
    analyseur_de_la_base(A),
    forall(( A \== udpipe1, udpipe_seul(Test, Instance, Motif) ),
           format(user_error, "SAUTÉ : instance ~w ~w, lecture UDPipe seulement : ~w~n", [Test, Instance, Motif])).

:- end_tests(coord_lecture).

:- begin_tests(coord_requete, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% SPEC_GENRE v0.2 G5 (11B22, 11B23) : aucun terme n'est dicible, G2
test(la_suffisante_exige_chaque_terme, [forall(exige(N, L, g2))]) :-
    juger_g2_v02(N, L).
test(la_suffisante_exige_chaque_terme, [forall(( exige(N, L, Atomes), Atomes \== g2, applicable(exige, N-L) ))]) :-
    suffisante(N, L, S, _, _, _),
    assertion(S = requete(_, _)),
    forall(member(A, Atomes), ( implique(L, S, A) -> true ; format(user_error, "~w ~w : ~q n'implique pas ~q~n", [N, L, S, A]), fail )).
test(la_suffisante_exige_chaque_terme_lecture_stanza, [condition(lecture_stanza), forall(exige_stanza(N, L, Atomes))]) :-
    suffisante(N, L, S, _, _, _),
    assertion(S = requete(_, _)),
    forall(member(A, Atomes), ( implique(L, S, A) -> true ; format(user_error, "~w ~w : ~q n'implique pas ~q~n", [N, L, S, A]), fail )).
% R5 : une ligne compilee le reste et porte la note ; une ligne partielle le reste
% SPEC_GENRE v0.2 G2 (11B22, 11B23) : non_prise_en_charge, la raison du genre seule, sans note
test(statut_et_note, [forall(exige(N, L, g2))]) :-
    juger_g2_v02(N, L).
test(statut_et_note, [forall(( exige(N, L, A), A \== g2 ))]) :-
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
% SPEC_GENRE v0.2 G2 et G3 (11B22, 11B23) : la nécessaire est aucune par G2
test(la_necessaire_equivaut_a_l_ancienne, [forall(exige(N, L, g2))]) :-
    juger_g2_v02(N, L).
test(la_necessaire_equivaut_a_l_ancienne, [forall(( exige(N, L, A), A \== g2 ))]) :-
    avant(N, L, _, Ne0, _, _), suffisante(N, L, _, Ne, _, _),
    (   Ne0 = requete(_, _) -> assertion(Ne = requete(_, _)), assertion(equivalentes(L, Ne, Ne0))
    ;   assertion(Ne == aucune) ).
% SPEC_GENRE G1 : pour les lignes de genre (23M11, 43A343, 48C30, 48C90111), la suffisante de l'avant est restreinte aux mots de genre.
test(sans_coordination_conjonctive_sans_note_ni_changement, [forall(inchange_cas(N, L, _))]) :-
    avant(N, L, S0, Ne0, St0, _), suffisante(N, L, S, Ne, St, Rs),
    assertion(attendue_sous_g1(L, q(S0, Ne0, St0, libre), q(S, Ne, St, Rs))), nombre_de_notes(Rs, K), assertion(K == 0).
test(une_disjonction_reste_etablie_par_un_seul_terme) :-
    suffisante('31A5349', en, S, _, _, _), assertion(etablie(en, S, [moustache])).

:- end_tests(coord_requete).

% ================================================================================================================================
% SPEC_GENRE (v0.1 et v0.2) G1 à G3 : dans la suffisante d'un genre, seuls les mots de genre restent (genre/1 ou genre_mode/1, ou composé dont
% la tête, dernier mot en anglais et premier en français, est dans genre/1) ; la nécessaire est inchangée, ou aucune par G2. Les tests qui
% comparaient la ligne d'un genre à « l'avant » comparent à l'avant ainsi restreint. Listes recopiées de la spécification (genre/1, genre_mode/1).
% ================================================================================================================================

genre_1_spec([landscape, seascape, portrait, view, veduta, cityscape, townscape, panorama, representation, 'still-life', depiction,
              paysage, marine, vue, 'représentation', 'nature morte', portraiture]).
mot_de_genre_spec(_, W) :- genre_1_spec(G), memberchk(W, G), !.
mot_de_genre_spec(_, W) :- memberchk(W, [portray, depict, represent, portraiturer, 'représenter', figurer]), !.
% v0.2 : en anglais le composé se coupe aussi au trait d'union ; en français un mot à trait d'union n'est pas coupé
mot_de_genre_spec(fr, W) :- atomic_list_concat([T, _|_], ' ', W), genre_1_spec(G), memberchk(T, G).
mot_de_genre_spec(en, W) :-
    atomic_list_concat(Ms, ' ', W), last(Ms, D), atomic_list_concat(Ps, '-', D), last(Ps, F),
    genre_1_spec(G),
    (   Ms = [_, _|_], memberchk(D, G) -> true ; ( Ms = [_, _|_] -> true ; Ps = [_, _|_] ), memberchk(F, G) ).

% sous_g1(+L, +Suffisante0, -Suffisante) : une disjonction de genres est restreinte (aucune si rien ne reste) ; le reste est inchangé
sous_g1(L, requete(N, F0), S) :-
    ( F0 = ou(As) -> true ; As = [F0] ), forall(member(A, As), A = genre(_)), !,
    include({L}/[genre(W)]>>mot_de_genre_spec(L, W), As, Gs),
    (   Gs == [] -> S = aucune ; Gs = [G] -> S = requete(N, G) ; S = requete(N, ou(Gs)) ).
sous_g1(_, S, S).

% la ligne attendue d'après « l'avant » : nécessaire et statut inchangés, ou G2
attendue_sous_g1(L, q(S0, Ne0, St0, Rs0), q(S, Ne, St, Rs)) :-
    sous_g1(L, S0, S1),
    (   S1 == aucune, S0 \== aucune
    ->  S == aucune, Ne == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre]
    ;   S-Ne =@= S1-Ne0, St == St0, ( Rs0 == libre -> true ; Rs =@= Rs0 ) ).

% lecture_inchangee/1, la suffisante d'un genre restreinte (G1)
lecture_inchangee_sous_g1(N-L) :-
    valeurs(N, L, S0-Ne0-_-_-D0, S-Ne-_-Rs-D),
    (   D =@= D0, sous_g1(L, S0, S1), S-Ne =@= S1-Ne0, nombre_de_notes(Rs, 0) -> true
    ;   format(user_error, "coord_comitatif : lecture de main perdue ~w ~w~n    ~q~n    ~q~n", [N, L, D0-S0, D-S]), fail ).

% ================================================================================================================================
% R6 : pour un genre, nécessaire et suffisante sont deux termes distincts
% ================================================================================================================================

genre_coord('11B22', en, genre(hand)).
genre_coord('11B23', en, genre(chalice)).

:- begin_tests(coord_genre, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% SPEC_GENRE v0.2 G2 et G5 : 11B22 et 11B23 en, les deux lignes de genre_coord, n'ont aucun terme dicible ; chaque test juge G2 pour elles
test(la_necessaire_et_la_suffisante_sont_distinctes, [forall(( genre_coord(N, L, _), genre_sans_requete_v02(N) ))]) :-
    juger_g2_v02(N, L).                                          % v0.2 : ni suffisante ni nécessaire à distinguer
test(la_necessaire_et_la_suffisante_sont_distinctes, [forall(( genre_coord(N, L, _), \+ genre_sans_requete_v02(N) ))]) :-
    suffisante(N, L, S, Ne, _, _),
    assertion(S \=@= Ne),
    incluse_essai(L, Ne, S, R), assertion(R = non(_)).           % la nécessaire n'exige pas la coordination
test(la_necessaire_garde_l_union, [forall(( genre_coord(N, L, _), genre_sans_requete_v02(N) ))]) :-
    juger_g2_v02(N, L).                                          % v0.2 : la nécessaire est aucune par G2, l'union n'est plus gardée
test(la_necessaire_garde_l_union, [forall(( genre_coord(N, L, _), \+ genre_sans_requete_v02(N) ))]) :-
    avant(N, L, _, Ne0, _, _), suffisante(N, L, _, Ne, _, _), assertion(equivalentes(L, Ne, Ne0)).
test(la_suffisante_implique_la_necessaire, [forall(( genre_coord(N, L, _), genre_sans_requete_v02(N) ))]) :-
    juger_g2_v02(N, L).                                          % v0.2 : pas de suffisante, donc aucune implication à tenir
test(la_suffisante_implique_la_necessaire, [forall(( genre_coord(N, L, _), \+ genre_sans_requete_v02(N) ))]) :-
    suffisante(N, L, S, Ne, _, _), incluse_essai(L, S, Ne, R), assertion(R == oui).
test(un_terme_seul_ne_donne_pas_la_suffisante, [forall(( genre_coord(N, L, _), genre_sans_requete_v02(N) ))]) :-
    juger_g2_v02(N, L).                                          % v0.2 : pas de suffisante qu'un terme pourrait donner
test(un_terme_seul_ne_donne_pas_la_suffisante, [forall(( genre_coord(N, L, A), \+ genre_sans_requete_v02(N) ))]) :-
    suffisante(N, L, S, _, _, _), incluse_essai(L, requete(ref, A), S, R), assertion(R = non(_)).
% SPEC_GENRE G1 et G3 : « cyclorama » n'est pas un mot de genre ; la coordination ne change rien d'autre
test(un_genre_juxtapose_ne_change_pas) :-                        % limite : « panorama, cyclorama »
    forall(member(L, [en, fr]),
           ( avant('43A343', L, S0, Ne0, _, _), suffisante('43A343', L, S, Ne, _, _), sous_g1(L, S0, S1), assertion(S-Ne =@= S1-Ne0) )).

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

% la lecture Stanza : ces deux libellés français ont une chaîne conj bien formée, comme leur version anglaise ci-dessus (A2 ne
% vaut que pour un « et » qu'aucune chaîne ne couvre)
sans_abstention_stanza('12A73', fr).
sans_abstention_stanza('11L5', fr).

:- begin_tests(coord_abstention, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(la_ligne_passe_partielle_avec_la_raison_nommee, [forall(( abstention(N, L, Raison), applicable(abstention, N-L) ))]) :- % R3, A1, A2, A5
    suffisante(N, L, _, _, St, Rs),
    format(user_error, "coord_abstention : ~w ~w : ~w ~q~n", [N, L, St, Rs]),
    assertion(St == partielle), assertion(raison_nommee(Raison, Rs)).
test(les_autres_lignes_n_ont_aucune_raison_de_retrait, [forall(sans_abstention(N, L))]) :-
    suffisante(N, L, _, _, _, Rs), assertion(\+ une_raison_de_retrait(Rs)).
test(les_autres_lignes_n_ont_aucune_raison_de_retrait_lecture_stanza,
     [condition(lecture_stanza), forall(sans_abstention_stanza(N, L))]) :-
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
    avec_parties_lues(N, Ps, But).
:- meta_predicate avec_parties_lues(+, +, 0).
avec_parties_lues(N, Ps, But) :-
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
    avant_parties(Cas, Avants).
avant_parties(Cas, Avants) :-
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
test(conjoint_de_la_region_non_exige, [forall(( non_exige_sous_frequence(N, L, A), applicable(frequence, N-L) ))]) :-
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
    assertion(attendue_sous_g1(L, q(S0, Ne0, St0, Rs0), q(S, Ne, St, Rs))), nombre_de_notes(Rs, K), assertion(K == 0).
% SPEC_GENRE G1 : un aspect qui n'est pas un mot de genre (arts, apply, art, appliquer, heroic poetry) n'est plus dans la suffisante, et ne
% suffit plus ; un aspect qui en est un vaut ce qu'il valait.
test(l_aspect_vaut_ce_qu_il_valait, [forall(aspect_de(N, L, A))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, _, _, _),
    classe_d_inclusion(L, requete(ref, A), S0, C0), classe_d_inclusion(L, requete(ref, A), S, C),
    (   A = genre(W), mot_de_genre_spec(L, W) -> assertion(C == C0) ; assertion(C == non) ).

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

ligne_inchangee_sous_g1(N-L) :-
    avant_def(N, L, D0), definition_de(N, L, D),
    avant(N, L, S0, Ne0, St0, Rs0), suffisante(N, L, S, Ne, St, Rs),
    (   D =@= D0, attendue_sous_g1(L, q(S0, Ne0, St0, Rs0), q(S, Ne, St, Rs)), nombre_de_notes(Rs, 0) -> true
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
    % SPEC_GENRE G1 à G3 : la définition est inchangée, la suffisante est restreinte aux mots de genre (la nécessaire inchangée, ou G2)
    exclude(ligne_inchangee_sous_g1, Ls, Faux), assertion(Faux == []).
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

% lecture UDPipe seulement : Stanza lit « pray » racine et « shrine » en obl, il n'y a pas d'union des trois termes (montage A12)
test(la_91E73_dit_sanctuaire_ou_deucalion_et_pyrrha, [condition(lecture_udpipe), forall(( retire_reel(N, L, Lieu), L == en ))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, _, St, Rs),
    controle_retire(L, N, S0, nom('DEUCALION'), nom('PYRRHA'), type(Lieu), S, St, Rs),
    assertion(raison_nommee(coordination_sous_frequence, Rs)).    % A15 : aussi après une simple virgule (« shrine »)
% A19, A20 d : en français, « en prière » est après la coordination (Deucalion et Pyrrha), le sanctuaire retiré par A12 n'en est pas un
% terme : il est distribué sur Deucalion et sur Pyrrha, pas sur le sanctuaire. Attendu : sanctuaire ou (D(Deucalion) et D(Pyrrha)), D(T)
% étant la requête du code d'avant pour la lecture réduite « T en prière »
% lecture UDPipe seulement : Stanza lit « sanctuaire » en nmod de Deucalion, le témoin (Pyrrha conj, prière nmod) n'existe pas
test(la_91E73_fr_distribue_en_priere, [condition(lecture_udpipe)]) :-
    N = '91E73', L = fr, lire_avant([N]), avant(N, L, S0, _, _, _),
    once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)])),
    assertion(( memberchk(mot(1, 'Deucalion', _, _, _, _, _, _, _), Ms), memberchk(mot(3, 'Pyrrha', _, _, _, 1, conj, _, _), Ms),
                memberchk(mot(5, 'prière', _, _, _, 1, nmod, _, _), Ms) )),          % témoin : prière, rattachée au seul Deucalion
    findall(cas(d(T, Ids), N, L, [P]), ( member(T, [1, 3]), lecture_reduite(L, Ms, T, [1, 3], [5], P, Ids) ), Cas),
    avant_parties(Cas, Avants),
    findall(F, ( member(T, [1, 3]),
                 memberchk(avant(d(T, Ids), compilation(_, _, _, requete(_, F0), _, _, _, _), _), Avants),
                 rangs_d_origine(Ids, F0, F) ), Fs),
    Fs = [FD, FP],
    (   forme_retiree(S0, N, nom('DEUCALION'), nom('PYRRHA'), type(sanctuaire), _, DX, DY, DZ) -> true
    ;   format(user_error, "montage A12 : l'union d'avant n'a pas la forme attendue : ~q~n", [S0]), fail ),
    suffisante(N, L, S, _, St, Rs),
    format(user_error, "  91E73 fr : ~w ~q~n    D = ~q~n    S = ~q~n", [St, Rs, Fs, S]),
    assertion(St == partielle), assertion(raison_nommee(coordination_incomplete, Rs)),
    assertion(raison_nommee(coordination_sous_frequence, Rs)),
    assertion(s_implique(L, N, S, ou([DZ, FD]))), assertion(s_implique(L, N, S, ou([DZ, FP]))),     % distribuée
    assertion(s_implique(L, N, S, ou([DZ, et([DX, DY])]))),                                          % implique la lecture locale
    assertion(implique_formule(L, N, DZ, S)),                                                        % le sanctuaire seul suffit
    assertion(implique_formule(L, N, et(Fs), S)),                                                    % rien de plus que la distribuée
    assertion(n_implique_pas_formule(L, N, FD, S)), assertion(n_implique_pas_formule(L, N, FP, S)),  % ni l'un ni l'autre seul
    incluse(L, S, S0, R), assertion(R == oui).                                                       % § 4, contre main (A20 c)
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

test(les_lignes_reelles_sont_partielles_avec_la_raison, [forall(( sous_frequence_reelle(N, L), applicable(sous_frequence, N-L) ))]) :-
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
% n'est pas un terme nu. 42B741 fr (« le père avec son enfant, homme et enfant ») n'est pas ici : comitatif et coordination, A21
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
    assertion(sans_gain(L, S, S0)).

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
    forall(member(G, Groupes), assertion(etablie(L, S, G))),
    forall(member(W, Mots), assertion(\+ etablie(L, S, [W]))).
test(la_definition_reelle_a_une_alternative_par_groupe, [forall(unites_reelles(N, L, Groupes, Mots))]) :-
    avant_def(N, L, def(T, [_|Reste], C, K, M)),
    definition_de(N, L, def(T1, E, C1, K1, M1)),
    findall(U, ( member(un_de(As), Reste), member(A, As), member(U, A) ), Extras),          % les parenthèses, inchangées
    controle_definition_juxtaposee(E, Groupes, Mots, Extras),
    assertion(def(T1, C1, K1, M1) =@= def(T, C, K, M)).
% SPEC_GENRE v0.2, G5 : 11B22 et 11B23 sont des genres dont les termes ont chacun un mot hors genre (« hand », « croix »…) : aucune
% alternative n'est dicible, la ligne est G2 en anglais comme en français.
test(les_listes_reelles_a_un_coordinateur_exigent_les_trois_termes, [forall(un_seul_reel(N, L, Termes))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, Ne, St, Rs),
    (   genre_sans_requete_v02(N)
    ->  assertion(S-Ne-St-Rs == aucune-aucune-non_prise_en_charge-[genre_sans_mot_de_genre])
    ;   controle_trois_exiges(N, L, Termes, S0, S, St) ).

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
% A19 et A21 : lecture UD des listes (commun). Termes = la tête de la liste (racine) et ses conj, quand un de ces conj porte un coordinateur.
% ================================================================================================================================

base_de_relation(R, B) :- atomic_list_concat([B|_], ':', R).

termes_de_liste(Ms, [H|Cs]) :-
    memberchk(mot(H, _, _, _, _, 0, _, _, _), Ms),
    findall(C, member(mot(C, _, _, _, _, H, conj, _, _), Ms), Cs), Cs \== [],
    once(( member(C1, Cs), memberchk(mot(_, _, _, _, _, C1, cc, _, _), Ms) )).

sous_arbre(Ms, D, Ids) :-
    findall(F, member(mot(F, _, _, _, _, D, _, _, _), Ms), Fs),
    maplist(sous_arbre(Ms), Fs, Ss), append([[D]|Ss], Ids0), sort(Ids0, Ids).

% le comitatif : classe fermée de deux lemmes (A21), « case » d'un « nmod » nominal
lemme_comitatif(with).
lemme_comitatif(avec).
comitatif(Ms, D) :-
    member(mot(C, _, Lm, _, _, D, case, _, _), Ms), C \== D, lemme_comitatif(Lm),
    memberchk(mot(D, _, _, U, _, _, R, _, _), Ms), base_de_relation(R, nmod), memberchk(U, ['NOUN', 'PROPN']).

% A19 : les dépendants (amod, nmod, acl, obl) directs d'un terme, hors possessifs pronominaux ; Hors = sous-arbre tout entier avant le
% premier terme ou après le dernier ; Locaux = les autres
dependant(Ms, Termes, D) :-
    member(P, Termes), member(mot(D, _, _, U, _, P, R, _, _), Ms), \+ memberchk(D, Termes),
    base_de_relation(R, B), memberchk(B, [amod, nmod, acl, obl]), \+ memberchk(U, ['PRON', 'DET']).
hors_etendue(Ms, Termes, D) :-
    min_list(Termes, Min), max_list(Termes, Max), sous_arbre(Ms, D, Ids),
    ( max_list(Ids, M1), M1 < Min -> true ; min_list(Ids, M2), M2 > Max ).
dependants_hors(Ms, Termes, Hors) :-
    findall(D, ( dependant(Ms, Termes, D), hors_etendue(Ms, Termes, D) ), Hors).

% recoit(+Ms, +Terme, +Dependant) : le terme le porte, ou aucun de ses dépendants directs n'a la même étiquette UD entière (A20 b précisé
% par A21 : nmod:poss n'est pas nmod ; un possessif est un dépendant direct comme un autre)
recoit(Ms, T, H) :-
    memberchk(mot(H, _, _, _, _, P, R, _, _), Ms),
    (   P == T -> true
    ;   \+ ( member(mot(D, _, _, _, _, T, R, _, _), Ms), D \== H ) ).

% lecture_reduite(+Langue, +Ms, +Terme, +Termes, +Hors, -Partie, -Ids) : la lecture « Terme, ses propres dépendants et les dépendants hors étendue qu'il reçoit (A20 b) », les
% autres termes, coordinateurs et virgules retirés. C'est « le dépendant sur ce terme » ; le code d'avant en donne la requête. Ids : les
% jetons d'origine, dans l'ordre des nouveaux rangs.
lecture_reduite(L, Ms, T, Termes, Hors0, p(L, 1, propre, Net, [], [phrase(Ms1)]), Ids) :-
    include(recoit(Ms, T), Hors0, Hors),
    findall(C, ( member(mot(C, _, _, _, _, T, R, _, _), Ms), \+ memberchk(C, Termes), base_de_relation(R, B), \+ memberchk(B, [cc, punct, conj]) ), Cs),
    append(Cs, Hors, Racines0), sort(Racines0, Racines),
    maplist(sous_arbre(Ms), Racines, Ss), append([[T]|Ss], Ids0), sort(Ids0, Ids),
    renumeroter(Ids, Ms, T, Hors, Ids, 1, 0, Ms1, Formes),
    atomic_list_concat(Formes, ' ', Net).
renumeroter([], _, _, _, _, _, _, [], []).
renumeroter([I|Is], Ms, T, Hors, Ids, K, Pos, [mot(K, F, Lm, U, Fe, H1, R1, Pos, Fin)|Rs], [F|Fs]) :-
    memberchk(mot(I, F, Lm, U, Fe, H, R, _, _), Ms),
    (   I == T -> H1 = 0, R1 = root
    ;   memberchk(I, Hors) -> once(nth1(H1, Ids, T)), R1 = R
    ;   once(nth1(H1, Ids, H)), R1 = R ),
    atom_length(F, Len), Fin is Pos + Len, Pos1 is Fin + 1, K1 is K + 1,
    renumeroter(Is, Ms, T, Hors, Ids, K1, Pos1, Rs, Fs).

% les variables d'une lecture réduite reprennent le rang du jeton d'origine : dans la conjonction des « dépendant sur T », chaque terme a sa
% variable, et un dépendant distribué peut désigner le même individu pour tous (« un bœuf et un âne à la crèche ») ou un par terme : la
% spécification ne dit pas lequel, la conjonction à individu partagé, plus forte, admet les deux
rangs_d_origine(Ids, v(A), v(B)) :-
    atom(A), atom_concat('e_1_', K0, A), atom_number(K0, K), integer(K), nth1(K, Ids, O), !, atom_concat('e_1_', O, B).
rangs_d_origine(Ids, T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(rangs_d_origine(Ids), As0, As), T =.. [F|As].
rangs_d_origine(_, T, T).

s_implique(L, N, S, F) :- incluse_essai(L, S, requete(N, F), R), R == oui.
s_n_implique_pas(L, N, S, F) :- incluse_essai(L, S, requete(N, F), R), R = non(_).

% le disjoint d'avant qui porte le terme de rang R
union_d_avant(requete(_, ou(Ds)), Ds) :- !.
union_d_avant(requete(_, F), [F]).
disjoint_du_rang(Ds, Rang, D) :-
    atom_concat('e_1_', Rang, E), include({E}/[X]>>(sub_term(T, X), T == v(E)), Ds, [D]).
% disjoints_des_termes(Ds, Rangs, D0) : un disjoint par terme, dans l'ordre des termes. En anglais, le code d'avant met parfois la tête (le
% premier terme) dans le disjoint d'un autre : le disjoint de la tête est alors celui qui ne porte aucun autre terme
disjoints_des_termes(Ds, [H|Rs], [DH|Dr]) :-
    length(Ds, K), length([H|Rs], K),
    maplist(disjoint_du_rang(Ds), Rs, Dr),
    include({Rs}/[D]>>(\+ ( member(R, Rs), porte_le_rang(R, D) )), Ds, [DH]),
    porte_le_rang(H, DH).
porte_le_rang(Rang, D) :- atom_concat('e_1_', Rang, E), sub_term(T, D), T == v(E), !.
% union_des_termes(S0, Rangs, Ou, Ds, D0) : l'union d'avant qui donne un disjoint par terme, même sous une conjonction avec un contexte
% hérité
union_des_termes(requete(_, F), Rangs, ou(Ds), Ds, D0) :-
    once(( sub_term(U, F), nonvar(U), U = ou(Ds), disjoints_des_termes(Ds, Rangs, D0) )).

% ================================================================================================================================
% A22 (qui restreint A21 ; D1) : l'abstention coordination_portee_comitative n'est posée que si, après le comitatif (« with », « avec »),
% un séparateur (virgule ou point-virgule) qui n'est pas suivi d'un coordinateur ouvre un autre segment de la coordination. La condition se
% lit sur le texte, jamais sur le rattachement UD.
%   Abstention : la ligne passe partielle et garde la lecture de main (l'union) : définition, suffisante et nécessaire d'AVANT, aucune
%     note, aucune raison retirée. L'attendu n'est composé d'aucune forme logique : c'est la sortie du code d'avant.
%   Sinon (« father with son and daughter ») : R1 puis A19, tous les termes sont exigés. L'attendu est composé des disjoints de l'union
%     d'avant et, pour un dépendant hors étendue, des lectures réduites du code d'avant ; jamais d'une sortie du code testé.
% ================================================================================================================================

% montage_comitatif(Langue, Preposition, Forme, Coordinateur, Mots, Jetons) : quatre mots [X, Y, Z, W] ; les formes à trois mots ignorent W.
%   avec séparateur (abstention) : « X prep Y, Z et W » (chaine_*, appos_*), « X prep Y; Z et W » (point_virgule) ;
%   sans : « X prep Y et Z » (dedans, dehors), « X et Y prep Z » (fin_*), « X prep Y, et Z » (virgule_coordinateur),
%   « X prep Y; et Z » (point_virgule_coordinateur), « X, Y prep Z et W » (virgule_avant).
montage_comitatif(L, P, Forme, Coord, [X, Y, Z, W],
                  [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(',', ',', 'PUNCT', 5, punct),
                   j(Z, Z, 'NOUN', HZ, RZ), j(C, C, 'CCONJ', 7, cc), j(W, W, 'NOUN', HW, conj)]) :-
    rattachement_comitatif(Forme, HZ, RZ, HW),
    coordinateur_conjonctif(L, Coord, C).
montage_comitatif(L, P, point_virgule, Coord, [X, Y, Z, W],
                  [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(';', ';', 'PUNCT', 5, punct),
                   j(Z, Z, 'NOUN', 1, conj), j(C, C, 'CCONJ', 7, cc), j(W, W, 'NOUN', 1, conj)]) :-
    coordinateur_conjonctif(L, Coord, C).
montage_comitatif(L, P, Forme, Coord, [X, Y, Z|_],
                  [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(C, C, 'CCONJ', 5, cc),
                   j(Z, Z, 'NOUN', H, conj)]) :-
    rattachement_trois(Forme, H),
    coordinateur_conjonctif(L, Coord, C).
montage_comitatif(L, P, Forme, Coord, [X, Y, Z|_],
                  [j(X, X, 'NOUN', 0, root), j(C, C, 'CCONJ', 3, cc), j(Y, Y, 'NOUN', 1, conj), j(P, P, 'ADP', 5, case),
                   j(Z, Z, 'NOUN', H, nmod)]) :-
    rattachement_final(Forme, H),
    coordinateur_conjonctif(L, Coord, C).
montage_comitatif(L, P, Forme, Coord, [X, Y, Z|_],
                  [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(Sep, Sep, 'PUNCT', 6, punct),
                   j(C, C, 'CCONJ', 6, cc), j(Z, Z, 'NOUN', 1, conj)]) :-
    separateur_coordonne(Forme, Sep),
    coordinateur_conjonctif(L, Coord, C).
montage_comitatif(L, P, virgule_avant, Coord, [X, Y, Z, W],
                  [j(X, X, 'NOUN', 0, root), j(',', ',', 'PUNCT', 3, punct), j(Y, Y, 'NOUN', 1, conj), j(P, P, 'ADP', 5, case),
                   j(Z, Z, 'NOUN', 3, nmod), j(C, C, 'CCONJ', 7, cc), j(W, W, 'NOUN', 1, conj)]) :-
    coordinateur_conjonctif(L, Coord, C).
% A23 (2) : un seul mot après le séparateur libre suffit (« X prep Y et Z, W ») ; un séparateur final, ou suivi d'une seule ponctuation,
% n'ouvre aucun segment (« X prep Y et Z, » ; « ... ; » ; « ..., . »)
montage_comitatif(L, P, Forme, Coord, [X, Y, Z, W],
                  [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(C, C, 'CCONJ', 5, cc),
                   j(Z, Z, 'NOUN', H, conj), j(Sep, Sep, 'PUNCT', 7, punct), j(W, W, 'NOUN', 1, conj)]) :-
    un_mot_apres(Forme, H, Sep),
    coordinateur_conjonctif(L, Coord, C).
montage_comitatif(L, P, Forme, Coord, [X, Y, Z|_],
                  [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(C, C, 'CCONJ', 5, cc),
                   j(Z, Z, 'NOUN', H, conj)|Fin]) :-
    separateur_final(Forme, H, Fin),
    coordinateur_conjonctif(L, Coord, C).
un_mot_apres(un_mot_dehors, 1, ',').
un_mot_apres(un_mot_dedans, 3, ',').
un_mot_apres(un_mot_point_virgule, 1, ';').
separateur_final(virgule_finale_dehors, 1, [j(',', ',', 'PUNCT', 1, punct)]).
separateur_final(virgule_finale_dedans, 3, [j(',', ',', 'PUNCT', 1, punct)]).
separateur_final(point_virgule_final, 1, [j(';', ';', 'PUNCT', 1, punct)]).
separateur_final(virgule_puis_point, 1, [j(',', ',', 'PUNCT', 1, punct), j('.', '.', 'PUNCT', 1, punct)]).
% rattachement_comitatif(Forme, Tete de Z, Relation de Z, Tete de W)
rattachement_comitatif(chaine_de_y, 3, conj, 3).       % 42B741 fr : Z et W conj du nom comitatif
rattachement_comitatif(chaine_de_x, 1, conj, 1).       % 71M63 : Z et W conj de la tête de liste
rattachement_comitatif(appos_de_x, 1, appos, 5).
rattachement_comitatif(appos_de_y, 3, appos, 5).
rattachement_trois(dedans, 3).                         % 42B113 : « X avec (Y et Z) »
rattachement_trois(dehors, 1).                         % « (X avec Y) et Z »
rattachement_final(fin_dernier, 3).                    % « X et (Y avec Z) »
rattachement_final(fin_tete, 1).                       % « (X et Y) avec Z »
separateur_coordonne(virgule_coordinateur, ',').
separateur_coordonne(point_virgule_coordinateur, ';').

forme_abstention(F) :- rattachement_comitatif(F, _, _, _).
forme_abstention(point_virgule).
forme_abstention(F) :- un_mot_apres(F, _, _).
forme_sans_abstention(F) :- rattachement_trois(F, _).
forme_sans_abstention(F) :- rattachement_final(F, _).
forme_sans_abstention(F) :- separateur_coordonne(F, _).
forme_sans_abstention(virgule_avant).
forme_sans_abstention(F) :- separateur_final(F, _, _).
forme_comitative(F) :- forme_abstention(F) ; forme_sans_abstention(F).

% la condition d'A22, lue sur le texte seul (formes, catégories et ordre des jetons, aucune tête ni relation, hormis « case » qui désigne la
% préposition) : après une préposition comitative, une virgule ou un point-virgule que ne suit aucun coordinateur, puis au moins un mot
% (A23 (2) ; une ponctuation n'est pas un mot)
separateur_apres_comitatif(Ms) :-
    member(mot(I, _, Lm, _, _, _, case, _, _), Ms), lemme_comitatif(Lm),
    member(mot(J, F, _, _, _, _, _, _, _), Ms), J > I, memberchk(F, [',', ';']), J1 is J + 1,
    \+ ( memberchk(mot(J1, F1, _, _, _, _, _, _, _), Ms), downcase_atom(F1, F1d), memberchk(F1d, [and, et, '&', or, ou]) ),
    member(mot(K, _, _, U, _, _, _, _, _), Ms), K > J, U \== 'PUNCT', !.

% deux analyses du même texte qui ne diffèrent que par le rattachement. memes_requetes : le code d'avant donne aussi la même suffisante et
% la même nécessaire ; definitions_seules : ses requêtes diffèrent (une apposition ajoute une relation) mais sa définition est la même
% (témoin dans le test)
paire_de_rattachements(chaine_de_x, chaine_de_y, memes_requetes).
paire_de_rattachements(appos_de_x, appos_de_y, definitions_seules).
paire_sans_abstention(dehors, dedans).
paire_sans_abstention(fin_tete, fin_dernier).
paire_sans_abstention(virgule_finale_dehors, virgule_finale_dedans).

preposition(comitative, en, with).      preposition(comitative, fr, avec).
preposition(autre, en, of).             preposition(autre, fr, de).
preposition(autre, en, in).             preposition(autre, fr, dans).

jetons_des_cas(Ms, Cas) :-
    findall(cas(I, N, L, [partie(L, 1, propre, [], Js)]),
            ( nth1(I, Ms, m(L, P, F, C, Ts)), hote(N), once(montage_comitatif(L, P, F, C, Ts, Js)) ), Cas),
    length(Ms, K), length(Cas, K1), assertion(K1 == K).

% retenu : raison nommée, partielle, lecture de main (définition, suffisante, nécessaire), aucune note, raisons d'avant gardées
abstention_comitative(N, L, S0-Ne0-St0-Rs0-D0, S-Ne-St-Rs-D) :-
    format(user_error, "  ~w ~w : ~w -> ~w ~q~n", [N, L, St0, St, Rs]),
    assertion(St == partielle),
    assertion(raison_nommee(coordination_portee_comitative, Rs)),
    (   D =@= D0 -> true ; format(user_error, "    définition d'avant ~q~n    définition ~q~n", [D0, D]) ),
    assertion(D =@= D0),
    (   S-Ne =@= S0-Ne0 -> true ; format(user_error, "    avant ~q~n    S = ~q~n", [S0-Ne0, S-Ne]) ),
    assertion(S-Ne =@= S0-Ne0),
    nombre_de_notes(Rs, K), assertion(K == 0),
    assertion(forall(member(R, Rs0), memberchk(R, Rs))).

% controle_comitatif(+Ms) : abstention pour chaque montage m(Langue, Preposition, Forme, Coordinateur, Mots)
controle_comitatif(Ms) :-
    jetons_des_cas(Ms, Cas), avant_synthetique(Cas, Avants),
    forall(nth1(I, Ms, M),
           ( M = m(L, _, F, C, Ts),
             memberchk(avant(I, compilation(_, _, _, S0, Ne0, St0, Rs0, _), D0), Avants),
             memberchk(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas),
             format(user_error, "  ~w ~w ~w ~w~n", [L, F, C, Ts]),
             assertion(dans_le_domaine(L, Js)),
             lecture_synthetique(L, Js, ( definition_de(N, L, D), suffisante(N, L, S, Ne, St, Rs) )),
             abstention_comitative(N, L, S0-Ne0-St0-Rs0-D0, S-Ne-St-Rs-D) )).

% --- sans abstention : R1 puis A19, tous les termes exigés -----------------------------------------------------------------------------

% la chaîne coordonnée : une tête et ses conj, dont l'un porte le coordinateur (la tête n'est pas forcément la racine)
chaine(Ms, [H|Cs]) :-
    member(mot(H, _, _, _, _, _, _, _, _), Ms),
    findall(C, member(mot(C, _, _, _, _, H, conj, _, _), Ms), Cs), Cs \== [],
    once(( member(C1, Cs), memberchk(mot(_, _, _, _, _, C1, cc, _, _), Ms) )).

% les atomes qui disent un terme : son type ou son nom (la personne héritée n'est pas un terme du libellé)
atome_de_terme(type(v(_), _)).
atome_de_terme(nom(v(V), _)) :- V \== personne.
% prive(+Cible, +Atomes, -Formule) : la formule sans les atomes identiques à Cible à la variable près
prive(Cible, As, et(Bs)) :- findall(A, ( member(A, As), \+ meme_terme(Cible, A) ), Bs), Bs \== As.
meme_terme(type(_, W), type(_, W1)) :- W1 == W.
meme_terme(nom(_, K), nom(v(V), K1)) :- V \== personne, K1 == K.

% controle_tous_exiges(+Id, +Langue, +Notation, +Disjoints d'avant, +Lectures distribuées, +RienDePlus, +Suffisante) :
% S demande chaque disjoint et chaque lecture distribuée ; ôter un seul terme de l'image complète ne l'établit plus
controle_tous_exiges(Id, L, N, Ds, Fs, RienDePlus, S) :-
    append(Ds, Fs, Tout),
    maplist(conjoints, Tout, Ass), append(Ass, As0), sort(0, @<, As0, As),
    Complete = et(As),
    findall(Cible, ( member(Cible0, As), atome_de_terme(Cible0), copy_term(Cible0, Cible) ), Cibles), assertion(Cibles \== []),
    (   s_implique(L, N, S, et(Ds)) -> true ; format(user_error, "    ~w : tous les disjoints ne sont pas demandés~n    ~q~n    S = ~q~n", [Id, Ds, S]) ),
    assertion(s_implique(L, N, S, et(Ds))),
    forall(member(F, Fs),
           (   (   s_implique(L, N, S, F) -> true ; format(user_error, "    ~w : la lecture distribuée n'est pas demandée~n    ~q~n    S = ~q~n", [Id, F, S]) ),
               assertion(s_implique(L, N, S, F)) )),
    forall(( member(Cible, Cibles), prive(Cible, As, Ampute) ),
           (   (   n_implique_pas_formule(L, N, Ampute, S) -> true
               ;   format(user_error, "    ~w : ~q n'est pas exigé~n    S = ~q~n", [Id, Cible, S]) ),
               assertion(n_implique_pas_formule(L, N, Ampute, S)) )),
    (   RienDePlus == oui
    ->  (   implique_formule(L, N, Complete, S) -> true ; format(user_error, "    ~w : la suffisante demande plus que la lecture~n    ~q~n    S = ~q~n", [Id, Complete, S]) ),
        assertion(implique_formule(L, N, Complete, S))
    ;   true ).

% controle_sans_abstention(+Ms) : montages m(Langue, Preposition, Forme, Coordinateur, Mots) sans séparateur après le comitatif. L'avant du
% montage et, pour un dépendant hors étendue (« X et Y avec Z »), de ses lectures réduites, en un seul sous-processus. A23 (3) : dans « X
% avec Y et Z », le comitatif porte sur la coordination entière et rien n'est redit : la suffisante ne demande rien de plus
controle_sans_abstention(Ms) :-
    jetons_des_cas(Ms, Cas),
    findall(cas(s(I), N, L, Ps), ( member(cas(I, N, L, Parties), Cas), parties_lues(Parties, Ps) ), Pleins),
    findall(cas(d(I, T, Ids), N, L, [P]),
            ( member(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas), analyse(Js, _, [phrase(Mo)]), once(chaine(Mo, Termes)),
              dependants_hors(Mo, Termes, Hors), Hors \== [], member(T, Termes), lecture_reduite(L, Mo, T, Termes, Hors, P, Ids) ),
            Reduits),
    append(Pleins, Reduits, Tous), avant_parties(Tous, Avants),
    forall(nth1(I, Ms, m(L, _, Forme, C, Ts)),
           ( memberchk(avant(s(I), compilation(_, _, _, S0, _, St0, _, _), _), Avants),
             memberchk(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas),
             findall(F, ( member(avant(d(I, _, Ids), compilation(_, _, _, requete(_, F0), _, _, _, _), _), Avants),
                          rangs_d_origine(Ids, F0, F) ), Fs),
             union_d_avant(S0, Ds),
             format(user_error, "  ~w ~w ~w ~w~n", [L, Forme, C, Ts]),
             analyse(Js, _, [phrase(Mo)]),
             assertion(\+ separateur_apres_comitatif(Mo)),
             assertion(dans_le_domaine(L, Js)),
             termes_de(Js, Noms), assertion(forall(member(W, Noms), sub_term(type(_, W), Ds))),                 % témoin
             ( memberchk(Forme, [fin_dernier, fin_tete]) -> assertion(Fs \== []) ; assertion(Fs == []) ),     % témoin
             lecture_synthetique(L, Js, suffisante(N, L, S, _, St, Rs)),
             assertion(\+ raison_nommee(coordination_portee_comitative, Rs)),
             assertion(\+ raison_nommee(partage_non_distribue, Rs)),
             ( St0 \== compilee -> assertion(St \== compilee) ; true ),
             assertion(sans_gain(L, S, S0)),
             controle_tous_exiges(L-Forme-Ts, L, N, Ds, Fs, oui, S) )).

% autre préposition : pas d'abstention comitative ; « X prep Y, Z et W » (Z et W conj de X) suit R1 : les trois termes
controle_non_comitatif(Ms) :-
    jetons_des_cas(Ms, Cas), avant_synthetique(Cas, Avants),
    forall(nth1(I, Ms, m(L, _, F, C, Ts)),
           ( memberchk(avant(I, compilation(_, _, _, S0, _, St0, _, _), _), Avants),
             memberchk(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas),
             format(user_error, "  ~w ~w ~w ~w~n", [L, F, C, Ts]),
             assertion(F == chaine_de_x),
             assertion(dans_le_domaine(L, Js)),
             lecture_synthetique(L, Js, suffisante(N, L, S, _, St, Rs)),
             union_d_avant(S0, Ds),
             (   maplist(disjoint_du_rang(Ds), [3, 5, 7], [DX, DZ, DW]) -> true
             ;   format(user_error, "montage A22 : union d'avant inattendue ~q~n", [S0]), fail ),
             assertion(\+ raison_nommee(coordination_portee_comitative, Rs)),
             assertion(\+ raison_nommee(coordination_incomplete, Rs)),
             ( St0 == compilee -> assertion(St == compilee) ; assertion(St \== compilee) ),
             assertion(s_implique(L, N, S, et([DX, DZ, DW]))),
             forall(member(Mn, [et([DX, DZ]), et([DX, DW]), et([DZ, DW]), DX]), assertion(n_implique_pas_formule(L, N, Mn, S))) )).

% controle_rattachements(+[p(Langue, Preposition, Coordinateur, Mots, Forme1, Forme2, Genre)]) : même définition, même abstention
controle_rattachements(Ps) :-
    findall(M, ( member(p(L, P, C, Ts, F1, F2, _), Ps), member(F, [F1, F2]), M = m(L, P, F, C, Ts) ), Ms),
    jetons_des_cas(Ms, Cas), avant_synthetique(Cas, Avants),
    forall(nth1(J, Ps, p(L, P, C, Ts, F1, F2, Genre)),
           ( I1 is 2 * J - 1, I2 is 2 * J,
             memberchk(avant(I1, compilation(_, _, _, A1, B1, _, _, _), DA1), Avants),
             memberchk(avant(I2, compilation(_, _, _, A2, B2, _, _, _), DA2), Avants),
             assertion(DA1 =@= DA2),                                                 % témoin : la référence ne dépend pas du rattachement
             ( Genre == memes_requetes -> assertion(A1-B1 =@= A2-B2) ; true ),
             memberchk(cas(I1, N, L, [partie(_, _, _, _, Js1)]), Cas), memberchk(cas(I2, N, L, [partie(_, _, _, _, Js2)]), Cas),
             assertion(Js1 \== Js2),                                                 % témoin : deux analyses
             termes_de(Js1, T1), termes_de(Js2, T2), assertion(T1 == T2),            % du même texte
             format(user_error, "  ~w ~w ~w ~w : ~w / ~w~n", [L, P, C, Ts, F1, F2]),
             lecture_synthetique(L, Js1, ( definition_de(N, L, D1), suffisante(N, L, S1, Ne1, St1, Rs1) )),
             lecture_synthetique(L, Js2, ( definition_de(N, L, D2), suffisante(N, L, S2, Ne2, St2, Rs2) )),
             (   D1 =@= D2 -> true ; format(user_error, "    ~w : ~q~n    ~w : ~q~n", [F1, D1, F2, D2]) ),
             assertion(D1 =@= D2),
             assertion(St1 == partielle), assertion(St2 == partielle),
             assertion(raison_nommee(coordination_portee_comitative, Rs1)),
             assertion(raison_nommee(coordination_portee_comitative, Rs2)),
             ( Genre == memes_requetes -> assertion(S1-Ne1 =@= S2-Ne2) ; true ) )).

% --- les lignes réelles ------------------------------------------------------------------------------------------------------------
% abstention : une virgule que ne suit aucun coordinateur vient après le comitatif et ouvre un autre terme de la liste
comitatif_abstention('42B741', fr).          % le père avec son enfant, homme et enfant
comitatif_abstention('71M63', en).           % meal with his father, mother and friends
comitatif_abstention('71F512', en).          % with his concubine, his servant, and two saddled asses
comitatif_abstention('71C1311', en).         % Abraham with Isaac, an ass and the servants on their way to Moriah
comitatif_abstention('71C1311', fr).
% un seul mot ou plus après le séparateur libre ouvre un segment (A23 (2)), même un titre, une proposition ou un absolu
comitatif_abstention('11U4', en).            % ... together with the judging Christ, 'Deesis'
comitatif_abstention('71D178', en).          % back in Canaan with Jacob, empty their sacks and each of them ...
comitatif_abstention('73B83211', en).        % ... John the Baptist with others, Elisabeth present
% sans abstention, et tous les termes exigés (cas cités par A22 et par la tâche)
comitatif_exige_tout('42B113', en).          % father with son and daughter
comitatif_exige_tout('42B113', fr).          % père avec son fils et sa fille
comitatif_exige_tout('11I4262', en).         % fabulous animal with four different heads and four different legs
comitatif_exige_tout('92D192141', en).       % Psyche with Pan and Echo
comitatif_exige_tout('92D192141', fr).       % rattaché hors « nmod »
% A23 (3) : « X with Y and Z » en une seule partie, sans marque : rien n'est redit (les autres cas ont une parenthèse ou un contexte)
rien_de_plus_reel('92D192141', en).
rien_de_plus_reel('92D192141', fr).
% sans abstention : la virgule est avant le comitatif, ou suivie d'un coordinateur, ou absente (rien d'autre n'est fixé ici)
comitatif_libre('73G531', en).
comitatif_libre('73B8211', fr).              % avec Jean Baptiste, et Élisabeth
comitatif_libre('71D182', en).               % with Benjamin, and with gifts for Joseph
comitatif_libre('71S225', en).               % Joshua, the high priest, with the angel of the Lord and Satan
comitatif_libre('71S226', en).               % with a bowl on top and seven lamps, and an olive-tree
% le nom introduit par « with » / « avec » n'est pas un nmod nominal (ADP case sur un autre rattachement)
comitatif_autrement_rattache('92D192141', fr).
comitatif_autrement_rattache('73G531', en).

% la préposition comitative, quel que soit le rattachement du nom qu'elle introduit
a_une_preposition_comitative(Ms) :-
    member(mot(_, _, Lm, _, _, _, case, _, _), Ms), lemme_comitatif(Lm), !.
a_un_coordinateur_et(Ms) :-
    member(mot(_, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, Fd), memberchk(Fd, [and, et, '&']), !.

ligne_comitative_coordonnee(N, L, Ms) :-
    libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)|_]),
    a_une_preposition_comitative(Ms), a_un_coordinateur_et(Ms),
    definitions:type_libelle(N, T), memberchk(T, [classe, genre]).
% hors de la règle, ou couvert par une autre : « and/or » (R2), fréquence (A3), exception (R3 b), entrée composée (R3 c), genre à unités hors
% des termes (A11), notation à parenthèse (la compilation par gabarit ne lit pas la partie propre) ou à lettres doublées
hors_de_l_abstention(N, L, et_ou) :- et_ou_du_libelle(N, L).
hors_de_l_abstention(N, L, frequence) :- a_une_marque_de_frequence(N, L).
hors_de_l_abstention(N, L, exception) :- a_un_marqueur(N, L).
hors_de_l_abstention(N, L, entree_lexicale) :- a_une_entree_lexicale(N, L).
hors_de_l_abstention(N, L, genre_hors_termes) :- genre_hors_termes(N, L).
hors_de_l_abstention(N, _, notation) :- \+ forme_notation(sans_parenthese, N).

abstention_attendue_sur(N, L) :-
    once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)|_])), separateur_apres_comitatif(Ms).

lignes_comitatives(Ps) :-
    findall(N-L, ligne_comitative_coordonnee(N, L, _), Ps0), sort(Ps0, Ps), pairs_keys(Ps, Ns), lire_avant(Ns).

valeurs(N, L, S0-Ne0-St0-Rs0-D0, S-Ne-St-Rs-D) :-
    avant(N, L, S0, Ne0, St0, Rs0), avant_def(N, L, D0),
    definition_de(N, L, D), suffisante(N, L, S, Ne, St, Rs).

abstient_reel(N-L) :-
    valeurs(N, L, A, B),
    (   A = _-_-St0-_-_, St0 == non_prise_en_charge                        % statut et raisons non fixés : seule la lecture l'est
    ->  A = S0-Ne0-_-_-D0, B = S-Ne-_-Rs-D, assertion(D =@= D0), assertion(S-Ne =@= S0-Ne0), nombre_de_notes(Rs, K), assertion(K == 0)
    ;   abstention_comitative(N, L, A, B) ).
respecte(N-L) :-                                                              % vrai si aucune des propriétés de l'abstention ne manque
    valeurs(N, L, S0-Ne0-St0-Rs0-D0, S-Ne-St-Rs-D),
    D =@= D0, S-Ne =@= S0-Ne0, nombre_de_notes(Rs, 0),
    ( St0 == non_prise_en_charge -> true
    ; St == partielle, raison_nommee(coordination_portee_comitative, Rs), forall(member(R, Rs0), memberchk(R, Rs)) ).

% lecture_inchangee(+N-L) : la lecture de main, sans note (la raison et le statut ne sont pas fixés)
lecture_inchangee(N-L) :-
    valeurs(N, L, S0-Ne0-_-_-D0, S-Ne-_-Rs-D),
    (   D =@= D0, S-Ne =@= S0-Ne0, nombre_de_notes(Rs, 0) -> true
    ;   format(user_error, "coord_comitatif : lecture de main perdue ~w ~w~n    ~q~n    ~q~n", [N, L, D0-S0, D-S]), fail ).

% une ligne sans séparateur après le comitatif : jamais la raison comitative
sans_raison_comitative(N-L) :-
    suffisante(N, L, _, _, St, Rs),
    (   \+ raison_nommee(coordination_portee_comitative, Rs) -> true
    ;   format(user_error, "coord_comitatif : abstention sans séparateur ~w ~w : ~w ~q~n", [N, L, St, Rs]), fail ).
pas_de_gain(N-L) :-
    avant(N, L, S0, _, St0, _), suffisante(N, L, S, _, St, _),
    ( St0 \== compilee -> St \== compilee ; true ),
    ( S0 = requete(_, _), S \=@= S0 -> sans_gain(L, S, S0) ; true ).

:- begin_tests(coord_comitatif_reel, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% témoin sur l'entrée : les analyses des cas nommés rattachent les termes tantôt à la tête (71M63, 71F512), tantôt au nom comitatif ; la
% condition d'A22 se lit sur le texte des cas nommés comme les listes le disent
% lecture UDPipe seulement : le témoin décrit les rattachements d'UDPipe (Stanza lit 71F512 comme une scène et rattache 71M63
% autrement)
test(temoin_les_analyses_des_cas_nommes_different, [condition(lecture_udpipe)]) :-
    forall(member(N, ['71M63', '71F512']),
           ( once(libelles_lus:partie(N, en, 1, _, _, _, [phrase(Ms)])),
             assertion(comitatif(Ms, _)), assertion(\+ nom_comitatif_tete(Ms)) )),
    once(libelles_lus:partie('42B741', fr, 1, _, _, _, [phrase(M)])), assertion(nom_comitatif_tete(M)),
    forall(comitatif_autrement_rattache(N1, L1),
           ( once(libelles_lus:partie(N1, L1, 1, _, _, _, [phrase(M1)])),
             assertion(a_une_preposition_comitative(M1)), assertion(\+ comitatif(M1, _)) )).
test(temoin_le_separateur_est_lu_sur_les_cas_nommes) :-
    forall(comitatif_abstention(N, L), assertion(abstention_attendue_sur(N, L))),
    forall(( comitatif_exige_tout(N1, L1) ; comitatif_libre(N1, L1) ), assertion(\+ abstention_attendue_sur(N1, L1))).

test(le_cas_nomme_s_abstient_et_garde_l_union, [forall(( comitatif_abstention(N, L), applicable(comitatif_abstention, N-L) ))]) :-
    lire_avant([N]), abstient_reel(N-L).
test(le_cas_sans_separateur_exige_tous_les_termes, [forall(comitatif_exige_tout(N, L))]) :-
    lire_avant([N]), avant(N, L, S0, _, St0, _), suffisante(N, L, S, _, St, Rs),
    format(user_error, "  ~w ~w : ~w -> ~w ~q~n    avant ~q~n    S = ~q~n", [N, L, St0, St, Rs, S0, S]),
    assertion(\+ raison_nommee(coordination_portee_comitative, Rs)),
    ( St0 \== compilee -> assertion(St \== compilee) ; true ),
    assertion(sans_gain(L, S, S0)),
    union_d_avant(S0, Ds),
    ( rien_de_plus_reel(N, L) -> RienDePlus = oui ; RienDePlus = non ),
    controle_tous_exiges(N-L, L, N, Ds, [], RienDePlus, S).
% R1 sur la définition : un groupe exigé par terme ; aucun terme seul ne la satisfait, ni deux sans le troisième. La parenthèse
% (« father-love », « amour paternel »), hors de la partie propre, est inchangée : ses unités, lues dans la définition d'avant, sont données
test(la_definition_exige_chaque_terme_de_42B113_fr) :- definition_exige('42B113', fr, ['père', fils, fille]).
% limite connue (A23 (5)) : la définition de 42B113 en ne nomme pas « son », défaut antérieur de main, hors de la règle. Les autres termes
% restent exigés ; le test échoue si « son » apparaît dans la définition : la limite est alors à revoir. La suffisante, elle, est jugée par
% le_cas_sans_separateur_exige_tous_les_termes, qui exige chaque terme de l'union d'avant
test(limite_connue_42B113_en_ne_nomme_pas_son) :-
    definition_exige('42B113', en, [father, daughter]),
    avant_def('42B113', en, D0), definition_de('42B113', en, D),
    assertion(\+ nomme(son, D0)),                                                  % témoin : le défaut est déjà dans main
    assertion(\+ nomme(son, D)),
    assertion(nomme(daughter, D)).                                                 % témoin : la recherche trouve un nom présent
test(le_cas_sans_separateur_n_a_pas_la_raison_comitative, [forall(comitatif_libre(N, L))]) :-
    lire_avant([N]), sans_raison_comitative(N-L), assertion(pas_de_gain(N-L)).
% exhaustif : toutes les lignes de classe et de genre à « with » / « avec » et « and » / « et » / « & » : avec un séparateur que ne suit
% aucun coordinateur, l'abstention et la lecture de main ; sans, jamais la raison, ni gain de compilee, ni suffisante plus permissive
test(toutes_les_lignes_comitatives_a_separateur_s_abstiennent) :-
    lignes_comitatives(Ps),
    findall(N-L, ( member(N-L, Ps), abstention_attendue_sur(N, L), \+ hors_de_l_abstention(N, L, _) ), Dedans),
    length(Ps, KP), length(Dedans, KD),
    format(user_error, "coord_comitatif_reel : ~d lignes à préposition comitative et « et », ~d sous l'abstention : ~q~n", [KP, KD, Dedans]),
    % témoin : les cas nommés sont dans l'ensemble balayé (ceux que Stanza lit comme des scènes : lecture UDPipe seulement)
    assertion(forall(( comitatif_abstention(N1, L1), applicable(comitatif_abstention, N1-L1) ), memberchk(N1-L1, Dedans))),
    % « la lecture de main » est celle du moteur sans la règle, E-H compris (71F621 en et fr : la liste héritée de RUTH est restreinte)
    avec_reference_sans_option((
        pairs_keys(Dedans, Ns), lire_avant(Ns),
        exclude(respecte, Dedans, Faux), length(Faux, KF),
        ( Faux == [] -> true ; afficher_defauts(comitatif, Faux) ),
        assertion(KF == 0) )).
test(les_lignes_comitatives_sans_separateur_n_ont_pas_la_raison) :-
    lignes_comitatives(Ps),
    findall(N-L, ( member(N-L, Ps), \+ abstention_attendue_sur(N, L) ), Sans),
    length(Sans, K), format(user_error, "coord_comitatif_reel : ~d lignes sans séparateur après le comitatif~n", [K]),
    assertion(K >= 40), assertion(memberchk('42B113'-en, Sans)), assertion(memberchk('11I4262'-en, Sans)),
    exclude(sans_raison_comitative, Sans, Faux), length(Faux, E), assertion(E == 0),
    exclude(pas_de_gain, Sans, Gains), ( Gains == [] -> true ; afficher_defauts(comitatif_gain, Gains) ), assertion(Gains == []).
% limite : hors de la règle. Avec un séparateur après le comitatif (notation à parenthèse, « and/or », fréquence) : la lecture de main,
% sans note. Sans séparateur, l'abstention ne les couvre plus : « and/or » reste la lecture de main (R2) ; une notation à parenthèse garde
% la suffisante et la nécessaire d'avant (§ 1, gabarit), sa définition suit R1 (A22)
test(les_lignes_hors_de_la_regle_a_separateur_gardent_la_lecture_de_main) :-
    lignes_comitatives(Ps),
    findall(N-L, ( member(N-L, Ps), abstention_attendue_sur(N, L), once(hors_de_l_abstention(N, L, M)), M \== genre_hors_termes ), Hors),
    assertion(memberchk('95A(PHRIXUS)31'-en, Hors)),
    % SPEC_GENRE G1 : la suffisante d'un genre hors de la règle (11U1 en) est restreinte aux mots de genre
    exclude(lecture_inchangee_sous_g1, Hors, Faux), assertion(Faux == []).
test(les_lignes_hors_de_la_regle_sans_separateur_suivent_les_autres_regles) :-
    lignes_comitatives(Ps),
    findall(N-L, ( member(N-L, Ps), \+ abstention_attendue_sur(N, L), hors_de_l_abstention(N, L, et_ou) ), EtOu),
    % SPEC_GENRE G1 (comme le test précédent) : la suffisante d'un genre hors de la règle (11C2) est restreinte aux mots de genre
    assertion(memberchk('11G1922'-en, EtOu)), exclude(lecture_inchangee_sous_g1, EtOu, Faux), assertion(Faux == []),
    findall(N-L, ( member(N-L, Ps), \+ abstention_attendue_sur(N, L), hors_de_l_abstention(N, L, notation) ), Notation),
    temoin_udpipe('Stanza lit 83(OVID...) en comme une scène', memberchk('83(OVID, Metamorphoses XIV:772-804)'-en, Notation)),
    exclude(inchangee_requete, Notation, Faux2), assertion(Faux2 == []).
% négatif : un comitatif entre parenthèses n'est pas de la partie propre
test(le_comitatif_entre_parentheses_ne_compte_pas) :-
    lire_avant(['11D353']), suffisante('11D353', fr, _, _, _, Rs),
    assertion(\+ raison_nommee(coordination_portee_comitative, Rs)).

:- end_tests(coord_comitatif_reel).

definition_exige(N, L, Mots) :-
    avant_def(N, L, def(_, [_|Parenthese], _, _, _)), definition_de(N, L, def(_, E, _, _, _)),
    format(user_error, "  ~w ~w : ~q~n", [N, L, E]),
    findall(mot(W), member(W, Mots), Us),
    findall(U, ( member(un_de(As), Parenthese), member(A, As), member(U, A) ), Extras),
    append(Us, Extras, Tout), assertion(satisfait(E, Tout)),
    forall(select(_, Us, Moins), ( append(Moins, Extras, M2), assertion(\+ satisfait(E, M2)) )).
% nomme(+Mot, +Terme) : un atome du terme est ce mot, à la casse près
nomme(W, T) :- sub_term(A, T), atom(A), downcase_atom(A, W), !.

% le nom comitatif porte-t-il lui-même une chaîne conj ?
nom_comitatif_tete(Ms) :- comitatif(Ms, D), memberchk(mot(_, _, _, _, _, D, conj, _, _), Ms), !.

:- begin_tests(coord_comitatif, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% témoin : le montage, la classe fermée et la condition d'A22 sur chaque forme
test(temoin_le_comitatif_et_le_separateur_sont_lus_sur_le_montage) :-
    forall(( member(L, [en, fr]), preposition(G, L, P), forme_comitative(F) ),
           ( vocabulaire(L, [X, Y, Z, W|_]), once(montage_comitatif(L, P, F, et, [X, Y, Z, W], Js)),
             analyse(Js, _, [phrase(Ms)]), a_un_coordinateur_et(Ms),
             ( G == comitative
             ->  assertion(a_une_preposition_comitative(Ms)), assertion(comitatif(Ms, _)),
                 ( forme_abstention(F) -> assertion(separateur_apres_comitatif(Ms)) ; assertion(\+ separateur_apres_comitatif(Ms)) )
             ;   assertion(\+ a_une_preposition_comitative(Ms)), assertion(\+ separateur_apres_comitatif(Ms)) ) )).
% « horse with lion, eagle and bear », sous les quatre rattachements
test(horse_with_lion_eagle_and_bear) :-
    findall(m(en, with, F, et, [horse, lion, eagle, bear]), rattachement_comitatif(F, _, _, _), Ms),
    controle_comitatif(Ms).
test(chaque_forme_a_separateur_s_abstient, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, V), length(Ts, 4), append(Ts, _, V),
    findall(m(L, P, F, et, Ts), forme_abstention(F), Ms), controle_comitatif(Ms).
test(chaque_forme_sans_separateur_exige_tous_les_termes, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, V), length(Ts, 4), append(Ts, _, V),
    findall(m(L, P, F, et, Ts), forme_sans_abstention(F), Ms), controle_sans_abstention(Ms).
% limite : le mot repris (42B741 : « enfant » dans les deux groupes) et « & »
test(limite_terme_repris_et_esperluette, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, [X, Y, Z, W|_]),
    findall(m(L, P, F, C, [X, Y, Z, Y]), ( rattachement_comitatif(F, _, _, _), member(C, [et, esperluette]) ), Ms),
    findall(m(L, P, point_virgule, esperluette, [X, Y, Z, W]), true, Ms2),
    append(Ms, Ms2, Tous), controle_comitatif(Tous).
test(limite_esperluette_sans_separateur, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, [X, Y, Z, W|_]),
    findall(m(L, P, F, esperluette, [X, Y, Z, W]), member(F, [dedans, dehors, fin_tete, virgule_coordinateur, virgule_avant]), Ms),
    controle_sans_abstention(Ms).
% limite : deux coordinateurs (« X with Y and Z, V and W ») : la virgule n'est suivie d'aucun coordinateur, l'abstention (l'emporte sur A16)
test(limite_comitatif_et_deux_coordinateurs, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, [X, Y, Z, V, W|_]), once(coordinateur_conjonctif(L, et, C)), hote(N),
    Js = [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(C, C, 'CCONJ', 5, cc), j(Z, Z, 'NOUN', 1, conj),
          j(',', ',', 'PUNCT', 7, punct), j(V, V, 'NOUN', 1, conj), j(C, C, 'CCONJ', 9, cc), j(W, W, 'NOUN', 1, conj)],
    avant_synthetique([cas(1, N, L, [partie(L, 1, propre, [], Js)])], [avant(1, compilation(_, _, _, S0, Ne0, St0, Rs0, _), D0)]),
    assertion(dans_le_domaine(L, Js)),
    lecture_synthetique(L, Js, ( definition_de(N, L, D), suffisante(N, L, S, Ne, St, Rs) )),
    abstention_comitative(N, L, S0-Ne0-St0-Rs0-D0, S-Ne-St-Rs-D).
% limites d'A23 (2) : exactement un mot après le séparateur libre ; aucun mot après lui
test(limite_un_seul_mot_apres_le_separateur, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, [X, Y, Z, W|_]),
    findall(m(L, P, F, C, [X, Y, Z, W]), ( un_mot_apres(F, _, _), member(C, [et, esperluette]) ), Ms),
    controle_comitatif(Ms).
test(limite_separateur_sans_mot_apres_lui, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, [X, Y, Z, W|_]),
    findall(m(L, P, F, C, [X, Y, Z, W]), ( separateur_final(F, _, _), member(C, [et, esperluette]) ), Ms),
    controle_sans_abstention(Ms).
% négatif : « of », « de », « in », « dans » : R1, pas d'abstention comitative
test(une_autre_preposition_n_abstient_pas, [forall(( member(L, [en, fr]), preposition(autre, L, P) ))]) :-
    vocabulaire(L, Ts0), length(Ts, 4), append(Ts, _, Ts0),
    controle_non_comitatif([m(L, P, chaine_de_x, et, Ts)]).
% négatif : sans coordinateur, le comitatif seul ne change rien (R4)
test(sans_coordinateur_le_comitatif_ne_change_rien, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, [X, Y, Z|_]), hote(N),
    Js = [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(',', ',', 'PUNCT', 5, punct),
          j(Z, Z, 'NOUN', 1, conj)],
    avant_synthetique([cas(1, N, L, [partie(L, 1, propre, [], Js)])], [avant(1, compilation(_, _, _, S0, Ne0, St0, _, _), D0)]),
    lecture_synthetique(L, Js, ( definition_de(N, L, D), suffisante(N, L, S, Ne, St, Rs) )),
    assertion(D =@= D0), assertion(S-Ne =@= S0-Ne0), assertion(St == St0), nombre_de_notes(Rs, K), assertion(K == 0),
    assertion(\+ raison_nommee(coordination_portee_comitative, Rs)).
% limite : sous une disjonction rien n'est renforcé (R2) : la lecture de main, sans note. La raison n'est pas fixée
test(sous_une_disjonction_rien_n_est_renforce, [forall(member(L, [en, fr]))]) :-
    preposition(comitative, L, P), vocabulaire(L, [X, Y, Z, W|_]), hote(N), once(lien(L, ou, [j0(Ou, _, _)])),
    Js = [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', 3, case), j(Y, Y, 'NOUN', 1, nmod), j(',', ',', 'PUNCT', 5, punct),
          j(Z, Z, 'NOUN', 1, conj), j(Ou, Ou, 'CCONJ', 7, cc), j(W, W, 'NOUN', 1, conj)],
    avant_synthetique([cas(1, N, L, [partie(L, 1, propre, [], Js)])], [avant(1, compilation(_, _, _, S0, Ne0, _, _, _), D0)]),
    lecture_synthetique(L, Js, ( definition_de(N, L, D), suffisante(N, L, S, Ne, _, Rs) )),
    assertion(D =@= D0), assertion(S-Ne =@= S0-Ne0), nombre_de_notes(Rs, K), assertion(K == 0).
% propriété : préposition, forme, langue, coordinateur et mots tirés au hasard
test(comitatifs_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_comitatif : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(Gr-M, ( between(1, K, _), comitatif_tire(Gr, M) ), Tires0),
    exclude([_-m(L, _, _, _, Ts)]>>lexicale(L, Ts), Tires0, Tires),
    findall(M, member(abstention-M, Tires), Oui), findall(M, member(sans-M, Tires), Sans), findall(M, member(autre-M, Tires), Non),
    length(Oui, KO), length(Sans, KS), length(Non, KN),
    format(user_error, "coord_comitatif : ~d à abstention, ~d sans séparateur, ~d autre préposition~n", [KO, KS, KN]),
    assertion(Oui \== []), assertion(Sans \== []), assertion(Non \== []),
    controle_comitatif(Oui), controle_sans_abstention(Sans), controle_non_comitatif(Non).

:- end_tests(coord_comitatif).

comitatif_tire(Genre, m(L, P, F, C, Ts)) :-
    random_member(L, [en, fr]), random_member(Genre, [abstention, abstention, sans, sans, autre]),
    ( Genre == autre -> G2 = autre ; G2 = comitative ),
    findall(P0, preposition(G2, L, P0), Ps), random_member(P, Ps),
    (   Genre == abstention -> findall(F0, forme_abstention(F0), Fs), random_member(F, Fs)
    ;   Genre == sans -> findall(F0, forme_sans_abstention(F0), Fs), random_member(F, Fs)
    ;   F = chaine_de_x ),
    random_member(C, [et, et, esperluette]),
    vocabulaire(L, V), random_permutation(V, Perm), length(Ts, 4), append(Ts, _, Perm).

% ================================================================================================================================
% A22, métamorphique : deux analyses du même texte, qui ne diffèrent que par le rattachement des termes au nom comitatif ou à la tête. Le
% rattachement ne compte pas : avec séparateur, même définition et même abstention ; sans, ni l'une ni l'autre ne s'abstient et les deux
% exigent tous les termes.
% ================================================================================================================================

% rattacher(+Ms, -Ms2) : les conj placés après le nom comitatif D passent de D à la tête G de D s'il en porte, de G à D sinon ; échoue s'il
% n'y a rien à rattacher
rattacher(Ms, Ms2) :-
    once(comitatif(Ms, D)), memberchk(mot(D, _, _, _, _, G, _, _, _), Ms),
    ( member(mot(I0, _, _, _, _, D, conj, _, _), Ms), I0 > D -> De = D, Vers = G ; De = G, Vers = D ),
    maplist(deplacer(D, De, Vers), Ms, Ms2),
    Ms2 \== Ms.
deplacer(D, De, Vers, mot(I, F, Lm, U, Fe, H, conj, B, E), mot(I, F, Lm, U, Fe, Vers, conj, B, E)) :- H == De, I > D, I \== Vers, !.
deplacer(_, _, _, M, M).

% la lecture de (N, L) avec sa partie propre remplacée ; les autres parties (parenthèses, gabarit) sont gardées
parties_de(N, L, Ms1, Ps) :-
    findall(p(L, R, G, Net, Mk, Ph),
            ( libelles_lus:partie(N, L, R, G, Net, Mk, Ph0), ( R == 1 -> Ph = [phrase(Ms1)] ; Ph = Ph0 ) ), Ps).
lecture_des_parties(N, L, Ms1, D-S-Ne-St-Rs) :-
    parties_de(N, L, Ms1, Ps),
    avec_parties_lues(N, Ps, ( definition_de(N, L, D), suffisante(N, L, S, Ne, St, Rs) )).

reels_rattachables(Cas) :-
    findall(N-L, ( ligne_comitative_coordonnee(N, L, Ms), comitatif(Ms, _), forme_notation(sans_parenthese, N) ), Ps0), sort(Ps0, Ps),
    findall(r(N, L, Ms, Ms2),
            ( member(N-L, Ps), once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)|_])), rattacher(Ms, Ms2) ), Cas),
    length(Ps, KP), length(Cas, K),
    format(user_error, "coord_comitatif_metamorphique : ~d lignes comitatives à notation simple, ~d rattachables~n", [KP, K]).

memes_decisions(r(N, L, Ms, Ms2)) :-
    lecture_des_parties(N, L, Ms, D1-S1-Ne1-St1-Rs1),
    lecture_des_parties(N, L, Ms2, D2-S2-Ne2-St2-Rs2),
    (   decisions_conformes(N, L, Ms, D1-S1-Ne1-St1-Rs1, D2-S2-Ne2-St2-Rs2)
    ->  true
    ;   format(user_error, "rattachement ~w ~w : ~w ~q / ~w ~q~n    ~q~n    ~q~n", [N, L, St1, Rs1, St2, Rs2, D1-S1, D2-S2]), fail ).
decisions_conformes(N, L, _, D1-S1-Ne1-St1-_, D2-S2-Ne2-St2-_) :-
    hors_de_l_abstention(N, L, _), !,
    D1 =@= D2, S1-Ne1 =@= S2-Ne2, St1 == St2.
decisions_conformes(N, L, Ms, D1-S1-Ne1-St1-Rs1, D2-S2-Ne2-St2-Rs2) :-
    separateur_apres_comitatif(Ms), !,
    D1 =@= D2, S1-Ne1 =@= S2-Ne2, St1 == St2,
    ( St1 == non_prise_en_charge -> true
    ; raison_nommee(coordination_portee_comitative, Rs1), raison_nommee(coordination_portee_comitative, Rs2), St1 == partielle ).
decisions_conformes(_, _, _, _-_-_-_-Rs1, _-_-_-_-Rs2) :-
    \+ raison_nommee(coordination_portee_comitative, Rs1), \+ raison_nommee(coordination_portee_comitative, Rs2).

:- begin_tests(coord_comitatif_metamorphique, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(deux_rattachements_d_un_montage_a_separateur_donnent_la_meme_definition,
     [forall(( member(L, [en, fr]), paire_de_rattachements(F1, F2, Genre) ))]) :-
    preposition(comitative, L, P), vocabulaire(L, V), length(Ts, 4), append(Ts, _, V),
    controle_rattachements([p(L, P, et, Ts, F1, F2, Genre), p(L, P, esperluette, Ts, F1, F2, Genre)]).
test(deux_rattachements_d_un_montage_sans_separateur_exigent_tous_les_termes,
     [forall(( member(L, [en, fr]), paire_sans_abstention(F1, F2) ))]) :-
    preposition(comitative, L, P), vocabulaire(L, V), length(Ts, 4), append(Ts, _, V),
    once(montage_comitatif(L, P, F1, et, Ts, J1)), once(montage_comitatif(L, P, F2, et, Ts, J2)),
    assertion(J1 \== J2), termes_de(J1, T1), termes_de(J2, T2), assertion(T1 == T2),                    % témoin : le même texte
    controle_sans_abstention([m(L, P, F1, et, Ts), m(L, P, F2, et, Ts)]).
% les cas réels : le même libellé, ses termes rattachés à l'autre nom
test(deux_rattachements_d_un_libelle_reel_decident_de_meme) :-
    reels_rattachables(Cas), length(Cas, K), assertion(K >= 30),
    % témoins : les cas nommés sont rattachables (71F512 en et 42B741 fr ne le sont que dans la lecture UDPipe)
    assertion(memberchk(r('71M63', en, _, _), Cas)), assertion(memberchk(r('42B113', en, _, _), Cas)),
    temoin_udpipe('Stanza rattache 42B741 fr sans nom comitatif à déplacer', memberchk(r('42B741', fr, _, _), Cas)),
    temoin_udpipe('Stanza lit 71F512 en comme une scène', memberchk(r('71F512', en, _, _), Cas)),
    exclude(memes_decisions, Cas, Faux), length(Faux, E),
    findall(N-L, member(r(N, L, _, _), Faux), Ids),
    format(user_error, "coord_comitatif_metamorphique : ~d décisions qui dépendent du rattachement : ~q~n", [E, Ids]),
    assertion(E == 0).
% général, deux genres tirés avec la même graine : paires à séparateur (même définition, abstention) et paires sans séparateur (tous les
% termes exigés sous les deux rattachements)
test(rattachements_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_comitatif_metamorphique : graine ~d, ~d paires de chaque genre (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n",
           [G, K]),
    set_random(seed(G)),
    findall(Pa, ( between(1, K, _), rattachement_tire(Pa) ), Pas0),
    exclude([p(L, _, _, Ts, _, _, _)]>>lexicale(L, Ts), Pas0, Pas), assertion(Pas \== []),
    findall(Ms, ( between(1, K, _), paire_sans_tiree(Ms) ), Mss0),
    exclude([[m(L, _, _, _, Ts)|_]]>>lexicale(L, Ts), Mss0, Mss), assertion(Mss \== []),
    append(Mss, Sans),
    controle_rattachements(Pas),
    controle_sans_abstention(Sans).
% les cas nommés sans séparateur exigent tous les termes sous l'autre rattachement aussi
test(le_cas_sans_separateur_rattache_autrement_exige_tous_les_termes, [forall(member(N-L, ['42B113'-en, '42B113'-fr, '11I4262'-en]))]) :-
    lire_avant([N]), avant(N, L, S0, _, _, _),
    once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)|_])), once(rattacher(Ms, Ms2)),
    lecture_des_parties(N, L, Ms2, _-S-_-_-Rs),
    format(user_error, "  ~w ~w rattaché : ~q~n    S = ~q~n", [N, L, Rs, S]),
    assertion(\+ raison_nommee(coordination_portee_comitative, Rs)),
    union_d_avant(S0, Ds),
    controle_tous_exiges(rattache-N-L, L, N, Ds, [], non, S).

:- end_tests(coord_comitatif_metamorphique).

rattachement_tire(p(L, P, C, Ts, F1, F2, Genre)) :-
    random_member(L, [en, fr]), preposition(comitative, L, P),
    findall(a(A, B, Gr), paire_de_rattachements(A, B, Gr), As), random_member(a(F1, F2, Genre), As),
    random_member(C, [et, et, esperluette]),
    vocabulaire(L, V), random_permutation(V, Perm), length(Ts, 4), append(Ts, _, Perm).
paire_sans_tiree([m(L, P, F1, et, Ts), m(L, P, F2, et, Ts)]) :-
    random_member(L, [en, fr]), preposition(comitative, L, P),
    findall(A-B, paire_sans_abstention(A, B), As), random_member(F1-F2, As),
    vocabulaire(L, V), random_permutation(V, Perm), length(Ts, 4), append(Ts, _, Perm).

% ================================================================================================================================
% A19 : un dépendant hors de l'étendue d'une coordination conjonctive est distribué sur chaque terme.
% Pour une lecture : S0, l'union d'avant (la lecture locale est la conjonction de ses disjoints) ; D(T), la requête d'avant de la lecture
% réduite « T et les dépendants hors étendue ». Attendu : S implique chaque D(T) (distribuée), implique la lecture locale, n'en demande pas
% plus, et la lecture locale n'implique pas S.
% ================================================================================================================================

% vocabulaire des dépendants ; aucun ne forme de mot composé avec les noms du vocabulaire (témoin)
adjectif(en, broken).      adjectif(en, ancient).     adjectif(en, tiny).
adjectif(fr, 'brisé').     adjectif(fr, ancien).      adjectif(fr, 'doré').
complement(en, of, war).       complement(en, of, winter).
complement(fr, de, guerre).    complement(fr, de, hiver).

% montage_dep(+Langue, +Coordinateur, +Termes, +Deps, -Jetons) : Termes = les noms ; Deps = d(Place, Rang, Forme) où Place = avant | entre(K)
% (après le K-ième terme) | devant(K) (devant le K-ième, après son séparateur) | apres, Rang = le terme qui porte le dépendant,
% Forme = adj(A) | compl(P, W) (complément, postposé) | acl(W, Lemme) | poss(W) (« W's », nmod:poss) | compl_adj(P, A, W). La virgule
% sépare les termes, le coordinateur précède le dernier.
montage_dep(L, Coord, Termes, Deps, Js) :-
    findall(x, member(_, Termes), Xs), length(Xs, K),
    elements(Termes, 1, K, Coord, Deps, Es0),
    findall(E, ( member(d(avant, R, F), Deps), member(E, [dep(R, F)]) ), Avant),
    findall(E, ( member(d(apres, R, F), Deps), member(E, [dep(R, F)]) ), Apres),
    append([Avant, Es0, Apres], Es),
    positions_dep(Es, 1, Ps),
    jetons_dep(Es, L, Ps, Js).
elements([], _, _, _, _, []).
elements([T|Ts], I, K, Coord, Deps, Es) :-
    ( I =:= 1 -> Sep = [] ; I =:= K -> Sep = [sep(Coord, I)] ; Sep = [sep(virgule, I)] ),
    findall(dep(R, F), member(d(devant(I), R, F), Deps), Devant),             % après le séparateur, devant le terme
    findall(dep(R, F), member(d(entre(I), R, F), Deps), Entre),
    I1 is I + 1, elements(Ts, I1, K, Coord, Deps, Suite),
    append([Sep, Devant, [terme(I, T)], Entre, Suite], Es).
largeur(terme(_, _), 1).
largeur(sep(_, _), 1).
largeur(dep(_, adj(_)), 1).
largeur(dep(_, acl(_, _)), 1).
largeur(dep(_, compl(_, _)), 2).
largeur(dep(_, poss(_)), 2).
largeur(dep(_, compl_adj(_, _, _)), 3).
positions_dep([], _, []).
positions_dep([E|Es], P, [E-P|Ps]) :- largeur(E, N), P1 is P + N, positions_dep(Es, P1, Ps).
jetons_dep([], _, _, []).
jetons_dep([E|Es], L, Ps, Js) :- jetons_de(E, L, Ps, A), jetons_dep(Es, L, Ps, B), append(A, B, Js).
place_du_terme(Ps, I, P) :- once(member(terme(I, _)-P, Ps)).
jetons_de(terme(I, T), _, Ps, [j(T, T, 'NOUN', H, R)]) :-
    ( I =:= 1 -> H = 0, R = root ; place_du_terme(Ps, 1, H), R = conj ).
jetons_de(sep(virgule, I), _, Ps, [j(',', ',', 'PUNCT', H, punct)]) :- !, place_du_terme(Ps, I, H).
jetons_de(sep(Coord, I), L, Ps, [j(C, C, 'CCONJ', H, cc)]) :- place_du_terme(Ps, I, H), coordinateur_ou(L, Coord, C).
jetons_de(dep(R, adj(A)), _, Ps, [j(A, A, 'ADJ', H, amod)]) :- place_du_terme(Ps, R, H).
jetons_de(dep(R, acl(W, Lm)), _, Ps, [j(W, Lm, 'VERB', H, acl)]) :- place_du_terme(Ps, R, H).
jetons_de(E, _, Ps, [j(P, P, 'ADP', PW, case), j(W, W, 'NOUN', H, nmod)]) :-
    E = dep(R, compl(P, W)), !, place_du_terme(Ps, R, H), once(member(E-Debut, Ps)), PW is Debut + 1.
% « W's terme » : nmod:poss
jetons_de(E, _, Ps, [j(W, W, 'NOUN', H, 'nmod:poss'), j('\'s', '\'s', 'PART', Debut, case)]) :-
    E = dep(R, poss(W)), !, place_du_terme(Ps, R, H), once(member(E-Debut, Ps)).
% un adjectif sur le nom du complément : il n'est pas un dépendant direct du terme
jetons_de(E, _, Ps, [j(P, P, 'ADP', PW, case), j(A, A, 'ADJ', PW, amod), j(W, W, 'NOUN', H, nmod)]) :-
    E = dep(R, compl_adj(P, A, W)), place_du_terme(Ps, R, H), once(member(E-Debut, Ps)), PW is Debut + 2.
coordinateur_ou(L, et, C) :- coordinateur_conjonctif(L, et, C).
coordinateur_ou(L, esperluette, C) :- coordinateur_conjonctif(L, esperluette, C).
coordinateur_ou(en, ou, or).
coordinateur_ou(fr, ou, ou).

% lectures_dep(+[c(Id, Langue, Coord, Termes, Deps)], -[r(Id, L, Js, Termes(rangs), Hors, S0, Ne0, St0, Fs)]) : Fs = les D(T) d'avant
lectures_dep(Cs, Rs) :-
    hote(N),
    findall(c(Id, L, Js, Rangs, Hors, Ms),
            ( member(c(Id, L, Coord, Ts, Deps), Cs), once(montage_dep(L, Coord, Ts, Deps, Js)), analyse(Js, _, [phrase(Ms)]),
              findall(I, ( member(mot(I, F, _, 'NOUN', _, _, Rel, _, _), Ms), memberchk(F, Ts), memberchk(Rel, [root, conj]) ), Rangs),
              dependants_hors(Ms, Rangs, Hors) ), Ls),
    findall(cas(s(Id), N, L, [P]), ( member(c(Id, L, Js, _, _, _), Ls), parties_lues([partie(L, 1, propre, [], Js)], [P]) ), C0),
    findall(cas(d(Id, T, Ids), N, L, [P]),
            ( member(c(Id, L, _, Rangs, Hors, Ms), Ls), member(T, Rangs), lecture_reduite(L, Ms, T, Rangs, Hors, P, Ids) ), C1),
    append(C0, C1, Cas), avant_parties(Cas, Avants),
    findall(r(Id, L, Js, Rangs, Hors, S0, Ne0, St0, Fs),
            ( member(c(Id, L, Js, Rangs, Hors, _), Ls),
              memberchk(avant(s(Id), compilation(_, _, _, S0, Ne0, St0, _, _), _), Avants),
              maplist({Id, Avants}/[T, F]>>( memberchk(avant(d(Id, T, Ids), compilation(_, _, _, requete(_, F0), _, _, _, _), _), Avants),
                                             rangs_d_origine(Ids, F0, F) ), Rangs, Fs) ), Rs),
    length(Cs, K), length(Rs, K1), assertion(K1 == K).

% le montage est bien celui annoncé : domaine, union d'avant d'un disjoint par terme, D(porteur) au moins aussi fort que le disjoint d'avant
% du porteur (le code d'avant perd parfois un complément), et le dépendant change bien le terme qui ne le portait pas
temoin_dep(r(_, L, Js, Rangs, Hors, S0, _, _, Fs), N, Ds) :-
    hote(N), assertion(dans_le_domaine(L, Js)),
    union_d_avant(S0, Ds), disjoints_des_termes(Ds, Rangs, D0),
    analyse(Js, _, [phrase(Ms)]),
    forall(( Hors \== [], nth1(I, Rangs, R) ),
           ( nth1(I, Fs, F), nth1(I, D0, D),
             (   member(H, Hors), \+ memberchk(mot(H, _, _, _, _, R, _, _, _), Ms), recoit(Ms, R, H)
             ->  assertion(n_implique_pas_formule(L, N, D, requete(N, F)))       % le disjoint d'avant n'a pas le dépendant
             ;   assertion(implique_formule(L, N, F, requete(N, D))) ) )).

% Chaque contrôle rend la liste des propriétés qui échouent (assertion/1 ne fait pas échouer le but : un décompte fondé sur elle serait faux)
echoue(_-But) :- \+ But.
proprietes_en_echec(Paires, Echecs) :- include(echoue, Paires, E), pairs_keys(E, Echecs).

% controle_distribution(+Resultat, -Echecs) : un dépendant hors étendue au moins
controle_distribution(R, Echecs) :-
    R = r(Id, L, Js, Rangs, Hors, S0, Ne0, St0, Fs), assertion(Hors \== []),
    temoin_dep(R, N, Ds),
    lecture_synthetique(L, Js, suffisante(N, L, S, Ne, St, Rs)),
    format(user_error, "  ~w ~q : ~w ~q~n    avant ~q~n    S = ~q~n", [L, Id, St, Rs, S0, S]),
    analyse(Js, _, [phrase(Ms)]),
    % A24 : un partage bloqué rend la ligne au plus partielle, avec sa raison ; sans blocage, R5
    ( partages_bloques(Ms, Rangs, Hors, []) -> Bloque = non ; Bloque = oui ),
    (   recus(Ms, Rangs, Hors, [_|_])
    ->  Propres = [ la_locale_seule_ne_suffit_pas-n_implique_pas_formule(L, N, et(Ds), S),
                    statut_et_note-statut_selon_le_partage(Bloque, St0, St, Rs) ]
    ;   Propres = [ statut-( Bloque == oui -> statut_partage_bloque(St0, St, Rs) ; statut_apres_local(St0, St) ) ] ),  % A20 b
    % A20 b : le dépendant n'est pas exigé du terme qui porte déjà la même relation
    findall(non_distribue_sur_terme_bloque-s_n_implique_pas(L, N, S, FD),
            ( member(H, Hors), member(T, Rangs), \+ recoit(Ms, T, H),
              memberchk(mot(H, _, _, _, _, P, _, _, _), Ms), once(nth1(IP, Rangs, P)), once(nth1(IT, Rangs, T)),
              nth1(IP, Fs, FP), nth1(IT, Fs, FT), sur_le_terme(FP, FT, FD) ), Bloques),
    proprietes_en_echec([ distribuee-forall(member(F, Fs), s_implique(L, N, S, F)),
                          implique_la_locale-s_implique(L, N, S, et(Ds)),
                          rien_de_plus-implique_formule(L, N, et(Fs), S),                     % rien de plus que la distribuée
                          necessaire_inchangee-equivalentes(L, Ne, Ne0)                       % R6
                        | Propres ], Locales),
    proprietes_en_echec(Bloques, E2), append(Locales, E2, Echecs).
% les couples (terme, dépendant) réellement distribués : un terme qui ne le portait pas le reçoit
recus(Ms, Rangs, Hors, Cs) :-
    findall(T-H, ( member(H, Hors), member(T, Rangs), \+ memberchk(mot(H, _, _, _, _, T, _, _, _), Ms), recoit(Ms, T, H) ), Cs).
statut_selon_le_partage(non, St0, St, Rs) :- statut_apres(St0, St, Rs).
statut_selon_le_partage(oui, St0, St, Rs) :- statut_partage_bloque(St0, St, Rs).
% A24 : un partage bloqué porte la raison ; la ligne est au plus partielle, jamais compilee. Une ligne compilee avant devient partielle
% (retrait), une autre ne devient pas compilee
statut_partage_bloque(St0, St, Rs) :-
    raison_nommee(partage_non_distribue, Rs),
    ( St0 == compilee -> St == partielle ; St \== compilee ).
% R5 et A19 : une ligne compilee le reste, avec la note ; une autre ne le devient pas
statut_apres(compilee, St, Rs) :- !, St == compilee, porte_la_note(Rs).
statut_apres(_, St, _) :- St \== compilee.

% tout dépendant entre deux termes : la conjonction d'avant, rien de distribué
controle_local(R, Echecs) :-
    R = r(Id, L, Js, Rangs, Hors, _, _, St0, Fs), assertion(Hors == []),
    temoin_dep(R, N, Ds),
    lecture_synthetique(L, Js, suffisante(N, L, S, _, St, Rs)),
    format(user_error, "  ~w ~q : ~w ~q~n    S = ~q~n", [L, Id, St, Rs, S]),
    analyse(Js, _, [phrase(Ms)]),
    % le dépendant n'est pas exigé du terme qui ne le porte pas
    findall(non_distribue-s_n_implique_pas(L, N, S, FD),
            ( member(D, Rangs), dependant(Ms, Rangs, H), \+ memberchk(mot(H, _, _, _, _, D, _, _, _), Ms),
              memberchk(mot(H, _, _, _, _, P, _, _, _), Ms), once(nth1(IP, Rangs, P)), once(nth1(ID, Rangs, D)),
              nth1(IP, Fs, FP), nth1(ID, Fs, DD), sur_le_terme(FP, DD, FD) ), NonDistribues),
    proprietes_en_echec([ conjonction_d_avant-equivalentes(L, S, requete(N, et(Ds))),
                          statut-statut_apres_local(St0, St) | NonDistribues ], Echecs).
statut_apres_local(compilee, St) :- !, St == compilee.
statut_apres_local(_, St) :- St \== compilee.
% « le dépendant sur le terme D » : le type de D et les conjoints du porteur autres que son type, rapportés à la variable de D
sur_le_terme(et([type(VP, _)|Reste]), DD, et(Fs)) :-
    premier_type(DD, type(VD, W)),
    maplist(substituer(VP, VD), Reste, Reste1),
    Fs = [type(VD, W)|Reste1].
premier_type(F, T) :- once(( sub_term(T, F), nonvar(T), T = type(_, _) )).
substituer(De, Vers, T, Vers) :- T == De, !.
substituer(De, Vers, T0, T) :- is_list(T0), !, maplist(substituer(De, Vers), T0, T).
substituer(De, Vers, T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(substituer(De, Vers), As0, As), T =.. [F|As].
substituer(_, _, T, T).

% une disjonction ne distribue rien : la requête d'avant, sans note
controle_disjonction(r(Id, L, Js, _, _, S0, Ne0, St0, _), Echecs) :-
    hote(N), lecture_synthetique(L, Js, suffisante(N, L, S, Ne, St, Rs)),
    format(user_error, "  ~w ~q : ~w ~q~n    S = ~q~n", [L, Id, St, Rs, S]),
    proprietes_en_echec([ inchangee-(S-Ne =@= S0-Ne0), statut-(St == St0), sans_note-nombre_de_notes(Rs, 0) ], Echecs).

% defauts(+Controle, +Resultats, -Defauts) : Id-Propriétés pour chaque résultat en défaut
defauts(Controle, Rs, Defauts) :-
    findall(Id-E, ( member(R, Rs), R = r(Id, L, _, _, _, _, _, _, _),
                    (   catch(call(Controle, R, E), X, ( print_message(error, X), fail )) -> true ; E = [controle_en_echec] ),
                    E \== [], format(user_error, "DEFAUT ~w ~q : ~q~n", [L, Id, E]) ), Defauts).

% --- les montages écrits --------------------------------------------------------------------------------------------------------------
% cas_distribution(Forme, Langue, Rangs des termes (2 ou 3), Deps) : les mots sont pris au vocabulaire
forme_dep(adjectif_antepose,          2, L, [d(avant, 1, adj(A))]) :- once(adjectif(L, A)).
forme_dep(adjectif_apres_sur_tete,    2, L, [d(apres, 1, adj(A))]) :- once(adjectif(L, A)).          % 25G49 fr
forme_dep(adjectif_apres_sur_dernier, 2, L, [d(apres, 2, adj(A))]) :- once(adjectif(L, A)).
forme_dep(complement_sur_dernier,     2, L, [d(apres, 2, compl(P, W))]) :- once(complement(L, P, W)).
forme_dep(complement_sur_tete,        2, L, [d(apres, 1, compl(P, W))]) :- once(complement(L, P, W)).
forme_dep(participe_apres,            2, fr, [d(apres, 2, acl(assis, asseoir))]).
forme_dep(trois_termes_antepose,      3, L, [d(avant, 1, adj(A))]) :- once(adjectif(L, A)).
forme_dep(trois_termes_apres_tete,    3, L, [d(apres, 1, compl(P, W))]) :- once(complement(L, P, W)).
forme_dep(trois_termes_apres_dernier, 3, L, [d(apres, 3, adj(A))]) :- once(adjectif(L, A)).
forme_dep(avant_et_apres,             2, L, [d(avant, 1, adj(A)), d(apres, 2, compl(P, W))]) :- once(adjectif(L, A)), once(complement(L, P, W)).

forme_locale(adjectif_entre_sur_second,  2, L, [d(entre(1), 2, adj(A))]) :- once(adjectif(L, A)).     % « X and D Y »
forme_locale(adjectif_entre_sur_premier, 2, L, [d(entre(1), 1, adj(A))]) :- once(adjectif(L, A)).     % « X D et Y »
forme_locale(complement_entre,           2, L, [d(entre(1), 1, compl(P, W))]) :- once(complement(L, P, W)).
forme_locale(trois_termes_entre,         3, L, [d(entre(2), 2, adj(A))]) :- once(adjectif(L, A)).
% « X D et Y » : la forme « entre » est antérieure au coordinateur ; « X and D Y » la suit (le dépendant du second)

termes_du_vocabulaire(L, K, Ts) :- vocabulaire(L, V), length(Ts, K), append(Ts, _, V).

% A20 b : formes à deux dépendants de même relation UD (le second est hors étendue)
deux_adjectifs(L, A, B) :- findall(X, adjectif(L, X), [A, B|_]).
deux_complements(L, P1-W1, P2-W2) :- findall(P-W, complement(L, P, W), [P1-W1, P2-W2|_]).
forme_bloquee(vierges_sages_et_folles, 2, L, [d(entre(1), 1, adj(A)), d(apres, 2, adj(B))]) :- deux_adjectifs(L, A, B).   % 73C841 fr
forme_bloquee(adjectif_apres_sur_tete_bloque, 2, L, [d(entre(1), 2, adj(A)), d(apres, 1, adj(B))]) :- deux_adjectifs(L, A, B).
forme_bloquee(complement_de_chacun, 2, L, [d(entre(1), 1, compl(P, W)), d(apres, 2, compl(Q, V))]) :-                    % 11P911 en
    deux_complements(L, P-W, Q-V).
forme_bloquee(deux_hors_etendue, 2, L, [d(avant, 1, adj(A)), d(apres, 2, adj(B))]) :- deux_adjectifs(L, A, B).
% limite : trois termes, le premier porte la relation, le deuxième non : distribué sur le deuxième seul
forme_bloquee(bloque_sur_un_terme_de_trois, 3, L, [d(entre(1), 1, adj(A)), d(apres, 3, adj(B))]) :- deux_adjectifs(L, A, B).
% négatif : relations différentes (amod porté, nmod hors étendue) : distribué comme en A19
forme_autre_relation(adjectif_porte_complement_distribue, 2, L, [d(entre(1), 1, adj(A)), d(apres, 2, compl(P, W))]) :-
    once(adjectif(L, A)), once(complement(L, P, W)).

% A20 b précisé par A21 : étiquette entière (« war's » nmod:poss contre « of winter » nmod) et dépendant direct du receveur.
% forme_etiquette(Nom, Nombre de termes, Langue, Dependants, Attendus) : Attendus = les couples Rang du terme - mot du dépendant reçu
forme_etiquette(nmod_poss_et_nmod_se_croisent, 2, en, [d(avant, 1, poss(war)), d(apres, 2, compl(of, winter))], [2-war, 1-winter]).
forme_etiquette(nmod_poss_bloque_nmod_poss, 2, en, [d(avant, 1, poss(war)), d(devant(2), 2, poss(winter))], []).       % « and winter's Y »
forme_etiquette(adjectif_du_complement_n_est_pas_direct, 2, L, [d(entre(1), 1, compl_adj(P, A, W)), d(apres, 2, adj(B))], [1-B]) :-
    deux_adjectifs(L, A, B), once(complement(L, P, W)).

% les couples réellement reçus, par mot
recus_par_mot(r(_, _, Js, Rangs, Hors, _, _, _, _), Couples) :-
    analyse(Js, _, [phrase(Ms)]), recus(Ms, Rangs, Hors, Cs),
    findall(I-W, ( member(T-H, Cs), once(nth1(I, Rangs, T)), memberchk(mot(H, W, _, _, _, _, _, _, _), Ms) ), C0), sort(C0, Couples).

% générateur : un dépendant porté entre les deux premiers termes, un dépendant hors étendue après le dernier
tirer_bloque(I, c(b(I, Genre), L, Coord, Ts, [d(entre(1), 1, F1), d(apres, K, F2)])) :-
    random_member(L, [en, fr]), random_member(Genre, [meme_relation, meme_relation, autre_relation]),
    random_between(2, 3, K), vocabulaire(L, V), random_permutation(V, P), length(Ts, K), append(Ts, _, P),
    random_member(Coord, [et, et, esperluette]),
    findall(adj(A), adjectif(L, A), As), findall(compl(Pr, W), complement(L, Pr, W), Cs),
    random_member(Famille-Autre, [As-Cs, Cs-As]),
    random_permutation(Famille, [F1, F2b|_]),
    ( Genre == meme_relation -> F2 = F2b ; random_member(F2, Autre) ).

cas_forme(Predicat, Coord, c(F-L, L, Coord, Ts, Deps)) :-
    member(L, [en, fr]), call(Predicat, F, K, L, Deps), termes_du_vocabulaire(L, K, Ts).

:- begin_tests(coord_distribution, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(temoin_les_dependants_ne_forment_aucun_mot_compose) :-
    findall(L-D-T, ( vocabulaire(L, V), member(T, V), ( adjectif(L, D) -> true ), adjectif(L, D1), compose_(L, D1, T) ), P1),
    findall(L-T-C, ( vocabulaire(L, V), member(T, V), complement(L, P, C), atomic_list_concat([T, P, C], ' ', C3), lemme_de(L, C3) ), P2),
    assertion(P1 == []), assertion(P2 == []).
test(temoin_la_place_du_dependant_est_lue, [nondet]) :-
    montage_dep(en, et, [horse, lion], [d(avant, 1, adj(broken))], J1), analyse(J1, _, [phrase(M1)]),
    termes_de_liste(M1, T1), assertion(T1 == [2, 4]), dependants_hors(M1, T1, H1), assertion(H1 == [1]),
    montage_dep(en, et, [horse, lion], [d(entre(1), 2, adj(broken))], J2), analyse(J2, _, [phrase(M2)]),
    termes_de_liste(M2, T2), assertion(T2 == [1, 4]), dependants_hors(M2, T2, H2), assertion(H2 == []),
    montage_dep(fr, et, [chien, lion], [d(apres, 2, compl(de, guerre))], J3), analyse(J3, _, [phrase(M3)]),
    termes_de_liste(M3, T3), dependants_hors(M3, T3, H3), assertion(H3 == [5]).
% positif, négatif (la lecture locale seule) et distribuée => locale, pour chaque forme écrite
test(chaque_forme_hors_etendue_est_distribuee) :-
    findall(C, cas_forme(forme_dep, et, C), Cs), lectures_dep(Cs, Rs),
    defauts(controle_distribution, Rs, D), assertion(D == []).
test(esperluette_distribue_comme_et) :-
    findall(C, ( cas_forme(forme_dep, esperluette, C), C = c(F-_, _, _, _, _), memberchk(F, [adjectif_antepose, complement_sur_dernier]) ), Cs),
    lectures_dep(Cs, Rs),
    defauts(controle_distribution, Rs, D), assertion(D == []).
test(un_dependant_entre_les_termes_reste_local) :-
    findall(C, cas_forme(forme_locale, et, C), Cs), lectures_dep(Cs, Rs),
    defauts(controle_local, Rs, D), assertion(D == []).
test(une_disjonction_ne_distribue_rien) :-
    findall(C, cas_forme(forme_dep, ou, C), Cs), lectures_dep(Cs, Rs),
    defauts(controle_disjonction, Rs, D), assertion(D == []).
% A20 b
test(pas_de_distribution_sur_un_terme_qui_porte_la_meme_relation) :-
    findall(C, cas_forme(forme_bloquee, et, C), Cs), lectures_dep(Cs, Rs),
    defauts(controle_distribution, Rs, D), assertion(D == []).
test(une_autre_relation_n_empeche_pas_la_distribution) :-
    findall(C, cas_forme(forme_autre_relation, et, C), Cs), lectures_dep(Cs, Rs),
    forall(member(r(_, _, Js, Rangs, Hors, _, _, _, _), Rs),
           ( analyse(Js, _, [phrase(Ms)]), recus(Ms, Rangs, Hors, Recus), assertion(Recus \== []) )),       % témoin
    defauts(controle_distribution, Rs, D), assertion(D == []).
test(l_etiquette_ud_entiere_et_le_dependant_direct_decident) :-
    findall(c(F-L, L, et, Ts, Deps),
            ( member(L, [en, fr]), forme_etiquette(F, K, L, Deps, _), termes_du_vocabulaire(L, K, Ts) ), Cs),
    lectures_dep(Cs, Rs),
    forall(( member(R, Rs), R = r(F-L, _, _, _, _, _, _, _, _) ),
           ( forme_etiquette(F, _, L, _, A0), sort(A0, A), recus_par_mot(R, Obtenus), assertion(F-Obtenus == F-A) )),     % témoin
    defauts(controle_distribution, Rs, D), assertion(D == []).
% 71P12 en « King Nebuchadnezzar's first dream, and its interpretation » : « its » (nmod:poss) est déjà sur l'interprétation, qui ne reçoit
% donc pas « Nebuchadnezzar's » ; « first » (amod), qu'elle ne porte pas, est distribué
test(la_71P12_ne_donne_pas_un_second_possessif_a_l_interpretation) :-
    N = '71P12', L = en, lire_avant([N]), avant(N, L, S0, _, _, _),
    once(ligne_a_dependant(N, L, Ms, Termes, Hors)), Termes = [T1, T2], Hors = [Nb, Premier],
    assertion(\+ recoit(Ms, T2, Nb)), assertion(recoit(Ms, T2, Premier)), assertion(recoit(Ms, T1, Nb)),       % témoin
    findall(cas(d(T, Ids), N, L, [P]), ( member(T, Termes), lecture_reduite(L, Ms, T, Termes, Hors, P, Ids) ), Cas),
    avant_parties(Cas, Avants),
    maplist({Avants}/[T, F]>>( memberchk(avant(d(T, Ids), compilation(_, _, _, requete(_, F0), _, _, _, _), _), Avants),
                               rangs_d_origine(Ids, F0, F) ), Termes, [F1, F2]),
    suffisante(N, L, S, _, _, _),
    format(user_error, "  71P12 en : avant ~q~n    attendu ~q~n    S = ~q~n", [S0, [F1, F2], S]),
    assertion(s_implique(L, N, S, F1)), assertion(s_implique(L, N, S, F2)),
    assertion(implique_formule(L, N, et([F1, F2]), S)).                        % rien de plus : pas de second possessif sur T2
% lignes réelles citées : 73C841 fr « les vierges sages et les vierges folles », 11P911 en « the pope on horseback, and Christ on an ass » :
% la lecture locale (la requête d'avant, son union devenue conjonction), rien de distribué
test(les_cas_cites_restent_locaux, [forall(member(N-L-Rangs, ['73C841'-fr-[2, 6], '11P911'-en-[2, 7]]))]) :-
    lire_avant([N]), avant(N, L, requete(Id, F0), Ne0, St0, _), suffisante(N, L, S, Ne, St, Rs),
    union_des_termes(requete(Id, F0), Rangs, Ou, Ds, _), substituer(Ou, et(Ds), F0, Locale),
    format(user_error, "  ~w ~w : ~w ~q~n    S = ~q~n", [N, L, St, Rs, S]),
    assertion(St0 \== compilee), assertion(St \== compilee),
    assertion(equivalentes(L, S, requete(N, Locale))),
    incluse(L, S, requete(Id, F0), R), assertion(R == oui),
    ( Ne0 = requete(_, _) -> assertion(equivalentes(L, Ne, Ne0)) ; assertion(Ne == aucune) ).
test(dependants_bloques_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_distribution (A20 b) : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(C, ( between(1, K, I), tirer_bloque(I, C) ), Cs0),
    exclude([c(_, L, _, Ts, _)]>>lexicale(L, Ts), Cs0, Cs),
    lectures_dep(Cs, Rs),
    assertion(member(r(b(_, meme_relation), _, _, _, _, _, _, _, _), Rs)),
    assertion(member(r(b(_, autre_relation), _, _, _, _, _, _, _, _), Rs)),
    defauts(controle_distribution, Rs, D), length(Rs, NR), length(D, E),
    format(user_error, "coord_distribution (A20 b) : ~d cas, ~d défauts~n", [NR, E]),
    assertion(E == 0).
% 25G49 : « fleurs et plantes artificielles » (après le dernier, rattaché à la tête), « artificial plants and flowers » (avant le premier).
% « artificial flower » est aussi une entrée composée de WordNet, que le code d'avant lit comme un seul type pour « artificial flowers » : la
% spécification ne dit pas laquelle des deux écritures prendre, les deux sont admises pour ce terme
test(la_25G49_distribue_l_adjectif, [forall(member(L-Autre-Adj, [fr-plante-artificiel, en-flower-artificial]))]) :-
    lire_avant(['25G49']), avant('25G49', L, S0, Ne0, St0, _), suffisante('25G49', L, S, Ne, St, Rs),
    union_d_avant(S0, Ds),
    ( L == fr -> Porteur = fleur ; Porteur = plant ),
    assertion(s_implique(L, '25G49', S, et([type(v(x), Porteur), propriete(v(x), Adj)]))),
    assertion(( s_implique(L, '25G49', S, et([type(v(y), Autre), propriete(v(y), Adj)])) -> true
              ; L == en, s_implique(L, '25G49', S, type(v(y), 'artificial flower')) )),
    assertion(s_implique(L, '25G49', S, et(Ds))),
    assertion(n_implique_pas_formule(L, '25G49', et(Ds), S)),
    assertion(equivalentes(L, Ne, Ne0)),
    assertion(statut_apres(St0, St, Rs)).
% propriété : langue, nombre de termes, coordinateur, place, porteur et forme des dépendants tirés au hasard
test(dependants_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_distribution : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(C, ( between(1, K, I), tirer_dep(I, C) ), Cs0),
    exclude([c(_, L, _, Ts, _)]>>lexicale(L, Ts), Cs0, Cs),
    lectures_dep(Cs, Rs),
    partition([r(t(_, Genre), _, _, _, _, _, _, _, _)]>>(Genre == distribue), Rs, Dist, Autres),
    partition([r(t(_, Genre), _, _, _, _, _, _, _, _)]>>(Genre == local), Autres, Locaux, Disj),
    assertion(Dist \== []), assertion(Locaux \== []), assertion(Disj \== []),
    defauts(controle_distribution, Dist, F1),
    defauts(controle_local, Locaux, F2),
    defauts(controle_disjonction, Disj, F3),
    length(Dist, ND), length(F1, E1), length(Locaux, NL), length(F2, E2), length(Disj, NJ), length(F3, E3),
    format(user_error, "coord_distribution : distribués ~d (~d défauts), locaux ~d (~d), disjonctions ~d (~d)~n", [ND, E1, NL, E2, NJ, E3]),
    assertion(E1-E2-E3 == 0-0-0).

:- end_tests(coord_distribution).

compose_(L, D, T) :- atomic_list_concat([D, T], ' ', W), lemme_de(L, W), !.
lemme_de(en, W) :- wordnet:s(_, _, W, _, _, _), !.
lemme_de(fr, W) :- ressources:wolf(_, W), !.

tirer_dep(I, c(t(I, Genre), L, Coord, Ts, Deps)) :-
    random_member(L, [en, fr]), random_member(Genre, [distribue, distribue, local, disjonction]),
    random_between(2, 3, K), vocabulaire(L, V), random_permutation(V, P), length(Ts, K), append(Ts, _, P),
    ( Genre == disjonction -> Coord = ou ; random_member(Coord, [et, et, esperluette]) ),
    (   Genre == local -> M is K - 1, random_between(1, M, E), dep_local(L, E, D), Deps = [D]
    ;   dep_hors(L, K, D1),
        (   random_between(1, 3, 1), dep_hors(L, K, D2), D1 = d(P1, _, _), D2 = d(P2, _, _), P1 \== P2 -> Deps = [D1, D2] ; Deps = [D1] ) ).
% avant le premier : un adjectif du premier ; après le dernier : adjectif ou complément, sur la tête ou sur le dernier
dep_hors(L, K, D) :-
    random_member(Place, [avant, apres]),
    (   Place == avant -> findall(A, adjectif(L, A), As), random_member(A0, As), D = d(avant, 1, adj(A0))
    ;   random_member(R, [1, K]), forme_tiree(L, F), D = d(apres, R, F) ).
forme_tiree(L, F) :-
    findall(adj(A), adjectif(L, A), As), findall(compl(P, W), complement(L, P, W), Cs), append(As, Cs, Fs), random_member(F, Fs).
% entre deux termes : sur le précédent (postposé) ou sur le suivant (adjectif antéposé)
dep_local(L, E, d(entre(E), R, F)) :-
    E1 is E + 1, random_member(R, [E, E1]),
    ( R == E -> forme_tiree(L, F) ; findall(A, adjectif(L, A), As), random_member(A0, As), F = adj(A0) ).

% ================================================================================================================================
% A19 sur les lignes réelles : un tirage à graine parmi les lignes de classe et de genre dont la partie propre est une seule liste
% conjonctive (un coordinateur, noms) avec au moins un dépendant hors étendue. L'inventaire vient de l'analyse UD et de l'index d'avant.
% Écartés (autre règle ou non tranché) : notations à parenthèse ou gabarit, disjonction, plusieurs coordinateurs (A16), « : » et « ; »,
% marqueurs d'exception et de fréquence, entrée lexicale composée, genre à unités hors des termes (A11), préposition comitative (A21, A22 : voir coord_comitatif_reel),
% éléments juxtaposés, noms composés (compound), dépendant qui contient une coordination.
% Jugée : la ligne dont la requête d'avant a un disjoint par terme et dont chaque lecture réduite est observable (aucun non_couvert, et elle
% implique le disjoint d'avant de son terme). Les lignes écartées sont comptées et écrites.
% ================================================================================================================================

ligne_a_dependant(N, L, Ms, Termes, Hors) :-
    libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)]),
    forme_notation(sans_parenthese, N),
    termes_de_liste(Ms, Termes),
    forall(member(T, Termes), ( memberchk(mot(T, _, _, U, _, _, _, _, _), Ms), memberchk(U, ['NOUN', 'PROPN']) )),
    findall(x, ( member(mot(_, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, Fd), memberchk(Fd, [and, et, '&']) ), [x]),
    \+ ( member(mot(_, F1, _, _, _, _, _, _, _), Ms), downcase_atom(F1, F1d), memberchk(F1d, [or, ou, '/', ';', ':']) ),
    forall(( member(T, Termes), member(mot(D, _, _, _, _, T, R, _, _), Ms), \+ memberchk(D, Termes) ),
           ( base_de_relation(R, B), memberchk(B, [det, case, cc, punct, amod, nmod, acl, obl]) )),
    dependants_hors(Ms, Termes, Hors), Hors \== [],
    \+ a_une_preposition_comitative(Ms),
    \+ ( member(H, Hors), sous_arbre(Ms, H, Ids), member(X, Ids), memberchk(mot(X, _, _, _, _, _, cc, _, _), Ms) ).

lignes_a_dependant(Ls) :-
    findall(N-L, ( ligne_a_dependant(N, L, _, _, _) ), Ps0), sort(Ps0, Ps), pairs_keys(Ps, Ns0), sort(Ns0, Ns),
    lire_definitions_avant(Ns),
    findall(N-L, ( member(N-L, Ps), once(avant_definition(N, L, def(T, _, _, _, _))), memberchk(T, [classe, genre]),
                   \+ genre_hors_termes(N, L), \+ a_un_marqueur(N, L), \+ a_une_marque_de_frequence(N, L),
                   \+ a_une_entree_lexicale(N, L), \+ dependant_compose(N, L) ), Ls).
dependant_compose(N, L) :-
    once(ligne_a_dependant(N, L, Ms, Termes, Hors)),
    member(H, Hors), memberchk(mot(H, _, LH, _, _, _, amod, _, _), Ms),
    member(T, Termes), memberchk(mot(T, _, LT, _, _, _, _, _, _), Ms),
    ( compose_(L, LH, LT) -> true ; compose_(L, LT, LH) ), !.

:- dynamic tirage_reel_memo/2.
% tirage_reel(-Total, -Cas) : Cas = reel(N, L, Ms, Termes, Hors) ; par langue, taille OEDIPAMAAS_N_COORD
tirage_reel(Total, Cas) :-
    (   tirage_reel_memo(Total, Cas) -> true
    ;   graine(G), taille(Taille), lignes_a_dependant(Ls), length(Ls, Total),
        findall(N-L, ( member(L, [en, fr]), findall(N0, member(N0-L, Ls), Ns0), set_random(seed(G)), random_permutation(Ns0, Ns1),
                       length(Ns1, K), Pris is min(K, Taille), length(Ns, Pris), append(Ns, _, Ns1), member(N, Ns) ), Ps),
        format(user_error, "coord_distribution_reelle : ~d lignes à dépendant hors étendue, ~w tirées (graine ~d, ~d par langue)~n",
               [Total, Ps, G, Taille]),
        findall(reel(N, L, Ms, Termes, Hors), ( member(N-L, Ps), once(ligne_a_dependant(N, L, Ms, Termes, Hors)) ), Cas),
        assertz(tirage_reel_memo(Total, Cas))
    ).

:- dynamic jugees_memo/1.
% jugees(-Js) : j(N, L, Termes, S0, Union, Disjoints, Fs) pour les lignes observables du tirage ; les autres sont comptées par motif
jugees(Js) :-
    (   jugees_memo(Js) -> true
    ;   tirage_reel(_, Cas),
        findall(N, member(reel(N, _, _, _, _), Cas), Ns), lire_avant(Ns),
        findall(cas(d(N, L, T, Ids), N, L, [P]),
                ( member(reel(N, L, Ms, Termes, Hors), Cas), member(T, Termes), lecture_reduite(L, Ms, T, Termes, Hors, P, Ids) ), C),
        avant_parties(C, Avants),
        findall(V, ( member(R, Cas), observable(R, Avants, V) ), Vs),
        findall(J, member(ok(J), Vs), Js),
        findall(M, member(ecartee(M, _), Vs), Ms0), msort(Ms0, Ms1), clumped(Ms1, Motifs),
        length(Js, K), format(user_error, "coord_distribution_reelle : ~d jugées, écartées ~q~n", [K, Motifs]),
        forall(member(ecartee(M, Id), Vs), format(user_error, "  écartée ~w ~q~n", [M, Id])),
        assertz(jugees_memo(Js))
    ).
observable(reel(N, L, _, Termes, _), Avants, V) :-
    (   \+ once(avant_requete(N, L, _, _, _, _)) -> V = ecartee(sans_requete_d_avant, N-L)
    ;   once(avant_requete(N, L, S0, _, _, _)), \+ union_des_termes(S0, Termes, _, _, _)
    ->  V = ecartee(union_d_avant_sans_un_disjoint_par_terme, N-L)
    ;   once(avant_requete(N, L, S0, _, _, _)), union_des_termes(S0, Termes, Ou, Ds, Ds0),
        (   maplist({N, L, Avants}/[T, F]>>( memberchk(avant(d(N, L, T, Ids), compilation(_, _, _, requete(_, F0), _, _, _, _), _), Avants),
                                             rangs_d_origine(Ids, F0, F) ), Termes, Fs),
            \+ ( member(T, Termes), memberchk(avant(d(N, L, T, _), compilation(_, _, _, _, _, _, Rs, _), _), Avants),
                 memberchk(non_couvert(_), Rs) )
        ->  (   lectures_fideles(N, L, Termes, Ds0, Fs) -> V = ok(j(N, L, Termes, S0, Ou, Ds, Fs))
            ;   V = ecartee(lecture_reduite_qui_n_implique_pas_son_disjoint, N-L) )
        ;   V = ecartee(dependant_non_couvert_avant, N-L) )
    ).
% chaque lecture réduite implique le disjoint d'avant de son terme (elle peut être plus forte : le code d'avant perd parfois un complément,
% qu'il soit porté ou distribué) et garde, à la lettre, ce que ce disjoint dit du terme lui-même ; sinon la réduction a changé la lecture du
% terme (96A1321 fr : « Picus » seul est lu comme un nom commun, et l'implication passait par la personne héritée)
lectures_fideles(N, L, Termes, Ds0, Fs) :-
    forall(( nth1(I, Ds0, D), nth1(I, Fs, F), nth1(I, Termes, T) ),
           ( implique_formule(L, N, F, requete(N, D)), atomes_du_terme_gardes(T, D, F) )).
atomes_du_terme_gardes(T, D, F) :-
    atom_concat('e_1_', T, E), conjoints(D, Cs), conjoints(F, Gs),
    forall(( member(C, Cs), once(( sub_term(V, C), V == v(E) )) ), memberchk(C, Gs)).

% la lecture locale est la requête d'avant où l'union des termes devient leur conjonction
controle_reel(distribuee, j(N, L, _, S0, _, _, Fs)) :-
    suffisante(N, L, S, _, _, _),
    (   forall(member(F, Fs), s_implique(L, N, S, F)) -> true
    ;   format(user_error, "DEFAUT distribuee ~w ~w~n    avant ~q~n    attendu chacun de ~q~n    S = ~q~n", [N, L, S0, Fs, S]), fail ).
controle_reel(locale, j(N, L, _, requete(_, F0), Ou, Ds, _)) :-
    suffisante(N, L, S, _, _, _), substituer(Ou, et(Ds), F0, Locale),
    ( s_implique(L, N, S, Locale) -> true ; format(user_error, "DEFAUT locale ~w ~w S = ~q~n", [N, L, S]), fail ).
% rien de plus que la distribuée : seulement quand la partie propre est la seule partie du libellé
controle_reel(exacte, j(N, L, _, _, _, _, Fs)) :-
    (   findall(x, libelles_lus:partie(N, L, _, _, _, _, _), [x]), once(libelles_lus:partie(N, L, 1, _, _, [], _))
    ->  suffisante(N, L, S, _, _, _),
        ( implique_formule(L, N, et(Fs), S) -> true
        ; format(user_error, "DEFAUT exacte ~w ~w~n    attendu ~q~n    S = ~q~n", [N, L, Fs, S]), fail )
    ;   true ).
controle_reel(statut_et_necessaire, j(N, L, _, _, _, _, _)) :-
    once(avant_requete(N, L, _, Ne0, St0, _)), suffisante(N, L, _, Ne, St, Rs),
    once(ligne_a_dependant(N, L, Ms, Termes, Hors)),
    ( partages_bloques(Ms, Termes, Hors, []) -> Bloque = non ; Bloque = oui ),                     % A24
    (   statut_selon_le_partage(Bloque, St0, St, Rs),
        ( Ne0 = requete(_, _) -> equivalentes(L, Ne, Ne0) ; Ne == aucune )
    ->  true
    ;   format(user_error, "DEFAUT statut ~w ~w : ~w -> ~w ~q~n    Ne0 ~q Ne ~q~n", [N, L, St0, St, Rs, Ne0, Ne]), fail ).

controle_des_reels(Controle) :-
    jugees(Js), length(Js, K), assertion(K >= 30),                                    % non vacueux
    exclude(controle_reel(Controle), Js, Faux), length(Faux, E),
    findall(N-L, member(j(N, L, _, _, _, _, _), Faux), Ids),
    format(user_error, "coord_distribution_reelle ~w : ~d défauts sur ~d : ~q~n", [Controle, E, K, Ids]),
    assertion(E == 0).

:- begin_tests(coord_distribution_reelle, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(la_suffisante_distribue_le_dependant_sur_chaque_terme) :- controle_des_reels(distribuee).
test(la_lecture_distribuee_implique_la_lecture_locale) :- controle_des_reels(locale).
% E-H : mêmes listes de noms que les lectures du moteur (code courant, option désactivée)
test(la_suffisante_ne_demande_rien_de_plus) :- avec_reference_sans_option(controle_des_reels(exacte)).
test(statut_note_et_necessaire) :- controle_des_reels(statut_et_necessaire).

:- end_tests(coord_distribution_reelle).

% ================================================================================================================================
% A22 (D2) : un partage bloqué par A20 (b) reçoit la raison nommée partage_non_distribue (73C841 fr, 11P911 en). Un partage est bloqué quand
% un dépendant hors étendue ne va pas à un terme qui porte déjà un dépendant direct de même étiquette UD. Sans partage bloqué (tout est
% distribué, tout est local, disjonction), pas de raison. Aucun mot de métalangage n'est traité à part. A24 (retire A23 (1)) : la raison est
% bloquante : une ligne à partage bloqué est au plus partielle, jamais compilee.
% ================================================================================================================================

% les couples Dépendant hors étendue - Terme qui ne le reçoit pas
partages_bloques(Ms, Rangs, Hors, Bs) :-
    findall(H-T, ( member(H, Hors), member(T, Rangs), \+ recoit(Ms, T, H) ), Bs).

controle_partage(r(Id, L, Js, Rangs, Hors, _, _, St0, _), Echecs) :-
    hote(N), analyse(Js, _, [phrase(Ms)]),
    partages_bloques(Ms, Rangs, Hors, Bs),
    lecture_synthetique(L, Js, suffisante(N, L, _, _, St, Rs)),
    format(user_error, "  ~w ~q : bloqués ~w, ~w ~q~n", [L, Id, Bs, St, Rs]),
    (   Bs \== [], \+ memberchk(mot(_, or, _, _, _, _, cc, _, _), Ms), \+ memberchk(mot(_, ou, _, _, _, _, cc, _, _), Ms)
    ->  proprietes_en_echec([ raison_de_partage-raison_nommee(partage_non_distribue, Rs),
                              au_plus_partielle-statut_partage_bloque(St0, St, Rs) ], Echecs)
    ;   proprietes_en_echec([ aucune_raison_de_partage-( \+ raison_nommee(partage_non_distribue, Rs) ) ], Echecs) ).

% complément fait d'un mot de métalangage (« of the name », « de l'histoire ») : traité comme un autre
metalangage(en, of, name, story).
metalangage(fr, de, nom, histoire).

cas_partage(bloque, c(F-L, L, et, Ts, Deps)) :-
    member(L, [en, fr]), forme_bloquee(F, K, L, Deps), termes_du_vocabulaire(L, K, Ts).
cas_partage(bloque, c(metalangage-L, L, et, Ts, [d(entre(1), 1, compl(P, A)), d(apres, 2, compl(P, B))])) :-
    member(L, [en, fr]), metalangage(L, P, A, B), termes_du_vocabulaire(L, 2, Ts).
cas_partage(bloque, c(etiquette-L, L, et, Ts, Deps)) :-
    member(L, [en]), forme_etiquette(nmod_poss_bloque_nmod_poss, K, L, Deps, _), termes_du_vocabulaire(L, K, Ts).
cas_partage(libre, c(F-L, L, et, Ts, Deps)) :-
    member(L, [en, fr]), ( forme_dep(F, K, L, Deps) ; forme_locale(F, K, L, Deps) ; forme_autre_relation(F, K, L, Deps) ),
    termes_du_vocabulaire(L, K, Ts).
cas_partage(libre, c(metalangage_libre-L, L, et, Ts, [d(apres, 2, compl(P, A))])) :-
    member(L, [en, fr]), metalangage(L, P, A, _), termes_du_vocabulaire(L, 2, Ts).
cas_partage(disjonction, c(F-L, L, ou, Ts, Deps)) :-
    member(L, [en, fr]), forme_bloquee(F, K, L, Deps), termes_du_vocabulaire(L, K, Ts).

% la raison est attendue, lue sur le montage : il y a bien un partage bloqué (ou aucun), témoin de l'attendu
temoin_partage(Genre, r(Id, _, Js, Rangs, Hors, _, _, _, _)) :-
    analyse(Js, _, [phrase(Ms)]), partages_bloques(Ms, Rangs, Hors, Bs),
    ( Genre == libre -> assertion(Id-Bs == Id-[]) ; assertion(Bs \== []) ).

pairs_de(Cas, Ns) :- findall(N, member(reel(N, _, _, _, _), Cas), Ns0), sort(Ns0, Ns).

partage_reel('73C841', fr, oui).     % les vierges sages et les vierges folles
partage_reel('11P911', en, oui).     % the pope on horseback, and Christ on an ass
partage_reel('11P911', fr, non).     % à cheval (nmod) et monté sur un âne (acl) : relations différentes, distribué
partage_reel('25G49', fr, non).      % fleurs et plantes artificielles : distribué
partage_reel('25G49', en, non).
partage_reel('92B12182', en, non).   % Jupiter and Europa as lovers : distribué

:- begin_tests(coord_partage, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(un_partage_bloque_recoit_la_raison) :-
    findall(C, cas_partage(bloque, C), Cs), lectures_dep(Cs, Rs),
    maplist(temoin_partage(bloque), Rs),
    assertion(member(r(_, _, _, _, _, _, _, compilee, _), Rs)),                  % témoin : A24 est jugé sur des lignes compilee avant
    defauts(controle_partage, Rs, D), assertion(D == []).
test(sans_partage_bloque_pas_de_raison) :-
    findall(C, cas_partage(libre, C), Cs), lectures_dep(Cs, Rs),
    maplist(temoin_partage(libre), Rs), defauts(controle_partage, Rs, D), assertion(D == []).
% limite : une disjonction ne distribue rien, il n'y a donc aucun partage, même entre deux dépendants de même relation
test(une_disjonction_n_a_pas_de_partage_bloque) :-
    findall(C, cas_partage(disjonction, C), Cs), lectures_dep(Cs, Rs),
    defauts(controle_partage, Rs, D), assertion(D == []).
test(les_lignes_reelles_citees, [forall(partage_reel(N, L, Attendu))]) :-
    lire_avant([N]), avant(N, L, _, _, St0, _), suffisante(N, L, _, _, St, Rs),
    format(user_error, "  ~w ~w : ~w -> ~w ~q~n", [N, L, St0, St, Rs]),
    (   Attendu == oui
    ->  assertion(raison_nommee(partage_non_distribue, Rs)), assertion(statut_partage_bloque(St0, St, Rs))
    ;   assertion(\+ raison_nommee(partage_non_distribue, Rs)) ).
% A24, sur la ligne que la mesure cite : « conseils d'administration et comité de direction » était compilee ; « conseils » porte déjà un
% nmod, « de direction » ne lui est pas distribué : partielle. Le blocage et la valeur d'avant sont établis indépendamment (témoins)
test(la_46A6_fr_compilee_avant_devient_partielle) :-
    N = '46A6', L = fr, lire_avant([N]),
    once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)])), once(chaine(Ms, Termes)),
    dependants_hors(Ms, Termes, Hors), partages_bloques(Ms, Termes, Hors, Bs), assertion(Bs \== []),       % témoin
    avant(N, L, _, _, St0, _), assertion(St0 == compilee),                                                % témoin
    suffisante(N, L, _, _, St, Rs), format(user_error, "  ~w ~w : bloqués ~w, ~w -> ~w ~q~n", [N, L, Bs, St0, St, Rs]),
    assertion(raison_nommee(partage_non_distribue, Rs)), assertion(St == partielle).
% à la lettre d'A19 et d'A20 (b), voulu selon A23 (4) : « four different heads and four different legs », le « different » de « heads »
% précède le premier terme et « legs » porte déjà un amod
test(la_11I4262_en_a_un_different_bloque) :-
    N = '11I4262', L = en, lire_avant([N]),
    once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)])), once(chaine(Ms, Termes)),
    dependants_hors(Ms, Termes, Hors), partages_bloques(Ms, Termes, Hors, Bs), assertion(Bs \== []),       % témoin
    avant(N, L, _, _, St0, _), suffisante(N, L, _, _, St, Rs),
    format(user_error, "  ~w ~w : bloqués ~w, ~w -> ~w ~q~n", [N, L, Bs, St0, St, Rs]),
    assertion(statut_partage_bloque(St0, St, Rs)).
% les lignes réelles du tirage de la distribution : la raison exactement quand un partage y est bloqué
test(les_lignes_du_tirage_ont_la_raison_quand_un_partage_est_bloque) :-
    tirage_reel(_, Cas), pairs_de(Cas, Ns), lire_avant(Ns),
    findall(N-L-Bs-Rs, ( member(reel(N, L, Ms, Termes, Hors), Cas), partages_bloques(Ms, Termes, Hors, Bs),
                         suffisante(N, L, _, _, St, Rs), St \== non_prise_en_charge ), Vs),
    findall(N-L-St0-St1, ( member(N-L-[_|_]-_, Vs), once(avant_requete(N, L, _, _, St0, _)), suffisante(N, L, _, _, St1, Rs1),
                           \+ statut_partage_bloque(St0, St1, Rs1) ), Fautes),                            % A24
    include([_-_-[_|_]-_]>>true, Vs, Bloques), include([_-_-[]-_]>>true, Vs, Libres),
    length(Bloques, NB), length(Libres, NL),
    findall(N-L, ( member(N-L-_-Rs, Bloques), \+ raison_nommee(partage_non_distribue, Rs) ), Muettes),
    findall(N-L, ( member(N-L-_-Rs, Libres), raison_nommee(partage_non_distribue, Rs) ), EnTrop),
    length(Muettes, NbM), length(EnTrop, NbE),
    format(user_error, "coord_partage : tirage, ~d lignes à partage bloqué (~d sans la raison : ~q), ~d sans blocage (~d avec la raison : ~q)~n",
           [NB, NbM, Muettes, NL, NbE, EnTrop]),
    assertion(NB >= 1), assertion(NL >= 30), assertion(Muettes == []), assertion(EnTrop == []),
    format(user_error, "coord_partage : lignes à partage bloqué compilee, muettes ou non passées partielle : ~q~n", [Fautes]),
    assertion(Fautes == []).
test(partages_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_partage : graine ~d, ~d cas bloqués ou libres (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(C, ( between(1, K, I), ( 0 =:= I mod 2 -> tirer_bloque(I, C) ; tirer_dep(I, C) ) ), Cs0),
    exclude([c(_, L, _, Ts, _)]>>lexicale(L, Ts), Cs0, Cs),
    lectures_dep(Cs, Rs),
    partition([r(Id, _, Js, Rangs, Hors, _, _, _, _)]>>( Id \= t(_, disjonction), analyse(Js, _, [phrase(Ms)]),
                                                         partages_bloques(Ms, Rangs, Hors, [_|_]) ), Rs, Bloques, Libres),
    length(Bloques, NB), length(Libres, NL), assertion(NB >= 5), assertion(NL >= 5),
    defauts(controle_partage, Rs, D), length(D, E),
    format(user_error, "coord_partage : ~d avec partage bloqué, ~d sans, ~d défauts~n", [NB, NL, E]),
    assertion(E == 0).

:- end_tests(coord_partage).

% ================================================================================================================================
% Les lignes des limites d'A23 (6) et d'A24. Les listes viennent d'une mesure du moteur (document de mesures pour les 7, preuve pour les
% 19) : elles ne donnent aucune formule attendue, et pour les 26 lignes des deux premières ce groupe ne constate donc PAS la limite. Il juge
% ce que le texte en garantit : elles sont partielle et restent sûres : la suffisante implique celle d'avant la règle (§ 4). Seule 31E113 en
% a une limite décrite par le texte (A24) assez précisément pour être constatée.
% ================================================================================================================================

% A23 (6) : ce que la compilation ne lit pas du dépendant du porteur reste à côté d'une disjonction
ligne_de_limite(a_cote, N, en) :- member(N, ['11P31', '43A425', '71F61', '71U431', '73F', '94L3112']).
ligne_de_limite(a_cote, '94L3112', fr).
% A24 : l'alternative du porteur est ou contient le dépendant et n'en reçoit rien
ligne_de_limite(rien_recu, '73A622', en).
ligne_de_limite(rien_recu, N, fr) :-
    member(N, ['73C7454', '91B1114', '92B14', '92B24', '92B34', '92B44', '92B54', '92C44', '92D14', '92D414', '92G44', '92H14', '92L14',
               '92L251', '92L54', '94M4', '94P4', '94R4']).
% A24 : « last » fondu dans « last word »
ligne_de_limite(mot_fondu, '31E113', en).

:- begin_tests(coord_limites, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% témoin : les listes sont complètes (7 lignes, 19 dont 1 en et 18 fr)
test(temoin_les_listes_ont_la_taille_dite) :-
    aggregate_all(count, ligne_de_limite(a_cote, _, _), 7),
    aggregate_all(count, ligne_de_limite(rien_recu, _, en), 1),
    aggregate_all(count, ligne_de_limite(rien_recu, _, fr), 18).
test(la_ligne_est_partielle_et_reste_sous_la_lecture_d_avant, [forall(ligne_de_limite(G, N, L))]) :-
    lire_avant([N]), avant(N, L, S0, _, St0, _), suffisante(N, L, S, _, St, Rs),
    format(user_error, "  ~w ~w ~w : ~w -> ~w ~q~n", [G, N, L, St0, St, Rs]),
    assertion(St == partielle),
    % l'identité vaut inclusion (comme dans coord_abstention) : l'inclusion d'une requête contradictoire ou hors fragment dans
    % elle-même est indéterminée
    (   S0 = requete(_, _) -> ( S =@= S0 -> true ; incluse(L, S, S0, R), assertion(R == oui) )
    ;   assertion(S \= requete(_, _)) ).
% limite connue (A24) : « last words and last favours, nuncupate » : « last » est fondu dans « last word » ; la condition distribuée sur
% « nuncupate » est ce type, plus forte que « last ». Le test échoue si la limite disparaît : elle est alors à revoir
% lecture UDPipe seulement : Stanza lit « nuncupate » VERB en parataxe, la limite n'existe pas dans cette lecture
test(limite_connue_31E113_en_nuncupate_exige_last_word, [condition(lecture_udpipe)]) :-
    N = '31E113', L = en, lire_avant([N]), avant(N, L, S0, _, _, _), suffisante(N, L, S, _, _, _),
    alternatives_qui_nomment(nuncupate, S0, A0), assertion(A0 \== []),
    assertion(forall(member(A, A0), \+ nomme('last word', A))),                  % témoin : avant la règle, rien de tel
    alternatives_qui_nomment(nuncupate, S, As), assertion(As \== []),
    assertion(forall(member(A1, As), nomme('last word', A1))).

:- end_tests(coord_limites).

% les alternatives d'une disjonction de la requête qui nomment le mot
alternatives_qui_nomment(W, S, As) :-
    findall(A, ( sub_term(X, S), nonvar(X), X = ou(Ds), member(A, Ds), nomme(W, A) ), As).

% ================================================================================================================================
% A22 (C1) : la condition distribuée reprend le terme tel qu'il est déjà compilé, mêmes listes de noms, synonymes compris. Sur 92B12182 en,
% « Zeus » satisfait la lecture distribuée et la suffisante. L'image est faite des lectures réduites du code d'avant (la lecture
% distribuée), où la liste de noms est remplacée par un seul de ses noms : la suffisante doit l'accepter.
% ================================================================================================================================

% listes_de_noms(+Formules, -Listes) : les listes à plusieurs noms
listes_de_noms(Fs, Ls) :- findall(K, ( sub_term(X, Fs), nonvar(X), X = nom(_, K), K = [_, _|_] ), Ls0), sort(Ls0, Ls).
% reduire(+Liste, +Nom, +Formule0, -Formule) : la liste devient [Nom] partout
reduire(K, A, nom(V, K0), nom(V, [A])) :- K0 == K, !.
reduire(K, A, T0, T) :- is_list(T0), !, maplist(reduire(K, A), T0, T).
reduire(K, A, T0, T) :- compound(T0), !, T0 =.. [F|As0], maplist(reduire(K, A), As0, As), T =.. [F|As].
reduire(_, _, T, T).

% controle_synonymes(+Id, +Langue, +Notation, +Lectures distribuées, +Suffisante) : chaque nom de chaque liste
controle_synonymes(Id, L, N, Fs, S) :-
    listes_de_noms(Fs, Ls),
    forall(( member(K, Ls), member(A, K) ),
           ( maplist(reduire(K, A), Fs, Gs),
             (   implique_formule(L, N, et(Gs), S) -> true
             ;   format(user_error, "    ~w : « ~w » (de ~w) n'est pas accepté~n    image ~q~n    S = ~q~n", [Id, A, K, Gs, S]) ),
             assertion(implique_formule(L, N, et(Gs), S)) )).

% le nom que porte le rang T dans sa propre lecture distribuée
nom_du_terme(T, F, nom(v(E), K)) :- atom_concat('e_1_', T, E), once(( sub_term(X, F), nonvar(X), X = nom(v(V), K), V == E )).

% controle_sans_le_dependant : pour chaque terme, l'image où ce terme n'est qu'un nom (sans le dépendant distribué) ne suffit pas
controle_sans_le_dependant(Id, L, N, Termes, Fs, S) :-
    forall(nth1(I, Termes, T),
           ( nth1(I, Fs, F, Autres), nom_du_terme(T, F, Nu),
             (   n_implique_pas_formule(L, N, et([Nu|Autres]), S) -> true
             ;   format(user_error, "    ~w : le terme ~w sans le dépendant suffit~n    S = ~q~n", [Id, T, S]) ),
             assertion(n_implique_pas_formule(L, N, et([Nu|Autres]), S)) )).

% montage à nom hérité : « <dieu> et Diane <dépendant> » placé sur la notation du dieu, qui en hérite la liste des noms
hote_divin('92B12182', en, 'Jupiter').    hote_divin('92B12182', fr, 'Jupiter').
hote_divin('92B423', en, 'Mars').         hote_divin('92B423', fr, 'Mars').
hote_divin('92C44', en, 'Venus').         hote_divin('92C44', fr, 'Vénus').
hote_divin('92B24', en, 'Vulcan').        hote_divin('92B24', fr, 'Vulcain').
partenaire_divin(en, 'Diana').            partenaire_divin(fr, 'Diane').
dependant_divin(complement_apres_sur_dieu, L, [d(apres, 1, compl(P, W))]) :- complement(L, P, W).
dependant_divin(complement_apres_sur_partenaire, L, [d(apres, 2, compl(P, W))]) :- complement(L, P, W).
dependant_divin(adjectif_devant_le_dieu, L, [d(avant, 1, adj(A))]) :- adjectif(L, A).

montage_divin(H, L, Deps, Js) :-
    hote_divin(H, L, Dieu), partenaire_divin(L, P),
    montage_dep(L, et, [Dieu, P], Deps, Js0), maplist(nom_propre([Dieu, P]), Js0, Js).
nom_propre(Ns, j(F, Lm, _, H, R), j(F, Lm, 'PROPN', H, R)) :- memberchk(F, Ns), !.
nom_propre(_, J, J).

% controle_divins(+[h(Forme, Hote, Langue, Deps)], -Juges) : avant du montage et de ses lectures réduites, puis les synonymes. Un montage
% dont une lecture réduite n'implique pas le disjoint d'avant de son terme (« Vulcain de guerre » lu avec le type « vulcain » au lieu du
% nom) n'est pas observable : il est écrit et compté, pas jugé. Juges : les montages jugés
controle_divins(Hs, Juges) :-
    findall(cas(s(I), H, L, [P]),
            ( nth1(I, Hs, h(_, H, L, Deps)), once(montage_divin(H, L, Deps, Js)), parties_lues([partie(L, 1, propre, [], Js)], [P]) ), C0),
    findall(cas(d(I, T, Ids), H, L, [P]),
            ( nth1(I, Hs, h(_, H, L, Deps)), once(montage_divin(H, L, Deps, Js)), analyse(Js, _, [phrase(Ms)]),
              once(chaine(Ms, Termes)), dependants_hors(Ms, Termes, Hors), member(T, Termes),
              lecture_reduite(L, Ms, T, Termes, Hors, P, Ids) ), C1),
    append(C0, C1, Cas), avant_parties(Cas, Avants),
    findall(H, ( nth1(I, Hs, H), controle_divin(I, H, Avants) ), Juges),
    length(Hs, KH), length(Juges, KJ), format(user_error, "coord_noms : ~d montages, ~d jugés~n", [KH, KJ]).
controle_divin(I, h(Forme, H, L, Deps), Avants) :-
    once(montage_divin(H, L, Deps, Js)), analyse(Js, _, [phrase(Ms)]), once(chaine(Ms, Termes)),
    maplist({I, Avants}/[T, F]>>( memberchk(avant(d(I, T, Ids), compilation(_, _, _, requete(_, F0), _, _, _, _), _), Avants),
                                  rangs_d_origine(Ids, F0, F) ), Termes, Fs),
    memberchk(avant(s(I), compilation(_, _, _, S0, _, _, _, _), _), Avants),
    (   union_des_termes(S0, Termes, _, _, Ds0), lectures_fideles(H, L, Termes, Ds0, Fs)
    ->  listes_de_noms(Fs, Ls), assertion(Ls \== []),                                   % témoin : une liste à synonymes
        lecture_synthetique_sur(H, L, Js, suffisante(H, L, S, _, _, Rs)),
        format(user_error, "  ~w ~w ~w ~q : ~q ~q~n", [H, L, Forme, Deps, Ls, Rs]),
        controle_synonymes(H-L-Forme, L, H, Fs, S),
        controle_sans_le_dependant(H-L-Forme, L, H, Termes, Fs, S)
    ;   format(user_error, "  écarté ~w ~w ~w ~q : lecture réduite infidèle ~q~n", [H, L, Forme, Deps, Fs]), fail ).

:- meta_predicate lecture_synthetique_sur(+, +, +, 0).
lecture_synthetique_sur(N, L, Js, But) :- lectures_de_parties(N, [partie(L, 1, propre, [], Js)], But).

:- begin_tests(coord_noms, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(zeus_satisfait_la_lecture_distribuee_et_la_suffisante, [forall(member(L, [en, fr]))]) :-
    N = '92B12182', lire_avant([N]),
    once(ligne_a_dependant(N, L, Ms, Termes, Hors)),
    findall(cas(d(T, Ids), N, L, [P]), ( member(T, Termes), lecture_reduite(L, Ms, T, Termes, Hors, P, Ids) ), Cas),
    avant_parties(Cas, Avants),
    maplist({Avants}/[T, F]>>( memberchk(avant(d(T, Ids), compilation(_, _, _, requete(_, F0), _, _, _, _), _), Avants),
                               rangs_d_origine(Ids, F0, F) ), Termes, Fs),
    listes_de_noms(Fs, Ls), assertion(memberchk(['JUPITER', 'ZEUS'], Ls)),                    % témoin
    suffisante(N, L, S, _, _, _),
    controle_synonymes(N-L, L, N, Fs, S),
    % négatif : Zeus sans le lien aux amants, ou Europe sans lui, ne suffit pas
    controle_sans_le_dependant(N-L, L, N, Termes, Fs, S).
% les lignes réelles du tirage qui ont une liste à plusieurs noms
% E-H : la liste de noms d'un terme est celle que le moteur compile aujourd'hui (A22 : « tel qu'il est déjà compilé ») : les
% lectures réduites sont faites par le code courant, option désactivée
test(les_lignes_reelles_acceptent_chaque_nom) :-
    avec_reference_sans_option((
        jugees(Js),
        include([j(N, L, _, _, _, _, Fs)]>>( listes_de_noms(Fs, [_|_]),
                                             findall(x, libelles_lus:partie(N, L, _, _, _, _, _), [x]) ), Js, Qs),
        length(Qs, K), format(user_error, "coord_noms : ~d lignes réelles à liste de plusieurs noms~n", [K]), assertion(K >= 2),
        forall(member(j(N, L, _, _, _, _, Fs), Qs),
               ( suffisante(N, L, S, _, _, _), controle_synonymes(N-L, L, N, Fs, S) )) )).
% limite et propriété : notation héritée, langue, dépendant et place tirés au hasard
test(chaque_place_du_dependant_sur_un_nom_herite, [forall(member(L, [en, fr]))]) :-
    findall(h(F, '92B12182', L, Deps), ( member(F, [complement_apres_sur_dieu, complement_apres_sur_partenaire, adjectif_devant_le_dieu]),
                                         once(dependant_divin(F, L, Deps)) ), Hs),
    controle_divins(Hs, Juges), assertion(Juges \== []).
test(noms_herites_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K1 = K0 ; K1 = 60 ), K is min(K1, 24),
    format(user_error, "coord_noms : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH, plafond 24)~n", [G, K]),
    set_random(seed(G)),
    findall(h(F, H, L, Deps),
            ( between(1, K, _), random_member(L, [en, fr]), findall(H0, hote_divin(H0, L, _), H0s), random_member(H, H0s),
              random_member(F, [complement_apres_sur_dieu, complement_apres_sur_partenaire, adjectif_devant_le_dieu]),
              findall(D, dependant_divin(F, L, D), Ds), random_member(Deps, Ds) ), Hs),
    controle_divins(Hs, Juges), length(Juges, KJ), assertion(KJ >= 12).

:- end_tests(coord_noms).

% ================================================================================================================================
% A22 (C2) : quand un terme est une disjonction (un terme et son sous-segment : « X of war, winter and Y »), la condition distribuée est
% posée dans chaque branche. L'attendu est composé des disjoints de la suffisante d'avant : chaque branche du terme X, et le terme Y ; avec
% le dépendant partagé sur chacun.
% ================================================================================================================================

% montage_disjonctif(Forme, Langue, X, [W1|Ws], Y, A, Jetons) : « X de W1, W2[, W3] et Y A » (suffixe : A, adjectif après Y) ou
% « A X de W1, W2[, W3] et Y » (prefixe : A, adjectif devant X)
montage_disjonctif(Forme, L, X, [W1|Ws], Y, A, Js) :-
    complement_de(L, P), coordinateur_conjonctif(L, et, C),
    ( Forme == prefixe -> D = 1, Devant = [j(A, A, 'ADJ', IX, amod)] ; D = 0, Devant = [] ),
    IX is D + 1, IW is D + 3,
    length(Ws, K), IC is IW + 2 * K + 1, IY is IC + 1,
    branches_suivantes(Ws, IW, IW, Suite),
    ( Forme == suffixe -> Apres = [j(A, A, 'ADJ', IY, amod)] ; Apres = [] ),
    append([Devant, [j(X, X, 'NOUN', 0, root), j(P, P, 'ADP', IW, case), j(W1, W1, 'NOUN', IX, nmod)], Suite,
            [j(C, C, 'CCONJ', IY, cc), j(Y, Y, 'NOUN', IX, conj)], Apres], Js).
branches_suivantes([], _, _, []).
branches_suivantes([W|Ws], IW1, I, [j(',', ',', 'PUNCT', IW, punct), j(W, W, 'NOUN', IW1, conj)|R]) :-
    IW is I + 2, branches_suivantes(Ws, IW1, IW, R).
complement_de(en, of).
complement_de(fr, de).

mots_de_complement(en, [war, winter, snow, summer]).
mots_de_complement(fr, [guerre, hiver, neige, printemps]).

% la condition partagée posée sur la tête d'une branche
tete_de(F, V) :- once(( sub_term(T, F), nonvar(T), ( T = type(v(V), _) ; T = nom(v(V), _) ) )).
avec_partage(A, F, et(Cs)) :-
    conjoints(F, Cs0), ( memberchk(propriete(_, A), Cs0) -> Cs = Cs0 ; tete_de(F, V), Cs = [propriete(v(V), A)|Cs0] ).
sans_partage(A, F, et(Cs)) :- conjoints(F, Cs0), findall(C, ( member(C, Cs0), \+ est_le_partage(A, C) ), Cs).
est_le_partage(A, propriete(_, A1)) :- A1 == A.
% le terme W seul : les conjoints du disjoint qui ne parlent que de sa variable (le code d'avant recopie parfois le contexte de l'autre
% terme dans le disjoint d'un terme : « broken horse ... and lion »)
propre_a(W, F, et(Cs)) :-
    conjoints(F, Cs0), once(member(type(v(V), W), Cs0)),
    findall(C, ( member(C, Cs0), forall(sub_term(v(V2), C), V2 == V) ), Cs).
de_type(W, F) :- once(( sub_term(T, F), nonvar(T), T = type(_, W1), W1 == W )).

% controle_disjonctifs(+[d(Forme, Langue, X, Ws, Y, A)])
controle_disjonctifs(Ds0) :-
    findall(cas(I, N, L, [partie(L, 1, propre, [], Js)]),
            ( nth1(I, Ds0, d(F, L, X, Ws, Y, A)), hote(N), once(montage_disjonctif(F, L, X, Ws, Y, A, Js)) ), Cas),
    length(Ds0, K), length(Cas, K1), assertion(K1 == K),
    avant_synthetique(Cas, Avants),
    forall(nth1(I, Ds0, d(F, L, X, Ws, Y, A)),
           ( memberchk(avant(I, compilation(_, _, _, S0, _, St0, _, _), _), Avants),
             memberchk(cas(I, N, L, [partie(_, _, _, _, Js)]), Cas),
             controle_disjonctif(F-L-X-Ws-Y-A, N, L, X, Y, A, Js, S0, St0) )).

controle_disjonctif(Id, N, L, X, Y, A, Js, S0, St0) :-
    assertion(dans_le_domaine(L, Js)),
    union_d_avant(S0, Disjoints),
    (   partition(de_type(Y), Disjoints, [Porteur], Branches), Branches = [_, _|_], member(B0, Branches), de_type(X, B0) -> true
    ;   format(user_error, "montage A22 C2 : union d'avant inattendue ~w : ~q~n", [Id, S0]), fail ),
    lecture_synthetique(L, Js, suffisante(N, L, S, _, St, Rs)),
    format(user_error, "  ~q : ~w ~q~n    S = ~q~n", [Id, St, Rs, S]),
    assertion(\+ raison_nommee(partage_non_distribue, Rs)),
    ( St0 \== compilee -> assertion(St \== compilee) ; true ),
    assertion(sans_gain(L, S, S0)),
    propre_a(Y, Porteur, Seul), avec_partage(A, Seul, PorteurA), sans_partage(A, Seul, PorteurSans),
    forall(member(B, Branches),
           ( avec_partage(A, B, BA), sans_partage(A, B, BSans),
             (   implique_formule(L, N, et([BA, PorteurA]), S) -> true ; format(user_error, "    branche refusée : ~q~n", [BA]) ),
             assertion(implique_formule(L, N, et([BA, PorteurA]), S)),                        % la branche avec le partage suffit
             (   \+ de_type(X, B), implique_formule(L, N, B, S)                        % branche lue juxtaposée (A1) : écrit
             ->  format(user_error, "    branche juxtaposée (suffit seule) : ~q~n", [B])
             ;   (   n_implique_pas_formule(L, N, et([BSans, PorteurA]), S) -> true
                 ;   format(user_error, "    le partage manque dans la branche : ~q~n", [B]) ),
                 assertion(n_implique_pas_formule(L, N, et([BSans, PorteurA]), S)),
                 assertion(n_implique_pas_formule(L, N, BA, S)),                       % sans Y : non
                 (   n_implique_pas_formule(L, N, et([BA, PorteurSans]), S) -> true
                 ;   format(user_error, "    le partage manque sur ~w~n", [Y]) ),
                 assertion(n_implique_pas_formule(L, N, et([BA, PorteurSans]), S)) ) )),
    assertion(n_implique_pas_formule(L, N, PorteurA, S)).                              % sans aucune branche de X : non

% négatif : « X de W1, W2 et A Y » : l'adjectif entre les termes reste à Y, les branches de X ne le reçoivent pas
controle_disjonctif_local(L, X, Ws, Y, A) :-
    montage_disjonctif(suffixe, L, X, Ws, Y, A, Js0), append(Debut, [Jy, j(A, A, 'ADJ', IY, amod)], Js0),
    length(Debut, K), IY1 is K + 2,
    Jy = j(Y, Y, U, H, R),
    maplist(decaler_tete(K, IY, IY1), Debut, Debut1),
    append(Debut1, [j(A, A, 'ADJ', IY1, amod), j(Y, Y, U, H, R)], Js),
    hote(N), avant_synthetique([cas(1, N, L, [partie(L, 1, propre, [], Js)])], [avant(1, compilation(_, _, _, S0, _, _, _, _), _)]),
    union_d_avant(S0, Disjoints),
    (   partition(de_type(Y), Disjoints, [Porteur], Branches), Branches = [_, _|_] -> true
    ;   format(user_error, "montage A22 C2 local : union d'avant inattendue ~q~n", [S0]), fail ),
    lecture_synthetique(L, Js, suffisante(N, L, S, _, _, _)),
    format(user_error, "  local ~w ~w ~w ~w : S = ~q~n", [L, X, Ws, Y, S]),
    propre_a(Y, Porteur, Seul),
    forall(member(B, Branches), assertion(implique_formule(L, N, et([B, Seul]), S))).
decaler_tete(_, IY, IY1, j(F, Lm, U, H, R), j(F, Lm, U, H1, R)) :- ( H == IY -> H1 = IY1 ; H1 = H ).

tirer_disjonctif(d(F, L, X, Ws, Y, A)) :-
    random_member(L, [en, fr]), random_member(F, [suffixe, prefixe]), random_between(2, 3, K),
    vocabulaire(L, V), random_permutation(V, [X, Y|_]),
    mots_de_complement(L, M), random_permutation(M, Mp), length(Ws, K), append(Ws, _, Mp),
    findall(A0, adjectif(L, A0), As), random_member(A, As).

:- begin_tests(coord_terme_disjonctif, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

test(le_partage_est_dans_chaque_branche, [forall(( member(L, [en, fr]), member(F, [suffixe, prefixe]) ))]) :-
    vocabulaire(L, [X, Y|_]), mots_de_complement(L, [W1, W2|_]), once(adjectif(L, A)),
    controle_disjonctifs([d(F, L, X, [W1, W2], Y, A)]).
% limite : trois branches
test(limite_trois_branches, [forall(( member(L, [en, fr]), member(F, [suffixe, prefixe]) ))]) :-
    vocabulaire(L, [X, Y|_]), mots_de_complement(L, [W1, W2, W3|_]), once(adjectif(L, A)),
    controle_disjonctifs([d(F, L, X, [W1, W2, W3], Y, A)]).
test(un_dependant_entre_les_termes_ne_va_pas_dans_les_branches, [forall(member(L, [en, fr]))]) :-
    vocabulaire(L, [X, Y|_]), mots_de_complement(L, [W1, W2|_]), once(adjectif(L, A)),
    once(controle_disjonctif_local(L, X, [W1, W2], Y, A)).
test(termes_disjonctifs_tires_au_hasard) :-
    graine(G), ( getenv('OEDIPAMAAS_N_SYNTH', T), atom_number(T, K0), integer(K0), K0 > 0 -> K = K0 ; K = 60 ),
    format(user_error, "coord_terme_disjonctif : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_SYNTH)~n", [G, K]),
    set_random(seed(G)),
    findall(D, ( between(1, K, _), tirer_disjonctif(D) ), Ds),
    controle_disjonctifs(Ds).

:- end_tests(coord_terme_disjonctif).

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

% ================================================================================================================================
% A22 (C2), 43C7123 fr : un terme dont un segment a pour tête un VERBE. « Quand le segment contient des mots de D [...] ou n'a pas un
% référent unique : un dépendant reçu est posé tel quel, C restant libre dans l'alternative » (docs/preuves/COORDINATION_DE_CLASSE.md,
% § 1). Seul un référent reçoit un dépendant, jamais l'événement d'un verbe de tête ; la coordination ne lève pas
% coordination_mal_formee (une variable à deux sortes).
% ================================================================================================================================

% montage_verbe_de_tete(+Langue, +X, +Y, +Z, +Verbe, -Jetons) : « X , et Y de Z , où on Verbe » : la relative dépend de X, « de Z » de Y
montage_verbe_de_tete(fr, X, Y, Z, F-Lm,
    [ j(X, X, 'NOUN', 0, root), j(',', ',', 'PUNCT', 4, punct), j(et, et, 'CCONJ', 4, cc), j(Y, Y, 'NOUN', 1, conj),
      j(de, de, 'ADP', 6, case), j(Z, Z, 'NOUN', 4, nmod), j(',', ',', 'PUNCT', 10, punct), j('où', 'où', 'PRON', 10, 'obl:mod'),
      j(on, on, 'PRON', 10, nsubj), j(F, Lm, 'VERB', 1, 'acl:relcl') ]).
% le même sans la relative : aucun segment n'a de verbe de tête
montage_sans_verbe(fr, X, Y, Z,
    [ j(X, X, 'NOUN', 0, root), j(',', ',', 'PUNCT', 4, punct), j(et, et, 'CCONJ', 4, cc), j(Y, Y, 'NOUN', 1, conj),
      j(de, de, 'ADP', 6, case), j(Z, Z, 'NOUN', 4, nmod) ]).

% les alternatives : les membres de chaque « ou », à plat
alternatives_de(F, Alts) :-
    findall(Cs, ( sub_term(O, F), nonvar(O), O = ou(Ds), member(D, Ds), conjoints(D, Cs) ), Alts).
variable_d_evenement(F, V) :- sub_term(T, F), nonvar(T), ( T = evenement(v(V), _) ; T = role(v(V), _, _) ).
deux_sortes(F, V) :-
    sub_term(T, F), nonvar(T), ( T = type(v(V), _) ; T = nom(v(V), _) ), variable_d_evenement(F, V), !.
% le dépendant « de Z » posé sur une variable C : C n'est pas celle d'un verbe
dependant_de(Z, Cs, C) :-
    member(relation(v(C), de, v(X)), Cs), member(type(v(X1), Z1), Cs), X1 == X, Z1 == Z.

% controle_referent(+F, +Tete, +Z, +Verbe) : Tete = le type du terme qui a la relative. Aucune variable à deux sortes, aucun
% événement ne reçoit « de Z », le référent du terme le reçoit ; et dans toute alternative du verbe sans référent du terme, « de Z » est
% posé tel quel sur une variable libre, qui ne sert qu'à cela
controle_referent(F, Tete, Z, Verbe) :-
    (   deux_sortes(F, V) -> format(user_error, "    variable à deux sortes : ~w~n    ~q~n", [V, F]), fail ; true ),
    assertion(\+ ( sub_term(T, F), nonvar(T), T = relation(v(E), de, _), variable_d_evenement(F, E) )),
    conjoints(F, Tout), alternatives_de(F, Alts),
    (   member(Bs, [Tout|Alts]), member(type(v(R), T2), Bs), T2 == Tete, dependant_de(Z, Bs, C2), C2 == R -> true
    ;   format(user_error, "    le référent ~w ne reçoit pas « de ~w » : ~q~n", [Tete, Z, F]), fail ),
    forall(( member(As, Alts), member(evenement(_, Lv), As), Lv == Verbe, \+ ( member(type(v(R1), T3), As), T3 == Tete,
                                                                             dependant_de(Z, As, R2), R2 == R1 ) ),
           (   pose_tel_quel(Z, As) -> true
           ;   format(user_error, "    pas de « de ~w » posé tel quel dans le segment du verbe : ~q~n", [Z, As]), fail )).
pose_tel_quel(Z, As) :-
    dependant_de(Z, As, C), \+ variable_d_evenement(et(As), C),
    exclude({C}/[G]>>( \+ ( sub_term(S, G), S == v(C) ) ), As, Sur_c), Sur_c = [_], !.
% le cas du défaut est bien présent : une alternative porte le verbe sans le référent du terme
alternative_du_verbe_seul(F, Tete, Z, Verbe) :-
    alternatives_de(F, Alts), member(As, Alts), member(evenement(_, Lv), As), Lv == Verbe,
    \+ ( member(type(v(R), T), As), T == Tete, dependant_de(Z, As, C), C == R ),
    pose_tel_quel(Z, As), !.

mots_verbe_de_tete(X, Y, Z, F-Lm) :-
    random_permutation([jeu, danse, course, ronde, lutte], [X, Y|_]),
    random_member(Z, [enfant, berger, soldat]),
    random_member(F-Lm, [saute-sauter, chante-chanter, court-courir]).

% graine fixée et graine variable (OEDIPAMAAS_GRAINE_COORD, sinon l'horloge), écrites sur la sortie d'erreur
graines_verbe([25122601, G]) :-
    ( getenv('OEDIPAMAAS_GRAINE_COORD', T), atom_number(T, G0), integer(G0) -> G = G0 ; get_time(Now), G is truncate(Now) ).

:- begin_tests(coord_verbe_de_tete, [condition(base_disponible), setup(preparer_la_base), cleanup(retirer_registre)]).

% la ligne réelle : « 'hop petit coq' : jeu, et variantes de ce jeu, où l'on saute ... » compile
test(la_43C7123_fr_compile_sans_coordination_mal_formee) :-
    suffisante('43C7123', fr, S, _, St, Rs), assertion(S = requete(_, _)), assertion(memberchk(St, [compilee, partielle])),
    S = requete(_, F), format(user_error, "  43C7123 fr : ~w ~q~n", [St, Rs]),
    controle_referent(F, jeu, jeu, sauter), assertion(alternative_du_verbe_seul(F, jeu, jeu, sauter)).
% et n'exige rien de moins que la suffisante d'avant la règle (§ 1 : les conditions sont conjointes, jamais retirées)
test(la_43C7123_fr_n_a_aucun_gain) :-
    lire_avant(['43C7123']), avant('43C7123', fr, S0, _, _, _), suffisante('43C7123', fr, S, _, _, _), sans_gain(fr, S, S0).
test(montage_verbe_de_tete) :-
    montage_verbe_de_tete(fr, jeu, variante, enfant, saute-sauter, Js), hote(N),
    lecture_synthetique(fr, Js, suffisante(N, fr, requete(N, F), _, _, _)),
    controle_referent(F, jeu, enfant, sauter), assertion(alternative_du_verbe_seul(F, jeu, enfant, sauter)).
% limite : sans la relative, aucun verbe de tête ; le seul référent reçoit le dépendant
test(montage_sans_verbe_le_referent_recoit) :-
    montage_sans_verbe(fr, jeu, variante, enfant, Js), hote(N),
    lecture_synthetique(fr, Js, suffisante(N, fr, requete(N, F), _, _, _)),
    assertion(\+ variable_d_evenement(F, _)), conjoints(F, Cs),
    assertion(( member(type(v(J), jeu), Cs), dependant_de(enfant, Cs, C), C == J )).
test(aucun_evenement_ne_recoit_de_dependant_a_graines, [forall((graines_verbe(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (verbe de tête) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 4, _),
           ( mots_verbe_de_tete(X, Y, Z, V), V = _-Lm, montage_verbe_de_tete(fr, X, Y, Z, V, Js), hote(N),
             lecture_synthetique(fr, Js, suffisante(N, fr, requete(N, F), _, _, _)),
             ( controle_referent(F, X, Z, Lm) -> true ; format(user_error, "  tirage ~w ~w ~w ~w~n", [X, Y, Z, V]), fail ) )).

:- end_tests(coord_verbe_de_tete).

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

% A22, négatif exhaustif : sans préposition comitative, sans coordinateur ou sans séparateur après le comitatif que ne suit aucun
% coordinateur, pas d'abstention comitative
test(la_raison_comitative_n_est_que_sur_un_libelle_a_comitatif_et_coordination) :-
    findall(N-L-St, ( balayee(N, L, _, St, Rs, _), raison_nommee(coordination_portee_comitative, Rs),
                      \+ porte_comitatif_et_coordination(N, L) ), Ds),
    afficher(a21, Ds), assertion(Ds == []).
% A22 (D2), négatif exhaustif : pas de partage sans coordinateur conjonctif
test(la_raison_de_partage_n_est_que_sur_une_ligne_a_coordinateur_conjonctif) :-
    findall(N-L-St, ( balayee(N, L, _, St, Rs, _), raison_nommee(partage_non_distribue, Rs), \+ a_une_conjonction(N, L) ), Ds),
    afficher(a22, Ds), assertion(Ds == []).
% A24, exhaustif : aucune ligne marquée n'est compilee ; celles qui l'étaient avant sont partielle
test(une_ligne_a_partage_non_distribue_n_est_jamais_compilee) :-
    findall(N-L-St-Rs, ( balayee(N, L, _, St, Rs, _), raison_nommee(partage_non_distribue, Rs) ), Marquees),
    findall(N, member(N-_-_-_, Marquees), Ns), lire_avant(Ns),
    findall(N-L-St0-St-Rs, ( member(N-L-St-Rs, Marquees), once(avant_requete(N, L, _, _, St0, _)) ), Vs),
    length(Marquees, KM), length(Vs, KV),
    aggregate_all(count, member(_-_-compilee-_-_, Vs), KC),
    format(user_error, "coord_balayage : ~d lignes à partage_non_distribue, ~d comparées à l'avant, ~d compilee avant~n", [KM, KV, KC]),
    assertion(KV >= 1), assertion(KC >= 1),                                                               % non vacueux
    findall(N-L-compilee-Rs, member(N-L-compilee-Rs, Marquees), Certifiees),
    afficher(a24_certifiees, Certifiees), assertion(Certifiees == []),
    findall(N-L-St0-St-Rs, ( member(N-L-St0-St-Rs, Vs), \+ statut_partage_bloque(St0, St, Rs) ), Ds),
    afficher(a24_statut, Ds), assertion(Ds == []).

:- end_tests(coord_balayage).

porte_comitatif_et_coordination(N, L) :-
    mots_propres(N, L, Ms), a_une_preposition_comitative(Ms), separateur_apres_comitatif(Ms), jetons(N, L, Js), once(( member(W, Js), memberchk(W, [and, et, '&', or, ou]) )).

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
    once(( member(mot(Ic, F, _, 'CCONJ', _, _, cc, _, _), Ms), downcase_atom(F, Fd), memberchk(Fd, [and, et, '&']) )),
    coordinateur_devant_le_dernier_terme(Ic, I, Ts),                     % A16, A17 : R1 ne vaut que là
    \+ ( member(mot(_, O, _, _, _, _, _, _, _), Ms), downcase_atom(O, Od), memberchk(Od, [or, ou, '/']) ),
    length(Ts, K0), K is K0 + 1.

% A16, A17 : R1 est la règle d'une liste à un seul coordinateur placé avant son dernier terme ; un terme écrit après le groupe
% fermé (« X et Y ; Z ») est une alternative, pas un conjoint exigé
coordinateur_devant_le_dernier_terme(Ic, I, Ts) :-
    findall(J, member(mot(J, _, _, _, _, _, _, _, _), Ts), Js), msort([I|Js], Ids),
    append(_, [P, Der], Ids), !, Ic > P, Ic < Der.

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
    ;   raison_nommee(partage_non_distribue, Rs) -> D = partage_sans_dependant(Rs)           % des noms seuls : rien à partager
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
    Ligne = requete_compilee(N, _, Ty, Su, _, _, _, _),
    graphe(L, Mots, G), k_essai(K),
    politique_de_la_ligne(N, L, Ty, Su, Entrees),
    avec_familles(Entrees, avec_ligne(Ligne, coder(L, G, exhaustif, [k(K), normaliser(non)], R))),
    (   memberchk(code(N, S, _, _), R) -> Statut = S ; Statut = aucun_code ).

% protocole 1.9 : la politique approuve famille_justifiee(Signature, Langue) de la suffisante de la ligne. Sans suffisante, il n'y a rien à
% approuver ; une signature qui échoue est une erreur (un échec viderait en silence les findall des tests négatifs).
politique_de_la_ligne(_, _, _, aucune, []) :- !.
politique_de_la_ligne(N, L, Ty, Su, [Entree]) :-
    (   familles_d_essai:entree_de_politique(Ty, Su, L, Entree) -> true ; throw(error(signature_echoue(N, L), _)) ).

ligne(N, L, St, Rs, requete_compilee(N, L, Ty, S, Ne, St, Rs, Fa)) :-
    compilation_de(N, L, compilation(N, L, Ty, S, Ne, _, _, Fa)).

% VER-26 option C (docs/VERSIONS_LIBELLE.md) : avant d'examiner un « etabli », le registre des défauts de la base est chargé (le
% registre réel, jamais une absence déclarée) ; sans attestation dans la langue de la requête, une autre version présente bloque :
% etabli devient etablissable. Une attestation d'essai de la signature exacte lève ce blocage : elle sépare le plafond de la note
% (R5, F-28 R4) de celui des versions.
preparer_le_plafond :-
    preparer_la_base, getenv('OEDIPAMAAS_BASE', Base), fidelite:charger_registre_de_la_base(Base).
finir_le_plafond :- fidelite:effacer_etat_du_registre, retirer_registre.

:- meta_predicate avec_attestation(+, +, 0).
avec_attestation(requete_compilee(N, _, _, Su, _, _, _, Type/_/_), L, But) :-
    signature_famille:signature(Type, Su, Sig),
    setup_call_cleanup(
        % docs/VERSIONS_LIBELLE.md : une attestation porte la liste figée des notations qu'elle couvre
        assertz(versions_libelle:versions_attestees([version_attestee(Sig, L, notations([N]),
                    qualification(essai_coord, '2027-01-01', 'tests/plunit/test_coord_classes_spec.pl'))]), Ref),
        But,
        erase(Ref)).

:- begin_tests(coord_plafond, [condition(base_disponible), setup(preparer_le_plafond), cleanup(finir_le_plafond)]).

test(la_ligne_renforcee_donne_etablissable_jamais_etabli, [forall(paire(N, L, X, Y))]) :-
    suffisante(N, L, _, _, St, Rs), assertion(St == compilee), assertion(porte_la_note(Rs)),
    ligne(N, L, St, Rs, Ligne),
    avec_attestation(Ligne, L, code_de(Ligne, L, [X, Y], S)), assertion(S == etablissable).   % la note plafonne même attestée
test(la_meme_ligne_sans_la_note_donne_etabli, [forall(paire(N, L, X, Y))]) :-   % témoin : la famille est bien justifiée
    suffisante(N, L, _, _, _, Rs), exclude([R]>>(R = renforcee(_)), Rs, Rs1),
    ligne(N, L, compilee, Rs1, Ligne),
    avec_attestation(Ligne, L, code_de(Ligne, L, [X, Y], S)), assertion(S == etabli).
test(sans_attestation_l_autre_version_bloque, [forall(paire(N, L, X, Y))]) :-   % VER-26 option C
    suffisante(N, L, _, _, _, Rs), exclude([R]>>(R = renforcee(_)), Rs, Rs1),
    ligne(N, L, compilee, Rs1, Ligne),
    code_de(Ligne, L, [X, Y], S), assertion(S == etablissable).
test(un_terme_seul_ne_donne_pas_un_code_etabli_ni_etablissable, [forall(paire(N, L, X, _))]) :-
    suffisante(N, L, _, _, St, Rs), ligne(N, L, St, Rs, Ligne),
    code_de(Ligne, L, [X], S), assertion(S \== etabli), assertion(S \== etablissable).
test(un_libelle_a_un_segment_n_est_pas_plafonne) :-               % limite
    suffisante('49E32', en, _, _, compilee, Rs), ligne('49E32', en, compilee, Rs, Ligne),
    avec_attestation(Ligne, en, code_de(Ligne, en, ['inorganic chemistry'], S)), assertion(S == etabli),
    code_de(Ligne, en, ['inorganic chemistry'], S1), assertion(S1 == etablissable).     % VER-26 C : l'autre version bloque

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
% lecture UDPipe seulement : Stanza lit « De Civitate Dei » en flat:foreign et « Cité » en apposition, sans contradiction
test(temoin_la_contradiction_est_deja_dans_l_index_d_avant, [condition(lecture_udpipe)]) :-
    avant('11L61', fr, S0, _, _, _), assertion(contradictoire(S0)),
    incluse(fr, S0, S0, R), assertion(R = indetermine(_)).
test(defaut_anterieur_la_suffisante_de_11L61_fr_implique_l_ancienne) :-
    avant('11L61', fr, S0, _, _, _), suffisante('11L61', fr, S, _, _, _),
    % l'identité vaut inclusion : l'inclusion d'une requête qui porte « meme » n'est pas décidée, même dans elle-même ; seconde preuve
    % admise, la θ-subsomption (sans_gain/3)
    ( S =@= S0 -> true ; sans_gain(fr, S, S0) ).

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
retrait_pur_depuis_avant(N-L) :-
    (   once(avant_requete(N, L, S0, Ne0, _, _))
    ->  suffisante(N, L, S, Ne, _, _),
        (   Ne =@= Ne0, ( S =@= S0 -> true ; S0 = requete(_, _), sans_gain(L, S, S0) ) -> true
        ;   format(user_error, "coord_inchanges : ~w ~w : ni inchangée ni retrait pur : avant ~q, après ~q~n", [N, L, S0-Ne0, S-Ne]), fail )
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
% « inchangés » : la règle de coordination désactivée et activée donnent la même requête. Depuis le code 7148226b, E-H a
% restreint des listes de noms (retrait pur, nécessaire inchangée : docs/mesures/HERITAGE_NOMS_2612.md) : contre 7148226b, on exige
% ces deux propriétés (nécessaire égale, suffisante incluse) et non l'identité
test(requetes_des_scenes_individus_recits_rubriques) :-
    preparer_autres(quelconque-[scene, individu, recit, rubrique], Ps),
    exclude(retrait_pur_depuis_avant, Ps, Faux0), assertion(Faux0 == []),
    avec_reference_sans_option((
        pairs_keys(Ps, Ns), lire_avant(Ns),
        exclude(inchangee_requete, Ps, Faux), assertion(Faux == []) )).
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
% la conjonction d'un groupe ; elle doit contenir une alternative ancienne. Ailleurs, et sous l'abstention d'A22 (lecture de main), chaque
% alternative nouvelle est une ancienne.
sous_groupe(N-L, G, O) :-
    (   once(libelles_lus:partie(N, L, 1, _, _, _, [phrase(Ms)|_])), groupes_fermes(Ms)
    ->  forall(member(A, G), ( member(B, O), subset(B, A) ))
    ;   subset(G, O) ).

groupes_fermes(Ms) :- plusieurs_coordinateurs(Ms), \+ separateur_apres_comitatif(Ms).

% defaut_requete(+N-L, -Defaut, -Forte) : Forte = 1 si la suffisante est strictement plus forte
% La référence est antérieure à SPEC_GENRE (genre_oeuvre_3112) : sa suffisante de genre est lue sous G1 (les seuls mots de genre) ;
% la nécessaire est inchangée (G3) ; sans mot de genre, G2 est attendu tel quel.
defaut_requete(N-L, Defaut, Forte) :-
    once(avant_requete(N, L, S00, Ne0, St0, _)),
    suffisante(N, L, S, Ne, St, Rs),
    sous_g1(L, S00, S0),
    (   S0 == aucune, S00 \== aucune
    ->  Forte = 0,
        (   S == aucune, Ne == aucune, St == non_prise_en_charge, Rs == [genre_sans_mot_de_genre] -> Defaut = aucun
        ;   Defaut = g2_non_tenu(S00, S-Ne-St-Rs) )
    ;   juger_suffisante(N-L, S0, S, Forte, D1),
        premier_defaut([D1, statut(N-L, S0, S, St0, St, Rs), r3(N-L, Rs), necessaire(L, Ne0, Ne), inchangee(N-L, S0-Ne0, S-Ne, Rs),
                        hors_termes(N-L, S0-Ne0-St0, S-Ne-St, Rs)], Defaut)
    ).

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
    ;   raison_nommee(coordination_portee_comitative, Rs), \+ porte_comitatif_et_coordination(N, L) -> D = comitative_sans_comitatif
    ;   D = aucun ).
controle(hors_termes(N-L, A, B, Rs), D) :-                % A11
    (   genre_hors_termes(N, L)
    ->  (   B =@= A, nombre_de_notes(Rs, 0), \+ une_raison_de_retrait(Rs), \+ raison_nommee(partage_non_distribue, Rs) -> D = aucun
        ;   D = genre_hors_termes_change(A, B, Rs) )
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
