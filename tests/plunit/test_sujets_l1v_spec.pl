/*  Tests de spécification de L1v, les variantes de nom attestées par Iconclass dans le canal des sujets.

    SPÉCIFICATION : SPEC_CORRECTION_L1V.md, version 0.5 (22/12), SHA-256
    04d46a40d4d8074549924e1e1ce3a10fada8925ae779e243a04cb1d49d3923bf (données, hors dépôt :
    /home/user/donnees/etudes/desig_parentheses_2212/), avec docs/CANAL_SUJETS.md (§ 4, § 5, § 7 ter, D1 à D17). Les « § »
    ci-dessous renvoient à SPEC_CORRECTION_L1V sauf mention « canal ». Les valeurs attendues viennent de ces textes et des
    fixtures écrites à la main, jamais de la sortie du canal. Écrits sans lire l'implémentation de L1v.

    HYPOTHÈSES D'INTERFACE. L'intégrateur les ajuste au besoin dans la section « interface supposée », sans changer les
    attendus.
      H1  construire_table/1 reçoit l'option variantes_l1v(Fichier) ; la commande construire_table.pl, l'option
          --variantes-l1v FICHIER (noms fixés par l'orchestrateur).
      H2  Fichier TSV, UTF-8, sans échappement, première ligne d'en-tête : notation, langue, forme, libelle_source, classe,
          fondement, version_iconclass. version_iconclass s'écrit « iconclass/data@<commit> » (format de la ressource
          v0.1) ; <commit> doit être celui de L1 (commit_iconclass de la construction).
      H3  designer/4 garde la forme designation(Statut, Notations, Provenance, Forme, Regles) ; la provenance d'une variante
          est e(iconclass_variante, Ligne, Langue, Forme, Notation) : Ligne est le numéro de ligne du fichier TSV (l'en-tête
          est la ligne 1), entier ou atome ; Forme est la chaîne telle qu'écrite dans le TSV.
      H4  Dans la sortie JSON de la commande : {"source": "iconclass_variante", "id": "<Ligne>", "langue", "libelle"}, et le
          validateur du schéma (schema_sujets) accepte cette source.
      H5  La table construite avec l'option porte les variantes : charger_table/1 sur son dossier suffit, et le chargement
          d'une table sans variantes n'en garde aucune de la table précédente.
      H6  Les « clés L1v » du manifeste de table sont celles dont le nom contient « l1v » ou « variante » (à toute
          profondeur). Le refus d'un manifeste ainsi amputé vient de la demande de l'orchestrateur (exemple du § 3 quater),
          non du texte de la spécification.

    FIXTURES : tests/plunit/donnees_sujets/l1v_spec/ (libellés L1 synthétiques ou recopiés de la spécification, extrait
    Wikidata de deux lignes, registre de défauts, variantes.tsv). Ce n'est pas la ressource réelle.

    GÉNÉRATIF : graine fixe 20261222, ou OEDIPAMAAS_GRAINE (entier ; une valeur invalide est refusée) ; la graine employée
    est écrite sur la sortie d'erreur.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(random)).
:- use_module(library(crypto)).
:- use_module('../../oedipamaas/sujets/construction_table', [construire_table/1]).
:- use_module('../../oedipamaas/sujets/table_sujets_lecture', [charger_table/1]).
:- use_module('../../oedipamaas/sujets/designation', [designer/4]).
:- use_module('../../oedipamaas/sujets/schema_sujets', [valider_ligne/2]).
:- encoding(utf8).

% ------------------------------------------------------------------------------------------------------------------
% interface supposée (seule section à ajuster)

option_variantes(F, variantes_l1v(F)).                               % H1
option_cli_variantes('--variantes-l1v').                             % H1
source_variante(iconclass_variante).                                 % H3
commit_l1('0123456789abcdef0123456789abcdef01234567').               % celui qu'écrit la colonne version_iconclass de la fixture
commit_autre('fedcba9876543210fedcba9876543210fedcba98').
prefixe_de_version("iconclass/data@").                               % H2

% ligne_de(+Id, -N) : le numéro de ligne porté par la provenance (H3)
ligne_de(Id, N) :- integer(Id), !, N = Id.
ligne_de(Id, N) :- atom_number(Id, N), integer(N).

% ------------------------------------------------------------------------------------------------------------------
% chemins, tables

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
fixture(Rel, P) :- dossier_des_tests(D), atomic_list_concat([D, '/donnees_sujets/l1v_spec/', Rel], P0), absolute_file_name(P0, P).

:- dynamic espace_dir/1, table_cache/2.
espace(E) :- espace_dir(E), !.
espace(E) :- tmp_file(sujets_l1v, E), make_directory_path(E), assertz(espace_dir(E)).
nettoyer :- ( espace_dir(E), exists_directory(E) -> catch(delete_directory_and_contents(E), _, true) ; true ).
:- at_halt(nettoyer).

sous_espace(Prefixe, Dir) :-
    espace(E), flag(sujets_l1v_n, N, N + 1),
    format(atom(Dir), '~w/~w_~d', [E, Prefixe, N]), make_directory_path(Dir).

options_de_base(Sortie, [sortie(Sortie), iconclass(Ic), extrait_l2(Ex), commit_iconclass(C)]) :-
    fixture('iconclass-data', Ic), fixture('extrait_wikidata.jsonl', Ex), commit_l1(C).

% construire(+OptionsEnPlus, +Dossier) ; iconclass(D) dans les options en plus remplace le L1 de la fixture
construire(Plus, Dir) :-
    options_de_base(Dir, Base0),
    ( memberchk(iconclass(_), Plus) -> selectchk(iconclass(_), Base0, Base) ; Base = Base0 ),
    append(Base, Plus, Opts),
    construire_table(Opts).

% L1 étendu (§ 3 quater, option b) : une copie de la fixture où 94O23 porte le libellé « le sacrifice d'Isaac », partagé
% avec 71C131 (« le sacrifice d'Isaac (Genèse 22) ») ; 94O23 est incompatible avec Gn 22
:- dynamic iconclass_etendu_dir/1.
iconclass_etendu(D) :- iconclass_etendu_dir(D), !.
iconclass_etendu(D) :-
    sous_espace(l1_etendu, E), directory_file_path(E, 'iconclass-data', D),
    fixture('iconclass-data', D0), copy_directory(D0, D),
    directory_file_path(D, 'txt/fr/txt_fr_9.txt', F),
    setup_call_cleanup(open(F, append, O, [encoding(utf8)]), format(O, "94O23|le sacrifice d'Isaac~n", []), close(O)),
    assertz(iconclass_etendu_dir(D)).

% table(+Nom, -Dossier) : `sans` (sans l'option) ou `avec` (la fixture variantes.tsv) ; construite au premier appel
table(Nom, Dir) :- table_cache(Nom, Dir), !.
table(Nom, Dir) :-
    sous_espace(Nom, Dir),
    once(options_de_table(Nom, Plus)),
    construire(Plus, Dir),
    assertz(table_cache(Nom, Dir)).

:- discontiguous options_de_table/2.
:- discontiguous lignes_en_plus/2.
options_de_table(sans, []).
options_de_table(avec, [O]) :- fixture('variantes.tsv', F), option_variantes(F, O).

% ------------------------------------------------------------------------------------------------------------------
% désignations : d(Statut, Notations, Provenance, Forme, Regles), provenance ramenée à une forme comparable

d_de(designation(S, Ns, P0, F, R), d(S, Ns, P, F, R)) :- maplist(entree_normee, P0, P1), sort(P1, P).

entree_normee(e(S, Id0, La, Lib0, N), e(S, Id, La, Lib, N)) :-
    text_to_string(Lib0, Lib),
    (   source_variante(S), ligne_de(Id0, Id1) -> Id = Id1 ; Id = Id0 ).

% designer_sur(+DossierTable, +Langue, +Sorte, +Chaine, -D)
designer_sur(Dir, Langue, Sorte, Chaine, D) :-
    charger_table(Dir),
    once(designer(Langue, Sorte, Chaine, D0)),
    d_de(D0, D).

avec(Langue, Sorte, Chaine, D) :- table(avec, T), designer_sur(T, Langue, Sorte, Chaine, D).
avec(Langue, Chaine, D) :- avec(Langue, titre, Chaine, D).
sans(Langue, Sorte, Chaine, D) :- table(sans, T), designer_sur(T, Langue, Sorte, Chaine, D).
sans(Langue, Chaine, D) :- sans(Langue, titre, Chaine, D).

usage(designe_sous_hypothese(usage_conventionnel)).
nom_seul(designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))).

% v(Ligne, Forme, Notation, Langue) : l'entrée de provenance attendue pour une ligne du TSV
v(Ligne, Forme, Notation, Langue, e(S, Ligne, Langue, Forme, Notation)) :- source_variante(S).

sans_variante(d(_, _, P, _, _)) :- source_variante(S), \+ memberchk(e(S, _, _, _, _), P).

% lignes de la fixture dont la forme est la clé du personnage de la notation même (écrit à la main d'après les fixtures :
% ligne 15, « Vedastus », clé de 11H(VEDASTUS))
ligne_d_etape_2(15).

% attend_non_resolu(+D)
attend_non_resolu(d(S, Ns, P, _, _)) :-
    assertion(S == non_resolu), assertion(Ns == []), assertion(P == []).

% attend_usage(+D, +Notation, +Provenance) : désignation unique sous usage_conventionnel, provenance exacte
attend_usage(d(S, Ns, P, _, _), N, Prov0) :-
    usage(U), sort(Prov0, Prov),
    assertion(S == U), assertion(Ns == [N]), assertion(P == Prov).

% attend_ambigu(+D, +Notations, +Fondement)
attend_ambigu(d(S, Ns, _, _, _), Attendues0, Fond0) :-
    sort(Attendues0, Attendues), sort(Fond0, Fond),
    assertion(Ns == Attendues),
    (   S = ambigu(Liste, F0)
    ->  maplist(reference_en_chaine, F0, F1), sort(F1, F),
        maplist(reference_en_chaine, Fond, FA0), sort(FA0, FA),
        assertion(Liste == Attendues), assertion(F == FA)
    ;   assertion(S = ambigu(_, _))
    ).

reference_en_chaine(reference(R), reference(S)) :- !, text_to_string(R, S).
reference_en_chaine(X, X).

attend_declare_gn22(d(S, Ns, _, _, _)) :-
    (   S = declare(reference(R)) -> text_to_string(R, RS), assertion(RS == "genesis 22") ; assertion(S = declare(reference(_))) ),
    assertion(Ns == ['71C131']).

statut_et_notations(d(S, Ns, P, _, _), S-Ns-P).

% les lignes de la fixture : row(Ligne, Notation, Langue, Forme)
lignes_tsv(Fichier, Lignes) :-
    read_file_to_string(Fichier, T, [encoding(utf8)]),
    split_string(T, "\n", "", L0), exclude(==(""), L0, Lignes).
variantes_fixture(Rows) :-
    fixture('variantes.tsv', F), lignes_tsv(F, [_|Ls]),
    findall(row(I, N, La, Forme),
            ( nth1(K, Ls, L), I is K + 1, split_string(L, "\t", "", [NS, LaS, Forme|_]), atom_string(N, NS), atom_string(La, LaS) ),
            Rows).

% ------------------------------------------------------------------------------------------------------------------
% processus et fichiers

lancer(Script, Args, Exit, Err) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/sujets/', Script], S),
    current_prolog_flag(executable, Swipl),
    setup_call_cleanup(
        process_create(Swipl, [S|Args], [stdin(null), stdout(null), stderr(pipe(E)), process(Pid), cwd(R),
                                         environment(['LC_ALL'='C.UTF-8', 'LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, St) ),
        close(E)),
    ( St = exit(Exit) -> true ; Exit = St ).

args_construction(Sortie, ['--sortie', Sortie, '--iconclass', Ic, '--extrait-l2', Ex, '--commit-iconclass', C]) :-
    fixture('iconclass-data', Ic), fixture('extrait_wikidata.jsonl', Ex), commit_l1(C).

ecrire_texte(F, Texte) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), write(O, Texte), close(O)).
ecrire_lignes(F, Lignes) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), forall(member(L, Lignes), format(O, "~s~n", [L])), close(O)).

lire_json(F, D) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, D, []), close(S)).

% tsv_temporaire(+Lignes, -Fichier)
tsv_temporaire(Lignes, F) :-
    sous_espace(tsv, D), directory_file_path(D, 'variantes.tsv', F), ecrire_lignes(F, Lignes).

champs(L, Cs) :- split_string(L, "\t", "", Cs).
ligne_tsv(Cs, L) :- atomics_to_string(Cs, "\t", L).

version_tsv(Commit, V) :- prefixe_de_version(P), string_concat(P, Commit, V).

ligne_nouvelle(Notation, Forme, L) :-
    commit_l1(C), version_tsv(C, V),
    ligne_tsv([Notation, "fr", Forme, "libellé source synthétique", "V", "accord_A_B", V], L).

% remplacer_champ(+I, +Valeur, +Ligne0, -Ligne) : le champ I (à partir de 1) de la ligne
remplacer_champ(I, V, L0, L) :-
    champs(L0, Cs0), nth1(I, Cs0, _, Reste), nth1(I, Cs, V, Reste), ligne_tsv(Cs, L).

% essai(+OptionsEnPlus, -Resultat, -Dossier) : erreur(E) | succes | echec
essai(Plus, Res, Dir) :-
    sous_espace(essai, Dir),
    catch(( construire(Plus, Dir) -> Res = succes ; Res = echec ), E, Res = erreur(E)).

% refus(+FichierVariantes) : la construction lève une erreur et n'écrit pas de table (§ 4 : pas de repli silencieux)
refus(F) :-
    option_variantes(F, O), essai([O], Res, Dir),
    directory_file_path(Dir, 'table_sujets.pl', T),
    assertion(subsumes_term(erreur(_), Res)),
    assertion(\+ exists_file(T)).

% refus_mutation(:Mutation) : la fixture, mutée ; Mutation(+Lignes0, -Lignes)
:- meta_predicate refus_mutation(2).
refus_mutation(Mutation) :-
    fixture('variantes.tsv', F0), lignes_tsv(F0, L0),
    call(Mutation, L0, L), assertion(L \== L0),
    tsv_temporaire(L, F), refus(F).

sur_premiere_donnee(I, V, [H, D0|R], [H, D|R]) :- remplacer_champ(I, V, D0, D).

% ==================================================================================================================
% CONDITION DE CONTRÔLE : sans l'option, le comportement d'aujourd'hui (tâche ; § 4 ; canal § 5, D1, D2, D4, D17)

:- begin_tests(l1v_sans_option).

test(la_table_sans_option_se_construit) :-
    table(sans, D), directory_file_path(D, 'table_sujets.pl', T), assertion(exists_file(T)).

test(une_variante_entre_parentheses_ne_designe_rien, forall(member(Ch, ["Waast", "Akéda", "Zéphyrin", "Porcius"]))) :-
    sans(fr, Ch, D), attend_non_resolu(D).

test(la_reference_avec_une_variante_reste_declare,
     forall(member(Ch, ["Waast (Gn 22)", "Waast by Rubens (Gn 22)", "Waast à Rome (Gn 22)"]))) :-
    sans(fr, Ch, D), attend_declare_gn22(D).

test(le_libelle_l1_entier_designe_seul) :-
    sans(fr, "Caton l'Ancien", D),
    attend_usage(D, '98B(CATO)12', [e(iconclass, '98B(CATO)12', fr, "Caton l'Ancien", '98B(CATO)12')]).

test(les_noms_de_personnage_restent_designes, forall(member(Ch-N, ["Jérôme"-'11H(JEROME)', "Saint Jérôme"-'11H(JEROME)',
                                                                  "Vedastus"-'11H(VEDASTUS)', "Saint Maurice"-'11H(MAURICE)']))) :-
    sans(fr, Ch, d(S, Ns, _, _, _)), nom_seul(NS), assertion(S == NS), assertion(Ns == [N]).

test(l_alias_l2_designe) :-
    sans(fr, "Gast", D),
    attend_usage(D, '11H(VEDASTUS)', [e(wikidata, 'Q9500002', fr, "Gast", '11H(VEDASTUS)')]).

test(aucune_provenance_de_variante_sans_l_option, forall(member(Ch, ["Gast", "Vedastus", "Jérôme", "Waast (Gn 22)"]))) :-
    sans(fr, Ch, D), assertion(sans_variante(D)).

% H5 : charger la table avec L1v puis la table sans ne laisse aucune variante
test(le_chargement_d_une_table_sans_option_oublie_les_variantes) :-
    avec(fr, "Waast", _), sans(fr, "Waast", D), attend_non_resolu(D).

:- end_tests(l1v_sans_option).

% ==================================================================================================================
% § 3 : LA RÈGLE (égalité), POSITIFS

:- begin_tests(l1v_regle).

test(la_table_se_construit_avec_l1v) :-
    table(avec, D), directory_file_path(D, 'table_sujets.pl', T), assertion(exists_file(T)).

test(waast_fr_designe_vedastus_sous_usage_conventionnel_avec_la_provenance_de_la_variante) :-
    avec(fr, "Waast", D),
    v(2, "Waast", '11H(VEDASTUS)', fr, P),
    attend_usage(D, '11H(VEDASTUS)', [P]).

test(sans_langue_de_document_la_variante_fr_vaut) :-
    avec(aucune, "Waast", D), v(2, "Waast", '11H(VEDASTUS)', fr, P), attend_usage(D, '11H(VEDASTUS)', [P]).

test(une_variante_en_vaut_pour_un_document_en) :-
    avec(en, "Rocco", D), v(5, "Rocco", '11H(ROCH)', en, P), attend_usage(D, '11H(ROCH)', [P]).

test(les_trois_sortes_de_declaration, forall(member(Sorte, [titre, titre_texte, sujet]))) :-
    avec(fr, Sorte, "Waast", D), v(2, "Waast", '11H(VEDASTUS)', fr, P), attend_usage(D, '11H(VEDASTUS)', [P]).

% canal § 4 : mêmes règles de normalisation que pour les libellés
test(la_variante_passe_par_la_normalisation_declaree,
     forall(member(Ch-L-Forme-N, ["WAAST"-2-"Waast"-'11H(VEDASTUS)', "  Waast  "-2-"Waast"-'11H(VEDASTUS)',
                                  "Waast."-2-"Waast"-'11H(VEDASTUS)', "Waast, vers 1603"-2-"Waast"-'11H(VEDASTUS)',
                                  "Waast (1603)"-2-"Waast"-'11H(VEDASTUS)',
                                  "Cycle d\x2019\Abraham"-8-"Cycle d'Abraham"-'71C13',
                                  "Le Chemin de Moriah"-7-"Chemin de Moriah"-'71C1311']))) :-
    avec(fr, Ch, D), v(L, Forme, N, fr, P), attend_usage(D, N, [P]).

test(un_libelle_source_avec_guillemets_est_lu) :-
    avec(fr, "Porcius", D), v(17, "Porcius", '98B(CATO)14', fr, P), attend_usage(D, '98B(CATO)14', [P]).

% § 4 : « la table publie le SHA-256 de L1v »
test(le_manifeste_publie_le_sha256_de_l1v) :-
    table(avec, Dir), directory_file_path(Dir, 'table_sujets.manifeste.json', M),
    read_file_to_string(M, Txt, [encoding(utf8)]),
    fixture('variantes.tsv', F), crypto_file_hash(F, Sha, [algorithm(sha256), encoding(octet)]),
    assertion(sub_string(Txt, _, _, _, Sha)).

% H1, H4 ; § 3 : « la variante est identifiable dans la sortie » ; canal § 6 : schéma fermé validé
test(la_commande_ecrit_une_sortie_conforme_ou_la_variante_est_identifiable) :-
    sous_espace(cli_table, T), args_construction(T, A0), option_cli_variantes(Opt), fixture('variantes.tsv', Tsv),
    append(A0, [Opt, Tsv], Args),
    lancer('construire_table.pl', Args, E1, Err1),
    assertion(E1-Err1 = 0-_),
    sous_espace(cli_lot, Lot), directory_file_path(Lot, 'entree.jsonl', E), directory_file_path(Lot, 'sortie.jsonl', S),
    ecrire_lignes(E, ["{\"id\":\"d1\",\"langue\":\"fr\",\"titre\":\"Waast\"}"]),
    lancer('commande_sujets.pl', ['--entree', E, '--sortie', S, '--table', T], E2, Err2),
    assertion(E2-Err2 = 0-_),
    lire_json(S, Ligne),
    valider_ligne(Ligne, Erreurs), assertion(Erreurs == []),
    Ligne.designations = [Des],
    assertion(Des.statut == "designe_sous_hypothese(usage_conventionnel)"),
    assertion(Des.notations == ["11H(VEDASTUS)"]),
    Des.provenance = [P],
    assertion(P.source == "iconclass_variante"),
    assertion(P.id == "2"),
    assertion(P.langue == "fr"),
    assertion(P.libelle == "Waast").

:- end_tests(l1v_regle).

% ==================================================================================================================
% § 3 : NÉGATIFS ET LIMITES

:- begin_tests(l1v_negatifs).

test(la_meme_forme_dans_un_document_en_ne_designe_rien_par_l1v) :-
    avec(en, "Waast", D), attend_non_resolu(D).

test(une_variante_en_ne_vaut_pas_pour_un_document_fr) :-
    avec(fr, "Rocco", D), attend_non_resolu(D).

% § 2 et § 5 : une glose absente de la ressource ne désigne pas
test(saint_maurice_absent_de_la_ressource_ne_designe_pas, forall(member(L, [fr, aucune]))) :-
    avec(L, "Saint-Maurice", D), attend_non_resolu(D).

test(les_gloses_d_ordre_ou_de_lieu_ne_designent_pas, forall(member(Ch, ["les Lazaristes", "la Merced"]))) :-
    avec(fr, Ch, D), attend_non_resolu(D).

test(les_accents_ne_sont_pas_replies, forall(member(Ch, ["Akeda", "Zephyrin", "Waást"]))) :-
    avec(fr, Ch, D), attend_non_resolu(D).

% § 3 : « L1v n'est pas une clé de personnage » : le préfixe de saint (canal D2) ne s'applique pas à L1v
test(le_prefixe_saint_ne_s_applique_pas_a_une_variante, forall(member(Ch, ["Saint Waast", "St. Waast", "Saint Gast endormi"]))) :-
    avec(fr, Ch, D), attend_non_resolu(D).

test(aucune_sous_chaine_ne_designe, forall(member(Ch, ["Waasten", "Waas", "Photographie de Waast", "Waast endormi", "Moriah"]))) :-
    avec(fr, Ch, D), attend_non_resolu(D).

% § 3 bis : hors de la confrontation avec une référence, variante + complément ne désigne rien
test(une_variante_suivie_d_un_complement_ne_designe_rien,
     forall(member(Ch, ["Waast by Rubens", "Waast à Rome", "Waast par Rubens", "Akéda par Rembrandt"]))) :-
    avec(fr, Ch, D), attend_non_resolu(D).

% § 3 : « jamais declare ni un statut plus fort qu'un alias L2 » : pour chaque ligne du TSV, chaque sorte de déclaration
test(aucune_variante_seule_ne_donne_plus_que_usage_conventionnel) :-
    variantes_fixture(Rows), assertion(Rows \== []), table(avec, T),
    findall(I-Sorte-S,
            ( member(row(I, _, La, Forme), Rows), member(Sorte, [titre, titre_texte, sujet]),
              designer_sur(T, La, Sorte, Forme, d(S, _, P, _, _)),
              source_variante(Src), memberchk(e(Src, _, _, _, _), P),
              \+ usage(S), S \= ambigu(_, [usage_conventionnel]),
              \+ memberchk(e(wikidata, _, _, _, _), P), \+ memberchk(e(iconclass, _, _, _, _), P) ),
            Trop),
    assertion(Trop == []),
    findall(I-S, ( member(row(I, _, La, Forme), Rows), designer_sur(T, La, titre, Forme, d(S, _, _, _, _)),
                   S = declare(_) ), Declares),
    assertion(Declares == []).

% chaque ligne de la ressource est désignable et identifiée (sinon le test précédent serait vide), hors les lignes du
% § 3 ter « même notation par l'étape 2 » (ligne_d_etape_2/1), qui ont leur propre test dans l1v_trois_ter
test(chaque_ligne_du_tsv_designe_sa_notation) :-
    variantes_fixture(Rows), table(avec, T), source_variante(Src),
    findall(I-Forme,
            ( member(row(I, N, La, Forme), Rows), \+ ligne_d_etape_2(I),
              designer_sur(T, La, titre, Forme, d(_, Ns, P, _, _)),
              \+ ( memberchk(N, Ns), memberchk(e(Src, I, La, Forme, N), P) ) ),
            Manquantes),
    assertion(Manquantes == []).

:- end_tests(l1v_negatifs).

% ==================================================================================================================
% § 3 bis : L'UNION

:- begin_tests(l1v_union).

test(une_variante_partagee_par_deux_notations_est_ambigue) :-
    avec(fr, "Zéphyrin", D),
    attend_ambigu(D, ['94O21', '98B(CATO)13'], [usage_conventionnel]),
    v(10, "Zéphyrin", '94O21', fr, P1), v(11, "Zéphyrin", '98B(CATO)13', fr, P2), sort([P1, P2], Ps),
    D = d(_, _, P, _, _), assertion(P == Ps).

test(une_variante_partagee_par_un_personnage_et_une_autre_notation_donne_les_deux) :-
    avec(fr, "Vedastin", D),
    attend_ambigu(D, ['11H(VEDASTUS)', '94O21'], [usage_conventionnel]),
    v(12, "Vedastin", '11H(VEDASTUS)', fr, P1), v(13, "Vedastin", '94O21', fr, P2), sort([P1, P2], Ps),
    D = d(_, _, P, _, _), assertion(P == Ps).

test(une_variante_egale_au_libelle_l1_entier_d_une_autre_notation_est_ambigue_sur_les_deux,
     forall(member(Ch, ["Caton l'Ancien", "CATON L\x2019\ANCIEN."]))) :-
    avec(fr, Ch, D),
    attend_ambigu(D, ['98B(CATO)12', '98B(CATO)4'], [usage_conventionnel]),
    v(4, "Caton l'Ancien", '98B(CATO)4', fr, PV), PL = e(iconclass, '98B(CATO)12', fr, "Caton l'Ancien", '98B(CATO)12'),
    sort([PV, PL], Ps), D = d(_, _, P, _, _), assertion(P == Ps).

test(la_variante_d_un_personnage_egale_au_libelle_entier_d_une_autre_notation) :-
    avec(fr, "Le suicide de Caton", D),
    attend_ambigu(D, ['11H(ROCH)', '98B(CATO)13'], [usage_conventionnel]).

% limite : la variante fr ne s'unit pas au libellé pour un document d'une autre langue
test(pas_d_union_dans_une_autre_langue) :-
    avec(en, "Caton l'Ancien", D), attend_non_resolu(D).

% § 3 bis (union) et § 3 ter (« L1v ne peut qu'ajouter des notations, et alors ambigu sur l'union ») appliqués à une forme
% qui est aussi la clé d'un personnage (l'union l'emporte ici sur l'éviction du canal D1).
test(une_variante_egale_a_la_cle_d_un_personnage_donne_les_deux_notations) :-
    avec(fr, "Jérôme", d(S, Ns, P, _, _)),
    assertion(Ns == ['11H(JEROME)', '98B(HIERONYMUS)1']),
    assertion(S = ambigu(['11H(JEROME)', '98B(HIERONYMUS)1'], _)),
    v(14, "Jérôme", '98B(HIERONYMUS)1', fr, PV), assertion(memberchk(PV, P)),
    assertion(memberchk(e(iconclass, '11H(JEROME)', fr, _, '11H(JEROME)'), P)).

% limite du précédent : « Saint Jérôme » n'égale pas la variante « Jérôme » (D2 ne vaut que pour les clés)
test(saint_jerome_reste_le_seul_personnage) :-
    avec(fr, "Saint Jérôme", d(S, Ns, P, _, _)),
    nom_seul(NS), assertion(S == NS), assertion(Ns == ['11H(JEROME)']),
    source_variante(Src), assertion(\+ memberchk(e(Src, _, _, _, _), P)).

% union avec L2 sur la MÊME notation : ni montée ni ambiguïté, les deux provenances sont distinctes
test(variante_et_alias_l2_de_la_meme_notation) :-
    avec(fr, "Gast", D),
    v(3, "Gast", '11H(VEDASTUS)', fr, PV),
    attend_usage(D, '11H(VEDASTUS)', [PV, e(wikidata, 'Q9500002', fr, "Gast", '11H(VEDASTUS)')]).

:- end_tests(l1v_union).

% ==================================================================================================================
% § 3 bis : LA RÉFÉRENCE (canal D4, D17)

:- begin_tests(l1v_reference).

test(waast_avec_reference_est_ambigu) :-
    avec(fr, "Waast (Gn 22)", D),
    attend_ambigu(D, ['11H(VEDASTUS)', '71C131'], [reference("genesis 22"), usage_conventionnel]),
    D = d(_, _, P, _, _),
    v(2, "Waast", '11H(VEDASTUS)', fr, PV), assertion(memberchk(PV, P)),
    assertion(memberchk(e(iconclass, '71C131', _, _, '71C131'), P)).

test(waast_by_rubens_avec_reference_a_le_meme_statut_que_waast,
     forall(member(Ch, ["Waast by Rubens (Gn 22)", "Waast à Rome (Gn 22)", "Waast par Rubens (Genèse 22)"]))) :-
    avec(fr, "Waast (Gn 22)", D0),
    avec(fr, Ch, D),
    attend_ambigu(D, ['11H(VEDASTUS)', '71C131'], [reference("genesis 22"), usage_conventionnel]),
    statut_et_notations(D0, R0), statut_et_notations(D, R),
    assertion(R == R0).

test(une_variante_compatible_avec_la_reference_ne_change_rien,
     forall(member(Ch, ["Akéda (Gn 22)", "Chemin de Moriah (Gn 22)", "Cycle d'Abraham (Gn 22)", "Akéda by Rubens (Gn 22)"]))) :-
    sans(fr, Ch, D0), avec(fr, Ch, D),
    attend_declare_gn22(D),
    assertion(D == D0).

test(une_variante_fr_ne_confronte_pas_un_document_en, forall(member(Ch, ["Waast (Gn 22)", "Waast by Rubens (Gn 22)"]))) :-
    avec(en, Ch, D), attend_declare_gn22(D), assertion(sans_variante(D)).

test(une_variante_en_ne_confronte_pas_un_document_fr) :-
    avec(fr, "Rocco by Rubens (Gn 22)", D), attend_declare_gn22(D), assertion(sans_variante(D)).

% limite : une référence que la table n'associe à rien laisse la désignation par la variante (canal § 9)
test(reference_sans_notation_associee) :-
    avec(fr, "Waast (Gn 99)", D), v(2, "Waast", '11H(VEDASTUS)', fr, P), attend_usage(D, '11H(VEDASTUS)', [P]).

test(la_reference_nue_du_champ_sujet_est_inchangee) :-
    sans(fr, sujet, "Genèse 22", D0), avec(fr, sujet, "Genèse 22", D), attend_declare_gn22(D), assertion(D == D0).

% § 3 quater : l'union s'applique avant D4 ; libellé L1 compatible avec la référence et variante incompatible sur la même
% forme : ambigu.
test(la_forme_libelle_compatible_et_variante_incompatible_sans_reference_est_ambigue) :-
    avec_lignes(incompatible, fr, titre, "Le sacrifice d'Isaac", D),
    attend_ambigu(D, ['71C131', '94O21'], [usage_conventionnel]).

test(libelle_compatible_et_variante_incompatible_sur_la_meme_forme_donne_ambigu,
     forall(member(L-Sorte, [fr-titre, fr-titre_texte, fr-sujet, aucune-titre]))) :-
    sans(L, Sorte, "Le sacrifice d'Isaac (Gn 22)", D0), attend_declare_gn22(D0),
    avec_lignes(incompatible, L, Sorte, "Le sacrifice d'Isaac (Gn 22)", D),
    attend_ambigu(D, ['71C131', '94O21'], [reference("genesis 22"), usage_conventionnel]),
    D = d(_, _, P, _, _),
    v(18, "Le sacrifice d'Isaac", '94O21', fr, PV), assertion(memberchk(PV, P)).

% limite (§ 3 bis, D17) : le même couple derrière un complément d'agent
test(libelle_compatible_et_variante_incompatible_avec_complement_d_agent) :-
    sans(fr, "Le sacrifice d'Isaac by Rubens (Gn 22)", D0), attend_declare_gn22(D0),
    avec_lignes(incompatible, fr, titre, "Le sacrifice d'Isaac by Rubens (Gn 22)", d(S, Ns, P, _, _)),
    assertion(Ns == ['71C131', '94O21']),
    assertion(S = ambigu(['71C131', '94O21'], _)),
    ( S = ambigu(_, Fond) -> assertion(memberchk(usage_conventionnel, Fond)), assertion(memberchk(reference(_), Fond)) ; true ),
    v(18, "Le sacrifice d'Isaac", '94O21', fr, PV), assertion(memberchk(PV, P)).

% négatif : la variante de la même forme est compatible (71C13, ancêtre) : le declare reste
test(libelle_et_variante_tous_deux_compatibles_restent_declare) :-
    avec_lignes(compatible, fr, titre, "Le sacrifice d'Isaac (Gn 22)", D),
    attend_declare_gn22(D).

% négatif : la variante fr ne confronte pas un document en
test(la_variante_incompatible_fr_ne_touche_pas_un_document_en) :-
    sans(en, "Le sacrifice d'Isaac (Gn 22)", D0),
    avec_lignes(incompatible, en, titre, "Le sacrifice d'Isaac (Gn 22)", D),
    assertion(D == D0).

% § 3 quater : une seule notation incompatible APPORTÉE PAR L1v, parmi plusieurs, suffit, même si une autre est compatible
% (tables `mixte` : Zorgal = 71C13 compatible + 94O21 ; Zorbel = 71C13 + 71C1311 compatibles + 94O21)
test(une_notation_incompatible_parmi_plusieurs_variantes_donne_ambigu,
     forall(( member(Forme-Ns-Incomp, ["Zorgal"-['71C13', '71C131', '94O21']-19,
                                       "Zorbel"-['71C13', '71C1311', '71C131', '94O21']-22]),
              member(Suffixe, [" (Gn 22)", " by Rubens (Gn 22)"]),
              member(L-Sorte, [fr-titre, aucune-titre_texte, fr-sujet]) ))) :-
    string_concat(Forme, Suffixe, Ch),
    sans(L, Sorte, Ch, D0), attend_declare_gn22(D0),
    avec_lignes(mixte, L, Sorte, Ch, D),
    attend_ambigu(D, Ns, [reference("genesis 22"), usage_conventionnel]),
    D = d(_, _, P, _, _), v(Incomp, Forme, '94O21', fr, PV), assertion(memberchk(PV, P)).

% même règle quand la compatible vient aussi de L1 (71C131) et que L1v apporte une compatible et une incompatible
test(libelle_compatible_et_variantes_compatible_et_incompatible_donnent_ambigu) :-
    avec_lignes(mixte, fr, titre, "Le sacrifice d'Isaac (Gn 22)", D),
    attend_ambigu(D, ['71C13', '71C131', '94O21'], [reference("genesis 22"), usage_conventionnel]).

% négatif : toutes les notations apportées sont compatibles : la sortie est celle d'avant
test(plusieurs_variantes_toutes_compatibles_gardent_le_declare,
     forall(member(Ch, ["Zorcal (Gn 22)", "Zorcal by Rubens (Gn 22)"]))) :-
    sans(fr, Ch, D0), attend_declare_gn22(D0),
    avec_lignes(mixte, fr, titre, Ch, D), assertion(D == D0).

% limite : sans référence, les mêmes variantes donnent l'ambigu ordinaire
test(les_variantes_mixtes_sans_reference_sont_ambigues) :-
    avec_lignes(mixte, fr, titre, "Zorgal", D), attend_ambigu(D, ['71C13', '94O21'], [usage_conventionnel]).

:- end_tests(l1v_reference).

% ==================================================================================================================
% § 3 QUATER, OPTION b : une variante qui ne vise que des notations déjà désignées sans L1v ne change pas le statut ; elle
% n'ajoute au plus que sa provenance

lignes_en_plus(mixte, ["71C13"-"fr"-"Zorgal",                  % 18
                       "94O21"-"fr"-"Zorgal",                  % 19
                       "71C13"-"fr"-"Zorbel",                  % 20
                       "71C1311"-"fr"-"Zorbel",                % 21
                       "94O21"-"fr"-"Zorbel",                  % 22
                       "71C13"-"fr"-"Zorcal",                  % 23
                       "71C1311"-"fr"-"Zorcal",                % 24
                       "71C13"-"fr"-"Le sacrifice d'Isaac",    % 25
                       "94O21"-"fr"-"Le sacrifice d'Isaac"]).  % 26

lignes_etendues(etendu_sans_v, []).
lignes_etendues(etendu_n1, ["94O23"-"fr"-"Le sacrifice d'Isaac"]).                       % 18
lignes_etendues(etendu_n1_131, ["94O23"-"fr"-"Le sacrifice d'Isaac",                     % 18
                                "71C131"-"fr"-"Le sacrifice d'Isaac"]).                  % 19
lignes_etendues(etendu_n1_neuf, ["94O23"-"fr"-"Le sacrifice d'Isaac",                    % 18
                                 "94O21"-"fr"-"Le sacrifice d'Isaac"]).                  % 19

options_de_table(Nom, [iconclass(Ic)|O]) :-
    lignes_etendues(Nom, Specs), iconclass_etendu(Ic),
    (   Nom == etendu_sans_v -> O = [] ; options_avec_lignes(Specs, O) ).

% la désignation est celle d'avant ; la provenance ne perd rien et ne gagne au plus que les entrées de variante nommées
statut_inchange(d(S0, Ns0, P0, F, R), d(S, Ns, P, F1, R1), PVs) :-
    assertion(S == S0), assertion(Ns == Ns0), assertion(F1-R1 == F-R),
    assertion(subset(P0, P)),
    assertion(forall(( member(E, P), \+ memberchk(E, P0) ), memberchk(E, PVs))).

:- begin_tests(l1v_option_b).

% prémisse : sans L1v, l'union L1 contient une notation compatible (71C131) et une incompatible (94O23) : declare (D4)
test(premisse_sans_l1v_le_libelle_partage_reste_declare) :-
    avec_lignes(etendu_sans_v, fr, titre, "Le sacrifice d'Isaac (Gn 22)", D), attend_declare_gn22(D),
    avec_lignes(etendu_sans_v, fr, titre, "Le sacrifice d'Isaac", d(S, Ns, _, _, _)),
    assertion(Ns == ['71C131', '94O23']), assertion(S = ambigu(['71C131', '94O23'], _)).

test(variante_sur_une_notation_deja_designee_meme_incompatible_ne_change_pas_le_statut,
     forall(( member(Ch, ["Le sacrifice d'Isaac (Gn 22)", "Le sacrifice d'Isaac by Rubens (Gn 22)",
                          "Le sacrifice d'Isaac"]),
              member(L, [fr, aucune]), member(Sorte, [titre, titre_texte, sujet]) ))) :-
    avec_lignes(etendu_sans_v, L, Sorte, Ch, D0),
    avec_lignes(etendu_n1, L, Sorte, Ch, D),
    v(18, "Le sacrifice d'Isaac", '94O23', fr, PV),
    statut_inchange(D0, D, [PV]).

test(deux_variantes_sur_les_deux_notations_deja_designees_ne_changent_pas_le_statut,
     forall(member(Ch, ["Le sacrifice d'Isaac (Gn 22)", "Le sacrifice d'Isaac by Rubens (Gn 22)",
                        "Le sacrifice d'Isaac"]))) :-
    avec_lignes(etendu_sans_v, fr, titre, Ch, D0),
    avec_lignes(etendu_n1_131, fr, titre, Ch, D),
    v(18, "Le sacrifice d'Isaac", '94O23', fr, P1), v(19, "Le sacrifice d'Isaac", '71C131', fr, P2),
    statut_inchange(D0, D, [P1, P2]).

% limite : déjà ambigu sans L1v (notation incompatible seule) : rien ne change non plus
test(variante_sur_la_notation_d_un_conflit_deja_present_ne_change_rien) :-
    Ch = "Orphée et Eurydice (Gn 22)",
    sans(fr, Ch, D0), D0 = d(S0, _, _, _, _), assertion(S0 = ambigu(_, _)),
    avec_lignes(ter, fr, titre, Ch, D),
    v(21, "Orphée et Eurydice", '94O21', fr, PV),
    statut_inchange(D0, D, [PV]).

% négatif : une notation NOUVELLE et incompatible, à côté de la notation déjà désignée, fait descendre le statut
test(une_notation_nouvelle_incompatible_a_cote_d_une_ancienne_donne_ambigu,
     forall(member(Ch, ["Le sacrifice d'Isaac (Gn 22)", "Le sacrifice d'Isaac by Rubens (Gn 22)"]))) :-
    avec_lignes(etendu_n1_neuf, fr, titre, Ch, d(S, Ns, P, _, _)),
    assertion(Ns == ['71C131', '94O21', '94O23']),
    assertion(S = ambigu(['71C131', '94O21', '94O23'], _)),
    % le fondement garde en plus, avec un complément, la règle prefixe_de_titre (canal § 9, D9)
    (   S = ambigu(_, Fond) -> assertion(memberchk(usage_conventionnel, Fond)), assertion(memberchk(reference(_), Fond)) ; true ),
    v(19, "Le sacrifice d'Isaac", '94O21', fr, PV), assertion(memberchk(PV, P)).

:- end_tests(l1v_option_b).

% ==================================================================================================================
% § 3 QUATER : CHARGEMENT REFUSÉ : aucune variante de la table refusée ni d'une table antérieure ne reste active

copie_de_table(Source, Dir) :-
    sous_espace(copie, Dir),
    forall(member(Nom, ['table_sujets.pl', 'table_sujets.manifeste.json']),
           ( directory_file_path(Source, Nom, A), directory_file_path(Dir, Nom, B), copy_file(A, B) )).

sans_cles_l1v(J0, J) :-
    (   is_dict(J0)
    ->  dict_pairs(J0, T, Ps0), exclude(cle_l1v, Ps0, Ps1),
        maplist([K-V0, K-V]>>sans_cles_l1v(V0, V), Ps1, Ps), dict_pairs(J, T, Ps)
    ;   is_list(J0) -> maplist(sans_cles_l1v, J0, J)
    ;   J = J0
    ).
cle_l1v(K-_) :- downcase_atom(K, B), ( sub_atom(B, _, _, _, l1v) -> true ; sub_atom(B, _, _, _, variante) ).

inserer_dans_la_table(Dir, K, Texte) :-
    directory_file_path(Dir, 'table_sujets.pl', F),
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "", Ls),
    length(Avant, K), append(Avant, Apres, Ls), !,
    append(Avant, [Texte|Apres], Ls1), atomics_to_string(Ls1, "\n", T1), ecrire_texte(F, T1).
nombre_de_lignes(Dir, N) :-
    directory_file_path(Dir, 'table_sujets.pl', F),
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "", Ls), length(Ls, N).

terme_illisible("ceci n'est pas ( un terme.").

gater(syntaxe_a_la_fin, D) :- nombre_de_lignes(D, N), K is N - 1, terme_illisible(T), inserer_dans_la_table(D, K, T).
gater(syntaxe_au_milieu, D) :- nombre_de_lignes(D, N), K is N // 2, terme_illisible(T), inserer_dans_la_table(D, K, T).
gater(empreinte_fausse, D) :- inserer_dans_la_table(D, 0, "% ligne ajoutée après la construction").
gater(manifeste_illisible, D) :- directory_file_path(D, 'table_sujets.manifeste.json', F), ecrire_texte(F, "{").
gater(table_absente, D) :- directory_file_path(D, 'table_sujets.pl', F), delete_file(F).
gater(manifeste_sans_cles_l1v, D) :-
    directory_file_path(D, 'table_sujets.manifeste.json', F), lire_json(F, J0), sans_cles_l1v(J0, J),
    assertion(J \== J0),                                   % prémisse : des clés L1v ont été retirées
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), json_write_dict(O, J, []), close(O)).

% table_gatee(+Mode, -Dossier)
table_gatee(dossier_absent, D) :- !, sous_espace(absent, P), directory_file_path(P, 'nulle_part', D).
table_gatee(Mode, D) :- table(avec, Bonne), copie_de_table(Bonne, D), gater(Mode, D).

chargement_refuse(Dir) :- ( catch(charger_table(Dir), _, fail) -> fail ; true ).

% des formes que seules des variantes désignent (dans la table `avec` ou `mixte`)
formes_de_variante(["Waast", "Akéda", "Porcius", "Mauritius", "Zéphyrin", "Zorgal", "Zorbel"]).

aucune_variante_ne_designe :-
    formes_de_variante(Formes), source_variante(Src),
    findall(L-Ch-Ns-P,
            ( member(L, [fr, aucune]), member(F, Formes), member(Suf, ["", " (Gn 22)"]), string_concat(F, Suf, Ch),
              catch(designer(L, titre, Ch, D0), _, fail), d_de(D0, d(_, Ns, P, _, _)),
              (   memberchk(e(Src, _, _, _, _), P) -> true
              ;   Suf == "" -> Ns \== []
              ;   member(N, Ns), N \== '71C131' ) ),
            Actives),
    assertion(Actives == []).

modes_de_refus([syntaxe_a_la_fin, syntaxe_au_milieu, empreinte_fausse, manifeste_illisible, table_absente,
                dossier_absent, manifeste_sans_cles_l1v]).

:- begin_tests(l1v_chargement_refuse).

% contrôle : la copie non gâtée se charge et désigne ; les formes ci-dessus sont bien actives avant tout refus
test(controle_la_copie_non_gatee_se_charge) :-
    table(avec, B), copie_de_table(B, C), charger_table(C),
    once(designer(fr, titre, "Waast", D0)), d_de(D0, d(_, Ns, _, _, _)), assertion(Ns == ['11H(VEDASTUS)']).

test(apres_un_chargement_refuse_aucune_variante_ne_designe,
     forall(( modes_de_refus(Ms), member(Mode, Ms), member(Avant, [sans, mixte, avec]) ))) :-
    table(Avant, T0), table_gatee(Mode, Mauvaise),
    charger_table(T0),
    assertion(chargement_refuse(Mauvaise)),
    aucune_variante_ne_designe.

% limite : deux refus de suite, puis un chargement juste rétablit les variantes (le refus n'est pas définitif)
test(un_chargement_juste_apres_un_refus_retablit_les_variantes) :-
    table(mixte, M), table_gatee(syntaxe_a_la_fin, G1), table_gatee(dossier_absent, G2), table(avec, A),
    charger_table(M), assertion(chargement_refuse(G1)), assertion(chargement_refuse(G2)),
    aucune_variante_ne_designe,
    charger_table(A),
    once(designer(fr, titre, "Waast", D0)), d_de(D0, d(_, Ns, _, _, _)), assertion(Ns == ['11H(VEDASTUS)']),
    once(designer(fr, titre, "Zorgal", D1)), d_de(D1, D), attend_non_resolu(D).

% générateur : un terme illisible à une ligne tirée au hasard
test(un_terme_illisible_n_importe_ou_ne_laisse_aucune_variante) :-
    initialiser_graine(corruption),
    table(avec, B), terme_illisible(T),
    forall(between(1, 30, _),
           ( copie_de_table(B, C), nombre_de_lignes(C, N), Max is N - 1, random_between(0, Max, K),
             inserer_dans_la_table(C, K, T),
             random_member(Avant, [sans, mixte, avec]), table(Avant, T0), charger_table(T0),
             assertion(chargement_refuse(C)),
             aucune_variante_ne_designe )).

:- end_tests(l1v_chargement_refuse).

% ==================================================================================================================
% § 3 TER : PAS DE MONTÉE ; MÊME NOTATION PAR L'ÉTAPE 2, PAR L1 OU PAR L2

% lignes ajoutées à la fixture (numéros 18 et suivants) pour des tables dédiées
lignes_en_plus(ter, ["71C131"-"fr"-"Le Sacrifice d'Isaac par Abraham",                % 18 prefixe_de_titre, même notation
                     "94O21"-"fr"-"Abraham et Isaac en route vers Moriah par Rubens", % 19 prefixe_de_titre, autre notation
                     "11H(VEDASTUS)"-"fr"-"Saint Vedastus",                           % 20 étape 2 (préfixe de saint, D2)
                     "94O21"-"fr"-"Orphée et Eurydice",                               % 21 libellé L1 de la même notation
                     "71C131"-"en"-"Binding of Isaac"]).                              % 22 alias L2 de la même notation
lignes_en_plus(personnage_et_autre, ["94O21"-"fr"-"Vedastus"]).                       % 18 (15 : la même sur A)
lignes_en_plus(incompatible, ["94O21"-"fr"-"Le sacrifice d'Isaac"]).                  % 18
lignes_en_plus(compatible, ["71C13"-"fr"-"Le sacrifice d'Isaac"]).                    % 18

ligne_en(Notation, Langue, Forme, L) :-
    commit_l1(C), version_tsv(C, V),
    ligne_tsv([Notation, Langue, Forme, "libellé source synthétique", "V", "accord_A_B", V], L).

options_de_table(Nom, O) :-
    lignes_en_plus(Nom, Specs),
    options_avec_lignes(Specs, O).

% la fixture variantes.tsv suivie des lignes Notation-Langue-Forme
options_avec_lignes(Specs, [O]) :-
    maplist([N-La-F, L]>>ligne_en(N, La, F, L), Specs, Plus),
    fixture('variantes.tsv', F0), lignes_tsv(F0, L0), append(L0, Plus, Ls), tsv_temporaire(Ls, Fichier),
    option_variantes(Fichier, O).

avec_lignes(Nom, Langue, Sorte, Chaine, D) :- table(Nom, T), designer_sur(T, Langue, Sorte, Chaine, D).

prefixe(designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))).

% la sortie garde statut et notations ; la provenance ne perd rien et ne gagne au plus que l'entrée de variante nommée
garde_statut(d(S0, Ns0, P0, F, R), d(S, Ns, P, F1, R1), PV) :-
    assertion(S == S0), assertion(Ns == Ns0), assertion(F1-R1 == F-R),
    assertion(subset(P0, P)),
    assertion(forall(( member(E, P), \+ memberchk(E, P0) ), E == PV)).

:- begin_tests(l1v_trois_ter).

% --- même notation par l'étape 2 : sortie identique, provenance comprise ---
test(etape_2_meme_notation_la_sortie_est_identique_avec_et_sans_l1v,
     forall(( member(Ch, ["Vedastus", "VEDASTUS", "Vedastus, vers 1603"]), member(L, [fr, aucune]),
              member(Sorte, [titre, titre_texte, sujet]) ))) :-
    sans(L, Sorte, Ch, D0), D0 = d(S0, Ns0, _, _, _),
    nom_seul(NS), assertion(S0 == NS), assertion(Ns0 == ['11H(VEDASTUS)']),     % prémisse : l'étape 2 désigne
    avec(L, Sorte, Ch, D),
    assertion(D == D0).

% limite : forme égale à la clé seulement après retrait du préfixe de saint (D2), variante écrite avec le préfixe
test(etape_2_avec_prefixe_de_saint_la_sortie_est_identique) :-
    sans(fr, "Saint Vedastus", D0), D0 = d(S0, _, _, _, _), nom_seul(NS), assertion(S0 == NS),
    avec_lignes(ter, fr, titre, "Saint Vedastus", D),
    assertion(D == D0).

% § 3 quater : forme égale à la clé de A, variante de A et d'une autre notation B : ambigu sur {A, B}, la provenance L1v de
% A est gardée
test(cle_de_a_avec_variantes_de_a_et_de_b_donne_ambigu_et_garde_la_provenance_de_a,
     forall(member(L, [fr, aucune]))) :-
    avec_lignes(personnage_et_autre, L, titre, "Vedastus", d(S, Ns, P, _, _)),
    assertion(Ns == ['11H(VEDASTUS)', '94O21']), assertion(S = ambigu(['11H(VEDASTUS)', '94O21'], _)),
    v(15, "Vedastus", '11H(VEDASTUS)', fr, PA), v(18, "Vedastus", '94O21', fr, PB),
    assertion(memberchk(PA, P)), assertion(memberchk(PB, P)).

% --- pas de montée ---
test(prefixe_de_titre_garde_son_statut_quand_une_variante_de_la_meme_notation_l_egale,
     forall(member(Sorte, [titre, titre_texte, sujet]))) :-
    Ch = "Le Sacrifice d'Isaac par Abraham",
    sans(fr, Sorte, Ch, D0), D0 = d(S0, Ns0, _, _, _),
    prefixe(PT), assertion(S0 == PT), assertion(Ns0 == ['71C131']),             % prémisse
    avec_lignes(ter, fr, Sorte, Ch, D),
    v(18, Ch, '71C131', fr, PV),
    garde_statut(D0, D, PV).

test(prefixe_de_titre_avec_une_variante_d_une_autre_notation_donne_l_union_ambigue) :-
    Ch = "Abraham et Isaac en route vers Moriah par Rubens",
    sans(fr, Ch, D0), D0 = d(S0, Ns0, P0, _, _), prefixe(PT), assertion(S0 == PT), assertion(Ns0 == ['71C1311']),
    avec_lignes(ter, fr, titre, Ch, d(S, Ns, P, _, _)),
    assertion(S = ambigu(['71C1311', '94O21'], _)), assertion(Ns == ['71C1311', '94O21']),
    v(19, Ch, '94O21', fr, PV), sort([PV|P0], Attendue), assertion(P == Attendue).

% limite : la référence reste au-dessus : le declare d'un titre à complément d'agent n'est pas touché
test(le_declare_avec_complement_reste_declare) :-
    avec_lignes(ter, fr, titre, "Le Sacrifice d'Isaac par Abraham (Gn 22)", D),
    attend_declare_gn22(D).

% négatif : la variante fr ne s'applique pas à un document en
test(la_variante_fr_de_la_meme_forme_ne_touche_pas_un_document_en,
     forall(member(Ch, ["Le Sacrifice d'Isaac par Abraham", "Saint Vedastus", "Orphée et Eurydice"]))) :-
    sans(en, Ch, D0), avec_lignes(ter, en, titre, Ch, D), assertion(D == D0).

% --- même notation par L1 ou L2 : provenance ajoutée, statut inchangé ---
test(meme_notation_par_l1_la_provenance_s_ajoute_sans_changer_le_statut) :-
    Ch = "Orphée et Eurydice",
    sans(fr, Ch, D0), D0 = d(S0, Ns0, P0, F, R), usage(U), assertion(S0 == U), assertion(Ns0 == ['94O21']),
    avec_lignes(ter, fr, titre, Ch, D),
    v(21, Ch, '94O21', fr, PV), sort([PV|P0], P1),
    assertion(D == d(S0, Ns0, P1, F, R)).

test(meme_notation_par_l2_la_provenance_s_ajoute_sans_changer_le_statut) :-
    Ch = "Binding of Isaac",
    sans(en, Ch, D0), D0 = d(S0, Ns0, P0, F, R), usage(U), assertion(S0 == U), assertion(Ns0 == ['71C131']),
    assertion(memberchk(e(wikidata, 'Q9500001', en, _, _), P0)),
    avec_lignes(ter, en, titre, Ch, D),
    v(22, Ch, '71C131', en, PV), sort([PV|P0], P1),
    assertion(D == d(S0, Ns0, P1, F, R)).

:- end_tests(l1v_trois_ter).

% ==================================================================================================================
% § 4 : UNE FORME RÉSOLUE SANS L1v NE CHANGE PAS

:- begin_tests(l1v_non_regression).

test(une_forme_resolue_qui_n_est_pas_une_variante_garde_exactement_sa_designation,
     forall(member(L-Sorte-Ch, [fr-titre-"Le Sacrifice d'Isaac", fr-titre-"Le Sacrifice d'Isaac (Gn 22)",
                                fr-titre-"Le Sacrifice d'Isaac par Abraham", fr-titre-"Saint Jérôme", fr-titre-"Maurice",
                                fr-titre-"Saint Maurice", fr-titre-"Saint Vedastus", fr-titre-"Orphée et Eurydice",
                                en-titre-"Binding of Isaac", en-titre-"The Sacrifice of Isaac (Genesis 22)",
                                fr-sujet-"Gn 22", fr-titre-"Maurice (Gn 22)"]))) :-
    sans(L, Sorte, Ch, D0), D0 = d(S0, _, _, _, _), assertion(S0 \== non_resolu),
    avec(L, Sorte, Ch, D),
    assertion(D == D0).

:- end_tests(l1v_non_regression).

% ==================================================================================================================
% § 2 : LIGNES IGNORÉES ET COMPTÉES

% feuilles(+Json, -Chemin, -Valeur)
feuilles(J, C, V) :-
    (   is_dict(J) -> dict_pairs(J, _, Ps), member(K-X, Ps), feuilles(X, C0, V), C = [K|C0]
    ;   is_list(J) -> nth1(I, J, X), feuilles(X, C0, V), C = [I|C0]
    ;   C = [], V = J
    ).

% manifeste_avec_lignes(+LignesEnPlus, +Options, -Manifeste, -Dossier) : la fixture plus des lignes
manifeste_avec_lignes(Plus, Options, M, Dir) :-
    fixture('variantes.tsv', F0), lignes_tsv(F0, L0), append(L0, Plus, L), tsv_temporaire(L, F),
    option_variantes(F, O), essai([O|Options], Res, Dir),
    assertion(Res == succes),
    directory_file_path(Dir, 'table_sujets.manifeste.json', FM), lire_json(FM, M).

% un compte d'ignorées : une valeur numérique du manifeste qui vaut 1 avec une ligne à ignorer et 2 avec deux
compte_des_ignorees(M1, M2, Chemins) :-
    findall(C, ( feuilles(M1, C, V1), V1 == 1, feuilles(M2, C, V2), V2 == 2 ), Chemins).

:- begin_tests(l1v_lignes_ignorees).

test(une_notation_absente_de_l1_est_ignoree) :-
    ligne_nouvelle("11H(ZORG)", "Zorglub", L1),
    manifeste_avec_lignes([L1], [], _, Dir),
    designer_sur(Dir, fr, titre, "Zorglub", D), attend_non_resolu(D),
    designer_sur(Dir, fr, titre, "Waast", D2), v(2, "Waast", '11H(VEDASTUS)', fr, P), attend_usage(D2, '11H(VEDASTUS)', [P]).

test(une_notation_absente_de_l1_est_comptee) :-
    ligne_nouvelle("11H(ZORG)", "Zorglub", L1), ligne_nouvelle("11H(ZURG)", "Zurglob", L2),
    manifeste_avec_lignes([L1], [], M1, _), manifeste_avec_lignes([L1, L2], [], M2, _),
    compte_des_ignorees(M1, M2, Chemins),
    assertion(Chemins \== []).

test(une_notation_exclue_par_les_defauts_est_ignoree) :-
    fixture('defauts.pl', Df), ligne_nouvelle("71C2", "Exclusix", L1),
    manifeste_avec_lignes([L1], [defauts(Df)], _, Dir),
    designer_sur(Dir, fr, titre, "Exclusix", D), attend_non_resolu(D).

test(une_notation_exclue_par_les_defauts_est_comptee) :-
    fixture('defauts.pl', Df), ligne_nouvelle("71C2", "Exclusix", L1), ligne_nouvelle("71C3", "Exclusox", L2),
    manifeste_avec_lignes([L1], [defauts(Df)], M1, _), manifeste_avec_lignes([L1, L2], [defauts(Df)], M2, _),
    compte_des_ignorees(M1, M2, Chemins),
    assertion(Chemins \== []).

:- end_tests(l1v_lignes_ignorees).

% ==================================================================================================================
% § 4 : L1v MANQUANT, MAL FORMÉ OU D'UNE AUTRE VERSION QUE L1 : ERREUR

sans_entete([_|R], R).
entete_amputee([H0|R], [H|R]) :- champs(H0, Cs0), once(append(Cs, [_], Cs0)), ligne_tsv(Cs, H).
entete_renommee([H0|R], [H|R]) :- remplacer_champ(3, "variante", H0, H).
champ_en_moins([H, D0|R], [H, D|R]) :- champs(D0, Cs0), once(append(Cs, [_], Cs0)), ligne_tsv(Cs, D).
champ_en_plus([H, D0|R], [H, D|R]) :- string_concat(D0, "\tsurplus", D).
derniere_en_autre_version(L0, L) :-
    once(append(A, [D0], L0)), commit_autre(C), version_tsv(C, V), remplacer_champ(7, V, D0, D), once(append(A, [D], L)).
toute_en_autre_version([H|R0], [H|R]) :-
    commit_autre(C), version_tsv(C, V), maplist(remplacer_champ(7, V), R0, R).
derniere_de_classe_e(L0, L) :- once(append(A, [D0], L0)), remplacer_champ(5, "E", D0, D), once(append(A, [D], L)).
doublon_adjacent([H, D|R], [H, D, D|R]).
doublon_eloigne([H, D|R], L) :- append([H, D|R], [D], L).
ligne_vide_au_milieu([H, D|R], [H, D, ""|R]).
ligne_vide_a_la_fin(L0, L) :- append(L0, [""], L).
en_tete_seul([H|_], [H]).

:- begin_tests(l1v_erreurs).

% contrôle : la même mécanique (copie temporaire, non mutée) construit et désigne ; les refus ci-dessous ne sont donc pas
% dus au montage
test(controle_la_copie_non_mutee_se_construit) :-
    fixture('variantes.tsv', F0), lignes_tsv(F0, L), tsv_temporaire(L, F), option_variantes(F, O),
    essai([O], Res, Dir), assertion(Res == succes),
    designer_sur(Dir, fr, titre, "Waast", D), v(2, "Waast", '11H(VEDASTUS)', fr, P), attend_usage(D, '11H(VEDASTUS)', [P]).

test(fichier_absent) :-
    sous_espace(absent, D), directory_file_path(D, 'nulle_part.tsv', F), refus(F).

test(fichier_vide) :-
    sous_espace(vide, D), directory_file_path(D, 'variantes.tsv', F), ecrire_texte(F, ""), refus(F).

test(sans_entete) :- refus_mutation(sans_entete).
test(entete_amputee) :- refus_mutation(entete_amputee).
test(entete_renommee) :- refus_mutation(entete_renommee).
test(ligne_avec_un_champ_en_moins) :- refus_mutation(champ_en_moins).
test(ligne_avec_un_champ_en_plus) :- refus_mutation(champ_en_plus).
test(notation_vide) :- refus_mutation(sur_premiere_donnee(1, "")).
test(forme_vide) :- refus_mutation(sur_premiere_donnee(3, "")).
test(version_vide) :- refus_mutation(sur_premiere_donnee(7, "")).
test(toutes_les_lignes_d_une_autre_version) :- refus_mutation(toute_en_autre_version).
% limite : une seule ligne d'une autre version
test(une_seule_ligne_d_une_autre_version) :- refus_mutation(derniere_en_autre_version).

% limite : une L1v juste, mais un L1 d'un autre commit
test(l1_d_un_autre_commit_que_l1v) :-
    fixture('variantes.tsv', F), option_variantes(F, O),
    sous_espace(autre_l1, Dir), commit_autre(C),
    fixture('iconclass-data', Ic), fixture('extrait_wikidata.jsonl', Ex),
    catch(( construire_table([sortie(Dir), iconclass(Ic), extrait_l2(Ex), commit_iconclass(C), O]) -> Res = succes ; Res = echec ),
          Err, Res = erreur(Err)),
    assertion(subsumes_term(erreur(_), Res)),
    directory_file_path(Dir, 'table_sujets.pl', T), assertion(\+ exists_file(T)).

% § 3 ter : classe autre que V, doublon, ligne vide, fichier sans ligne de données : « mal formée »
test(une_classe_autre_que_v_est_une_erreur, forall(member(Classe, ["E", "N", ""]))) :-
    refus_mutation(sur_premiere_donnee(5, Classe)).

test(une_classe_autre_que_v_sur_la_derniere_ligne_est_une_erreur) :-
    refus_mutation(derniere_de_classe_e).

test(un_doublon_adjacent_est_une_erreur) :- refus_mutation(doublon_adjacent).
test(un_doublon_eloigne_est_une_erreur) :- refus_mutation(doublon_eloigne).

% § 3 quater : doublon jugé sur (notation, langue, forme normalisée), quel que soit le libellé source (canal § 4 : casse,
% espaces, apostrophes, article initial, ponctuation finale). Les lignes ajoutées ont toutes un autre libellé source.
ajouter_a_la_fixture(Lignes, F) :-
    fixture('variantes.tsv', F0), lignes_tsv(F0, L0), append(L0, Lignes, L), tsv_temporaire(L, F).

test(doublon_sur_la_forme_normalisee_quel_que_soit_le_libelle_source,
     forall(member(N-Forme, ["11H(VEDASTUS)"-"WAAST", "11H(VEDASTUS)"-"waast", "11H(VEDASTUS)"-"  Waast ",
                             "71C1311"-"Chemin   de  Moriah", "71C13"-"Cycle d\x2019\Abraham",
                             "71C1311"-"Le Chemin de Moriah", "11H(VEDASTUS)"-"Waast."]))) :-
    ligne_nouvelle(N, Forme, L), ajouter_a_la_fixture([L], F), refus(F).

test(doublon_de_forme_identique_avec_un_autre_libelle_source) :-
    ligne_nouvelle("11H(VEDASTUS)", "Waast", L), ajouter_a_la_fixture([L], F), refus(F).

% négatif : même forme normalisée sur une autre notation, ou même notation avec une forme qui ne diffère que par un accent
% (les accents ne sont pas repliés) : deux variantes distinctes, acceptées
test(des_formes_ou_des_notations_distinctes_ne_sont_pas_des_doublons,
     forall(member(N-Forme-Notations, ["94O21"-"WAAST"-['11H(VEDASTUS)', '94O21'], "71C131"-"Akeda"-['71C131']]))) :-
    ligne_nouvelle(N, Forme, L), ajouter_a_la_fixture([L], F), option_variantes(F, O),
    essai([O], Res, Dir), assertion(Res == succes),
    designer_sur(Dir, fr, titre, Forme, d(_, Ns, _, _, _)), assertion(Ns == Notations).

% limite : le doublon porte sur deux lignes ignorées (notation absente de L1) : erreur quand même
test(doublon_entre_deux_lignes_ignorees) :-
    ligne_nouvelle("11H(ZORG)", "Zorglub", L1), ligne_nouvelle("11H(ZORG)", "ZORGLUB", L2),
    ajouter_a_la_fixture([L1, L2], F), refus(F).

% propriété générale, à graine : toute ligne redite avec un bruit de casse, d'espaces, de ponctuation ou d'apostrophe est
% un doublon
test(un_doublon_bruite_au_hasard_est_toujours_refuse) :-
    initialiser_graine(doublon),
    variantes_fixture(Rows),
    findall(N-Ch,
            ( between(1, 40, _),
              random_member(row(_, N, fr, Forme), Rows),
              random_member(G, [majuscules, espaces, point, apostrophe]), bruit_(G, Forme, Ch),
              atom_string(N, NS), ligne_nouvelle(NS, Ch, L), ajouter_a_la_fixture([L], F),
              option_variantes(F, O), essai([O], Res, _), Res \= erreur(_) ),
            Acceptes),
    assertion(Acceptes == []).

% négatif du doublon : même notation et même forme dans une autre langue : deux variantes distinctes, acceptées
test(la_meme_forme_dans_une_autre_langue_n_est_pas_un_doublon) :-
    ligne_en("71C131", "en", "Akéda", L1),
    fixture('variantes.tsv', F0), lignes_tsv(F0, Ls0), append(Ls0, [L1], Ls), tsv_temporaire(Ls, F),
    option_variantes(F, O), essai([O], Res, Dir), assertion(Res == succes),
    designer_sur(Dir, en, titre, "Akéda", D), v(18, "Akéda", '71C131', en, P), attend_usage(D, '71C131', [P]).

test(une_ligne_vide_au_milieu_est_une_erreur) :- refus_mutation(ligne_vide_au_milieu).
test(une_ligne_vide_a_la_fin_est_une_erreur) :- refus_mutation(ligne_vide_a_la_fin).

test(un_fichier_reduit_a_l_en_tete_est_une_erreur) :- refus_mutation(en_tete_seul).

test(un_en_tete_seul_sans_fin_de_ligne_est_une_erreur) :-
    fixture('variantes.tsv', F0), lignes_tsv(F0, [H|_]),
    sous_espace(tete, D), directory_file_path(D, 'variantes.tsv', F), ecrire_texte(F, H), refus(F).

% § 3 ter : commit L1 inconnu. Le dossier des fixtures n'est pas la racine d'un dépôt git : sans commit_iconclass, le
% commit de L1 est inconnu (canal § 9). Contrôle : sans L1v, la même construction réussit.
test(commit_l1_inconnu_avec_l1v_est_une_erreur) :-
    fixture('iconclass-data', Ic), fixture('extrait_wikidata.jsonl', Ex),
    sous_espace(sans_commit_ok, T0),
    construire_table([sortie(T0), iconclass(Ic), extrait_l2(Ex)]),
    directory_file_path(T0, 'table_sujets.pl', Table0), assertion(exists_file(Table0)),
    fixture('variantes.tsv', F), option_variantes(F, O), sous_espace(sans_commit_ko, T1),
    catch(( construire_table([sortie(T1), iconclass(Ic), extrait_l2(Ex), O]) -> Res = succes ; Res = echec ),
          Err, Res = erreur(Err)),
    assertion(subsumes_term(erreur(_), Res)),
    directory_file_path(T1, 'table_sujets.pl', Table1), assertion(\+ exists_file(Table1)).

test(la_commande_refuse_un_commit_l1_inconnu_avec_le_code_2) :-
    option_cli_variantes(Opt), fixture('variantes.tsv', F),
    fixture('iconclass-data', Ic), fixture('extrait_wikidata.jsonl', Ex),
    sous_espace(cli_sc_ok, T0),
    lancer('construire_table.pl', ['--sortie', T0, '--iconclass', Ic, '--extrait-l2', Ex], E0, Err0),
    assertion(E0-Err0 = 0-_),
    sous_espace(cli_sc_ko, T1),
    lancer('construire_table.pl', ['--sortie', T1, '--iconclass', Ic, '--extrait-l2', Ex, Opt, F], E1, _),
    assertion(E1 == 2),
    directory_file_path(T1, 'table_sujets.pl', Table), assertion(\+ exists_file(Table)).

% H1 : la commande refuse (code 2, aucune table) une L1v d'une autre version ; précédé du cas accepté (code 0)
test(la_commande_refuse_une_autre_version_avec_le_code_2) :-
    option_cli_variantes(Opt), fixture('variantes.tsv', F0),
    sous_espace(cli_ok, T1), args_construction(T1, A1), append(A1, [Opt, F0], Args1),
    lancer('construire_table.pl', Args1, E1, Err1), assertion(E1-Err1 = 0-_),
    lignes_tsv(F0, L0), toute_en_autre_version(L0, L), tsv_temporaire(L, F),
    sous_espace(cli_ko, T2), args_construction(T2, A2), append(A2, [Opt, F], Args2),
    lancer('construire_table.pl', Args2, E2, _), assertion(E2 == 2),
    directory_file_path(T2, 'table_sujets.pl', Table), assertion(\+ exists_file(Table)).

:- end_tests(l1v_erreurs).

% ==================================================================================================================
% GÉNÉRATIF : différentiel avant / après (§ 4), bruit de normalisation, presque-variantes

graine(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A)
    ->  (   atom_number(A, G0), integer(G0) -> G = G0 ; throw(error(domain_error(graine_entiere, A), _)) )
    ;   G = 20261222
    ).
initialiser_graine(Nom) :-
    graine(G), set_random(seed(G)),
    format(user_error, "~w : graine ~w (OEDIPAMAAS_GRAINE pour la changer)~n", [Nom, G]).

% base(Forme, Collision) : Collision = true quand L1v ajoute par construction une notation à une forme déjà désignée
% (variante égale à un libellé entier ou à la clé d'un personnage d'une autre notation)
base(F, false) :- variantes_fixture(Rows), member(row(_, _, _, F), Rows), \+ base_en_collision(F).
base(F, true) :- base_en_collision(F).
base(F, false) :-
    member(F, ["Le Sacrifice d'Isaac", "Maurice", "Jerome", "Roch", "Orphée et Eurydice", "Binding of Isaac",
               "Cato the Elder", "Saint-Maurice", "Sans titre", "la vie de Jacob"]).

base_en_collision(F) :- member(F, ["Caton l'Ancien", "le suicide de Caton", "Jérôme"]).

decoration("", "").
decoration("Le ", "").
decoration("", ".").
decoration("", ", vers 1603").
decoration("", " (Gn 22)").
decoration("", " (Gn 99)").
decoration("", " by Rubens").
decoration("", " by Rubens (Gn 22)").
decoration("", " à Rome (Genèse 22)").
decoration("Saint ", "").
decoration("", " endormi").
decoration("Photographie de ", "").

cas_aleatoire(c(L, Sorte, Chaine, Collision), Bases, Decos) :-
    random_member(F-Collision, Bases), random_member(Pre-Suf, Decos),
    atomics_to_string([Pre, F, Suf], C0),
    ( maybe(0.2) -> string_upper(C0, Chaine) ; Chaine = C0 ),
    random_member(L, [fr, fr, en, aucune]), random_member(Sorte, [titre, titre_texte, sujet]).

resoudre(Nom, Cas, Ds) :-
    table(Nom, T), charger_table(T),
    maplist([c(L, So, Ch, _), D]>>( once(designer(L, So, Ch, D0)), d_de(D0, D) ), Cas, Ds).

fondement_contient(F, reference(_)) :- member(reference(_), F), !.
fondement_contient(F, X) :- memberchk(X, F).

ajouts_de_variantes_seulement(P0, P, Ns) :-
    subset(P0, P), source_variante(S),
    forall(( member(E, P), \+ memberchk(E, P0) ), ( E = e(S, _, _, _, N), memberchk(N, Ns) )).

% transition(+Collision, +Avant, +Apres) : les seuls changements admis (§ 4 v0.3, avec le § 3 ter). La forme et les règles de
% normalisation ne changent jamais. Collision : voir base/2 (garde de plus, propre au générateur).
transition(_, D, D) :- !.
% ajout d'une provenance iconclass_variante sans autre changement ; jamais sur une désignation de l'étape 2 (§ 3 ter)
transition(_, d(S, Ns, P0, F, R), d(S, Ns, P, F, R)) :- \+ de_l_etape_2(S), ajouts_de_variantes_seulement(P0, P, Ns), !.
% non_resolu -> désigné ou ambigu
transition(_, d(non_resolu, [], [], F, R), d(S, _, P, F, R)) :- !,
    ( usage(S) -> true ; S = ambigu(_, [usage_conventionnel]) ),
    source_variante(Src), forall(member(E, P), E = e(Src, _, _, _, _)).
% declare -> ambigu par conflit D4/D17 dû à L1v
transition(_, d(declare(_), Ns0, P0, F, R), d(ambigu(Ns, Fond), Ns, P, F, R)) :- !,
    fondement_contient(Fond, reference(_)), fondement_contient(Fond, usage_conventionnel),
    subset(Ns0, Ns), subset(P0, P),
    subtract(Ns, Ns0, Nouvelles), source_variante(Src),
    % § 3 quater : la seule référence déclarante du tirage est Gn 22
    once(( member(N, Nouvelles), \+ compatible_gn22(N), memberchk(e(Src, _, _, _, N), P) )).
% désigné -> ambigu, ou ambigu élargi, par l'union avec une variante d'une autre notation
transition(true, d(S0, Ns0, P0, F, R), d(ambigu(Ns, _), Ns, P, F, R)) :-
    S0 \== non_resolu, subset(Ns0, Ns), subset(P0, P),
    subtract(Ns, Ns0, Nouvelles), Nouvelles \== [], source_variante(Src),
    forall(member(N, Nouvelles), memberchk(e(Src, _, _, _, N), P)).

de_l_etape_2(S) :- nom_seul(S).
de_l_etape_2(ambigu(_, [designation_partielle(nom_seul)])).

% provenance_coherente(+Langue, +D, +Rows) : chaque entrée de variante est la ligne du TSV qu'elle nomme, de la langue admise
provenance_coherente(L, d(_, Ns, P, _, _), Rows) :-
    source_variante(S),
    forall(member(e(S, I, La, Forme, N), P),
           ( memberchk(row(I, N, La, Forme), Rows), memberchk(N, Ns), ( L == aucune -> true ; L == La ) )).

:- begin_tests(l1v_generatif).

test(differentiel_seuls_les_changements_admis) :-
    initialiser_graine(differentiel),
    findall(F-C, base(F, C), Bases), findall(P-S, decoration(P, S), Decos),
    length(Cas, 3000), maplist({Bases, Decos}/[X]>>cas_aleatoire(X, Bases, Decos), Cas),
    resoudre(sans, Cas, Avant), resoudre(avec, Cas, Apres),
    findall(C-A-B,
            ( nth1(I, Cas, C), nth1(I, Avant, A), nth1(I, Apres, B), C = c(_, _, _, Col),
              \+ transition(Col, A, B) ),
            Interdits0),
    exemples(Interdits0, Interdits), assertion(Interdits == []),
    variantes_fixture(Rows),
    findall(C-B, ( nth1(I, Cas, C), nth1(I, Apres, B), C = c(L, _, _, _), \+ provenance_coherente(L, B, Rows) ), Faux0),
    exemples(Faux0, Faux), assertion(Faux == []),
    % jamais de montée vers declare
    findall(C, ( nth1(I, Cas, C), nth1(I, Apres, d(declare(_), _, _, _, _)), nth1(I, Avant, d(S0, _, _, _, _)), S0 \= declare(_) ), Montees),
    assertion(Montees == []),
    % le tirage exerce la règle : des formes non résolues deviennent désignées et des declare descendent
    aggregate_all(count, ( nth1(I, Avant, d(non_resolu, _, _, _, _)), nth1(I, Apres, d(S1, _, _, _, _)), S1 \== non_resolu ), Nouveaux),
    aggregate_all(count, ( nth1(I, Avant, d(declare(_), _, _, _, _)), nth1(I, Apres, d(ambigu(_, _), _, _, _, _)) ), Descentes),
    assertion(Nouveaux > 0), assertion(Descentes > 0).

test(le_bruit_de_normalisation_ne_change_pas_la_designation_d_une_variante) :-
    initialiser_graine(bruit),
    variantes_fixture(Rows), table(avec, T), charger_table(T), source_variante(Src),
    findall(I-Ch-Attendu-Obtenu,
            ( between(1, 600, _),
              random_member(row(I, N, La, Forme), Rows),
              bruit(Forme, Ch), random_member(L, [La, aucune]), random_member(So, [titre, titre_texte, sujet]),
              % la référence est la forme nue lue dans la MÊME langue de document (D2 : sans langue, une entrée par langue)
              (   once(designer(L, titre, Forme, D0)) -> d_de(D0, d(S0, Ns0, P0, _, _)), Attendu = S0-Ns0-P0
              ;   Attendu = echec_de_designer(Forme), P0 = [] ),
              (   once(designer(L, So, Ch, D1)) -> d_de(D1, d(S1, Ns1, P1, _, _)), Obtenu = S1-Ns1-P1
              ;   Obtenu = echec_de_designer(Ch), P1 = [] ),
              % § 3 ter : une ligne d'étape 2 ne porte pas sa provenance (la désignation est celle de la clé)
              (   Obtenu \== Attendu -> true ; \+ ligne_d_etape_2(I), \+ memberchk(e(Src, I, La, Forme, N), P1) ) ),
            Ecarts0),
    exemples(Ecarts0, Ecarts), assertion(Ecarts == []).

test(une_presque_variante_n_a_jamais_de_provenance_de_variante) :-
    initialiser_graine(presque),
    variantes_fixture(Rows), table(avec, T), charger_table(T), source_variante(Src),
    findall(L-Ch-S,
            ( between(1, 600, _),
              random_member(row(_, _, La, Forme), Rows),
              presque(La, Forme, L, Ch),
              (   once(designer(L, titre, Ch, D0))
              ->  d_de(D0, d(S, _, P, _, _)), memberchk(e(Src, _, _, _, _), P)
              ;   S = echec_de_designer ) ),
            Trop0),
    exemples(Trop0, Trop), assertion(Trop == []).

% § 3 ter, propriété générale : une variante égale à une forme déjà désignée, sur une notation tirée au hasard.
% pool(Chaine, Etape, Notation) : ce que la forme désigne SANS L1v, écrit à la main d'après les fixtures et le canal § 4,
% § 7 ter (vérifié en prémisse sur la table sans L1v).
pool("Vedastus", etape_2, '11H(VEDASTUS)').
pool("Saint Vedastus", etape_2, '11H(VEDASTUS)').
pool("Saint Jérôme", etape_2, '11H(JEROME)').
pool("Maurice", etape_2, '11H(MAURICE)').
pool("Orphée et Eurydice", libelle, '94O21').
pool("La vie d'Isaac", libelle, '71C2').
pool("Abraham et Isaac en route vers Moriah", libelle, '71C1311').
pool("Le Sacrifice d'Isaac par Abraham", prefixe_de_titre, '71C131').
pool("La vie de Jacob par Rubens", prefixe_de_titre, '71C3').
pool("Orphée et Eurydice à Rome", prefixe_de_titre, '94O21').

notations_fixture(['11H(VEDASTUS)', '11H(MAURICE)', '11H(JEROME)', '11H(ROCH)', '71C13', '71C131', '71C1311', '71C2',
                   '71C3', '94O21', '98B(CATO)4', '98B(CATO)12', '98B(CATO)13', '98B(CATO)14', '98B(HIERONYMUS)1']).

statut_de_l_etape(etape_2, S) :- nom_seul(S).
statut_de_l_etape(libelle, S) :- usage(S).
statut_de_l_etape(prefixe_de_titre, S) :- prefixe(S).

% une moitié des tirages sur la notation déjà désignée, l'autre sur une notation quelconque
tirage(Ch-N) :- pool(Ch, _, Nd), notations_fixture(Ns), ( maybe(0.5) -> N = Nd ; random_member(N, Ns) ).

% conforme(+Etape, +NotationDesignee, +NotationVariante, +Avant, +Apres, +EntreeVariante)
conforme(Etape, N, N, D0, D, PV) :- !,
    D0 = d(S0, Ns0, P0, F, R),
    (   Etape == etape_2 -> D == D0
    ;   Etape == libelle -> sort([PV|P0], P1), D == d(S0, Ns0, P1, F, R)
    ;   D = d(S0, Ns0, P, F, R), subset(P0, P), forall(( member(E, P), \+ memberchk(E, P0) ), E == PV)
    ).
conforme(Etape, Nd, N, d(_, _, P0, F, R), d(S, Ns, P, F, R), PV) :-
    sort([Nd, N], Ns), S = ambigu(Ns, Fond), sort([PV|P0], P),
    ( Etape == libelle -> Fond == [usage_conventionnel] ; true ).

ecarts_d_un_tirage(Ecarts) :-
    findall(X, tirage(X), Tirages),
    findall(L, ( member(Ch-N, Tirages), ligne_en(N, "fr", Ch, L) ), Lignes),
    fixture('variantes.tsv', F0), lignes_tsv(F0, [H|_]), tsv_temporaire([H|Lignes], F),
    option_variantes(F, O), sous_espace(montee, Dir), construire([O], Dir),
    findall(Ch-N-L-So-D0-D,
            ( nth1(K, Tirages, Ch-N), I is K + 1, pool(Ch, Etape, Nd),
              random_member(L, [fr, aucune]), random_member(So, [titre, titre_texte, sujet]),
              sans(L, So, Ch, D0), D0 = d(S0, Ns0, _, _, _),
              statut_de_l_etape(Etape, Premisse), assertion(S0 == Premisse), assertion(Ns0 == [Nd]),
              v(I, Ch, N, fr, PV),
              ( designer_sur(Dir, L, So, Ch, D0b) -> D = D0b ; D = echec_de_designer ),
              \+ conforme(Etape, Nd, N, D0, D, PV) ),
            Ecarts).

test(une_variante_egale_a_une_forme_designee_ne_fait_jamais_monter_le_statut) :-
    initialiser_graine(montee),
    findall(E, ( between(1, 15, _), ecarts_d_un_tirage(Es), member(E, Es) ), Ecarts0),
    exemples(Ecarts0, Ecarts), assertion(Ecarts == []).

% § 3 quater, option b : le statut ne dépend que de l'ensemble des notations.
% sans_v(Forme, B) : les notations que la forme désigne SANS L1v (L1 étendu), écrites à la main d'après les fixtures. Aucune
% de ces formes ne porte de complément : la confrontation n'a qu'un segment.
sans_v("Zorgus", []).
sans_v("Zorvan", []).
sans_v("Le sacrifice d'Isaac", ['71C131', '94O23']).
sans_v("Orphée et Eurydice", ['94O21']).
sans_v("La vie d'Isaac", ['71C2']).
sans_v("Abraham et Isaac en route vers Moriah", ['71C1311']).
sans_v("Maurice", ['11H(MAURICE)']).
sans_v("Vedastus", ['11H(VEDASTUS)']).

% tire(-Forme, -NotationsNouvelles, -NotationsDejaDesignees)
tire(Ch, New, Deja) :-
    sans_v(Ch, B), notations_fixture(Toutes0), sort(['94O23'|Toutes0], Toutes),
    subtract(Toutes, B, Hors),
    % les compatibles sont tirées plus souvent : sinon la branche « toutes compatibles » ne serait presque jamais exercée
    ( maybe(0.3) -> include(compatible_gn22, Hors, Vivier) ; Vivier = Hors ),
    random_between(0, 3, K0), length(Vivier, LV), K is min(K0, LV),
    random_permutation(Vivier, Mel), length(New0, K), append(New0, _, Mel), sort(New0, New),
    include([_]>>maybe(0.5), B, Deja).

table_de_tirages(Lignes0, Dir) :-
    random_permutation(Lignes0, Lignes1),
    ( Lignes1 == [] -> Specs = ["94O21"-"fr"-"Remplissage"] ; Specs = Lignes1 ),      % une ressource vide est une erreur
    maplist([N-La-F, L]>>ligne_en(N, La, F, L), Specs, Ls),
    fixture('variantes.tsv', F0), lignes_tsv(F0, [H|_]), tsv_temporaire([H|Ls], Fichier),
    option_variantes(Fichier, O), iconclass_etendu(Ic), sous_espace(ensemble, Dir), construire([iconclass(Ic), O], Dir).

lignes_des_tirages(Tirages, Avec_deja, Lignes) :-
    findall(NS-"fr"-Ch,
            ( member(t(Ch, New, Deja), Tirages),
              ( Avec_deja == true -> append(New, Deja, Ns) ; Ns = New ),
              member(N, Ns), atom_string(N, NS) ),
            Lignes).

sans_numero(e(S, _, La, Lib, N), e(S, La, Lib, N)).

% attendu(+NouvellesNotations, +AvecReference, +SansL1v, +AvecL1v, -Branche) : réussit si la sortie est conforme
attendu([], _, d(S, Ns, _, F, R), d(S, Ns, _, F, R), aucune_nouvelle).
attendu(New, false, d(S0, Ns0, _, F, R), d(S, Ns, _, F, R), sans_reference) :- New \== [],
    ord_union(Ns0, New, U), Ns == U,
    (   U = [_] -> Ns0 == [], usage(S) ; S = ambigu(U, Fond), memberchk(usage_conventionnel, Fond) ),
    S \== S0.
attendu(New, true, d(declare(Ref), Ns0, _, F, R), d(S, Ns, _, F, R), Branche) :- New \== [],
    (   forall(member(N, New), compatible_gn22(N))
    ->  S = declare(Ref), Ns = Ns0, Branche = toutes_compatibles
    ;   Branche = une_incompatible
    ).
attendu(New, true, d(ambigu(_, _), Ns0, _, F, R), d(S, Ns, _, F, R), deja_ambigu) :- New \== [],
    ord_union(Ns0, New, U), Ns == U, S = ambigu(U, Fond), memberchk(reference(_), Fond).

% branche « une incompatible » : l'union est celle de la référence, des désignations sans L1v et des variantes
conforme_ensemble(Ch, Suffixe, B, New, D0, D, Branche) :-
    ( Suffixe == "" -> Ref = false ; Ref = true ),
    attendu(New, Ref, D0, D, Branche0),
    (   Branche0 == une_incompatible
    ->  ord_union(['71C131'], B, U0), ord_union(U0, New, U),
        D = d(ambigu(U, Fond), U, _, _, _), memberchk(reference(_), Fond), memberchk(usage_conventionnel, Fond)
    ;   true ),
    Branche = Branche0-Ch.

ecarts_d_un_ensemble(Ecarts, Branches) :-
    findall(t(Ch, New, Deja), ( sans_v(Ch, _), once(tire(Ch, New, Deja)) ), Tirages),
    lignes_des_tirages(Tirages, false, L1), lignes_des_tirages(Tirages, true, L2),
    table_de_tirages(L1, T1), table_de_tirages(L2, T2), table(etendu_sans_v, T0),
    findall(c(L, So, Chaine, Ch, Suf),
            ( member(t(Ch, _, _), Tirages), member(Suf, ["", " (Gn 22)", " by Rubens (Gn 22)"]),
              string_concat(Ch, Suf, Chaine),
              random_member(L, [fr, aucune]), random_member(So, [titre, titre_texte, sujet]) ),
            Cas),
    findall(x(C, D0, D1, D2),
            ( member(C, Cas), C = c(L, So, Chaine, _, _),
              designer_sur(T0, L, So, Chaine, D0), designer_sur(T1, L, So, Chaine, D1),
              designer_sur(T2, L, So, Chaine, D2) ),
            Xs),
    length(Cas, NC), length(Xs, NX), assertion(NC == NX),
    % (1) ajouter des variantes sur des notations déjà désignées ne change rien, sinon la provenance
    findall(C-D1-D2,
            ( member(x(C, _, D1, D2), Xs),
              D1 = d(S1, Ns1, P1, F1, R1), D2 = d(S2, Ns2, P2, F2, R2),
              \+ ( S1-Ns1-F1-R1 == S2-Ns2-F2-R2,
                   maplist(sans_numero, P1, Q1), maplist(sans_numero, P2, Q2), subset(Q1, Q2) ) ),
            E1),
    % (2) la sortie est celle que les ensembles de notations prévoient
    findall(Verdict,
            ( member(x(c(_, _, _, Ch, Suf), D0, D1, _), Xs), memberchk(t(Ch, New, _), Tirages), sans_v(Ch, B),
              (   conforme_ensemble(Ch, Suf, B, New, D0, D1, Br) -> Verdict = ok(Br)
              ;   Verdict = non(Ch, Suf, New, D0, D1) ) ),
            Vs),
    findall(non(A, Bb, Cc, Dd, Ee), member(non(A, Bb, Cc, Dd, Ee), Vs), E2),
    append(E1, E2, Ecarts),
    findall(Bn, member(ok(Bn-_), Vs), Branches).

test(le_statut_ne_depend_que_de_l_ensemble_des_notations) :-
    initialiser_graine(ensemble),
    findall(Es-Bs, ( between(1, 15, _), ecarts_d_un_ensemble(Es, Bs) ), Rs),
    pairs_keys_values(Rs, Ess, Bss), append(Ess, Ecarts0), append(Bss, Branches),
    exemples(Ecarts0, Ecarts), assertion(Ecarts == []),
    % le tirage exerce chaque branche de la règle
    (   Ecarts0 == []
    ->  forall(member(Br, [aucune_nouvelle, sans_reference, toutes_compatibles, une_incompatible, deja_ambigu]),
               assertion(memberchk(Br, Branches)))
    ;   true ).

:- end_tests(l1v_generatif).

% compatible avec Gn 22 (canal D4) : 71C131, ses ancêtres et ses descendants, parmi les notations des fixtures
compatible_gn22(N) :- memberchk(N, ['71C13', '71C131', '71C1311']).

% au plus trois exemples (les plus courts d'abord) : la trace d'un échec reste lisible
exemples(L0, L) :-
    length(L0, N), ( N > 0 -> format(user_error, "~d écarts~n", [N]) ; true ),
    map_list_to_pairs([X, K]>>( term_to_atom(X, A), atom_length(A, K) ), L0, Ps0), keysort(Ps0, Ps), pairs_values(Ps, Vs),
    ( length(L, 3), append(L, _, Vs) -> true ; L = Vs ).

a_un_article(F) :-
    string_lower(F, B), member(A, ["le ", "la ", "les ", "l'", "the "]), sub_string(B, 0, _, _, A), !.

bruit(F, Ch) :-
    random_member(G, [identite, majuscules, espaces, point, exclamation, date, date_parentheses, article, apostrophe]),
    bruit_(G, F, Ch).
bruit_(identite, F, F).
bruit_(majuscules, F, C) :- string_upper(F, C).
bruit_(espaces, F, C) :- split_string(F, " ", "", Ps), atomics_to_string(Ps, "   ", M), atomics_to_string(["  ", M, "  "], C).
bruit_(point, F, C) :- string_concat(F, ".", C).
bruit_(exclamation, F, C) :- string_concat(F, " !", C).
bruit_(date, F, C) :- random_between(1400, 1900, A), format(string(C), "~s, vers ~d", [F, A]).
bruit_(date_parentheses, F, C) :- random_between(1400, 1900, A), format(string(C), "~s (~d)", [F, A]).
bruit_(article, F, C) :- ( a_un_article(F) -> C = F ; random_member(A, ["Le ", "La ", "Les ", "L'"]), string_concat(A, F, C) ).
bruit_(apostrophe, F, C) :- atomic_list_concat(Ps, '\'', F), atomic_list_concat(Ps, '\x2019\', A), atom_string(A, C).

% presque(+LangueVariante, +Forme, -LangueDocument, -Chaine) : une forme qui n'égale aucune variante de la langue du document
presque(La, F, La, C) :-
    random_member(P-S, [""-" endormi", ""-"s", "Portrait de "-"", "Saint "-"", "Saint-"-"", ""-" by Rubens",
                        ""-" à Rome", "x"-""]),
    atomics_to_string([P, F, S], C).
presque(La, F, Autre, F) :- ( La == fr -> Autre = en ; Autre = fr ).
