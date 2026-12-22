/*  Tests de spécification de L1v, les variantes de nom attestées par Iconclass dans le canal des sujets.

    SPÉCIFICATION : SPEC_CORRECTION_L1V.md, version 0.2 (22/12), SHA-256
    bd57dcc9bf6ba1b756d5050f170b69ef26f9b566d574d1b2973c3e501835062e (données, hors dépôt :
    /home/user/donnees/etudes/desig_parentheses_2212/), avec docs/CANAL_SUJETS.md (§ 4, § 5, § 7 ter, D1 à D17). Les « § »
    ci-dessous renvoient à SPEC_CORRECTION_L1V sauf mention « canal ». Les valeurs attendues viennent de ces textes et des
    fixtures écrites à la main, jamais de la sortie du canal. Écrits sans lire l'implémentation de L1v.

    HYPOTHÈSES D'INTERFACE. L'intégrateur les ajuste au besoin dans la section « interface supposée », sans changer les
    attendus.
      H1  construire_table/1 reçoit l'option variantes(Fichier) ; la commande construire_table.pl, l'option --variantes FICHIER.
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

option_variantes(F, variantes(F)).                                   % H1
option_cli_variantes('--variantes').                                 % H1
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

% construire(+OptionsEnPlus, +Dossier)
construire(Plus, Dir) :-
    options_de_base(Dir, Base), append(Base, Plus, Opts),
    construire_table(Opts).

% table(+Nom, -Dossier) : `sans` (sans l'option) ou `avec` (la fixture variantes.tsv) ; construite au premier appel
table(Nom, Dir) :- table_cache(Nom, Dir), !.
table(Nom, Dir) :-
    sous_espace(Nom, Dir),
    options_de_table(Nom, Plus),
    construire(Plus, Dir),
    assertz(table_cache(Nom, Dir)).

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

% chaque ligne de la ressource est désignable et identifiée (sinon le test précédent serait vide)
test(chaque_ligne_du_tsv_designe_sa_notation) :-
    variantes_fixture(Rows), table(avec, T), source_variante(Src),
    findall(I-Forme,
            ( member(row(I, N, La, Forme), Rows),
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

% § 3 bis (union) appliqué à une forme qui est aussi la clé d'un personnage. Point à confirmer : canal D1 écarte
% « toute autre notation qui porterait le même libellé » ; § 3 bis dit « toutes les notations ».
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

:- end_tests(l1v_reference).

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

% canal § 5 et L1v § 3 (« étape 2 inchangée ») : une variante de la même notation ne fait pas monter nom_seul
test(un_nom_seul_reste_nom_seul_quand_une_variante_de_la_meme_notation_l_egale) :-
    sans(fr, "Vedastus", d(S0, Ns0, P0, _, _)),
    avec(fr, "Vedastus", d(S, Ns, P, _, _)),
    nom_seul(NS), assertion(S0 == NS), assertion(S == S0), assertion(Ns == Ns0),
    assertion(subset(P0, P)),
    source_variante(Src),
    forall(( member(E, P), \+ memberchk(E, P0) ), assertion(E = e(Src, 15, fr, "Vedastus", '11H(VEDASTUS)'))).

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

% § 2 : « classe (V seulement) ». Le texte ne dit pas si une autre classe est une erreur ou une ligne écartée : les deux
% sont admis, mais la forme ne doit jamais désigner.
test(une_classe_autre_que_v_ne_designe_jamais) :-
    ligne_nouvelle("11H(VEDASTUS)", "Arrasien", L0), remplacer_champ(5, "E", L0, L1),
    fixture('variantes.tsv', F0), lignes_tsv(F0, Ls0), append(Ls0, [L1], Ls), tsv_temporaire(Ls, F),
    option_variantes(F, O), essai([O], Res, Dir),
    (   Res = erreur(_) -> true
    ;   assertion(Res == succes), designer_sur(Dir, fr, titre, "Arrasien", D), attend_non_resolu(D)
    ).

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

% transition(+Collision, +Avant, +Apres) : les seuls changements admis (§ 4 ; § 3 bis pour les collisions)
transition(_, D, D) :- !.
transition(_, d(S, Ns, P0, F, R), d(S, Ns, P, F, R)) :- ajouts_de_variantes_seulement(P0, P, Ns), !.
transition(_, d(ambigu(Ns, F0), Ns, P0, F, R), d(ambigu(Ns, F1), Ns, P, F, R)) :-
    subset(F0, F1), ajouts_de_variantes_seulement(P0, P, Ns), !.
transition(_, d(non_resolu, [], [], F, R), d(S, _, P, F, R)) :- !,
    ( usage(S) -> true ; S = ambigu(_, [usage_conventionnel]) ),
    source_variante(Src), forall(member(E, P), E = e(Src, _, _, _, _)).
transition(_, d(declare(_), Ns0, _, F, R), d(ambigu(Ns, Fond), Ns, _, F, R)) :-
    fondement_contient(Fond, reference(_)), fondement_contient(Fond, usage_conventionnel), subset(Ns0, Ns), !.
transition(true, d(S0, Ns0, _, F, R), d(ambigu(Ns, _), Ns, _, F, R)) :- S0 \= declare(_), subset(Ns0, Ns).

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
              once(designer(L, titre, Forme, D0)), d_de(D0, d(S0, Ns0, P0, _, _)), Attendu = S0-Ns0-P0,
              once(designer(L, So, Ch, D1)), d_de(D1, d(S1, Ns1, P1, _, _)), Obtenu = S1-Ns1-P1,
              (   Obtenu \== Attendu -> true ; \+ memberchk(e(Src, I, La, Forme, N), P1) ) ),
            Ecarts0),
    exemples(Ecarts0, Ecarts), assertion(Ecarts == []).

test(une_presque_variante_n_a_jamais_de_provenance_de_variante) :-
    initialiser_graine(presque),
    variantes_fixture(Rows), table(avec, T), charger_table(T), source_variante(Src),
    findall(L-Ch-S,
            ( between(1, 600, _),
              random_member(row(_, _, La, Forme), Rows),
              presque(La, Forme, L, Ch),
              once(designer(L, titre, Ch, D0)), d_de(D0, d(S, _, P, _, _)),
              memberchk(e(Src, _, _, _, _), P) ),
            Trop0),
    exemples(Trop0, Trop), assertion(Trop == []).

:- end_tests(l1v_generatif).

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
