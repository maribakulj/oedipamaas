/*  TESTS DE MISE EN ŒUVRE du canal A⁻ des sujets déclarés (docs/CANAL_SUJETS.md ; oedipamaas/sujets/), écrits par l'ingénieur qui l'a
    implémenté, sur des données SYNTHÉTIQUES (un mini dépôt iconclass-data écrit ici, un extrait Wikidata et un registre de défauts
    synthétiques). Ils ne remplacent pas les tests de spécification, écrits par un autre ingénieur.

    Groupes : normalisation (S3 : chaque règle, un exemple et un contre-exemple) ; references (la table déclarée) ;
    construction (la table, son manifeste, ses refus) ; designation (S2 : les statuts) ; validateur (S2, S4 : le schéma fermé) ;
    commande (S4 : sortie, déterminisme, entrée fautive, table vide ou permutée) ; separation (S1) ; correspondances (S5).
    Un seul test lit le vrai iconclass-data (groupe construction_reelle), s'il est présent.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(prolog_xref)).
:- use_module('../../oedipamaas/sujets/commun').
:- use_module('../../oedipamaas/sujets/references').
:- use_module('../../oedipamaas/sujets/references_declarees').
:- use_module('../../oedipamaas/sujets/normalisation_declaree').
:- use_module('../../oedipamaas/sujets/construction_table').
:- use_module('../../oedipamaas/sujets/table_sujets_lecture').
:- use_module('../../oedipamaas/sujets/designation').
:- use_module('../../oedipamaas/sujets/schema_sujets').
:- use_module('../../oedipamaas/sujets/entree_sujets').
:- use_module('../../oedipamaas/sujets/canal_sujets').
:- use_module('../../oedipamaas/sujets/calcul_correspondances').
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
script(Nom, S) :- racine(R), atomic_list_concat([R, '/oedipamaas/sujets/', Nom], S).

% --- les données synthétiques ------------------------------------------------------------------------------------------------------------

% libelles_synthetiques : Fichier-Lignes ; (notation, libellé anglais, libellé français)
lib(Fichier, N, En, Fr) :- lib_(Fichier, N, En, Fr).
lib_(f_5678, '71C13', "the story of Abraham (part III)", "l'histoire d'Abraham (partie III)").
lib_(f_5678, '71C131', "the sacrifice of Isaac (Genesis 22)", "le sacrifice d'Isaac (Genèse 22)").
lib_(f_5678, '71C1311', "Abraham with Isaac, an ass and the servants on their way to Moriah", "Abraham avec Isaac, un âne et les serviteurs en route vers Moriah").
lib_(f_5678, '71C132', "Abraham sends Hagar away (Genesis 21:9-14)", "Abraham renvoie Agar (Genèse 21:9-14)").
lib_(f_5678, '71E1', "Moses saved from the water (Exodus 2:1-10)", "Moïse sauvé des eaux (Exode 2:1-10)").
lib_(f_5678, '71E2', "the burning bush (Exodus 3:1-6)", "le buisson ardent (Exode 3:1-6)").
lib_(f_5678, '73C7711', "beatitudes of the sermon on the mount as series (Matthew 5:3-12)", "les béatitudes du sermon sur la montagne (Matthieu 5:3-12)").
lib_(f_5678, '73C7431', "doctrine of Christ on adultery (Matthew 5:28)", "doctrine de Jésus-Christ sur l'adultère (Matthieu 5:28)").
lib_(f_5678, '73A(...)', "series of scenes (with NAME)", "série de scènes (avec NOM)").
lib_(f_5678, '83(OVID, Metamorphoses X:1-85)', "Orpheus and Eurydice", "Orphée et Eurydice").
lib_(f_5678, '71U1', "Judith and Holofernes", "Judith et Holopherne").
lib_(f_5678, '71F2', "a saint's day", "").
lib_(f_9, '94O21', "Orpheus and Eurydice", "Orphée et Eurydice").
lib_(f_9, '94O213', "Orpheus mourning Eurydice", "Orphée pleurant Eurydice").
lib_(f_9, '92I7118', "attributes of Medusa", "attributs de Méduse").
lib_(f_9, '97A2', "Attis changed into a pine-tree (Ovid, Metamorphoses X 104)", "Attis changé en pin (Ovide, Métamorphoses X 104)").
lib_(f_9, '97A3', "Cyparissus changed into a cypress (Ovid, Metamorphoses X 106)", "Cyparissus changé en cyprès (Ovide, Métamorphoses X 106)").
lib_(f_9, '94H213', "Laocoon and his twin sons are strangled by two serpents", "Laocoon et ses deux fils sont étouffés par deux serpents").

lib_(f_01, '11H(JEROME)', "the monk and hermit Jerome (Hieronymus); possible attributes: book, lion", "le moine et ermite Jérôme (Hieronymus) ; attributs possibles : livre, lion").
lib_(f_01, '11H(JEROME)12', "St. Jerome as Doctor of the Latin Church in his study", "Saint Jérôme comme docteur de l'Église latine dans son étude").
lib_(f_01, '11H(JOHN)', "the apostle John the Evangelist", "l'apôtre Jean l'Évangéliste").
lib_(f_01, '11H(...)', "male saints (with NAME)", "saints (avec NOM)").
lib_(f_01, '11HH(MARY MAGDALENE)', "the penitent Mary Magdalene", "Marie-Madeleine pénitente").
lib_(f_23, '25F23', "beasts of prey", "bêtes de proie").
lib_(f_23, '41A1', "house", "maison").

fichier_de(f_5678, '5_6_7_8').
fichier_de(f_9, '9').
fichier_de(f_01, '0_1').
fichier_de(f_23, '2_3').

ecrire_iconclass(Dir) :-
    forall(member(L, [fr, en]),
           ( atomic_list_concat([Dir, '/txt/', L], D), make_directory_path(D),
             forall(member(F, [f_5678, f_9, f_01, f_23]),
                    ( fichier_de(F, Suffixe), atomic_list_concat([D, '/txt_', L, '_', Suffixe, '.txt'], Fich),
                      setup_call_cleanup(open(Fich, write, O, [encoding(utf8)]),
                          ( ( F == f_5678 -> format(O, "# commentaire~n~n", []) ; true ),
                            forall(( lib(F, N, En, Fr), ( L == en -> T = En ; T = Fr ) ), format(O, "~w|~w~n", [N, T]))),
                          close(O)) )),
             atomic_list_concat([D, '/txt_', L, '_keys.txt'], K),
             setup_call_cleanup(open(K, write, O2, [encoding(utf8)]), format(O2, "7k1|Holy Trinity~n", []), close(O2)) )).

extrait_synthetique([
  l2("Q900001", "71C131", "fr", "Sacrifice d’Isaac", "label"),
  l2("Q900001", "71C131", "fr", "Le Sacrifice d'Abraham", "alias"),
  l2("Q900001", "71C131", "en", "Binding of Isaac", "label"),
  l2("Q900002", "11H(JEROME)", "fr", "Jérôme de Stridon", "label"),
  l2("Q900002", "11H(JEROME)", "fr", "saint Jérôme", "alias"),
  l2("Q900002", "11H(JEROME)", "en", "Jerome", "label"),
  l2("Q900003", "94O21", "fr", "Orphée et Eurydice", "label"),
  l2("Q900004", "94O213", "fr", "Orphée et Eurydice", "alias"),
  l2("Q900005", "94H213", "fr", "Laocoon", "label"),
  l2("Q900006", "71U1", "fr", "Judith", "label"),
  l2("Q900007", "25F23", "fr", "lion", "label"),
  l2("Q900008", "71C131", "de", "Opferung Isaaks", "label"),
  l2("Q900009", "71ZZZ9", "fr", "notation inconnue", "label")]).

ecrire_extrait(Fichier) :-
    extrait_synthetique(Ls),
    setup_call_cleanup(open(Fichier, write, O, [encoding(utf8)]),
        forall(member(l2(Q, N, La, Lib, T), Ls),
               ( json_en_chaine(obj([qid-Q, notation-N, langue-La, libelle-Lib, type-T]), S), format(O, "~s~n", [S]))),
        close(O)).

ecrire_defauts(Fichier) :-
    setup_call_cleanup(open(Fichier, write, O, [encoding(utf8)]),
        ( format(O, ":- module(defauts_ressource, [version_registre/2, defaut_ressource/4]).~n", []),
          format(O, "version_registre('0.0.1', synthetique).~n", []),
          format(O, "defaut_ressource('94O213', fr, 'RES-S1', erreur_confirmee).~n", []),
          format(O, "defaut_ressource('T1', fr, 'RES-S2', erreur_confirmee).~n", [])),
        close(O)).

% un espace de travail temporaire ; la table construite dedans
nouveau_dossier(D) :- tmp_file(sujets_impl, D), make_directory_path(D).

options_de_construction(Racine, Sortie, [ sortie(Sortie), iconclass(Ic), extrait_l2(Ex), date_extrait('2026-12-20'),
                                         requete_extrait(Rq), defauts(Df), commit_iconclass('0123456789abcdef0123456789abcdef01234567') ]) :-
    atomic_list_concat([Racine, '/iconclass-data'], Ic),
    atomic_list_concat([Racine, '/extrait.jsonl'], Ex),
    atomic_list_concat([Racine, '/defauts.pl'], Df),
    atomic_list_concat([Racine, '/requete_extrait.rq'], Rq).

% le banc de travail : racine/{iconclass-data, extrait.jsonl, defauts.pl, table/}
etablir_banc(Racine, Table) :-
    nouveau_dossier(Racine),
    atomic_list_concat([Racine, '/iconclass-data'], Ic), make_directory_path(Ic), ecrire_iconclass(Ic),
    atomic_list_concat([Racine, '/extrait.jsonl'], Ex), ecrire_extrait(Ex),
    atomic_list_concat([Racine, '/defauts.pl'], Df), ecrire_defauts(Df),
    atomic_list_concat([Racine, '/requete_extrait.rq'], Rq), ecrire_lignes(Rq, ["SELECT synthetique"]),
    atomic_list_concat([Racine, '/table'], Table), make_directory_path(Table),
    options_de_construction(Racine, Table, Opts),
    construire_table(Opts).

lancer(Script, Args, Exit, Err) :-
    racine(R), script(Script, S),
    setup_call_cleanup(
        process_create(path(swipl), [S|Args], [stdout(null), stderr(pipe(E)), process(Pid), cwd(R), environment(['LC_ALL'='C.UTF-8', 'LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, St) ), close(E)),
    ( St = exit(Exit) -> true ; Exit = St ).

ecrire_lignes(Fichier, Lignes) :-
    setup_call_cleanup(open(Fichier, write, O, [encoding(utf8)]), forall(member(L, Lignes), format(O, "~s~n", [L])), close(O)).

lire_fichier(F, S) :- read_file_to_string(F, S, [encoding(utf8)]).
lignes_json(F, Ds) :- lire_jsonl(F, Ls), findall(D, member(ligne(_, D), Ls), Ds).

% ===============================================================================================================================
:- begin_tests(normalisation).

n(S, Forme) :- normaliser(S, norm(Forme, _, _, _)).
r(S, Regles) :- normaliser(S, norm(_, _, Regles, _)).

% règle 1
test(r1_casse_espaces_apostrophes) :- n("Le  Sacrifice d’Isaac", F), assertion(F == "sacrifice d'isaac").
test(r1_apostrophe_modificatrice) :- n("L’Annonciation", F), assertion(F == "annonciation"), n("Jacob ʼs", F2), assertion(F2 == "jacob 's").
test(r1_contre_exemple_accent_conserve) :- n("Moïse", F), assertion(F == "moïse"), assertion(F \== "moise").
test(r1_contre_exemple_accent_grave_non_apostrophe) :- n("d`Isaac", F), assertion(F == "d`isaac").
% règle 2
test(r2_article_le) :- n("Le Sacrifice d'Isaac", F), assertion(F == "sacrifice d'isaac").
test(r2_article_l_apostrophe) :- n("L'Annonciation", F), assertion(F == "annonciation").
test(r2_article_the) :- n("The Flood", F), assertion(F == "flood").
test(r2_article_la_les) :- n("La Cène", F1), n("Les Noces de Cana", F2), assertion(F1 == "cène"), assertion(F2 == "noces de cana").
test(r2_contre_exemple_pas_un_mot) :- n("Lazare", F1), n("Theodore", F2), assertion(F1 == "lazare"), assertion(F2 == "theodore").
test(r2_contre_exemple_article_seul) :- n("Les", F), assertion(F == "les").
test(r2_un_seul_article) :- n("Le La Fontaine", F), assertion(F == "la fontaine").
test(r2_contre_exemple_article_non_initial) :- n("Judith et le roi", F), assertion(F == "judith et le roi").
% règle 3
test(r3_date_vers) :- n("Judith, vers 1603", F), assertion(F == "judith").
test(r3_date_c) :- n("Judith, c. 1603", F), assertion(F == "judith").
test(r3_date_parentheses) :- n("Judith (1603)", F1), n("Judith (vers 1603)", F2), assertion(F1 == "judith"), assertion(F2 == "judith").
test(r3_ponctuation_finale) :- n("Judith et Holopherne.", F1), n("Judith ... ", F2), assertion(F1 == "judith et holopherne"), assertion(F2 == "judith").
test(r3_date_et_ponctuation) :- n("Judith, vers 1603.", F), assertion(F == "judith").
test(r3_contre_exemple_date_non_finale) :- n("Judith, 1603 av. J.-C.", F), assertion(F == "judith, 1603 av. j.-c").
test(r3_contre_exemple_deux_chiffres) :- n("Louis XIV (14)", F), assertion(F == "louis xiv (14)").
test(r3_contre_exemple_pas_de_separateur) :- n("Les 1001 nuits", F), assertion(F == "1001 nuits"), n("Judith 1603", F2), assertion(F2 == "judith 1603").
test(r3_contre_exemple_parenthese_non_date) :- n("Judith (Holopherne)", F), assertion(F == "judith (holopherne)").
% règle 4
test(r4_parenthese_de_reference) :-
    normaliser("Le Sacrifice d'Isaac (Gn 22)", norm(F, _, Rg, Refs)),
    assertion(F == "sacrifice d'isaac"), assertion(memberchk(reference_finale, Rg)),
    assertion(Refs = [ref(genesis, '22', '', _)]).
test(r4_reference_apres_date) :- n("Le Sacrifice d'Isaac (Gn 22), vers 1603", F), assertion(F == "sacrifice d'isaac").
test(r4_contre_exemple_parenthese_non_reference) :-
    normaliser("Judith (Holopherne)", norm(F, _, Rg, Refs)), assertion(F == "judith (holopherne)"),
    assertion(\+ memberchk(reference_finale, Rg)), assertion(Refs == []).
test(r4_contre_exemple_reference_non_finale) :- normaliser("Isaac (Gn 22) et Abraham", norm(F, _, _, Refs)), assertion(F == "isaac (gn 22) et abraham"), assertion(Refs == []).
test(r4_contre_exemple_livre_inconnu) :- normaliser("Isaac (Xx 22)", norm(F, _, _, Refs)), assertion(F == "isaac (xx 22)"), assertion(Refs == []).
test(r4_contre_exemple_reference_sans_parentheses_garde_la_chaine) :-
    normaliser("Genèse 22", norm(F, _, Rg, Refs)), assertion(F == "genèse 22"), assertion(\+ memberchk(reference_finale, Rg)),
    assertion(Refs = [ref(genesis, '22', '', _)]).
test(r4_plusieurs_references) :- normaliser("Le Rocher (Exodus 17:1-7; Numbers 20:2-13)", norm(F, _, _, Refs)), assertion(F == "rocher"), assertion(length(Refs, 2)).
% ce qui n'est pas normalisé
test(non_normalise_complement_d_agent) :- n("Le Sacrifice d'Isaac par Abraham", F), assertion(F == "sacrifice d'isaac par abraham").
test(non_normalise_genitif_saxon) :- n("Abraham's Sacrifice", F), assertion(F == "abraham's sacrifice").
test(regles_dans_l_ordre) :-
    r("Le Sacrifice d'Isaac (Gn 22), vers 1603.", Rg),
    assertion(Rg == [casse_espaces_apostrophes, article_initial, date_ponctuation_finale, reference_finale]).
test(deterministe) :- normaliser("Le Sacrifice d'Isaac (Gn 22)", A), normaliser("Le Sacrifice d'Isaac (Gn 22)", B), assertion(A == B).

:- end_tests(normalisation).

% ===============================================================================================================================
:- begin_tests(references).

ref(T, K, C, V) :- analyser_reference(T, ref(K, C, V, _)).

test(biblique_abreviation) :- ref("Gn 22", K, C, V), assertion([K, C, V] == [genesis, '22', '']).
test(biblique_nom_francais_accent) :- ref("Genèse 22", K, C, V), assertion([K, C, V] == [genesis, '22', '']).
test(biblique_point_et_casse) :- ref("gen. 22", K, C, V), assertion([K, C, V] == [genesis, '22', '']).
test(biblique_versets_francais) :- ref("Gn 22, 1-19", K, C, V), assertion([K, C, V] == [genesis, '22', '1-19']).
test(biblique_versets_anglais) :- ref("Matthew 5:3-12", K, C, V), assertion([K, C, V] == [matthew, '5', '3-12']).
test(biblique_livre_numerote) :- ref("1 S 16,1-13", K, C, V), assertion([K, C, V] == ['1_samuel', '16', '1-13']).
test(biblique_etendue_de_chapitres) :- ref("1 Samuel 9-12", K, C, V), assertion([K, C, V] == ['1_samuel', '9-12', '']).
test(biblique_psaume) :- ref("Ps. 9:9", K, C, V), assertion([K, C, V] == [psalms, '9', '9']).
test(ovide_livre_romain) :- ref("Ov., Mét. X", K, C, V), assertion([K, C, V] == [ovide_metamorphoses, '10', '']).
test(ovide_livre_et_vers) :- ref("Ovid, Metamorphoses XIV 521", K, C, V), assertion([K, C, V] == [ovide_metamorphoses, '14', '521']).
test(ovide_livre_arabe) :- ref("Ovide, Métamorphoses 10, 104", K, C, V), assertion([K, C, V] == [ovide_metamorphoses, '10', '104']).
test(contre_exemple_sans_chapitre) :- assertion(\+ analyser_reference("Gn", _)).
test(contre_exemple_livre_inconnu) :- assertion(\+ analyser_reference("Xx 22", _)), assertion(\+ analyser_reference("Jo. 3", _)).
test(contre_exemple_pas_une_sous_chaine) :- assertion(\+ analyser_reference("Gn 22 et 23", _)), assertion(\+ analyser_reference("voir Gn 22", _)).
test(contre_exemple_ovide_sans_auteur) :- assertion(\+ analyser_reference("Metamorphoses X 104", _)).
test(contre_exemple_ovide_livre_hors_limites) :- assertion(\+ analyser_reference("Ov., Mét. XVI", _)), assertion(\+ analyser_reference("Ov., Mét. IIII", _)).
test(table_aucun_nom_partage) :-
    findall(N-K, nom_livre_biblique(N, K), Ps), findall(N, member(N-_, Ps), Ns), msort(Ns, Tri), sort(Ns, U),
    assertion(Tri == U), length(Ps, L), assertion(L > 150).
test(table_les_noms_sont_en_minuscules_sans_point) :-
    forall(nom_livre_biblique(N, _), ( string_lower(N, N), \+ sub_string(N, _, _, _, ".") )).
test(parentheses_toutes_les_parties_ou_rien) :-
    assertion(references_de_parenthese("Exodus 17:1-7; Numbers 20:2-13", [_, _])),
    assertion(\+ references_de_parenthese("Exodus 17:1-7; le désert", _)),
    assertion(references_lisibles("Exodus 17:1-7; le désert", [_])).

:- end_tests(references).

% ===============================================================================================================================
:- begin_tests(construction, [setup(noter_banc), cleanup(oublier_banc)]).


test(fichiers_ecrits, [true]) :-
    current_banc(_, T),
    directory_file_path(T, 'table_sujets.pl', F), directory_file_path(T, 'table_sujets.manifeste.json', M),
    assertion(exists_file(F)), assertion(exists_file(M)).

test(libelles_l1_dans_les_divisions_seulement) :-
    current_banc(_, T), directory_file_path(T, 'table_sujets.pl', F),
    findall(N, ( faits(F, libelle(_, _, N)) ), Ns0), sort(Ns0, Ns),
    assertion(memberchk('71C131', Ns)), assertion(memberchk('11H(JEROME)', Ns)),
    assertion(\+ memberchk('25F23', Ns)), assertion(\+ memberchk('41A1', Ns)),
    assertion(\+ memberchk('7k1', Ns)).                       % la clé 7k1 vient d'un fichier de clés : jamais un libellé
test(modeles_et_commentaires_ignores_et_comptes) :-
    current_banc(_, T), directory_file_path(T, 'table_sujets.pl', F),
    assertion(\+ faits(F, libelle(_, _, '73A(...)'))), assertion(\+ faits(F, libelle(_, _, '11H(...)'))),
    manifeste(T, M), assertion(M.comptes.l1_modeles_ignores =:= 4),            % deux modèles, deux langues
    assertion(M.comptes.l1_commentaires =:= 2).
test(libelle_vide_ignore_et_compte) :-
    current_banc(_, T), directory_file_path(T, 'table_sujets.pl', F),
    assertion(faits(F, libelle(en, _, '71F2'))), assertion(\+ faits(F, libelle(fr, _, '71F2'))),
    manifeste(T, M), assertion(M.comptes.l1_libelles_vides =:= 1).
test(exclusion_des_defauts) :-
    current_banc(_, T), directory_file_path(T, 'table_sujets.pl', F),
    assertion(\+ faits(F, libelle(fr, _, '94O213'))), assertion(faits(F, libelle(en, _, '94O213'))),
    manifeste(T, M), assertion(M.comptes.l1_exclus_par_defaut =:= 1), assertion(M.exclusions.entrees =:= 2),
    assertion(re_match_hex(M.exclusions.empreinte)).
test(l2_les_rejets_sont_comptes) :-
    current_banc(_, T), manifeste(T, M), C = M.comptes,
    assertion(C.l2_lignes_lues =:= 13), assertion(C.l2_rejetees.langue_hors_fr_en =:= 1),
    assertion(C.l2_rejetees.notation_hors_divisions =:= 1), assertion(C.l2_rejetees.element_oeuvre =:= 0),
    % § 7 ter, D5 : L2 ne garde que des notations de L1 ; une notation absente de L1 est exclue et comptée par motif
    assertion(C.l2_rejetees.notation_absente_de_l1 =:= 1), assertion(C.libelles_l2 =:= 10).
test(personnages) :-
    current_banc(_, T), directory_file_path(T, 'table_sujets.pl', F),
    findall(N, faits(F, personnage(N, _)), Ns0), sort(Ns0, Ns),
    assertion(Ns == ['11H(JEROME)', '11H(JOHN)', '11HH(MARY MAGDALENE)']).
test(references_associees_seulement_quand_le_libelle_les_cite) :-
    current_banc(_, T), directory_file_path(T, 'table_sujets.pl', F),
    findall(N, faits(F, reference_notation(genesis, '22', '', N, _, _)), Ns0), sort(Ns0, Ns),
    assertion(Ns == ['71C131']),
    assertion(\+ faits(F, reference_notation(genesis, '22', _, '71C13', _, _))),         % « the story of Abraham » ne cite rien
    assertion(faits(F, reference_notation(ovide_metamorphoses, '10', '104', '97A2', _, _))).
test(manifeste_provenance_empreintes) :-
    current_banc(Racine, T), manifeste(T, M),
    atomic_list_concat([Racine, '/requete_extrait.rq'], Rq), sha256_fichier(Rq, ShaRq),
    atom_string(Rq, RqS), assertion(M.sources.wikidata.requete.chemin == RqS),
    assertion(M.sources.iconclass.commit == "0123456789abcdef0123456789abcdef01234567"),
    assertion(M.sources.wikidata.date == "2026-12-20"), assertion(M.sources.wikidata.requete.sha256 == ShaRq),
    assertion(M.sources.iconclass.licence == "CC0"),
    directory_file_path(T, 'table_sujets.pl', F), sha256_fichier(F, Sha),
    get_dict(table, M, TabM), get_dict(sha256, TabM, ShaM), assertion(ShaM == Sha),
    forall(member(Fi, M.sources.iconclass.fichiers), ( get_dict(sha256, Fi, ShF), assertion(re_match_hex(ShF)) )).
test(deterministe_a_l_octet) :-
    current_banc(Racine, T),
    nouveau_dossier(T2), options_de_construction(Racine, T2, Opts), construire_table(Opts),
    forall(member(Nom, ['table_sujets.pl', 'table_sujets.manifeste.json']),
           ( directory_file_path(T, Nom, A), directory_file_path(T2, Nom, B), lire_fichier(A, SA), lire_fichier(B, SB), assertion(SA == SB) )),
    delete_directory_and_contents(T2).
test(refus_dossier_dans_le_depot, [error(permission_error(ecrire, dossier, _))]) :-
    current_banc(Racine, _), racine(R), atomic_list_concat([R, '/tests/plunit/essai_sujets_interdit'], D),
    make_directory_path(D),
    options_de_construction(Racine, D, Opts),
    setup_call_cleanup(true, construire_table(Opts), delete_directory_and_contents(D)).
test(refus_defauts_vides, [error(existence_error(defauts_retenus, _))]) :-
    current_banc(Racine, _), nouveau_dossier(T2), atomic_list_concat([Racine, '/defauts_vides.pl'], Df),
    ecrire_lignes(Df, [":- module(defauts_ressource, [version_registre/2])."|["version_registre('0.0.1', x)."]]),
    options_de_construction(Racine, T2, Opts0), selectchk(defauts(_), Opts0, Opts1),
    setup_call_cleanup(true, construire_table([defauts(Df)|Opts1]), delete_directory_and_contents(T2)).
test(extrait_l2_sans_ligne_retenue_table_vide_dite_au_manifeste) :-    % pas d'erreur (une table vide sert à X0), mais dit
    current_banc(Racine, _), nouveau_dossier(T2), atomic_list_concat([Racine, '/extrait_vide.jsonl'], Ex),
    ecrire_lignes(Ex, ["{\"qid\":\"Q1\",\"notation\":\"71C131\",\"langue\":\"de\",\"libelle\":\"x\",\"type\":\"label\"}"]),
    options_de_construction(Racine, T2, Opts0), selectchk(extrait_l2(_), Opts0, Opts1),
    construire_table([extrait_l2(Ex)|Opts1]),
    manifeste(T2, M), assertion(M.comptes.libelles_l2 =:= 0), assertion(M.avertissements == ["aucune ligne L2 retenue"]),
    delete_directory_and_contents(T2).
test(refus_type_inconnu_dans_l2, [error(domain_error(type_label_ou_alias, _))]) :-
    current_banc(Racine, _), nouveau_dossier(T2), atomic_list_concat([Racine, '/extrait_mauvais.jsonl'], Ex),
    ecrire_lignes(Ex, ["{\"qid\":\"Q1\",\"notation\":\"71C131\",\"langue\":\"fr\",\"libelle\":\"x\",\"type\":\"autre\"}"]),
    options_de_construction(Racine, T2, Opts0), selectchk(extrait_l2(_), Opts0, Opts1),
    setup_call_cleanup(true, construire_table([extrait_l2(Ex)|Opts1]), delete_directory_and_contents(T2)).
test(refus_ligne_l2_illisible, [error(syntax_error(ligne_json(1)))]) :-
    current_banc(Racine, _), nouveau_dossier(T2), atomic_list_concat([Racine, '/extrait_illisible.jsonl'], Ex),
    ecrire_lignes(Ex, ["pas du json"]),
    options_de_construction(Racine, T2, Opts0), selectchk(extrait_l2(_), Opts0, Opts1),
    setup_call_cleanup(true, construire_table([extrait_l2(Ex)|Opts1]), delete_directory_and_contents(T2)).
test(refus_iconclass_absent, [error(existence_error(directory, _))]) :-
    current_banc(Racine, _), nouveau_dossier(T2),
    options_de_construction(Racine, T2, Opts0), selectchk(iconclass(_), Opts0, Opts1),
    setup_call_cleanup(true, construire_table([iconclass('/inexistant/iconclass-data')|Opts1]), delete_directory_and_contents(T2)).
test(refus_ligne_iconclass_inattendue, [error(syntax_error(ligne_inattendue(_)))]) :-
    nouveau_dossier(Racine), atomic_list_concat([Racine, '/iconclass-data'], Ic), make_directory_path(Ic), ecrire_iconclass(Ic),
    atomic_list_concat([Ic, '/txt/fr/txt_fr_9.txt'], Fr),
    setup_call_cleanup(open(Fr, append, O, [encoding(utf8)]), format(O, "ligne sans barre~n", []), close(O)),
    atomic_list_concat([Racine, '/extrait.jsonl'], Ex), ecrire_extrait(Ex),
    atomic_list_concat([Racine, '/defauts.pl'], Df), ecrire_defauts(Df),
    atomic_list_concat([Racine, '/requete_extrait.rq'], Rq), ecrire_lignes(Rq, ["SELECT synthetique"]),
    nouveau_dossier(T2), options_de_construction(Racine, T2, Opts),
    setup_call_cleanup(true, construire_table(Opts), ( delete_directory_and_contents(T2), delete_directory_and_contents(Racine) )).
test(refus_option_obligatoire_manquante, [error(existence_error(option, _))]) :-
    script('construire_table.pl', _), lancer_construction_sans_options.

% --- § 7 bis : œuvres exclues par `classes`, options facultatives, synonyme --wikidata -------------------------------------------------------

construire_avec_extrait(Lignes, Retirer, T2, M) :-
    current_banc(Racine, _), nouveau_dossier(T2), atomic_list_concat([Racine, '/extrait_classes.jsonl'], Ex),
    ecrire_lignes(Ex, Lignes),
    options_de_construction(Racine, T2, Opts0), selectchk(extrait_l2(_), Opts0, Opts1),
    foldl([K, A0, A]>>( T =.. [K, _], ( selectchk(T, A0, A) -> true ; A = A0 ) ), Retirer, Opts1, Opts2),
    construire_table([extrait_l2(Ex)|Opts2]),
    manifeste(T2, M).

ligne_l2(Q, N, L, Lib, Classes, S) :-
    format(string(S), "{\"qid\":\"~w\",\"notation\":\"~w\",\"langue\":\"~w\",\"libelle\":\"~w\",\"type\":\"label\"~w}", [Q, N, L, Lib, Classes]).

test(oeuvres_exclues_par_classes_et_comptees) :-
    ligne_l2("Q1", "71C131", "fr", "Sacrifice d'Isaac", ",\"classes\":[\"Q3305213\"]", A),              % peinture : exclue
    ligne_l2("Q1", "71C131", "en", "Sacrifice of Isaac", ",\"classes\":[\"Q3305213\",\"Q93184\"]", B),  % même élément, peinture et dessin
    ligne_l2("Q2", "71C131", "fr", "Ligature d'Isaac", ",\"classes\":[\"Q1190554\"]", C),                 % événement : gardée
    ligne_l2("Q3", "94O21", "fr", "Orphée aux enfers", ",\"classes\":[]", D),                              % classes vide : gardée
    ligne_l2("Q4", "94O21", "de", "Orpheus", ",\"classes\":[\"Q3305213\"]", E),                            % de : rejetée pour la langue
    construire_avec_extrait([A, B, C, D, E], [], T2, M),
    Cp = M.comptes, directory_file_path(T2, 'table_sujets.pl', F),
    assertion(Cp.libelles_l2 =:= 2), assertion(Cp.l2_rejetees.element_oeuvre =:= 2), assertion(Cp.l2_rejetees.langue_hors_fr_en =:= 1),
    assertion(Cp.l2_elements_oeuvres_exclus =:= 1), assertion(Cp.l2_elements_gardes =:= 2),
    assertion(Cp.l2_elements_oeuvres_par_classe.'Q3305213' =:= 1), assertion(Cp.l2_elements_oeuvres_par_classe.'Q93184' =:= 1),
    assertion(\+ faits(F, libelle_wikidata('Q1', _, _, _, _))),
    assertion(faits(F, libelle_wikidata('Q2', fr, label, _, '71C131'))), assertion(faits(F, libelle_wikidata('Q3', fr, label, _, '94O21'))),
    assertion(M.sources.wikidata.classes_extrait.lignes_avec_classes =:= 5),
    assertion(M.sources.wikidata.classes_extrait.lignes_sans_classes =:= 0),
    assertion(length(M.sources.wikidata.classes_oeuvre_exclues, 17)),    % liste fermée du manifeste v2 : 17 QID pour 14 classes
    delete_directory_and_contents(T2).
test(retable_q3714446_exclu_et_compte) :-          % Q3714446 (retable) est dans la liste fermée du manifeste v2 ; Q1473346 et Q14562306 aussi
    ligne_l2("Q1", "71C131", "fr", "Retable de Gand", ",\"classes\":[\"Q3714446\"]", A),
    ligne_l2("Q2", "71C131", "fr", "Vitrail de Chartres", ",\"classes\":[\"Q1473346\"]", B),
    ligne_l2("Q3", "71C131", "fr", "Bas-relief de Reims", ",\"classes\":[\"Q14562306\"]", C),
    ligne_l2("Q4", "71C131", "fr", "Ligature d'Isaac", ",\"classes\":[\"Q1190554\"]", D),
    construire_avec_extrait([A, B, C, D], [], T2, M),
    Cp = M.comptes, directory_file_path(T2, 'table_sujets.pl', F),
    assertion(Cp.l2_elements_oeuvres_exclus =:= 3), assertion(Cp.l2_elements_gardes =:= 1), assertion(Cp.libelles_l2 =:= 1),
    assertion(Cp.l2_elements_oeuvres_par_classe.'Q3714446' =:= 1),
    assertion(Cp.l2_elements_oeuvres_par_classe.'Q1473346' =:= 1), assertion(Cp.l2_elements_oeuvres_par_classe.'Q14562306' =:= 1),
    assertion(\+ faits(F, libelle_wikidata('Q1', _, _, _, _))), assertion(\+ faits(F, libelle_wikidata('Q2', _, _, _, _))),
    assertion(\+ faits(F, libelle_wikidata('Q3', _, _, _, _))), assertion(faits(F, libelle_wikidata('Q4', fr, label, _, '71C131'))),
    delete_directory_and_contents(T2).
test(liste_fermee_17_qid_pour_14_classes) :-
    findall(Q, classe_oeuvre(Q, _), Qs), sort(Qs, Qs1), assertion(length(Qs, 17)), assertion(length(Qs1, 17)),
    findall(C, classe_oeuvre(_, C), Cs), sort(Cs, Cs1), assertion(length(Cs1, 14)).
test(oeuvre_reconnue_sur_une_seule_ligne_de_l_element) :-          % la classe d'œuvre n'est portée que par une ligne : tout l'élément est une œuvre
    ligne_l2("Q1", "71C131", "fr", "Sacrifice d'Isaac", ",\"classes\":[\"Q3305213\"]", A),
    ligne_l2("Q1", "71C131", "en", "Sacrifice of Isaac", "", B),
    ligne_l2("Q2", "94O21", "fr", "Orphée", "", C),
    construire_avec_extrait([A, B, C], [], T2, M),
    assertion(M.comptes.libelles_l2 =:= 1), assertion(M.comptes.l2_elements_oeuvres_exclus =:= 1),
    assertion(M.sources.wikidata.classes_extrait.lignes_avec_classes =:= 1), assertion(M.sources.wikidata.classes_extrait.lignes_sans_classes =:= 2),
    assertion(sub_string(M.sources.wikidata.classes_extrait.champ, _, _, _, "certaines lignes")),
    delete_directory_and_contents(T2).
test(extrait_sans_classes_accepte_et_dit) :-
    ligne_l2("Q1", "71C131", "fr", "Sacrifice d'Isaac", "", A),
    construire_avec_extrait([A], [], T2, M),
    assertion(M.comptes.libelles_l2 =:= 1), assertion(M.comptes.l2_elements_oeuvres_exclus =:= 0),
    assertion(M.sources.wikidata.classes_extrait.lignes_avec_classes =:= 0),
    assertion(sub_string(M.sources.wikidata.classes_extrait.champ, 0, _, _, "absent")),
    delete_directory_and_contents(T2).
test(classes_mal_formees_refusees, [error(domain_error(classes_liste_de_qid, _))]) :-
    ligne_l2("Q1", "71C131", "fr", "Sacrifice d'Isaac", ",\"classes\":\"Q3305213\"", A),
    construire_avec_extrait([A], [], _, _).
test(classes_qid_invalide_refuse, [error(domain_error(classes_liste_de_qid, _))]) :-
    ligne_l2("Q1", "71C131", "fr", "Sacrifice d'Isaac", ",\"classes\":[\"peinture\"]", A),
    construire_avec_extrait([A], [], _, _).
test(options_facultatives_absentes_sont_null_au_manifeste) :-
    ligne_l2("Q1", "71C131", "fr", "Sacrifice d'Isaac", "", A),
    construire_avec_extrait([A], [defauts, date_extrait, requete_extrait, commit_iconclass], T2, M),
    assertion(M.sources.wikidata.date == null), assertion(M.sources.wikidata.requete == null),
    assertion(M.exclusions.fichier == null), assertion(M.exclusions.sha256_fichier == null), assertion(M.exclusions.version_registre == null),
    assertion(M.exclusions.entrees =:= 0), assertion(M.exclusions.note == "aucune liste d'exclusion"),
    assertion(re_match_hex(M.exclusions.empreinte)),
    assertion(M.sources.iconclass.commit == null),          % le dossier d'essai n'est pas la racine d'un dépôt git : pas de commit à déclarer
    directory_file_path(T2, 'table_sujets.pl', F), assertion(faits(F, libelle(fr, _, '71C131'))),
    charger_table(T2),                                      % et la table se charge
    delete_directory_and_contents(T2).
test(wikidata_synonyme_de_extrait_l2_et_deux_ensemble_refuses) :-
    current_banc(Racine, _),
    nouveau_dossier(T2), atomic_list_concat([Racine, '/iconclass-data'], Ic), atomic_list_concat([Racine, '/extrait.jsonl'], Ex),
    lancer('construire_table.pl', ['--iconclass', Ic, '--wikidata', Ex, '--sortie', T2], Exit, _), assertion(Exit == 0),
    nouveau_dossier(T4),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T4], Exit4, _), assertion(Exit4 == 0),
    directory_file_path(T4, 'table_sujets.pl', F1), directory_file_path(T2, 'table_sujets.pl', F2),
    lire_fichier(F1, S1), lire_fichier(F2, S2), assertion(S1 == S2), delete_directory_and_contents(T4),
    nouveau_dossier(T3),
    lancer('construire_table.pl', ['--iconclass', Ic, '--wikidata', Ex, '--extrait-l2', Ex, '--sortie', T3], Exit3, _), assertion(Exit3 == 2),
    delete_directory_and_contents(T2), delete_directory_and_contents(T3).

:- end_tests(construction).

:- dynamic banc_courant/2.
current_banc(R, T) :- banc_courant(R, T), !.
current_banc(R, T) :- throw(error(existence_error(banc, R-T), _)).

faits(F, Motif) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_tous(S, Ts), close(S)),
    member(Motif, Ts).
lire_tous(S, Ts) :- read_term(S, T, [double_quotes(string)]), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_tous(S, R) ).
manifeste(T, M) :- directory_file_path(T, 'table_sujets.manifeste.json', F), setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)).
re_match_hex(S) :- string(S), string_length(S, 64), string_codes(S, Cs), forall(member(C, Cs), ( C >= 0'0, C =< 0'9 ; C >= 0'a, C =< 0'f )).
lancer_construction_sans_options :-
    lancer('construire_table.pl', [], Exit, _), Exit =:= 2, throw(error(existence_error(option, sortie), _)).

noter_banc :- etablir_banc(R, T), retractall(banc_courant(_, _)), assertz(banc_courant(R, T)).
oublier_banc :- ( banc_courant(R, _) -> delete_directory_and_contents(R) ; true ), retractall(banc_courant(_, _)).

% ===============================================================================================================================
:- begin_tests(designation, [setup(noter_banc_charge), cleanup(oublier_banc)]).

noter_banc_charge :- noter_banc, banc_courant(_, T), charger_table(T).

d(Langue, Chaine, Statut, Ns) :- designer(Langue, Chaine, designation(Statut, Ns, _, _, _)).
% la déclaration `sujet` : la seule où une référence nue (« Genèse 22 ») vaut declare (§ 7 ter, D3)
ds(Langue, Chaine, Statut, Ns) :- designer(Langue, sujet, Chaine, designation(Statut, Ns, _, _, _)).

test(usage_conventionnel_egalite_l1) :- d(fr, "Le Sacrifice d'Isaac", S, Ns), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71C131']).
test(usage_conventionnel_egalite_l2_alias) :- d(fr, "Le sacrifice d'Abraham", S, Ns), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71C131']).
test(egalite_apres_normalisation_date_et_article) :- d(fr, "Le Sacrifice d’Isaac, vers 1603.", S, Ns), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71C131']).
test(provenance_non_vide_et_source_dite) :-
    designer(fr, "Le Sacrifice d'Isaac", designation(_, _, Prov, _, _)),
    assertion(Prov \== []), assertion(memberchk(e(iconclass, '71C131', fr, _, '71C131'), Prov)), assertion(memberchk(e(wikidata, _, fr, _, '71C131'), Prov)).
test(declare_par_reference) :-
    d(fr, "Paysage (Gn 22)", S, Ns), assertion(S = declare(reference(_))), assertion(Ns == ['71C131']).
test(declare_reference_en_entier_francais_anglais) :-
    ds(fr, "Genèse 22", S1, N1), ds(en, "Genesis 22", S2, N2), assertion(S1 == S2), assertion(N1 == N2), assertion(S1 = declare(_)).
test(declare_versets) :- ds(fr, "Matthieu 5,3-12", S, Ns), assertion(S = declare(_)), assertion(Ns == ['73C7711']).
test(reference_de_chapitre_plusieurs_notations_est_ambigue) :-
    ds(fr, "Mt 5", S, Ns), assertion(S = ambigu(['73C7431', '73C7711'], [reference(_)])), assertion(Ns == ['73C7431', '73C7711']).
test(reference_non_associee_ne_donne_pas_declare) :-
    d(fr, "Isaac (Gn 30)", S, Ns), assertion(S == non_resolu), assertion(Ns == []),
    d(fr, "Paysage (Ps. 3:1)", S2, _), assertion(S2 == non_resolu).
test(reference_inconnue_de_la_table_n_est_pas_une_reference) :- d(fr, "Isaac (Jo. 22)", S, _), assertion(S == non_resolu).
test(declare_toujours_avec_reference_dans_la_provenance) :-
    forall(member(T, ["Paysage (Gn 22)", "Ov., Mét. X, 104", "Ovide, Métamorphoses X 104"]),
           ( designer(fr, sujet, T, designation(S, _, P, _, _)), ( S = declare(_) -> assertion(P \== []) ; true ) )).
test(ovide_livre_et_vers) :- ds(fr, "Ovide, Métamorphoses X 104", S, Ns), assertion(S = declare(_)), assertion(Ns == ['97A2']).
test(ovide_livre_seul_ambigu) :- ds(fr, "Ov., Mét. X", S, Ns), assertion(S = ambigu(_, [reference(_)])), assertion(Ns == ['97A2', '97A3']).
test(ambigu_garde_toutes_les_notations) :-
    d(fr, "Orphée et Eurydice", S, Ns),
    assertion(Ns == ['83(OVID, Metamorphoses X:1-85)', '94O213', '94O21'] ; Ns == ['83(OVID, Metamorphoses X:1-85)', '94O21', '94O213']),
    assertion(S = ambigu(Ns, [usage_conventionnel])).
test(ambigu_langue_en_garde_les_libelles_de_la_langue) :- d(en, "Orpheus and Eurydice", S, Ns), assertion(S = ambigu(Ns, [usage_conventionnel])), assertion(length(Ns, 2)).
test(prefixe_de_titre_agent) :-
    d(fr, "Le Sacrifice d'Isaac par Abraham", S, Ns),
    assertion(S == designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))), assertion(Ns == ['71C131']).
test(prefixe_de_titre_lieu) :- d(fr, "Laocoon à Rome", S, _), assertion(S == designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))).
test(prefixe_de_titre_anglais_et_particule) :- d(en, "Orpheus mourning Eurydice by Peter Paul Rubens", S, Ns), assertion(S = designe_sous_hypothese(_, designation_partielle(prefixe_de_titre))), assertion(Ns == ['94O213']).
test(contre_exemple_prefixe_complement_sans_nom_propre) :-
    d(fr, "Le Sacrifice d'Isaac par ses fils", S, _), assertion(S == non_resolu),
    d(fr, "Laocoon à sa toilette", S2, _), assertion(S2 == non_resolu).
test(contre_exemple_prefixe_sans_connecteur) :- d(fr, "Laocoon Rome", S, _), assertion(S == non_resolu).
test(sous_chaine_seule_ne_designe_rien) :-
    d(fr, "Sacrifice", S1, N1), d(fr, "Méduse", S2, N2), d(en, "Medusa", S3, N3), d(fr, "Isaac", S4, N4),
    assertion([S1, S2, S3, S4] == [non_resolu, non_resolu, non_resolu, non_resolu]), assertion([N1, N2, N3, N4] == [[], [], [], []]).
test(libelle_entier_designe_mais_pas_sa_sous_chaine_92I7118) :-
    d(en, "Attributes of Medusa", S, Ns), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['92I7118']),
    d(en, "Medusa and her attributes", S2, _), assertion(S2 == non_resolu).
test(libelle_l2_de_personnage_seul_egalite_sur_les_personnages) :-   % § 7 ter, D1 : un libellé (non une clé) de personnage désigne le personnage seul
    d(fr, "Jérôme de Stridon", S, Ns),
    assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['11H(JEROME)']).
test(saint_jerome_egale_la_cle_apres_pliage_d2) :-                  % § 7 ter, D2 : « Saint Jérôme » -> jerome ; la clé l'emporte sur l'égalité de libellé (D1)
    d(fr, "Saint Jérôme", S, Ns),
    assertion(S == designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))), assertion(Ns == ['11H(JEROME)']).
test(nom_seul_par_la_cle_iconclass_sans_langue) :-
    d(fr, "Jerome", S, Ns), assertion(S = designe_sous_hypothese(_, designation_partielle(nom_seul))), assertion(Ns == ['11H(JEROME)']),
    d(en, "John", S2, Ns2), assertion(Ns2 == ['11H(JOHN)']), assertion(S2 = designe_sous_hypothese(_, designation_partielle(nom_seul))).
test(nom_seul_ne_designe_jamais_un_episode) :-
    forall(member(T, ["Saint Jérôme", "Jerome", "John", "Mary Magdalene", "Jérôme de Stridon"]),
           ( designer(fr, T, designation(S, Ns, _, _, _)),
             ( S = designe_sous_hypothese(_, designation_partielle(nom_seul))
             ->  forall(member(N, Ns), assertion(notation_est_personnage(N)))
             ;   true ) )),
    designer(fr, "Saint Jérôme", designation(_, Ns1, _, _, _)), assertion(\+ ( member(N, Ns1), sub_atom(N, _, _, _, '12') )).
test(nom_seul_et_complement_ne_designe_rien) :- d(fr, "Saint Jérôme par Rubens", S, _), assertion(S == non_resolu).
test(un_nom_de_personnage_n_est_pas_un_prefixe_de_titre) :- d(fr, "Jerome à Rome", S, _), assertion(S == non_resolu).
test(non_resolu_rien) :- d(fr, "Un paysage de neige", S, Ns), assertion(S == non_resolu), assertion(Ns == []).
test(chaine_vide_apres_normalisation) :- d(aucune, ".", S, Ns), assertion(S == non_resolu), assertion(Ns == []).
test(jamais_de_statut_designe_sans_hypothese) :-
    forall(member(T, ["Le Sacrifice d'Isaac", "Judith", "Saint Jérôme", "Gn 22", "Orphée et Eurydice", "x"]),
           ( designer(aucune, T, designation(S, _, _, _, _)), S \= designe, S \= designe(_), S \= etabli )).
test(langue_restreint_les_libelles) :- d(fr, "Binding of Isaac", S, _), assertion(S == non_resolu), d(en, "Binding of Isaac", S2, _), assertion(S2 \== non_resolu).
test(langue_absente_les_deux_langues) :- d(aucune, "Binding of Isaac", S, Ns), assertion(S \== non_resolu), assertion(Ns == ['71C131']).
test(deterministe) :- designer(fr, "Orphée et Eurydice", A), designer(fr, "Orphée et Eurydice", B), assertion(A == B).
test(exclusion_un_libelle_exclu_n_entre_pas) :- d(fr, "Orphée pleurant Eurydice", S, _), assertion(S == non_resolu).   % 94O213, fr : défaut de ressource

:- end_tests(designation).

% ===============================================================================================================================
:- begin_tests(validateur).

hexa("0123456789012345678901234567890123456789012345678901234567890123").

ligne_valide(D) :- hexa(H), atom_json_dict('{"canal":"sujets","protocole_sujets":"1.0","document":"d","designations":[], "versions":{"table":"x","exclusions":"x","regles":"x"}}', D0, []),
    D = D0.put(versions, _{table: H, exclusions: H, regles: H}).

ligne(Statut, Notations, Provenance, D) :-
    hexa(H), format(string(Id), "d/sujet/1", []),
    Des = _{id: Id, declaration: "titre", chaine: "x", forme_normalisee: "x", statut: Statut, notations: Notations, provenance: Provenance, regles: []},
    D = _{canal: "sujets", protocole_sujets: "1.0", document: "d", designations: [Des], versions: _{table: H, exclusions: H, regles: H}}.

prov(N, P) :- P = _{source: "iconclass", id: N, langue: "fr", libelle: "l"}.

test(ligne_vide_conforme) :- ligne_valide(D), valider_ligne(D, Es), assertion(Es == []).
test(usage_conventionnel_conforme) :- prov("71C131", P), ligne("designe_sous_hypothese(usage_conventionnel)", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es == []).
test(declare_conforme) :- prov("71C131", P), ligne("declare(reference('genesis 22'))", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es == []).
test(non_resolu_conforme) :- ligne("non_resolu", [], [], D), valider_ligne(D, Es), assertion(Es == []).
test(champ_hors_schema_refuse) :- ligne_valide(D0), D = D0.put(extra, 1), valider_ligne(D, Es), assertion(Es \== []).
test(champ_hors_schema_dans_la_designation_refuse) :-
    prov("71C131", P), ligne("designe_sous_hypothese(usage_conventionnel)", ["71C131"], [P], D0),
    nth0(0, D0.designations, De), De1 = De.put(etabli, true), D = D0.put(designations, [De1]), valider_ligne(D, Es), assertion(Es \== []).
test(statut_designe_sans_hypothese_refuse) :- prov("71C131", P), ligne("designe", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(statut_etabli_refuse) :- prov("71C131", P), ligne("etabli", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(declare_sans_reference_refuse) :- prov("71C131", P), ligne("declare", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(declare_avec_reference_vide_refuse) :- prov("71C131", P), ligne("declare(reference(''))", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(hypothese_autre_que_usage_conventionnel_refusee) :- prov("71C131", P), ligne("designe_sous_hypothese(deduction)", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(nom_seul_sur_un_episode_refuse) :-
    prov("71C131", P), ligne("designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []),
    prov("11H(JEROME)12", P2), ligne("designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))", ["11H(JEROME)12"], [P2], D2), valider_ligne(D2, Es2), assertion(Es2 \== []).
test(nom_seul_sur_un_personnage_conforme) :-
    prov("11H(JEROME)", P), ligne("designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))", ["11H(JEROME)"], [P], D), valider_ligne(D, Es), assertion(Es == []).
test(regle_partielle_inconnue_refusee) :-
    prov("71C131", P), ligne("designe_sous_hypothese(usage_conventionnel, designation_partielle(sous_chaine_libre))", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(ambigu_doit_garder_toutes_les_notations) :-
    prov("71C131", P), ligne("ambigu(['71C131', '71C132'])", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []),
    prov("71C132", P2), ligne("ambigu(['71C131', '71C132'])", ["71C131", "71C132"], [P, P2], D2), valider_ligne(D2, Es2), assertion(Es2 == []).
test(ambigu_a_au_moins_deux_notations) :- prov("71C131", P), ligne("ambigu(['71C131'])", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(provenance_vide_refusee) :- ligne("designe_sous_hypothese(usage_conventionnel)", ["71C131"], [], D), valider_ligne(D, Es), assertion(Es \== []).
test(non_resolu_avec_notation_refuse) :- prov("71C131", P), ligne("non_resolu", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(identifiant_instable_refuse) :-
    prov("71C131", P), ligne("designe_sous_hypothese(usage_conventionnel)", ["71C131"], [P], D0),
    nth0(0, D0.designations, De), De1 = De.put(id, "d/sujet/2"), D = D0.put(designations, [De1]), valider_ligne(D, Es), assertion(Es \== []).
test(notation_non_triee_ou_deseequilibree_refusee) :-
    prov("71C131", P), ligne("ambigu(['71C132', '71C131'])", ["71C132", "71C131"], [P, P], D), valider_ligne(D, Es), assertion(Es \== []),
    ligne("designe_sous_hypothese(usage_conventionnel)", ["11H(JEROME"], [P], D2), valider_ligne(D2, Es2), assertion(Es2 \== []).
test(versions_chaines_non_vides_exigees) :-          % § 6 n'impose pas la forme de l'empreinte : une chaîne non vide
    ligne_valide(D0), D = D0.put(versions, _{table: "abc", exclusions: "", regles: "abc"}), valider_ligne(D, Es), assertion(Es \== []),
    D1 = D0.put(versions, _{table: "abc", exclusions: "def", regles: "abc"}), valider_ligne(D1, Es1), assertion(Es1 == []).
test(provenance_iconclass_id_hors_notations_refusee) :- prov("71C999", P), ligne("designe_sous_hypothese(usage_conventionnel)", ["71C131"], [P], D), valider_ligne(D, Es), assertion(Es \== []).
test(un_non_objet_est_refuse) :- valider_ligne("x", Es), assertion(Es \== []).

:- end_tests(validateur).

% ===============================================================================================================================
:- begin_tests(commande, [setup(noter_banc), cleanup(oublier_banc)]).

entree_type([
  "{\"id\":\"d1\",\"titre\":\"Le Sacrifice d’Isaac par Abraham\",\"langue\":\"fr\",\"description\":\"ignorée\",\"inconnu\":{\"x\":[1]}}",
  "{\"id\":\"d2\",\"texte\":\"Saint Jérôme\",\"genre\":\"titre\",\"langue\":\"fr\",\"sujet\":\"Genèse 22\"}",
  "{\"id\":3,\"description\":\"pas de déclaration\"}",
  "",
  "{\"id\":\"d4\",\"titre\":\"Orphée et Eurydice\",\"texte\":\"Binding of Isaac\",\"genre\":\"titre\",\"sujet\":\"Paysage (Gn 22), vers 1650\"}",
  "{\"id\":\"d5\",\"titre\":\"Le Sacrifice d'Isaac\",\"texte\":\"Le Sacrifice d'Isaac\",\"genre\":\"titre\"}",
  "{\"id\":\"d6\",\"texte\":\"Le Sacrifice d'Isaac\"}"]).

lot(Entree, Sortie, Table, Exit, Err) :- lancer('commande_sujets.pl', ['--entree', Entree, '--sortie', Sortie, '--table', Table], Exit, Err).

test(sortie_schema_ferme_et_ordre) :-
    current_banc(R, T), entree_type(L), atomic_list_concat([R, '/e.jsonl'], E), ecrire_lignes(E, L),
    atomic_list_concat([R, '/s.jsonl'], S), lot(E, S, T, Exit, Err), assertion(Exit == 0), assertion(Err == ""),
    lignes_json(S, Ds), assertion(length(Ds, 6)),
    maplist([D, Es]>>valider_ligne(D, Es), Ds, Ess), assertion(forall(member(Es, Ess), Es == [])),
    maplist([D, Id]>>get_dict(document, D, Id), Ds, Ids), assertion(Ids == ["d1", "d2", 3, "d4", "d5", "d6"]).
test(declarations_lues_comme_la_commande_de_figure) :-
    current_banc(R, _), atomic_list_concat([R, '/s.jsonl'], S), lignes_json(S, Ds),
    nth1(2, Ds, D2), maplist([X, K]>>get_dict(declaration, X, K), D2.designations, K2), assertion(K2 == ["titre_texte", "sujet"]),      % texte de genre titre sans titre : « titre_texte » (§ 2, § 6)
    nth1(3, Ds, D3), assertion(D3.designations == []),
    nth1(4, Ds, D4), maplist([X, K]>>get_dict(declaration, X, K), D4.designations, K4), assertion(K4 == ["titre", "titre_texte", "sujet"]),
    nth1(5, Ds, D5), maplist([X, K]>>get_dict(declaration, X, K), D5.designations, K5), assertion(K5 == ["titre"]),     % texte identique au titre : une seule
    nth1(6, Ds, D6), assertion(D6.designations == []).                                                              % texte sans genre titre : pas une déclaration
test(identifiants_stables) :-
    current_banc(R, _), atomic_list_concat([R, '/s.jsonl'], S), lignes_json(S, Ds), nth1(4, Ds, D4),
    maplist([X, I]>>get_dict(id, X, I), D4.designations, Is), assertion(Is == ["d4/sujet/1", "d4/sujet/2", "d4/sujet/3"]).
test(determinisme_a_l_octet_deux_lancements) :-
    current_banc(R, T), atomic_list_concat([R, '/e.jsonl'], E),
    atomic_list_concat([R, '/s1.jsonl'], S1), atomic_list_concat([R, '/s2.jsonl'], S2),
    lot(E, S1, T, 0, _), lot(E, S2, T, 0, _),
    lire_fichier(S1, A), lire_fichier(S2, B), assertion(A == B).
test(manifeste_comptes_par_statut) :-
    current_banc(R, _), atomic_list_concat([R, '/s.jsonl.manifeste.json'], M),
    setup_call_cleanup(open(M, read, St, [encoding(utf8)]), json_read_dict(St, D), close(St)),
    valider_manifeste(D, Es), assertion(Es == []),
    assertion(D.documents == 6), assertion(D.documents_sans_declaration == 2), assertion(D.declarations == 7), assertion(D.documents_texte_ignore_sans_genre == 1),
    get_dict(versions, D, Vs), get_dict(regles, Vs, Rg), assertion(Rg \== ""), get_dict(table, D, Tb), get_dict(libelles_l1, Tb, NL1), assertion(NL1 > 0).
test(entree_et_table_non_modifiees) :-
    current_banc(R, T), atomic_list_concat([R, '/e.jsonl'], E), directory_file_path(T, 'table_sujets.pl', F),
    sha256_fichier(E, H1), sha256_fichier(F, H2),
    atomic_list_concat([R, '/s3.jsonl'], S), lot(E, S, T, 0, _),
    sha256_fichier(E, H1b), sha256_fichier(F, H2b), assertion(H1 == H1b), assertion(H2 == H2b).
test(entree_fautive_aucune_sortie_exit_2) :-
    current_banc(R, T), atomic_list_concat([R, '/e_mauvaise.jsonl'], E),
    ecrire_lignes(E, ["{\"id\":\"ok\",\"titre\":\"Judith\"}", "{\"titre\":\"sans id\"}"]),
    atomic_list_concat([R, '/s_mauvaise.jsonl'], S), lot(E, S, T, Exit, Err),
    assertion(Exit == 2), assertion(\+ exists_file(S)), assertion(sub_string(Err, _, _, _, "id_manquant")).
test(entree_json_illisible_refusee) :-
    current_banc(R, T), atomic_list_concat([R, '/e_illisible.jsonl'], E), ecrire_lignes(E, ["pas du json"]),
    atomic_list_concat([R, '/s_illisible.jsonl'], S), lot(E, S, T, Exit, _), assertion(Exit == 2), assertion(\+ exists_file(S)).
test(champ_invalide_refuse) :-
    current_banc(R, T), atomic_list_concat([R, '/e_ci.jsonl'], E),
    forall(member(L, ["{\"id\":\"a\",\"titre\":5}", "{\"id\":\"a\",\"langue\":\"de\"}", "{\"id\":\"a\",\"genre\":\"x\"}", "{\"id\":\"\"}", "{\"id\":true}", "{\"id\":\"a\",\"sujet\":[1]}"]),
           ( ecrire_lignes(E, [L]), atomic_list_concat([R, '/s_ci.jsonl'], S), lot(E, S, T, Exit, _), assertion(Exit == 2), assertion(\+ exists_file(S)) )).
test(table_absente_refusee_sans_repli) :-
    current_banc(R, _), atomic_list_concat([R, '/e.jsonl'], E), atomic_list_concat([R, '/s_nt.jsonl'], S),
    lancer('commande_sujets.pl', ['--entree', E, '--sortie', S], Exit, _), assertion(Exit == 2), assertion(\+ exists_file(S)),
    atomic_list_concat([R, '/pas_de_table'], P), lot(E, S, P, Exit2, _), assertion(Exit2 == 2).
test(table_alteree_refusee) :-
    current_banc(R, T), atomic_list_concat([R, '/table_alteree'], T2), copy_directory(T, T2),
    directory_file_path(T2, 'table_sujets.pl', F),
    setup_call_cleanup(open(F, append, O, [encoding(utf8)]), format(O, "libelle(fr, \"Judith\", '71U1').~n", []), close(O)),
    atomic_list_concat([R, '/e.jsonl'], E), atomic_list_concat([R, '/s_ta.jsonl'], S), lot(E, S, T2, Exit, Err),
    assertion(Exit == 2), assertion(\+ exists_file(S)), assertion(Err \== "").
test(table_vide_tout_est_non_resolu) :-
    current_banc(R, _), atomic_list_concat([R, '/table_vide'], T2), make_directory_path(T2),
    directory_file_path(T2, 'table_sujets.pl', F), ecrire_lignes(F, ["table_sujets_format('1')."]),
    sha256_fichier(F, Sha), hexa_vide(Ex),
    format(string(M), "{\"protocole_sujets\":\"1.0\",\"type\":\"table_sujets\",\"table\":{\"fichier\":\"table_sujets.pl\",\"sha256\":\"~s\"},\"exclusions\":{\"empreinte\":\"~s\"},\"comptes\":{\"libelles_l1\":0,\"libelles_l2\":0}}", [Sha, Ex]),
    directory_file_path(T2, 'table_sujets.manifeste.json', FM), ecrire_lignes(FM, [M]),
    atomic_list_concat([R, '/e.jsonl'], E), atomic_list_concat([R, '/s_tv.jsonl'], S), lot(E, S, T2, Exit, Err),
    assertion(Exit == 0), assertion(Err == ""),
    lignes_json(S, Ds), forall(member(D, Ds), forall(member(X, D.designations), ( assertion(X.statut == "non_resolu"), assertion(X.notations == []) ))).
test(table_permutee_memes_designations) :-
    current_banc(R, T), atomic_list_concat([R, '/table_permutee'], T2), make_directory_path(T2),
    directory_file_path(T, 'table_sujets.pl', F), directory_file_path(T2, 'table_sujets.pl', F2),
    lire_fichier(F, Txt), split_string(Txt, "\n", "", Ls0), exclude(==(""), Ls0, Ls), reverse(Ls, Rev), ecrire_lignes(F2, Rev),
    sha256_fichier(F2, Sha), directory_file_path(T, 'table_sujets.manifeste.json', FM0), directory_file_path(T2, 'table_sujets.manifeste.json', FM2),
    lire_fichier(FM0, M0), sha256_fichier(F, ShaOld),
    atomics_to_string([ShaOld], Old), atomics_to_string([Sha], New), split_string(M0, "", "", [Brut]),
    ( sub_string(Brut, B, _, A, Old) -> sub_string(Brut, 0, B, _, Av), sub_string(Brut, _, A, 0, Ap), atomics_to_string([Av, New, Ap], M2) ; M2 = Brut ),
    ecrire_lignes(FM2, [M2]),
    atomic_list_concat([R, '/e.jsonl'], E), atomic_list_concat([R, '/s_ref.jsonl'], S1), atomic_list_concat([R, '/s_perm.jsonl'], S2),
    lot(E, S1, T, 0, _), lot(E, S2, T2, Exit, Err), assertion(Exit == 0), assertion(Err == ""),
    lignes_json(S1, D1), lignes_json(S2, D2),
    maplist([D, Dd]>>get_dict(designations, D, Dd), D1, Z1), maplist([D, Dd]>>get_dict(designations, D, Dd), D2, Z2), assertion(Z1 == Z2).

hexa_vide("0000000000000000000000000000000000000000000000000000000000000000").

:- end_tests(commande).

% ===============================================================================================================================
:- begin_tests(separation).

% Les fichiers que F charge par directive (use_module, ensure_loaded, consult, include, load_files), quels que soient les prédicats importés :
% xref_uses_file(Source, Spec, Chemin). prolog_xref rend '<not_found>' pour un fichier sans module : Spec est alors résolue depuis le dossier
% de F ; une spécification introuvable est rendue non_resolu(F, Spec) et fait échouer la garde (aucun chargement ignoré en silence).
% Limite : un chargement fait à l'exécution (corps de clause, initialization/1) n'est pas vu.
fichiers_charges(F, Ps) :-
    xref_source(F, [silent(true)]),
    findall(P, ( xref_uses_file(F, Spec, P0), chemin_charge(F, Spec, P0, P) ), Ps0),
    findall(P, xref_defined(F, _, imported(P)), Ps1),
    append(Ps0, Ps1, Ps2), sort(Ps2, Ps).
chemin_charge(_, _, P, P) :- P \== '<not_found>', !.
chemin_charge(F, Spec, _, P) :-
    file_directory_name(F, D),
    absolute_file_name(Spec, P, [relative_to(D), file_type(prolog), access(read), file_errors(fail)]), !.
chemin_charge(F, Spec, _, non_resolu(F, Spec)).

hors_de(Dossier, P) :- atom(P), \+ sub_atom(P, 0, _, _, Dossier).

% la garde elle-même : un fichier qui charge sans rien importer, ou un fichier sans module, est vu (positif) ; une bibliothèque seule ne
% viole rien (négatif) ; une spécification introuvable n'est pas ignorée (limite)
test(garde_voit_un_chargement_sans_import_et_un_fichier_sans_module) :-
    nouveau_dossier(D),
    atomic_list_concat([D, '/avec_module.pl'], M), ecrire_lignes(M, [":- module(avec_module, [p/0]).", "p."]),
    atomic_list_concat([D, '/sans_module.pl'], N), ecrire_lignes(N, ["q."]),
    atomic_list_concat([D, '/inclus.pl'], I), ecrire_lignes(I, ["r."]),
    forall(member(Directive-Cible, [":- use_module('avec_module', [])."-M, ":- ensure_loaded(sans_module)."-N, ":- consult(sans_module)."-N,
                                    ":- include(inclus)."-I, ":- load_files([avec_module], [])."-M]),
           ( atomic_list_concat([D, '/c.pl'], C), ecrire_lignes(C, [":- module(c, []).", Directive]),
             fichiers_charges(C, Ps), assertion(memberchk(Cible, Ps)), xref_clean(C) )),
    delete_directory_and_contents(D).
test(garde_une_bibliotheque_seule_ne_viole_rien) :-
    nouveau_dossier(D), atomic_list_concat([D, '/c.pl'], C),
    ecrire_lignes(C, [":- module(c, []).", ":- use_module(library(lists), [])."]),
    fichiers_charges(C, Ps), assertion(Ps \== []), assertion(forall(member(P, Ps), hors_de(D, P))),
    delete_directory_and_contents(D).
test(garde_un_chargement_introuvable_n_est_pas_ignore) :-
    nouveau_dossier(D), atomic_list_concat([D, '/c.pl'], C),
    ecrire_lignes(C, [":- module(c, []).", ":- use_module(absent, [])."]),
    fichiers_charges(C, Ps), assertion(Ps == [non_resolu(C, absent)]), assertion(\+ forall(member(P, Ps), hors_de(D, P))),
    delete_directory_and_contents(D).

test(s1_la_commande_de_figure_ne_charge_aucun_module_du_canal) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/socle'], Socle), atomic_list_concat([R, '/oedipamaas/sujets/'], Canal),
    findall(F, directory_member(Socle, F, [extensions([pl])]), Fs), assertion(Fs \== []),
    findall(P, ( member(F, Fs), fichiers_charges(F, Ps), member(P, Ps) ), Tous), assertion(Tous \== []),
    forall(member(P, Tous), assertion(hors_de(Canal, P))).
test(s1_aucun_fichier_du_socle_ne_nomme_le_canal) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/socle'], Socle),
    forall(( directory_member(Socle, F, [extensions([pl, py])]) ),
           ( lire_fichier(F, S), assertion(\+ sub_string(S, _, _, _, "oedipamaas/sujets")), assertion(\+ sub_string(S, _, _, _, "canal_sujets")) )).
test(le_canal_ne_charge_aucun_module_du_socle_ni_du_noyau) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/sujets'], Canal), atomic_list_concat([R, '/oedipamaas/socle'], Socle),
    findall(F, directory_member(Canal, F, [extensions([pl])]), Fs), assertion(Fs \== []),
    findall(P, ( member(F, Fs), fichiers_charges(F, Ps), member(P, Ps) ), Tous), assertion(Tous \== []),
    forall(member(P, Tous), assertion(hors_de(Socle, P))).
test(x0_la_commande_de_figure_est_intacte_dans_ce_depot) :-
    racine(R), process_create(path(git), ['-C', R, 'diff', '--quiet', 'HEAD~0', '--', 'oedipamaas/socle'], [process(P)]),
    process_wait(P, St), assertion(St == exit(0)).

:- end_tests(separation).

% ===============================================================================================================================
:- begin_tests(correspondances, [setup(nouveau_dossier(D)), cleanup(true)]).

sujets_ligne(Doc, Designations, L) :-
    H = "0123456789012345678901234567890123456789012345678901234567890123",
    L = obj([canal-"sujets", protocole_sujets-"1.0", document-Doc, designations-Designations, versions-obj(["table"-H, exclusions-H, regles-H])]).
desig(Doc, N, Statut, Notations, Provs, obj([id-Id, declaration-Decl, chaine-"x", forme_normalisee-"x", statut-Statut, notations-Notations, provenance-Provs, regles-[]])) :-
    format(string(Id), "~w/sujet/~d", [Doc, N]), ( N =:= 1 -> Decl = "titre" ; Decl = "sujet" ).
prv(N, obj([source-"iconclass", id-N, langue-"fr", libelle-"l"])).

ecrire_json_lignes(F, Ls) :- setup_call_cleanup(open(F, write, O, [encoding(utf8)]), forall(member(L, Ls), ( ecrire_json(O, L), nl(O) )), close(O)).

lot_a_la_main(Dir, Fig, Suj) :-
    atomic_list_concat([Dir, '/fig.jsonl'], Fig), atomic_list_concat([Dir, '/suj.jsonl'], Suj),
    ecrire_json_lignes(Fig, [ obj([document-"a", codes-[obj([notation-"71C131"]), obj([notation-"71C13"]), obj([notation-"71C1311"]), obj([notation-"25F23(LION)"]), obj([notation-"11H"])]]),
                              obj([document-"b", codes-[obj([notation-"94O21"])]]),
                              obj([document-"c", codes-[], erreur-obj([code-"texte_absent"])]) ]),
    prv("71C131", P1), prv("94O21", P2), prv("94O213", P3), prv("11H(JEROME)", P4),
    desig("a", 1, "designe_sous_hypothese(usage_conventionnel)", ["71C131"], [P1], Da1),
    desig("a", 2, "designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))", ["11H(JEROME)"], [P4], Da2),
    desig("b", 1, "ambigu(['94O21', '94O213'])", ["94O21", "94O213"], [P2, P3], Db1),
    desig("b", 2, "non_resolu", [], [], Db2),
    sujets_ligne("a", [Da1, Da2], La), sujets_ligne("b", [Db1, Db2], Lb), sujets_ligne("c", [], Lc),
    ecrire_json_lignes(Suj, [La, Lb, Lc]).

corr(F, Id1, Id2, Rel, Notation) :-
    lignes_json(F, Ds), member(D, Ds), get_dict(id_figure, D, Id1), get_dict(id_sujet, D, Id2), get_dict(relation, D, Rel),
    ( get_dict(notation_sujet, D.calcul, Notation) -> true ; Notation = aucune ).

test(les_quatre_relations_et_les_entrees_intactes, [nondet]) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), sha256_fichier(Fig, HF), sha256_fichier(Suj, HS),
    atomic_list_concat([Dir, '/c.jsonl'], C), lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C], Exit, Err),
    assertion(Exit == 0), assertion(Err == ""),
    corr(C, "a/fig/1", "a/sujet/1", R1, _), assertion(R1 == "meme_code"),
    corr(C, "a/fig/2", "a/sujet/1", R2, _), assertion(R2 == "code_plus_general"),
    corr(C, "a/fig/3", "a/sujet/1", R3, _), assertion(R3 == "code_plus_specifique"),
    corr(C, "a/fig/4", "a/sujet/1", R4, _), assertion(R4 == "sans_rapport_etabli"),
    corr(C, "a/fig/5", "a/sujet/2", R5, _), assertion(R5 == "code_plus_general"),              % 11H ancêtre de 11H(JEROME) : les clés comptent
    corr(C, "b/fig/1", "b/sujet/1", "meme_code", N6), !, assertion(N6 == "94O21"),
    findall(R, corr(C, "b/fig/1", "b/sujet/1", R, _), Rs), msort(Rs, RsT), assertion(RsT == ["code_plus_general", "meme_code"]),   % ambigu : une correspondance par notation reliée
    corr(C, "b/fig/1", "b/sujet/2", R7, _), assertion(R7 == "sans_rapport_etabli"),            % non_resolu : rien n'est relié
    sha256_fichier(Fig, HF2), sha256_fichier(Suj, HS2), assertion(HF == HF2), assertion(HS == HS2),
    delete_directory_and_contents(Dir).
test(aucun_statut_dans_une_correspondance) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c.jsonl'], C),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C], 0, _),
    lignes_json(C, Ds), forall(member(D, Ds), ( assertion(\+ get_dict(statut, D, _)), assertion(\+ get_dict(satisfaction, D, _)) )),
    delete_directory_and_contents(Dir).
test(determinisme_a_l_octet) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c1.jsonl'], C1), atomic_list_concat([Dir, '/c2.jsonl'], C2),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C1], 0, _),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C2], 0, _),
    lire_fichier(C1, A), lire_fichier(C2, B), assertion(A == B), delete_directory_and_contents(Dir).
test(documents_d_un_seul_cote_ne_donnent_rien_et_sont_listes) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c.jsonl'], C),
    ecrire_json_lignes(Fig, [obj([document-"a", codes-[]])]),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C], Exit, Err), assertion(Exit == 0),
    assertion(sub_string(Err, _, _, _, "aucune correspondance")),
    atom_concat(C, '.manifeste.json', M), setup_call_cleanup(open(M, read, St, [encoding(utf8)]), json_read_dict(St, D), close(St)),
    assertion(is_list(D.documents_sans_sujets)), assertion(is_list(D.documents_sans_figure)),
    assertion(( D.documents_sans_sujets \== [] ; D.documents_sans_figure \== [] )),
    delete_directory_and_contents(Dir).
test(document_en_double_refuse, [error(domain_error(documents_distincts, _))]) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c.jsonl'], C),
    ecrire_json_lignes(Fig, [obj([document-"a", codes-[]]), obj([document-"a", codes-[]])]),
    setup_call_cleanup(true, calculer_correspondances(Fig, Suj, C), delete_directory_and_contents(Dir)).
test(ligne_de_sujets_non_conforme_refusee) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c.jsonl'], C),
    ecrire_json_lignes(Suj, [obj([canal-"sujets", document-"a"])]),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C], Exit, _), assertion(Exit == 2),
    delete_directory_and_contents(Dir).
test(relations_unitaires) :-
    forall(member(F-N-R, [ '71C13'-'71C131'-code_plus_general, '71C131'-'71C131'-meme_code, '71C1311'-'71C131'-code_plus_specifique,
                           '25F23'-'25F23(LION)'-code_plus_general, '25F23(LION)'-'25F23'-code_plus_specifique,
                           '71C1'-'71E1'-sans_rapport_etabli, '7'-'71C131'-code_plus_general,
                           '11H'-'11H(JEROME)'-code_plus_general, '11H(JEROME)'-'11H(JEROME)121'-code_plus_general ]),
           ( relation_de_notations(F, N, Rel), assertion(Rel == R) )).
test(un_prefixe_qui_n_est_pas_un_ancetre) :-     % « 71C13 » n'est pas ancêtre de « 71C2 » ; « 71C1 » n'est pas ancêtre de « 71C » (c'est l'inverse)
    assertion(\+ notation_ancetre('71C13', '71C2')), assertion(notation_ancetre('71C', '71C1')), assertion(\+ notation_ancetre('71C1', '71C')).
test(lettre_doublee_et_cles_7_bis) :-            % § 7 bis : 11H et 11HH sont frères ; une clé ne préfixe pas une autre clé
    forall(member(F-N, [ '11H'-'11HH(BARBARA)', '11HH(BARBARA)'-'11H', '11H(JEROME)'-'11H(JEROME OF PRAGUE)', '11H(JEROME'-'11H(JEROME OF PRAGUE)',
                         '11H(JEROME OF PRAGUE)'-'11H(JEROME)' ]),
           ( assertion(\+ notation_ancetre(F, N)), relation_de_notations(F, N, Rel), assertion(Rel == sans_rapport_etabli) )),
    assertion(notation_ancetre('11HH', '11HH(BARBARA)')),
    assertion(notation_ancetre('11H', '11H(JEROME)')),
    assertion(\+ notation_ancetre('11H(JEROME)', '11H(JEROME)')).

:- end_tests(correspondances).

% ===============================================================================================================================
% Les décisions D1 à D11 du § 7 ter (docs/CANAL_SUJETS.md) : tests du développeur, sur un banc synthétique à part (celui des groupes
% précédents n'est pas modifié). Les valeurs attendues viennent du texte des décisions.
:- begin_tests(decisions_7ter, [setup(banc_7ter), cleanup(oublier_banc_7ter)]).

:- dynamic banc7/4.            % banc7(Racine, TableIntegree, TableFichier, FichierClasses)

lib7(f_01, '11H(LAZARUS)', "Lazarus of Bethany", "Lazare de Béthanie").
lib7(f_01, '11H(LAZARUS)9', "the raising of Lazarus", "la résurrection de Lazare").
lib7(f_01, '11HH(HELENA)', "the empress Helena", "l'impératrice Hélène").
lib7(f_01, '11HH(MARY MAGDALENE)', "the penitent Mary Magdalene", "Marie-Madeleine pénitente").
lib7(f_01, '11HH(MARY MAGDALENE)36', "Mary Magdalene washing the feet of Christ", "Marie-Madeleine lavant les pieds du Christ").
lib7(f_01, '11H(JEROME)', "the monk Jerome (Hieronymus)", "le moine Jérôme (Hieronymus)").
lib7(f_01, '11H(JEROME)12', "Saint Jerome in his study", "saint Jérôme dans son étude").
lib7(f_01, '11H(ÉLOI)', "the goldsmith Eligius", "l'orfèvre Éloi").
lib7(f_01, '11H(AGNES)', "the abbess Agnes", "l'abbesse Agnès").
lib7(f_01, '11HH(AGNES)', "the martyr Agnes", "la martyre Agnès").
lib7(f_5678, '71B42', "the Tower of Babel (Genesis 11:1-9)", "la tour de Babel (Genèse 11:1-9)").
lib7(f_5678, '71B44', "the dispersion of the nations (Genesis 11:8-9)", "la dispersion des peuples (Genèse 11:8-9)").
lib7(f_5678, '71C13', "the story of Abraham", "l'histoire d'Abraham").
lib7(f_5678, '71C131', "the sacrifice of Isaac (Genesis 22)", "le sacrifice d'Isaac (Genèse 22)").
lib7(f_5678, '71O331', "the prophecy of Immanuel (Isaiah 7:14)", "la prophétie d'Emmanuel (Isaiah 7:14)").
lib7(f_5678, '83(SHAKESPEARE, All\'s Well That Ends Well, Act 4, scene 4)', "Helena", "Helena").
lib7(f_9, '94O21', "Orpheus and Eurydice", "Orphée et Eurydice").
lib7(f_9, '94O22', "Orpheus and Eurydice", "Orphée et Eurydice").

ecrire_iconclass_7ter(Dir) :-
    forall(member(L, [fr, en]),
           ( atomic_list_concat([Dir, '/txt/', L], D), make_directory_path(D),
             forall(member(F, [f_5678, f_9, f_01]),
                    ( fichier_de(F, Suffixe), atomic_list_concat([D, '/txt_', L, '_', Suffixe, '.txt'], Fich),
                      setup_call_cleanup(open(Fich, write, O, [encoding(utf8)]),
                          forall(( lib7(F, N, En, Fr), ( L == en -> T = En ; T = Fr ) ), format(O, "~w|~w~n", [N, T])),
                          close(O)) )) )).

% l'extrait : (qid, notation, langue, libellé, classes)
extrait_7ter([
  l7("Q1", "11H(LAZARUS)9", "en", "Lazarus", []),                          % un épisode qui porte le nom du personnage (B1)
  l7("Q2", "11H(JEROME)", "fr", "Jérôme de Stridon", []),                  % un alias complet du personnage
  l7("Q3", "11H(JEROME)12", "fr", "Jérôme de Stridon", []),                % le même libellé sur un épisode
  l7("Q4", "11HH(MARY MAGDALENE)36", "en", "Mary Magdalene", []),
  l7("Q5", "71ZZ9", "en", "Hieronymus", []),                               % D5 : notation absente de L1
  l7("Q6", "11HH(...)7(+2)", "en", "The Glorification of the Virgin", []), % D5 : un modèle
  l7("Q7", "71C131", "en", "Tied Isaac", ["Q79218"]),                      % D6 : une sous-classe d'œuvre (triptyque), absente de la liste intégrée
  l7("Q8", "11H(LAZARUS)9", "en", "Lazarus painted", ["Q3305213"]),        % une peinture : exclue des deux façons
  l7("Q9", "71C131", "fr", "Isaac lié", ["Q1190554"])]).                   % un événement : gardée

ecrire_extrait_7ter(F) :-
    extrait_7ter(Ls),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
        forall(member(l7(Q, N, La, Lib, Cs), Ls),
               ( findall(S, ( member(C, Cs), format(string(S), "\"~w\"", [C]) ), Ss), atomic_list_concat(Ss, ',', Liste),
                 json_en_chaine(obj([qid-Q, notation-N, langue-La, libelle-Lib, type-"label"]), J0),
                 sub_string(J0, 0, _, 1, J1), format(O, "~s,\"classes\":[~w]}~n", [J1, Liste]) )),
        close(O)).

banc_7ter :-
    nouveau_dossier(R),
    atomic_list_concat([R, '/iconclass-data'], Ic), make_directory_path(Ic), ecrire_iconclass_7ter(Ic),
    atomic_list_concat([R, '/extrait.jsonl'], Ex), ecrire_extrait_7ter(Ex),
    atomic_list_concat([R, '/classes.json'], Cl),
    ecrire_lignes(Cl, ["{\"racines\":[\"Q4502142\"],\"date\":\"2026-12-20\",\"classes\":[{\"qid\":\"Q3305213\",\"libelle_fr\":\"peinture\",\"elements_dans_extrait\":9},{\"qid\":\"Q79218\",\"libelle_en\":\"triptych\"}]}"]),
    atomic_list_concat([R, '/requete.json'], Rq), ecrire_lignes(Rq, ["{\"requete\":\"synthetique\"}"]),
    atomic_list_concat([R, '/t_int'], T1), make_directory_path(T1),
    atomic_list_concat([R, '/t_fic'], T2), make_directory_path(T2),
    construire_table([sortie(T1), iconclass(Ic), extrait_l2(Ex), commit_iconclass('0123456789abcdef0123456789abcdef01234567')]),
    construire_table([sortie(T2), iconclass(Ic), extrait_l2(Ex), commit_iconclass('0123456789abcdef0123456789abcdef01234567'),
                      classes_oeuvre(Cl), requete_extrait(Rq)]),
    retractall(banc7(_, _, _, _)), assertz(banc7(R, T1, T2, Cl)),
    charger_table(T1).
oublier_banc_7ter :- ( banc7(R, _, _, _) -> delete_directory_and_contents(R) ; true ), retractall(banc7(_, _, _, _)).

b7(R) :- banc7(R, _, _, _), !.

% les assistants des autres groupes (locaux à leur unité) : copies pour ce groupe
lot(Entree, Sortie, Table, Exit, Err) :- lancer('commande_sujets.pl', ['--entree', Entree, '--sortie', Sortie, '--table', Table], Exit, Err).
hexa("0123456789012345678901234567890123456789012345678901234567890123").
ligne(Statut, Notations, Provenance, D) :-
    hexa(H),
    Des = _{id: "d/sujet/1", declaration: "titre", chaine: "x", forme_normalisee: "x", statut: Statut, notations: Notations, provenance: Provenance, regles: []},
    D = _{canal: "sujets", protocole_sujets: "1.0", document: "d", designations: [Des], versions: _{table: H, exclusions: H, regles: H}}.
prov(N, _{source: "iconclass", id: N, langue: "fr", libelle: "l"}).
sujets_ligne(Doc, Designations, L) :-
    hexa(H), L = obj([canal-"sujets", protocole_sujets-"1.0", document-Doc, designations-Designations, versions-obj(["table"-H, exclusions-H, regles-H])]).
desig(Doc, N, Statut, Notations, Provs, obj([id-Id, declaration-Decl, chaine-"x", forme_normalisee-"x", statut-Statut, notations-Notations, provenance-Provs, regles-[]])) :-
    format(string(Id), "~w/sujet/~d", [Doc, N]), ( N =:= 1 -> Decl = "titre" ; Decl = "sujet" ).
prv(N, obj([source-"iconclass", id-N, langue-"fr", libelle-"l"])).
ecrire_json_lignes(F, Ls) :- setup_call_cleanup(open(F, write, O, [encoding(utf8)]), forall(member(L, Ls), ( ecrire_json(O, L), nl(O) )), close(O)).
lot_a_la_main(Dir, Fig, Suj) :-
    atomic_list_concat([Dir, '/fig.jsonl'], Fig), atomic_list_concat([Dir, '/suj.jsonl'], Suj),
    ecrire_json_lignes(Fig, [ obj([document-"a", codes-[obj([notation-"71C131"]), obj([notation-"71C13"])]]),
                              obj([document-"b", codes-[obj([notation-"94O21"])]]),
                              obj([document-"c", codes-[], erreur-obj([code-"texte_absent"])]) ]),
    prv("71C131", P1), prv("94O21", P2), prv("94O22", P3),
    desig("a", 1, "designe_sous_hypothese(usage_conventionnel)", ["71C131"], [P1], Da1),
    desig("b", 1, "ambigu(['94O21', '94O22'], [usage_conventionnel])", ["94O21", "94O22"], [P2, P3], Db1),
    sujets_ligne("a", [Da1], La), sujets_ligne("b", [Db1], Lb), sujets_ligne("c", [], Lc),
    ecrire_json_lignes(Suj, [La, Lb, Lc]).
t7(Sorte, Langue, Chaine, Statut, Ns, Prov) :- designer(Langue, Sorte, Chaine, designation(Statut, Ns, Prov, _, _)).
nom_seul(designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))).

% --- D1 : un nom de personnage ne désigne jamais un épisode --------------------------------------------------------------------------
test(d1_precondition_les_homonymes_d_episode_existent) :-
    assertion(entree_de_forme("helena", e(iconclass, _, en, _, '83(SHAKESPEARE, All\'s Well That Ends Well, Act 4, scene 4)'))),
    assertion(entree_de_forme("lazarus", e(wikidata, 'Q1', en, _, '11H(LAZARUS)9'))),
    assertion(entree_de_forme("mary magdalene", e(wikidata, 'Q4', en, _, '11HH(MARY MAGDALENE)36'))).
test(d1_helena_designe_le_personnage_jamais_la_scene) :-
    nom_seul(S),
    forall(member(La, [en, fr, aucune]),
           ( t7(titre, La, "Helena", St, Ns, _), assertion(St == S), assertion(Ns == ['11HH(HELENA)']) )).
test(d1_lazarus_et_mary_magdalene) :-
    nom_seul(S),
    t7(titre, en, "Lazarus", S1, N1, _), assertion(S1 == S), assertion(N1 == ['11H(LAZARUS)']),
    t7(titre, en, "Mary Magdalene", S2, N2, _), assertion(S2 == S), assertion(N2 == ['11HH(MARY MAGDALENE)']).
test(d1_ambigu_entre_personnages_seulement) :-
    t7(titre, fr, "Agnes", S, Ns, _),
    assertion(S = ambigu(['11H(AGNES)', '11HH(AGNES)'], [designation_partielle(nom_seul)])), assertion(Ns == ['11H(AGNES)', '11HH(AGNES)']).
test(d1_un_libelle_de_personnage_designe_les_personnages_seuls) :-
    t7(titre, fr, "Jérôme de Stridon", S, Ns, Prov),
    assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['11H(JEROME)']),     % jamais 11H(JEROME)12, de même libellé
    assertion(memberchk(e(wikidata, 'Q2', fr, _, '11H(JEROME)'), Prov)), assertion(\+ memberchk(e(_, _, _, _, '11H(JEROME)12'), Prov)).
test(d1_contre_exemple_un_libelle_d_episode_se_designe_comme_avant) :-
    t7(titre, en, "The raising of Lazarus", S, Ns, _), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['11H(LAZARUS)9']).
test(d1_regle_avant_l_egalite_de_libelle_et_apres_la_reference) :-
    t7(titre, en, "Helena (Gn 22)", S, Ns, _),            % la référence passe d'abord ; le nom de personnage n'y est pas compatible (D4)
    assertion(S = ambigu(_, _)), assertion(memberchk('71C131', Ns)), assertion(memberchk('11HH(HELENA)', Ns)).

% --- D2 : « seul nom propre » : préfixe de saint, accents, langue de la provenance ------------------------------------------------------
test(d2_saint_jerome_egale_la_cle) :-
    nom_seul(S),
    forall(member(La-Ch, [fr-"Saint Jérôme", en-"Saint Jerome", en-"St. Jerome", en-"St Jerome", fr-"Sainte Jérôme", fr-"Ste Jérôme", fr-"JÉRÔME"]),
           ( t7(titre, La, Ch, St, Ns, _), assertion(St == S), assertion(Ns == ['11H(JEROME)']) )).
test(d2_les_accents_sont_otes_des_deux_cotes) :-
    nom_seul(S),
    t7(titre, fr, "Eloi", S1, N1, _), assertion(S1 == S), assertion(N1 == ['11H(ÉLOI)']),
    t7(titre, fr, "Saint Éloi", S2, N2, _), assertion(S2 == S), assertion(N2 == ['11H(ÉLOI)']).
test(d2_contre_exemples_pas_de_prefixe_collant_ni_de_prefixe_seul) :-
    t7(titre, fr, "Saintjerome", S1, _, _), assertion(S1 == non_resolu),
    t7(titre, fr, "Saint", S2, _, _), assertion(S2 == non_resolu),
    t7(titre, fr, "Saint Jérôme par Rubens", S3, _, _), assertion(S3 == non_resolu).
test(d2_la_provenance_d_une_cle_porte_la_langue_de_la_declaration) :-
    t7(titre, fr, "Saint Jérôme", _, _, P1), assertion(P1 == [e(iconclass, '11H(JEROME)', fr, "JEROME", '11H(JEROME)')]),
    t7(titre, en, "Saint Jerome", _, _, P2), assertion(P2 == [e(iconclass, '11H(JEROME)', en, "JEROME", '11H(JEROME)')]),
    t7(titre, aucune, "Jerome", _, _, P3),          % sans langue de document : une entrée par langue admise
    assertion(P3 == [e(iconclass, '11H(JEROME)', en, "JEROME", '11H(JEROME)'), e(iconclass, '11H(JEROME)', fr, "JEROME", '11H(JEROME)')]).
test(d2_jamais_mul_dans_la_sortie_de_la_commande) :-
    b7(R), atomic_list_concat([R, '/e_d2.jsonl'], E), atomic_list_concat([R, '/s_d2.jsonl'], S),
    atomic_list_concat([R, '/t_int'], T),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Saint Jérôme\",\"langue\":\"fr\"}", "{\"id\":\"b\",\"titre\":\"Jerome\"}"]),
    lot(E, S, T, Exit, _), assertion(Exit == 0),
    lire_fichier(S, Txt), assertion(\+ sub_string(Txt, _, _, _, "mul")),
    lignes_json(S, Ds), forall(( member(D, Ds), member(X, D.designations), member(P, X.provenance) ), assertion(memberchk(P.langue, ["fr", "en"]))),
    forall(member(D, Ds), ( valider_ligne(D, Es), assertion(Es == []) )).
test(d2_le_schema_n_admet_plus_mul) :-
    hexa(H), P = _{source: "iconclass", id: "11H(JEROME)", langue: "mul", libelle: "JEROME"},
    Des = _{id: "d/sujet/1", declaration: "titre", chaine: "x", forme_normalisee: "x", statut: "designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))",
            notations: ["11H(JEROME)"], provenance: [P], regles: []},
    L = _{canal: "sujets", protocole_sujets: "1.0", document: "d", designations: [Des], versions: _{table: H, exclusions: H, regles: H}},
    valider_ligne(L, Es), assertion(Es \== []).

% --- D3 : la référence nue ne vaut que pour `sujet` --------------------------------------------------------------------------------
test(d3_reference_nue_dans_un_titre_n_est_pas_un_declare) :-
    forall(member(Sorte, [titre, titre_texte]),
           forall(member(La-Ch, [en-"Is 7", en-"Isaiah 7", fr-"Genèse 22", en-"Genesis 22", fr-"Gn 22"]),
                  ( t7(Sorte, La, Ch, St, Ns, _), assertion(St == non_resolu), assertion(Ns == []) ))).
test(d3_reference_nue_dans_sujet_est_un_declare) :-
    t7(sujet, en, "Is 7", S1, N1, _), assertion(S1 = declare(reference('isaiah 7'))), assertion(N1 == ['71O331']),
    t7(sujet, fr, "Genèse 22", S2, N2, _), assertion(S2 = declare(reference('genesis 22'))), assertion(N2 == ['71C131']).
test(d3_la_parenthese_finale_compte_dans_un_titre) :-
    t7(titre, en, "Portrait (Is 7)", S, N, _), assertion(S = declare(reference('isaiah 7'))), assertion(N == ['71O331']),
    t7(titre_texte, fr, "Paysage (Gn 22)", S2, N2, _), assertion(S2 = declare(_)), assertion(N2 == ['71C131']).
test(d3_designer_3_est_la_lecture_prudente_titre) :-
    designer(en, "Is 7", designation(S, _, _, _, _)), assertion(S == non_resolu).

% --- D4 : conflit entre référence et libellé ---------------------------------------------------------------------------------------
test(d4_la_tour_de_babel_gn_22_n_est_pas_un_declare) :-
    t7(titre, fr, "La Tour de Babel (Gn 22)", S, Ns, Prov),
    assertion(S = ambigu(['71B42', '71C131'], _)), assertion(Ns == ['71B42', '71C131']),
    S = ambigu(_, Fond), assertion(memberchk(reference('genesis 22'), Fond)), assertion(memberchk(usage_conventionnel, Fond)),
    assertion(memberchk(e(iconclass, '71B42', fr, _, '71B42'), Prov)), assertion(memberchk(e(iconclass, '71C131', fr, _, '71C131'), Prov)).
test(d4_forme_compatible_ou_vide_ou_non_designante_garde_le_declare) :-
    forall(member(Ch, ["Le Sacrifice d'Isaac (Gn 22)",          % même notation
                       "L'histoire d'Abraham (Gn 22)",          % 71C13 est un ancêtre de 71C131
                       "Paysage (Gn 22)",                       % la forme ne désigne rien
                       "(Gn 22)"]),                             % forme vide
           ( t7(titre, fr, Ch, S, Ns, _), assertion(S = declare(reference('genesis 22'))), assertion(Ns == ['71C131'] ) )).
test(d4_une_reference_a_versets_que_la_table_n_associe_pas_laisse_la_forme_decider) :-
    t7(titre, fr, "Le Sacrifice d'Isaac (Gn 22:1-19)", S, Ns, _), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71C131']).
test(d4_reference_non_associee_laisse_la_forme_decider) :-
    t7(titre, fr, "La Tour de Babel (Gn 30)", S, Ns, _), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71B42']).

% --- D9 : `ambigu` garde son fondement -----------------------------------------------------------------------------------------------
test(d9_ambigu_par_reference_dit_la_reference) :-
    t7(sujet, fr, "Gn 11", S, Ns, _), assertion(S = ambigu(['71B42', '71B44'], [reference('genesis 11')])), assertion(Ns == ['71B42', '71B44']).
test(d9_ambigu_par_egalite_et_par_prefixe) :-
    t7(titre, en, "Orpheus and Eurydice", S1, N1, _), assertion(S1 == ambigu(['94O21', '94O22'], [usage_conventionnel])), assertion(N1 == ['94O21', '94O22']),
    t7(titre, en, "Orpheus and Eurydice by Rubens", S2, _, _), assertion(S2 == ambigu(['94O21', '94O22'], [designation_partielle(prefixe_de_titre)])).
test(d9_les_regles_de_normalisation_restent_dans_la_sortie) :-
    designer(en, titre, "The Orpheus and Eurydice (Gn 30)", designation(_, _, _, _, Rg)),
    assertion(Rg == [casse_espaces_apostrophes, article_initial, reference_finale]).
test(d9_le_validateur_lit_le_fondement) :-
    prov("94O21", P1), prov("94O22", P2),
    forall(member(Fond, ["[usage_conventionnel]", "[designation_partielle(prefixe_de_titre)]", "[usage_conventionnel, reference('genesis 22')]"]),
           ( format(string(St), "ambigu(['94O21', '94O22'], ~s)", [Fond]), ligne(St, ["94O21", "94O22"], [P1, P2], D), valider_ligne(D, Es), assertion(Es == []) )),
    forall(member(Fond, ["[]", "[inconnu]", "[usage_conventionnel, usage_conventionnel]", "[reference('genesis 22'), usage_conventionnel]", "[designation_partielle(sous_chaine)]", "usage_conventionnel"]),
           ( format(string(St), "ambigu(['94O21', '94O22'], ~s)", [Fond]), ligne(St, ["94O21", "94O22"], [P1, P2], D), valider_ligne(D, Es), assertion(Es \== []) )).
test(d9_un_fondement_nom_seul_ne_porte_que_des_personnages) :-
    prov("11H(AGNES)", P1), prov("11HH(AGNES)", P2), prov("11H(AGNES)9", P3),
    ligne("ambigu(['11H(AGNES)', '11HH(AGNES)'], [designation_partielle(nom_seul)])", ["11H(AGNES)", "11HH(AGNES)"], [P1, P2], D), valider_ligne(D, Es), assertion(Es == []),
    ligne("ambigu(['11H(AGNES)', '11H(AGNES)9'], [designation_partielle(nom_seul)])", ["11H(AGNES)", "11H(AGNES)9"], [P1, P3], D2), valider_ligne(D2, Es2), assertion(Es2 \== []).

% --- D10 : une clé suivie d'une clé -----------------------------------------------------------------------------------------------------
test(d10_une_cle_suivie_d_une_seconde_cle_descend_de_la_premiere) :-
    assertion(notation_ancetre('25F23(LION)', '25F23(LION)(+12)')),
    assertion(notation_ancetre('25F23', '25F23(LION)(+12)')),
    assertion(\+ notation_ancetre('25F23(LION)(+12)', '25F23(LION)')),
    assertion(\+ notation_ancetre('25F23(LION)', '25F23(LION)')),
    relation_de_notations('25F23(LION)', '25F23(LION)(+12)', R1), assertion(R1 == code_plus_general),
    relation_de_notations('25F23(LION)(+12)', '25F23(LION)', R2), assertion(R2 == code_plus_specifique),
    assertion(\+ notation_ancetre('25F23(LION)', '25F23(LIONNE)')).

% --- D5 : L2 ne garde que des notations de L1 -----------------------------------------------------------------------------------------
test(d5_notations_absentes_de_l1_modeles_compris_sont_exclues_et_comptees) :-
    banc7(_, T1, _, _), manifeste(T1, M), directory_file_path(T1, 'table_sujets.pl', F),
    assertion(M.comptes.l2_rejetees.notation_absente_de_l1 =:= 2),
    assertion(\+ faits(F, libelle_wikidata('Q5', _, _, _, _))), assertion(\+ faits(F, libelle_wikidata('Q6', _, _, _, _))),
    assertion(\+ get_dict(l2_notation_absente_de_l1, M.comptes, _)),
    t7(titre, en, "The Glorification of the Virgin", S1, _, _), assertion(S1 == non_resolu),
    t7(titre, en, "Hieronymus", S2, _, _), assertion(S2 == non_resolu).
test(d5_le_motif_de_l_oeuvre_precede_celui_de_la_notation_absente) :-          % une œuvre à notation absente de L1 est comptée comme œuvre
    b7(R), nouveau_dossier(T), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait_d5.jsonl'], Ex),
    ecrire_lignes(Ex, ["{\"qid\":\"Q1\",\"notation\":\"71ZZ9\",\"langue\":\"fr\",\"libelle\":\"x\",\"type\":\"label\",\"classes\":[\"Q3305213\"]}",
                       "{\"qid\":\"Q2\",\"notation\":\"71ZZ8\",\"langue\":\"fr\",\"libelle\":\"y\",\"type\":\"label\",\"classes\":[]}"]),
    construire_table([sortie(T), iconclass(Ic), extrait_l2(Ex)]),
    manifeste(T, M), assertion(M.comptes.l2_rejetees.element_oeuvre =:= 1), assertion(M.comptes.l2_rejetees.notation_absente_de_l1 =:= 1),
    assertion(M.avertissements \== []),                                          % aucune ligne L2 retenue : dit au manifeste
    delete_directory_and_contents(T).

% --- D6 : classes d'œuvre fermées par sous-classes ------------------------------------------------------------------------------------
test(d6_sans_l_option_la_liste_integree_est_ecrite_au_manifeste) :-
    banc7(_, T1, _, _), manifeste(T1, M), C = M.sources.wikidata.classes_oeuvre,
    assertion(C.origine == "liste intégrée, P31 direct"), assertion(C.fichier == null), assertion(C.sha256 == null), assertion(C.nombre =:= 17),
    assertion(length(M.sources.wikidata.classes_oeuvre_exclues, 17)),
    directory_file_path(T1, 'table_sujets.pl', F), assertion(faits(F, libelle_wikidata('Q7', en, label, _, '71C131'))),     % Q79218 : non listée, gardée
    assertion(\+ faits(F, libelle_wikidata('Q8', _, _, _, _))),
    assertion(M.comptes.l2_elements_oeuvres_exclus =:= 1), assertion(M.comptes.l2_elements_oeuvres_par_classe.'Q3305213' =:= 1).
test(d6_avec_l_option_le_manifeste_dit_le_fichier_son_empreinte_le_nombre_et_les_comptes_par_classe) :-
    banc7(_, _, T2, Cl), manifeste(T2, M), C = M.sources.wikidata.classes_oeuvre, sha256_fichier(Cl, Sha),
    atom_string(Cl, ClS), assertion(C.fichier == ClS), assertion(C.sha256 == Sha), assertion(C.nombre =:= 2),
    assertion(sub_string(C.origine, 0, _, _, "fichier")),
    findall(Q, member(_{qid: Q}, M.sources.wikidata.classes_oeuvre_exclues), Qs0), msort(Qs0, Qs), assertion(Qs == ["Q3305213", "Q79218"]),
    directory_file_path(T2, 'table_sujets.pl', F),
    assertion(\+ faits(F, libelle_wikidata('Q7', _, _, _, _))), assertion(\+ faits(F, libelle_wikidata('Q8', _, _, _, _))),
    assertion(faits(F, libelle_wikidata('Q9', fr, label, _, '71C131'))),
    assertion(M.comptes.l2_elements_oeuvres_exclus =:= 2),
    assertion(M.comptes.l2_elements_oeuvres_par_classe.'Q79218' =:= 1), assertion(M.comptes.l2_elements_oeuvres_par_classe.'Q3305213' =:= 1),
    assertion(M.comptes.l2_rejetees.element_oeuvre =:= 2).
test(d6_la_table_ne_depend_pas_de_la_liste_integree_quand_un_fichier_est_donne) :-          % le fichier remplace la liste : Q3305213 y est, Q93184 non
    b7(R), nouveau_dossier(T), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait_d6.jsonl'], Ex), atomic_list_concat([R, '/classes_d6.json'], Cl),
    ecrire_lignes(Ex, ["{\"qid\":\"Q1\",\"notation\":\"71C131\",\"langue\":\"fr\",\"libelle\":\"dessin\",\"type\":\"label\",\"classes\":[\"Q93184\"]}"]),
    ecrire_lignes(Cl, ["{\"classes\":[{\"qid\":\"Q3305213\"}]}"]),
    construire_table([sortie(T), iconclass(Ic), extrait_l2(Ex), classes_oeuvre(Cl)]),
    manifeste(T, M), assertion(M.comptes.l2_elements_oeuvres_exclus =:= 0), assertion(M.comptes.libelles_l2 =:= 1),
    delete_directory_and_contents(T).
test(d6_fichier_de_classes_mal_forme_refuse) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait.jsonl'], Ex),
    forall(member(Contenu, ["{\"racines\":[\"Q1\"]}", "{\"classes\":[]}", "{\"classes\":[{\"qid\":\"peinture\"}]}", "{\"classes\":[{\"libelle\":\"x\"}]}", "{\"classes\":\"Q1\"}", "[]", "pas du json"]),
           ( atomic_list_concat([R, '/classes_mal.json'], Cl), ecrire_lignes(Cl, [Contenu]), nouveau_dossier(T),
             assertion(catch(( construire_table([sortie(T), iconclass(Ic), extrait_l2(Ex), classes_oeuvre(Cl)]), fail ), error(_, _), true)),
             directory_file_path(T, 'table_sujets.pl', FT), assertion(\+ exists_file(FT)),
             delete_directory_and_contents(T) )),
    nouveau_dossier(T2),
    assertion(catch(( construire_table([sortie(T2), iconclass(Ic), extrait_l2(Ex), classes_oeuvre('/inexistant/classes.json')]), fail ), error(existence_error(file, _), _), true)),
    delete_directory_and_contents(T2).
test(d6_option_de_la_ligne_de_commande) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait.jsonl'], Ex), atomic_list_concat([R, '/classes.json'], Cl),
    nouveau_dossier(T),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--classes-oeuvre', Cl, '--sortie', T], Exit, Err), assertion(Exit == 0), assertion(Err == ""),
    manifeste(T, M), assertion(M.sources.wikidata.classes_oeuvre.nombre =:= 2),
    delete_directory_and_contents(T).
test(d6_la_construction_est_lineaire_en_la_taille_de_l_extrait, [condition(true)]) :-
    % la version d'origine (listes, memberchk) était quadratique : 11 minutes pour l'extrait v2 ; ici 80 000 lignes, 40 000 éléments, 20 000 œuvres
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait_gros.jsonl'], Ex), atomic_list_concat([R, '/classes_gros.json'], Cl),
    setup_call_cleanup(open(Ex, write, O, [encoding(utf8)]),
        forall(between(1, 40000, I),
               ( ( I mod 2 =:= 0 -> Classe = "Q79218" ; Classe = "Q1190554" ),
                 forall(member(La, [fr, en]),
                        format(O, "{\"qid\":\"Q~d\",\"notation\":\"71C131\",\"langue\":\"~w\",\"libelle\":\"libelle ~d\",\"type\":\"label\",\"classes\":[\"~s\"]}~n", [I, La, I, Classe]) ))),
        close(O)),
    ecrire_lignes(Cl, ["{\"classes\":[{\"qid\":\"Q79218\"}]}"]),
    nouveau_dossier(T), get_time(T0),
    construire_table([sortie(T), iconclass(Ic), extrait_l2(Ex), classes_oeuvre(Cl)]),
    get_time(T1), Duree is T1 - T0,
    manifeste(T, M), assertion(M.comptes.l2_elements_oeuvres_exclus =:= 20000), assertion(M.comptes.l2_elements_gardes =:= 20000),
    assertion(M.comptes.l2_elements_oeuvres_par_classe.'Q79218' =:= 20000), assertion(M.comptes.l2_lignes_lues =:= 80000),
    assertion(Duree < 60),
    delete_directory_and_contents(T).

% --- D7 : correspondances, lots sans document commun ; figures en erreur ou sans code comptées ---------------------------------------------
test(d7_deux_lots_sans_document_commun_sont_refuses_et_rien_n_est_ecrit) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, _), atomic_list_concat([Dir, '/c.jsonl'], C),
    atomic_list_concat([Dir, '/suj_autre.jsonl'], Autre),
    prv("71C131", P1), desig("x", 1, "designe_sous_hypothese(usage_conventionnel)", ["71C131"], [P1], Dx), sujets_ligne("x", [Dx], Lx),
    ecrire_json_lignes(Autre, [Lx]),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Autre, '--sortie', C], Exit, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "lot")),
    assertion(\+ exists_file(C)), atom_concat(C, '.manifeste.json', M), assertion(\+ exists_file(M)),
    atom_concat(C, '.partiel', Pa), assertion(\+ exists_file(Pa)),
    assertion(catch(( calculer_correspondances(Fig, Autre, C), fail ), error(domain_error(lot_commun, _), _), true)),
    % un fichier de sujets vide : aucun document commun non plus
    atomic_list_concat([Dir, '/suj_vide.jsonl'], Vide), ecrire_lignes(Vide, []),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Vide, '--sortie', C], Exit2, _), assertion(Exit2 == 2), assertion(\+ exists_file(C)),
    delete_directory_and_contents(Dir).
test(d7_un_seul_document_commun_suffit) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c.jsonl'], C),
    ecrire_json_lignes(Fig, [obj([document-"a", codes-[obj([notation-"71C131"])]]), obj([document-"zzz", codes-[]])]),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C], Exit, _), assertion(Exit == 0),
    delete_directory_and_contents(Dir).
test(d7_les_figures_en_erreur_et_sans_code_sont_comptees) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c.jsonl'], C),
    ecrire_json_lignes(Fig, [ obj([document-"a", codes-[obj([notation-"71C131"])]]),
                              obj([document-"b", codes-[]]),                                            % sans code, sans erreur
                              obj([document-"c", codes-[], erreur-obj([code-"texte_absent"])]),         % en erreur
                              obj([document-"d", erreur-obj([code-"autre"])]),                          % en erreur, sans champ codes
                              obj([document-"e", codes-[], erreur-null]) ]),                            % sans code (erreur nulle)
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C], Exit, _), assertion(Exit == 0),
    atom_concat(C, '.manifeste.json', M), setup_call_cleanup(open(M, read, St, [encoding(utf8)]), json_read_dict(St, D), close(St)),
    assertion(D.figures_en_erreur =:= 2), assertion(D.figures_sans_code =:= 2),
    delete_directory_and_contents(Dir).

% --- D8 : entrées protégées --------------------------------------------------------------------------------------------------------------
test(d8_commande_sujets_refuse_une_sortie_egale_a_l_entree) :-
    b7(R), atomic_list_concat([R, '/t_int'], T), nouveau_dossier(Dir), atomic_list_concat([Dir, '/e.jsonl'], E),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Judith\"}"]), sha256_fichier(E, H0),
    lot(E, E, T, Exit, Err), assertion(Exit == 2), assertion(Err \== ""),
    sha256_fichier(E, H1), assertion(H0 == H1),
    atom_concat(E, '.manifeste.json', M), assertion(\+ exists_file(M)), atom_concat(E, '.partiel', Pa), assertion(\+ exists_file(Pa)),
    % le manifeste de sortie qui serait une entrée
    atomic_list_concat([Dir, '/x.jsonl'], X), atom_concat(X, '.manifeste.json', XM), ecrire_lignes(XM, ["{\"id\":\"a\",\"titre\":\"Judith\"}"]), sha256_fichier(XM, H2),
    lot(XM, X, T, Exit2, _), assertion(Exit2 == 2), sha256_fichier(XM, H3), assertion(H2 == H3), assertion(\+ exists_file(X)),
    % la sortie par un lien symbolique vers l'entrée
    atomic_list_concat([Dir, '/lien.jsonl'], Lien), link_file(E, Lien, symbolic),
    lot(E, Lien, T, Exit3, _), assertion(Exit3 == 2), sha256_fichier(E, H4), assertion(H0 == H4),
    % un des fichiers de la table
    directory_file_path(T, 'table_sujets.pl', FT), sha256_fichier(FT, HT0),
    lot(E, FT, T, Exit4, _), assertion(Exit4 == 2), sha256_fichier(FT, HT1), assertion(HT0 == HT1),
    delete_directory_and_contents(Dir).
test(d8_correspondances_refuse_une_sortie_egale_a_une_entree) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), sha256_fichier(Fig, HF), sha256_fichier(Suj, HS),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', Fig], E1, _), assertion(E1 == 2),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', Suj], E2, _), assertion(E2 == 2),
    sha256_fichier(Fig, HF2), sha256_fichier(Suj, HS2), assertion(HF == HF2), assertion(HS == HS2),
    atom_concat(Fig, '.manifeste.json', FM), assertion(\+ exists_file(FM)),
    % la sortie dont le manifeste serait l'entrée de sujets
    atomic_list_concat([Dir, '/c.jsonl'], C), atom_concat(C, '.manifeste.json', CM), copy_file(Suj, CM), sha256_fichier(CM, HC),
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', CM, '--sortie', C], E3, _), assertion(E3 == 2),
    sha256_fichier(CM, HC2), assertion(HC == HC2), assertion(\+ exists_file(C)),
    delete_directory_and_contents(Dir).
test(d8_construire_table_refuse_une_sortie_egale_a_une_entree) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait.jsonl'], Ex),
    nouveau_dossier(T), directory_file_path(T, 'table_sujets.manifeste.json', Choc), copy_file(Ex, Choc), sha256_fichier(Choc, H0),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Choc, '--sortie', T], Exit, Err), assertion(Exit == 2), assertion(Err \== ""),
    sha256_fichier(Choc, H1), assertion(H0 == H1), directory_file_path(T, 'table_sujets.pl', FT), assertion(\+ exists_file(FT)),
    % le fichier de classes ou de requête qui serait la sortie
    directory_file_path(T, 'table_sujets.pl', Choc2), atomic_list_concat([R, '/classes.json'], Cl), copy_file(Cl, Choc2), sha256_fichier(Choc2, H2),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--classes-oeuvre', Choc2, '--sortie', T], Exit2, _), assertion(Exit2 == 2),
    sha256_fichier(Choc2, H3), assertion(H2 == H3),
    delete_directory_and_contents(T).
test(d8_l_empreinte_de_l_entree_du_manifeste_est_celle_de_l_entree_telle_que_lue) :-
    b7(R), atomic_list_concat([R, '/t_int'], T), nouveau_dossier(Dir), atomic_list_concat([Dir, '/e.jsonl'], E), atomic_list_concat([Dir, '/s.jsonl'], S),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Judith\"}"]), sha256_fichier(E, H0),
    lot(E, S, T, 0, _), atom_concat(S, '.manifeste.json', M), setup_call_cleanup(open(M, read, St, [encoding(utf8)]), json_read_dict(St, D), close(St)),
    assertion(D.entree.sha256 == H0), delete_directory_and_contents(Dir).

% --- D11 ----------------------------------------------------------------------------------------------------------------------------------
test(d11_le_manifeste_de_table_porte_l_empreinte_du_fichier_de_requete) :-
    banc7(R, T1, T2, _), manifeste(T2, M), atomic_list_concat([R, '/requete.json'], Rq), sha256_fichier(Rq, Sha),
    atom_string(Rq, RqS), assertion(M.sources.wikidata.requete.chemin == RqS), assertion(M.sources.wikidata.requete.sha256 == Sha),
    manifeste(T1, M1), assertion(M1.sources.wikidata.requete == null).
test(d11_le_fichier_de_requete_absent_est_refuse) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait.jsonl'], Ex), nouveau_dossier(T),
    assertion(catch(( construire_table([sortie(T), iconclass(Ic), extrait_l2(Ex), requete_extrait('/inexistant/requete.json')]), fail ), error(existence_error(file, _), _), true)),
    delete_directory_and_contents(T).
test(d11_en_ligne_de_commande_la_requete_est_un_fichier_et_son_absence_donne_le_code_2) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait.jsonl'], Ex),
    atomic_list_concat([R, '/requete.json'], Rq), sha256_fichier(Rq, Sha),
    nouveau_dossier(T), lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--requete-extrait', Rq, '--sortie', T], Exit, Err),
    assertion(Exit == 0), assertion(Err == ""), manifeste(T, M), assertion(M.sources.wikidata.requete.sha256 == Sha),
    nouveau_dossier(T2), lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--requete-extrait', '/inexistant/requete.rq', '--sortie', T2], Exit2, Err2),
    assertion(Exit2 == 2), assertion(Err2 \== ""), directory_file_path(T2, 'table_sujets.pl', FT), assertion(\+ exists_file(FT)),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--fichier-requete', Rq, '--sortie', T2], Exit3, _), assertion(Exit3 == 2),
    delete_directory_and_contents(T), delete_directory_and_contents(T2).
test(d11_la_liste_integree_egale_la_liste_fermee_du_manifeste_v2, [condition(exists_file('/home/user/donnees/ressources/wikidata_iconclass_2012/MANIFESTE_v2_2026-12-20.json'))]) :-
    F = '/home/user/donnees/ressources/wikidata_iconclass_2012/MANIFESTE_v2_2026-12-20.json',
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)),
    findall(Q, ( member(D, M.classes_d_oeuvre_liste_fermee.qid), atom_string(Q, D.qid) ), L0), L0 \== [], sort(L0, Attendu),
    classes_oeuvre_integrees(Integre), assertion(Integre == Attendu), assertion(length(Integre, 17)).
test(d11_les_documents_dont_un_texte_est_ignore_faute_de_genre_sont_comptes) :-
    b7(R), atomic_list_concat([R, '/t_int'], T), nouveau_dossier(Dir), atomic_list_concat([Dir, '/e.jsonl'], E), atomic_list_concat([Dir, '/s.jsonl'], S),
    ecrire_lignes(E, ["{\"id\":\"a\",\"texte\":\"Judith\"}",                                      % ignoré : pas de genre
                      "{\"id\":\"b\",\"texte\":\"Judith\",\"genre\":\"cartel\"}",                 % genre connu, autre que titre : pas une déclaration, mais pas faute de genre
                      "{\"id\":\"c\",\"texte\":\"Judith\",\"genre\":\"titre\"}",                  % déclaration
                      "{\"id\":\"d\",\"texte\":\"  \"}",                                          % vide : rien à ignorer
                      "{\"id\":\"e\",\"titre\":\"Judith\",\"texte\":\"Orphée\"}"]),               % ignoré : pas de genre
    lot(E, S, T, Exit, _), assertion(Exit == 0),
    atom_concat(S, '.manifeste.json', M), setup_call_cleanup(open(M, read, St, [encoding(utf8)]), json_read_dict(St, D), close(St)),
    assertion(D.documents_texte_ignore_sans_genre =:= 2), valider_manifeste(D, Es), assertion(Es == []),
    delete_directory_and_contents(Dir).


% --- D12 : personnage et référence en conflit ---------------------------------------------------------------------------------------------
test(d12_un_nom_de_personnage_suivi_d_une_reference_en_conflit_donne_un_ambigu_valide) :-
    t7(titre, en, "Helena (Gn 22)", S, Ns, _),
    assertion(S = ambigu(['11HH(HELENA)', '71C131'], [designation_partielle(nom_seul), reference('genesis 22')])), assertion(Ns == ['11HH(HELENA)', '71C131']),
    t7(titre, fr, "Saint Jérôme (Is 7)", S2, Ns2, _),
    assertion(S2 = ambigu(['11H(JEROME)', '71O331'], [designation_partielle(nom_seul), reference('isaiah 7')])), assertion(Ns2 == ['11H(JEROME)', '71O331']).
test(d12_le_validateur_accepte_le_fondement_mixte_et_refuse_toujours_nom_seul_seul_sur_un_episode) :-
    prov("11H(AGNES)", P1), prov("71C131", P2), prov("11H(AGNES)9", P3),
    ligne("ambigu(['11H(AGNES)', '71C131'], [designation_partielle(nom_seul), reference('genesis 22')])", ["11H(AGNES)", "71C131"], [P1, P2], D1),
    valider_ligne(D1, Es1), assertion(Es1 == []),
    ligne("ambigu(['11H(AGNES)', '71C131'], [usage_conventionnel, designation_partielle(nom_seul)])", ["11H(AGNES)", "71C131"], [P1, P2], D2),
    valider_ligne(D2, Es2), assertion(Es2 == []),
    % un fondement réduit à nom_seul : toujours des personnages seulement
    ligne("ambigu(['11H(AGNES)', '71C131'], [designation_partielle(nom_seul)])", ["11H(AGNES)", "71C131"], [P1, P2], D3),
    valider_ligne(D3, Es3), assertion(Es3 \== []),
    ligne("ambigu(['11H(AGNES)', '11H(AGNES)9'], [designation_partielle(nom_seul)])", ["11H(AGNES)", "11H(AGNES)9"], [P1, P3], D4),
    valider_ligne(D4, Es4), assertion(Es4 \== []),
    % la désignation simple nom_seul sur un épisode reste refusée
    ligne("designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))", ["71C131"], [P2], D5), valider_ligne(D5, Es5), assertion(Es5 \== []).
test(d12_la_commande_ecrit_la_ligne_et_ne_fait_pas_tomber_le_lot) :-
    b7(R), atomic_list_concat([R, '/t_int'], T), nouveau_dossier(Dir), atomic_list_concat([Dir, '/e.jsonl'], E), atomic_list_concat([Dir, '/s.jsonl'], S),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Judith\"}", "{\"id\":\"b\",\"titre\":\"Helena (Gn 22)\"}", "{\"id\":\"c\",\"titre\":\"Saint Jérôme (Is 7)\"}",
                      "{\"id\":\"d\",\"titre\":\"Le Sacrifice d'Isaac\"}"]),
    lot(E, S, T, Exit, Err), assertion(Exit == 0), assertion(Err == ""),
    atom_concat(S, '.partiel', Pa), assertion(\+ exists_file(Pa)),
    lignes_json(S, Ds), assertion(length(Ds, 4)), forall(member(D, Ds), ( valider_ligne(D, Es), assertion(Es == []) )),
    nth1(2, Ds, D2), D2.designations = [X], assertion(sub_string(X.statut, 0, _, _, "ambigu(")), assertion(sub_string(X.statut, _, _, _, "designation_partielle(nom_seul)")),
    assertion(sub_string(X.statut, _, _, _, "reference('genesis 22')")), assertion(X.notations == ["11HH(HELENA)", "71C131"]),
    delete_directory_and_contents(Dir).

% --- D13 : un segment reconnu comme personnage n'est jamais candidat à prefixe_de_titre -------------------------------------------------
% Forme retenue : RIEN (non_resolu), non « nom_seul avec la règle prefixe_de_titre notée » : voir § 9.
test(d13_precondition_avant_la_decision_le_segment_helena_avait_la_scene_pour_candidat) :-
    assertion(entree_de_forme("helena", e(iconclass, _, en, "Helena", '83(SHAKESPEARE, All\'s Well That Ends Well, Act 4, scene 4)'))).
test(d13_helena_by_rossetti_ne_designe_ni_la_scene_ni_le_personnage) :-
    forall(member(La-Ch, [en-"Helena by Rossetti", aucune-"Helena by Rossetti", fr-"Helena par Rossetti", en-"Helena, by Rossetti"]),
           ( t7(titre, La, Ch, S, Ns, Prov), assertion(S == non_resolu), assertion(Ns == []), assertion(Prov == []) )).
test(d13_saint_lazarus_by_rubens_ne_designe_pas_le_prolongement_du_personnage) :-
    forall(member(La-Ch, [en-"Lazarus by Rubens", en-"Saint Lazarus by Rubens", aucune-"St. Lazarus by Rubens"]),
           ( t7(titre, La, Ch, S, Ns, _), assertion(S == non_resolu), assertion(Ns == []) )),
    t7(titre, fr, "Saint Jérôme par Rubens", S2, _, _), assertion(S2 == non_resolu),
    t7(titre, fr, "Jérôme de Stridon par Rubens", S3, _, _), assertion(S3 == non_resolu).           % un libellé de personnage : même exclusion
test(d13_contre_exemple_un_segment_qui_n_est_pas_un_personnage_reste_candidat) :-
    t7(titre, en, "Orpheus and Eurydice by Rubens", S, Ns, _), assertion(S == ambigu(['94O21', '94O22'], [designation_partielle(prefixe_de_titre)])), assertion(Ns == ['94O21', '94O22']),
    t7(titre, fr, "La Tour de Babel par Rubens", S2, Ns2, _), assertion(S2 == designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))), assertion(Ns2 == ['71B42']).
test(d13_le_nom_seul_garde_son_statut) :-
    t7(titre, en, "Helena", S, Ns, _), assertion(S == designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))), assertion(Ns == ['11HH(HELENA)']).

% --- D14 : --classes-sujet ------------------------------------------------------------------------------------------------------------------
% extrait : (qid, notation, langue, libellé, classes ou `absent`)
extrait_d14([
  l14("Q10", "71C131", "fr", "Isaac lié", ["Q5"]),                                  % une classe de sujet : gardé
  l14("Q10", "71C131", "en", "Tied Isaac", ["Q5"]),
  l14("Q11", "71B42", "fr", "Babel", ["Q1190554", "Q5"]),                           % deux classes de sujet : gardé, compté dans chacune
  l14("Q12", "71C13", "fr", "Histoire d'Abraham", ["Q9999"]),                       % une classe, pas de sujet : exclu faute de classe de sujet
  l14("Q13", "71O331", "fr", "Emmanuel", []),                                       % aucune P31 (liste vide) : exclu
  l14("Q14", "71B44", "fr", "Dispersion", absent),                                  % aucune P31 (champ absent) : exclu
  l14("Q15", "11H(JEROME)", "fr", "Jérôme de Stridon", ["Q5", "Q3305213"]),         % une classe de sujet ET une classe d'œuvre : exclu (D6 en plus)
  l14("Q16", "94O21", "fr", "Orphée", ["Q9999"]),                                   % exclu
  l14("Q16", "94O21", "en", "Orpheus", [])]).                                       % (l'union des lignes de l'élément compte)

ecrire_extrait_d14(F) :-
    extrait_d14(Ls),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
        forall(member(l14(Q, N, La, Lib, Cs), Ls),
               ( json_en_chaine(obj([qid-Q, notation-N, langue-La, libelle-Lib, type-"label"]), J0),
                 (   Cs == absent -> format(O, "~s~n", [J0])
                 ;   findall(S, ( member(C, Cs), format(string(S), "\"~w\"", [C]) ), Ss), atomic_list_concat(Ss, ',', Liste),
                     sub_string(J0, 0, _, 1, J1), format(O, "~s,\"classes\":[~w]}~n", [J1, Liste]) ) )),
        close(O)).

construire_d14(Options, T, M) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), nouveau_dossier(Dir), atomic_list_concat([Dir, '/ex14.jsonl'], Ex), ecrire_extrait_d14(Ex),
    atomic_list_concat([Dir, '/sujets.json'], Cs),
    ecrire_lignes(Cs, ["{\"racines\":[\"Q5\"],\"classes\":[{\"qid\":\"Q5\",\"libelle_en\":\"human\"},{\"qid\":\"Q1190554\"},{\"qid\":\"Q777\"}]}"]),
    atomic_list_concat([Dir, '/oeuvres.json'], Co), ecrire_lignes(Co, ["{\"classes\":[{\"qid\":\"Q3305213\"}]}"]),
    atomic_list_concat([Dir, '/t'], T), make_directory_path(T),
    foldl({Cs, Co}/[K, A0, A]>>( K = sujets -> A = [classes_sujet(Cs)|A0] ; K = oeuvres -> A = [classes_oeuvre(Co)|A0] ; A = A0 ), Options, [], Opts),
    construire_table([sortie(T), iconclass(Ic), extrait_l2(Ex), commit_iconclass('0123456789abcdef0123456789abcdef01234567')|Opts]),
    manifeste(T, M).

qids_de_la_table(T, Qs) :-
    directory_file_path(T, 'table_sujets.pl', F), findall(Q, faits(F, libelle_wikidata(Q, _, _, _, _)), Qs0), sort(Qs0, Qs).

test(d14_avec_l_option_un_element_n_est_garde_que_s_il_a_une_classe_de_sujet) :-
    construire_d14([sujets, oeuvres], T, M), qids_de_la_table(T, Qs),
    assertion(Qs == ['Q10', 'Q11']),
    C = M.comptes, assertion(C.l2_elements_gardes =:= 2), assertion(C.libelles_l2 =:= 3),
    assertion(C.l2_elements_gardes_par_classe_de_sujet.'Q5' =:= 2), assertion(C.l2_elements_gardes_par_classe_de_sujet.'Q1190554' =:= 1),
    assertion(\+ get_dict('Q777', C.l2_elements_gardes_par_classe_de_sujet, _)).
test(d14_les_exclus_sont_comptes_faute_de_classe_de_sujet_et_sans_p31) :-
    construire_d14([sujets, oeuvres], _, M), C = M.comptes,
    assertion(C.l2_elements_exclus_faute_de_classe_de_sujet =:= 2),       % Q12 ; Q16 (Q9999 sur une ligne, liste vide sur l'autre : l'union est {Q9999})
    assertion(C.l2_elements_exclus_sans_p31 =:= 2),                       % Q13 (liste vide), Q14 (champ absent)
    assertion(C.l2_rejetees.element_sans_classe_de_sujet =:= 5),          % lignes : Q12, Q13, Q14, Q16 x2
    assertion(C.l2_elements_gardes_sans_p31 =:= 0).
test(d14_le_compte_des_exclus_sans_p31_ne_compte_pas_un_element_qui_a_une_classe) :-
    construire_d14([sujets, oeuvres], _, M), C = M.comptes,
    assertion(C.l2_elements_exclus_sans_p31 + C.l2_elements_exclus_faute_de_classe_de_sujet =:= 4).     % Q12, Q13, Q14, Q16 (Q15 est une œuvre)
test(d14_d6_s_applique_en_plus_une_classe_de_sujet_et_une_classe_d_oeuvre_excluent) :-
    construire_d14([sujets, oeuvres], T, M), qids_de_la_table(T, Qs), assertion(\+ memberchk('Q15', Qs)),
    assertion(M.comptes.l2_elements_sujet_et_oeuvre_exclus =:= 1), assertion(M.comptes.l2_elements_oeuvres_exclus =:= 1),
    % sans la liste d'œuvres du fichier : la liste intégrée (Q3305213 y est) exclut aussi l'élément
    construire_d14([sujets], T2, M2), qids_de_la_table(T2, Qs2), assertion(\+ memberchk('Q15', Qs2)), assertion(M2.comptes.l2_elements_sujet_et_oeuvre_exclus =:= 1).
test(d14_le_manifeste_ecrit_le_fichier_son_empreinte_et_le_nombre) :-
    construire_d14([sujets, oeuvres], T, M), W = M.sources.wikidata.classes_sujet,
    T = _, atom_concat(Dir0, '/t', T), atomic_list_concat([Dir0, '/sujets.json'], Fich), sha256_fichier(Fich, Sha), atom_string(Fich, FichS),
    assertion(W.fichier == FichS), assertion(W.sha256 == Sha), assertion(W.nombre =:= 3), assertion(sub_string(W.origine, 0, _, _, "fichier figé")).
test(d14_sans_l_option_aucune_regle_positive_et_le_manifeste_le_dit) :-
    construire_d14([oeuvres], T, M), qids_de_la_table(T, Qs),
    assertion(Qs == ['Q10', 'Q11', 'Q12', 'Q13', 'Q14', 'Q16']),            % ni sans P31, ni faute de classe : rien n'est exclu par cette règle (Q15 : œuvre)
    W = M.sources.wikidata.classes_sujet, assertion(W.fichier == null), assertion(W.sha256 == null), assertion(W.nombre == null),
    assertion(sub_string(W.origine, 0, _, _, "aucune règle positive")),
    C = M.comptes, assertion(C.l2_elements_exclus_sans_p31 == null), assertion(C.l2_elements_exclus_faute_de_classe_de_sujet == null),
    assertion(C.l2_elements_gardes_par_classe_de_sujet == null), assertion(C.l2_rejetees.element_sans_classe_de_sujet =:= 0).
test(d14_options_facultatives_sans_effet_sur_les_tables_sans_option) :-
    % deux constructions sans --classes-sujet : mêmes octets (la règle n'ajoute rien à la table)
    construire_d14([oeuvres], T1, _), construire_d14([oeuvres], T2, _),
    directory_file_path(T1, 'table_sujets.pl', F1), directory_file_path(T2, 'table_sujets.pl', F2), lire_fichier(F1, S1), lire_fichier(F2, S2), assertion(S1 == S2).
test(d14_deterministe_a_l_octet_avec_l_option) :-
    construire_d14([sujets, oeuvres], T1, _), construire_d14([sujets, oeuvres], T2, _),
    directory_file_path(T1, 'table_sujets.pl', F1), directory_file_path(T2, 'table_sujets.pl', F2), lire_fichier(F1, S1), lire_fichier(F2, S2), assertion(S1 == S2).
test(d14_en_ligne_de_commande_fichier_absent_ou_fautif_refuse_et_rien_n_est_ecrit) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), nouveau_dossier(Dir), atomic_list_concat([Dir, '/ex14.jsonl'], Ex), ecrire_extrait_d14(Ex),
    atomic_list_concat([Dir, '/t'], T), make_directory_path(T), directory_file_path(T, 'table_sujets.pl', FT),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T, '--classes-sujet', '/inexistant/sujets.json'], E1, Err1), assertion(E1 == 2), assertion(Err1 \== ""),
    assertion(\+ exists_file(FT)),
    atomic_list_concat([Dir, '/mauvais.json'], Mauvais), ecrire_lignes(Mauvais, ["pas du json"]),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T, '--classes-sujet', Mauvais], E2, _), assertion(E2 == 2), assertion(\+ exists_file(FT)),
    atomic_list_concat([Dir, '/sans_cle.json'], SansCle), ecrire_lignes(SansCle, ["{\"autre\":[{\"qid\":\"Q5\"}]}"]),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T, '--classes-sujet', SansCle], E3, _), assertion(E3 == 2), assertion(\+ exists_file(FT)),
    atomic_list_concat([Dir, '/sans_qid.json'], SansQid), ecrire_lignes(SansQid, ["{\"classes\":[{\"nom\":\"humain\"}]}"]),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T, '--classes-sujet', SansQid], E4, _), assertion(E4 == 2), assertion(\+ exists_file(FT)),
    atomic_list_concat([Dir, '/vide.json'], Vide), ecrire_lignes(Vide, ["{\"classes\":[]}"]),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T, '--classes-sujet', Vide], E5, _), assertion(E5 == 2), assertion(\+ exists_file(FT)),
    atomic_list_concat([Dir, '/bon.json'], Bon), ecrire_lignes(Bon, ["{\"classes\":[{\"qid\":\"Q5\"}]}"]),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T, '--classes-sujet', Bon], E6, Err6), assertion(E6 == 0), assertion(Err6 == ""),
    assertion(exists_file(FT)), delete_directory_and_contents(Dir).
test(d14_le_fichier_de_classes_de_sujet_ne_peut_pas_etre_une_sortie_d8) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), nouveau_dossier(Dir), atomic_list_concat([Dir, '/ex14.jsonl'], Ex), ecrire_extrait_d14(Ex),
    directory_file_path(Dir, 'table_sujets.pl', Choc), ecrire_lignes(Choc, ["{\"classes\":[{\"qid\":\"Q5\"}]}"]), sha256_fichier(Choc, H0),
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', Dir, '--classes-sujet', Choc], Exit, Err), assertion(Exit == 2), assertion(Err \== ""),
    sha256_fichier(Choc, H1), assertion(H0 == H1), delete_directory_and_contents(Dir).
test(d14_un_extrait_sans_classes_avec_l_option_exclut_tout_et_le_dit) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait.jsonl'], _),
    nouveau_dossier(Dir), atomic_list_concat([Dir, '/sujets.json'], Cs), ecrire_lignes(Cs, ["{\"classes\":[{\"qid\":\"Q5\"}]}"]),
    atomic_list_concat([Dir, '/ex.jsonl'], Ex), ecrire_lignes(Ex, ["{\"qid\":\"Q1\",\"notation\":\"71C131\",\"langue\":\"fr\",\"libelle\":\"Isaac lié\",\"type\":\"label\"}"]),
    atomic_list_concat([Dir, '/t'], T), make_directory_path(T),
    construire_table([sortie(T), iconclass(Ic), extrait_l2(Ex), classes_sujet(Cs), commit_iconclass('0123456789abcdef0123456789abcdef01234567')]),
    manifeste(T, M), assertion(M.comptes.libelles_l2 =:= 0), assertion(M.comptes.l2_elements_exclus_sans_p31 =:= 1),
    assertion(M.avertissements \== []), delete_directory_and_contents(Dir).

% --- D15 : `act` n'est plus une abréviation des Actes ------------------------------------------------------------------------------------------
test(d15_act_au_singulier_n_est_plus_une_reference) :-
    assertion(\+ analyser_reference("Act 2", _)), assertion(\+ analyser_reference("Act 12", _)),
    forall(member(Ch, ["Othello (Act 2)", "Othello (Act 12)", "Hamlet (Act 5)", "Romeo and Juliet (Act 2)"]),
           ( normaliser(Ch, norm(_, _, Regles, Refs)), assertion(Refs == []), assertion(\+ memberchk(reference_finale, Regles)) )).
test(d15_ac_actes_acts_restent_les_formes_des_actes) :-
    forall(member(Ch, ["Ac 2", "Actes 2", "Acts 2", "Actes 9:3-5", "acts 12"]),
           ( analyser_reference(Ch, ref(K, _, _, _)), assertion(K == acts) )),
    livre_biblique(acts, 'Acts', Noms), assertion(Noms == [ac, actes, acts]).
test(d15_aucun_autre_livre_ne_prend_act) :-
    assertion(\+ ( livre_biblique(_, _, Ns), memberchk(act, Ns) )).

% --- D16 : aucun .partiel après un échec ; comptes des gardés sans P31 -----------------------------------------------------------------------
test(d16_ecrire_fichier_atomique_ne_laisse_aucun_partiel_sur_echec_ni_sur_erreur) :-
    nouveau_dossier(Dir), atomic_list_concat([Dir, '/f.txt'], F), atom_concat(F, '.partiel', Pa),
    assertion(\+ ecrire_fichier_atomique(F, [O]>>( write(O, partiel), fail ))),
    assertion(\+ exists_file(Pa)), assertion(\+ exists_file(F)),
    assertion(catch(ecrire_fichier_atomique(F, [O]>>( write(O, partiel), throw(boum) )), boum, true)),
    assertion(\+ exists_file(Pa)), assertion(\+ exists_file(F)),
    ecrire_fichier_atomique(F, [O]>>write(O, bon)), assertion(\+ exists_file(Pa)), lire_fichier(F, S), assertion(S == "bon"),
    % un échec ultérieur ne touche pas le fichier déjà écrit
    assertion(catch(ecrire_fichier_atomique(F, [O]>>( write(O, mauvais), throw(boum) )), boum, true)),
    assertion(\+ exists_file(Pa)), lire_fichier(F, S2), assertion(S2 == "bon"),
    delete_directory_and_contents(Dir).
test(d16_commande_sujets_apres_un_echec_d_ecriture_aucun_partiel) :-
    b7(R), atomic_list_concat([R, '/t_int'], T), nouveau_dossier(Dir), atomic_list_concat([Dir, '/e.jsonl'], E), atomic_list_concat([Dir, '/s.jsonl'], S),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Judith\"}"]),
    make_directory_path(S),                                    % la sortie est un dossier : le renommage échoue
    lot(E, S, T, Exit, Err), assertion(Exit == 2), assertion(Err \== ""),
    atom_concat(S, '.partiel', Pa), assertion(\+ exists_file(Pa)),
    atom_concat(S, '.manifeste.json', M), atom_concat(M, '.partiel', Pm), assertion(\+ exists_file(Pm)),
    delete_directory_and_contents(Dir).
test(d16_commande_sujets_ligne_non_conforme_aucun_partiel_ni_sortie) :-
    % une table altérée (empreinte recalculée, mêmes comptes) dont une notation a des parenthèses déséquilibrées : la ligne produite est
    % refusée par le validateur du canal, après l'ouverture de SORTIE.partiel
    b7(R), atomic_list_concat([R, '/t_int'], T), nouveau_dossier(Dir), atomic_list_concat([Dir, '/t'], T2), copy_directory(T, T2),
    directory_file_path(T2, 'table_sujets.pl', F), lire_fichier(F, Txt0),
    once(sub_string(Txt0, B0, L0, A0, "libelle(fr, \"Orphée et Eurydice\", '94O22')")), sub_string(Txt0, 0, B0, _, Av0), sub_string(Txt0, _, A0, 0, Ap0),
    atomics_to_string([Av0, "libelle(fr, \"Orphée et Eurydice\", '94O(22')", Ap0], Txt1), L0 > 0,
    ecrire_lignes(F, [Txt1]),
    sha256_fichier(F, Sha), directory_file_path(T, 'table_sujets.pl', F0), sha256_fichier(F0, Old),
    directory_file_path(T, 'table_sujets.manifeste.json', FM0), directory_file_path(T2, 'table_sujets.manifeste.json', FM2),
    lire_fichier(FM0, M0), atomics_to_string([Old], OldS), atomics_to_string([Sha], NewS),
    once(sub_string(M0, B, _, A, OldS)), sub_string(M0, 0, B, _, Av), sub_string(M0, _, A, 0, Ap), atomics_to_string([Av, NewS, Ap], M2),
    ecrire_lignes(FM2, [M2]),
    atomic_list_concat([Dir, '/e.jsonl'], E), atomic_list_concat([Dir, '/s.jsonl'], S),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Judith\"}", "{\"id\":\"b\",\"titre\":\"Orphée et Eurydice\"}"]),
    lot(E, S, T2, Exit, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "sortie_non_conforme")),
    assertion(\+ exists_file(S)), atom_concat(S, '.partiel', Pa), assertion(\+ exists_file(Pa)),
    atom_concat(S, '.manifeste.json', Sm), assertion(\+ exists_file(Sm)),
    delete_directory_and_contents(Dir).
test(d16_correspondances_apres_un_echec_aucun_partiel) :-
    nouveau_dossier(Dir), lot_a_la_main(Dir, Fig, Suj), atomic_list_concat([Dir, '/c.jsonl'], C),
    make_directory_path(C),                                    % la sortie est un dossier : le renommage échoue
    lancer('correspondances.pl', ['--figure', Fig, '--sujets', Suj, '--sortie', C], Exit, Err), assertion(Exit == 2), assertion(Err \== ""),
    atom_concat(C, '.partiel', Pa), assertion(\+ exists_file(Pa)),
    delete_directory_and_contents(Dir).
test(d16_construire_table_apres_un_echec_aucun_partiel) :-
    b7(R), atomic_list_concat([R, '/iconclass-data'], Ic), atomic_list_concat([R, '/extrait.jsonl'], Ex),
    nouveau_dossier(T), directory_file_path(T, 'table_sujets.pl', FT), make_directory_path(FT),          % la table à écrire est un dossier
    lancer('construire_table.pl', ['--iconclass', Ic, '--extrait-l2', Ex, '--sortie', T], Exit, Err), assertion(Exit == 2), assertion(Err \== ""),
    atom_concat(FT, '.partiel', Pa), assertion(\+ exists_file(Pa)),
    directory_file_path(T, 'table_sujets.manifeste.json', FM), atom_concat(FM, '.partiel', Pm), assertion(\+ exists_file(Pm)), assertion(\+ exists_file(FM)),
    delete_directory_and_contents(T).
test(d16_le_manifeste_de_table_compte_les_gardes_sans_p31) :-
    % sans la règle positive : les éléments gardés sans P31 sont comptés (ici : Q13, Q14 ; Q16 a une classe sur l'une de ses lignes)
    construire_d14([oeuvres], _, M), assertion(M.comptes.l2_elements_gardes_sans_p31 =:= 2), assertion(M.comptes.l2_elements_gardes =:= 6),
    % avec elle : zéro, par construction, mais écrit
    construire_d14([sujets, oeuvres], _, M2), assertion(M2.comptes.l2_elements_gardes_sans_p31 =:= 0).
test(d16_la_table_v2_du_banc_de_construction_compte_ses_gardes_sans_p31) :-
    banc7(_, T1, T2, _), manifeste(T1, M1), manifeste(T2, M2),
    assertion(integer(M1.comptes.l2_elements_gardes_sans_p31)), assertion(integer(M2.comptes.l2_elements_gardes_sans_p31)),
    assertion(M1.comptes.l2_elements_gardes_sans_p31 =:= 4), assertion(M2.comptes.l2_elements_gardes_sans_p31 =:= 4).     % Q1 à Q4 : `classes` vide

% --- D17 : un segment-personnage compte comme un conflit avec la référence ----------------------------------------------------------
% La monotonie : un complément d'agent ou de lieu ajouté à un titre ne fait pas monter le statut.
d17_egale(Sorte, La, Avec, Sans) :-
    designer(La, Sorte, Avec, designation(S1, N1, P1, _, _)), designer(La, Sorte, Sans, designation(S2, N2, P2, _, _)),
    assertion(Avec-S1-N1-P1 == Avec-S2-N2-P2).
test(d17_helena_by_rossetti_gn_22_a_le_statut_de_helena_gn_22) :-
    forall(member(La-Avec-Sans, [en-"Helena by Rossetti (Gn 22)"-"Helena (Gn 22)", fr-"Helena par Rossetti (Gn 22)"-"Helena (Gn 22)",
                                 en-"Helena, by Rossetti (Gn 22)"-"Helena (Gn 22)", aucune-"Helena by Rossetti (Gn 22)"-"Helena (Gn 22)",
                                 en-"The Helena at Rome (Genesis 22)"-"Helena (Genesis 22)"]),
           forall(member(Sorte, [titre, titre_texte, sujet]), d17_egale(Sorte, La, Avec, Sans))),
    t7(titre, en, "Helena by Rossetti (Gn 22)", S, Ns, _),
    assertion(S == ambigu(['11HH(HELENA)', '71C131'], [designation_partielle(nom_seul), reference('genesis 22')])),
    assertion(Ns == ['11HH(HELENA)', '71C131']).
test(d17_prefixe_de_saint_et_libelle_de_personnage) :-
    d17_egale(titre, fr, "Saint Jérôme par Rubens (Is 7)", "Saint Jérôme (Is 7)"),
    d17_egale(titre, fr, "Jérôme de Stridon par Rubens (Is 7)", "Jérôme de Stridon (Is 7)"),
    d17_egale(titre, en, "Saint Lazarus by Rubens (Gn 22)", "Saint Lazarus (Gn 22)"),
    t7(titre, fr, "Jérôme de Stridon par Rubens (Is 7)", S, _, _),
    assertion(S == ambigu(['11H(JEROME)', '71O331'], [usage_conventionnel, reference('isaiah 7')])).
test(d17_la_commande_ecrit_la_ligne_valide) :-
    b7(R), atomic_list_concat([R, '/t_int'], T), nouveau_dossier(Dir), atomic_list_concat([Dir, '/e.jsonl'], E), atomic_list_concat([Dir, '/s.jsonl'], S),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Helena by Rossetti (Gn 22)\"}"]),
    lot(E, S, T, Exit, Err), assertion(Exit == 0), assertion(Err == ""),
    lignes_json(S, [D]), valider_ligne(D, Es), assertion(Es == []),
    D.designations = [X], assertion(sub_string(X.statut, 0, _, _, "ambigu(")), assertion(X.notations == ["11HH(HELENA)", "71C131"]),
    delete_directory_and_contents(Dir).
test(d17_sans_reference_rien_ne_change) :-              % hors de la confrontation, D13 reste : le segment-personnage ne désigne rien
    forall(member(Ch, ["Helena by Rossetti", "Saint Lazarus by Rubens", "Helena by Rossetti (Gn 30)"]),
           ( t7(titre, en, Ch, S, Ns, Prov), assertion(S-Ns-Prov == non_resolu-[]-[]) )).
test(d17_contre_exemple_un_segment_qui_n_est_pas_un_personnage_ne_cree_pas_de_conflit) :-
    t7(titre, fr, "Paysage par Rubens (Gn 22)", S, Ns, _), assertion(S = declare(reference('genesis 22'))), assertion(Ns == ['71C131']),
    t7(titre, fr, "Le Sacrifice d'Isaac par Abraham (Gn 22)", S2, _, _), assertion(S2 = declare(reference('genesis 22'))).

:- end_tests(decisions_7ter).

% ===============================================================================================================================
:- begin_tests(d17_compatible, [setup(banc_d17), cleanup(oublier_banc_d17)]).

:- dynamic banc17/1.
lib17('11H(BARNABAS)', "Barnabas", "Barnabé").
lib17('11H(BARNABAS)3', "Barnabas sent out as missionary (Acts 13:1-3)", "Barnabé envoyé en mission (Actes 13:1-3)").
banc_d17 :-
    nouveau_dossier(R),
    atomic_list_concat([R, '/iconclass-data'], Ic),
    forall(member(L, [fr, en]),
           ( atomic_list_concat([Ic, '/txt/', L], D), make_directory_path(D),
             atomic_list_concat([D, '/txt_', L, '_01.txt'], F),
             setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                 forall(lib17(N, En, Fr), ( ( L == en -> T = En ; T = Fr ), format(O, "~w|~w~n", [N, T]) )), close(O)) )),
    atomic_list_concat([R, '/extrait.jsonl'], Ex), ecrire_lignes(Ex, []),
    atomic_list_concat([R, '/table'], Tb), make_directory_path(Tb),
    construire_table([sortie(Tb), iconclass(Ic), extrait_l2(Ex), commit_iconclass('0123456789abcdef0123456789abcdef01234567')]),
    retractall(banc17(_)), assertz(banc17(R)),
    charger_table(Tb).
oublier_banc_d17 :- ( banc17(R) -> delete_directory_and_contents(R) ; true ), retractall(banc17(_)).

test(d17_un_segment_personnage_compatible_garde_le_declare) :-
    forall(member(Ch, ["Barnabas (Acts 13)", "Barnabas by Rubens (Acts 13)", "Saint Barnabas at Antioch (Acts 13)"]),
           ( designer(en, titre, Ch, designation(S, Ns, _, _, _)),
             assertion(Ch-S == Ch-declare(reference('acts 13'))), assertion(Ns == ['11H(BARNABAS)3']) )).

:- end_tests(d17_compatible).

% ===============================================================================================================================
% D17, clauses écrites que les tests précédents ne tenaient pas (revue ciblée, § 4). Texte de référence : docs/CANAL_SUJETS.md, § 7 ter D17
% et § 9 (« D17 : ... une seule désignation incompatible suffit, et l'union garde alors les notations de la référence et de toutes les
% désignations confrontées. Une forme entière désignée [...] n'est pas découpée »). Banc synthétique ; l'attendu est écrit d'après la
% spécification (le modèle du générateur ne lit pas la table construite et n'appelle aucun prédicat du canal).
% Les clauses « toutes les désignations » et « une seule suffit » demandent deux découpes du même titre : la seconde ne s'observe qu'avec un
% connecteur à majuscule (« In Rome By Rubens »), lu comme un nom propre (§ 9 « mots à majuscule » ; § 10, R3, noté et non mesuré).
:- begin_tests(d17_clauses, [setup(banc_d17c), cleanup(oublier_banc_d17c)]).

:- dynamic banc17c/2.

lib17c(f_01, '11H(PAUL)', "the apostle Paul", "l'apôtre Paul").
lib17c(f_01, '11H(BARNABAS)', "Barnabas", "Barnabé").
lib17c(f_01, '11H(BARNABAS)3', "Barnabas sent out as missionary (Acts 13:1-3)", "Barnabé envoyé en mission (Actes 13:1-3)").
lib17c(f_01, '11H(BARNABAS)31', "Barnabas at Antioch", "Barnabas à Antioche").
lib17c(f_5678, '71C131', "the sacrifice of Isaac (Genesis 22)", "le sacrifice d'Isaac (Genèse 22)").
lib17c(f_5678, '71U1', "Judith and Holofernes", "Judith et Holopherne").
lib17c(f_5678, '73E1', "Barnabas in Rome", "Barnabas à Rome").
lib17c(f_5678, '73F22', "the last journey of the apostle (Acts 27-28)", "le dernier voyage de l'apôtre (Actes 27-28)").
lib17c(f_5678, '73F221', "Paul in Rome", "Paul à Rome").

banc_d17c :-
    nouveau_dossier(R),
    atomic_list_concat([R, '/iconclass-data'], Ic),
    forall(member(L, [fr, en]),
           ( atomic_list_concat([Ic, '/txt/', L], D), make_directory_path(D),
             forall(member(Fi, [f_01, f_5678]),
                    ( fichier_de(Fi, Suffixe), atomic_list_concat([D, '/txt_', L, '_', Suffixe, '.txt'], Fich),
                      setup_call_cleanup(open(Fich, write, O, [encoding(utf8)]),
                          forall(lib17c(Fi, N, En, Fr), ( ( L == en -> T = En ; T = Fr ), format(O, "~w|~w~n", [N, T]) )), close(O)) )) )),
    atomic_list_concat([R, '/extrait.jsonl'], Ex), ecrire_lignes(Ex, []),
    atomic_list_concat([R, '/table'], Tb), make_directory_path(Tb),
    construire_table([sortie(Tb), iconclass(Ic), extrait_l2(Ex), commit_iconclass('0123456789abcdef0123456789abcdef01234567')]),
    retractall(banc17c(_, _)), assertz(banc17c(R, Tb)),
    charger_table(Tb).
oublier_banc_d17c :- ( banc17c(R, _) -> delete_directory_and_contents(R) ; true ), retractall(banc17c(_, _)).

d17c(La, Sorte, Ch, S, Ns, Notations_de_provenance) :-
    designer(La, Sorte, Ch, designation(S, Ns, Prov, _, _)),
    findall(N, member(e(_, _, _, _, N), Prov), Ps0), sort(Ps0, Notations_de_provenance).

% --- une forme entière désignée n'est pas découpée -------------------------------------------------------------------------------------
test(d17_forme_entiere_designee_et_compatible_n_est_pas_decoupee) :-                                       % positif
    forall(( member(La-Ch, [fr-"Paul à Rome (Ac 27-28)", en-"Paul in Rome (Ac 27-28)", aucune-"Paul in Rome (Ac 27-28)"]),
             member(Sorte, [titre, titre_texte, sujet]) ),
           ( d17c(La, Sorte, Ch, S, Ns, Pn),
             assertion(Ch-S-Ns-Pn == Ch-declare(reference('acts 27-28'))-['73F22']-['73F22']) )).
test(d17_forme_entiere_non_designee_est_decoupee) :-                                                       % contre-exemple
    d17c(en, titre, "Paul at Ephesus (Ac 27-28)", S, Ns, Pn),
    assertion(S == ambigu(['11H(PAUL)', '73F22'], [designation_partielle(nom_seul), reference('acts 27-28')])),
    assertion(Ns == ['11H(PAUL)', '73F22']), assertion(Pn == ['11H(PAUL)', '73F22']).
test(d17_forme_entiere_designee_incompatible_l_union_n_a_pas_le_segment) :-                                % limite
    d17c(en, titre, "Paul in Rome (Gn 22)", S, Ns, Pn),
    assertion(S == ambigu(['71C131', '73F221'], [usage_conventionnel, reference('genesis 22')])),
    assertion(Ns == ['71C131', '73F221']), assertion(Pn == ['71C131', '73F221']).
test(d17_forme_entiere_apres_normalisation_n_est_pas_decoupee) :-                                          % limite : article et date ôtés
    d17c(en, titre, "The Paul in Rome (Ac 27-28), c. 1603.", S, Ns, _),
    assertion(S == declare(reference('acts 27-28'))), assertion(Ns == ['73F22']).

% --- l'union garde la référence et TOUTES les désignations confrontées -----------------------------------------------------------------
test(d17_union_garde_la_designation_compatible_avec_le_segment_incompatible) :-                            % positif
    d17c(en, titre, "Paul In Rome By Rubens (Ac 27-28)", S, Ns, Pn),
    assertion(S == ambigu(['11H(PAUL)', '73F22', '73F221'],
                          [designation_partielle(nom_seul), designation_partielle(prefixe_de_titre), reference('acts 27-28')])),
    assertion(Ns == ['11H(PAUL)', '73F22', '73F221']), assertion(Pn == ['11H(PAUL)', '73F22', '73F221']).
test(d17_union_garde_le_segment_compatible_avec_la_designation_incompatible) :-                            % limite : l'autre sens
    d17c(en, titre, "Barnabas in Rome By Rubens (Ac 13)", S, Ns, Pn),
    assertion(S == ambigu(['11H(BARNABAS)', '11H(BARNABAS)3', '73E1'],
                          [designation_partielle(nom_seul), designation_partielle(prefixe_de_titre), reference('acts 13')])),
    assertion(Ns == ['11H(BARNABAS)', '11H(BARNABAS)3', '73E1']), assertion(Pn == ['11H(BARNABAS)', '11H(BARNABAS)3', '73E1']).
test(d17_tout_compatible_aucune_union) :-                                                                  % négatif
    d17c(en, titre, "Barnabas At Antioch By Rubens (Ac 13)", S, Ns, Pn),
    assertion(S == declare(reference('acts 13'))), assertion(Ns == ['11H(BARNABAS)3']), assertion(Pn == ['11H(BARNABAS)3']).
test(d17_union_a_trois_fondements_ecrite_et_validee_par_la_commande) :-
    banc17c(R, T), atomic_list_concat([R, '/e.jsonl'], E), atomic_list_concat([R, '/s.jsonl'], S),
    ecrire_lignes(E, ["{\"id\":\"a\",\"titre\":\"Paul In Rome By Rubens (Ac 27-28)\",\"langue\":\"en\"}"]),
    lancer('commande_sujets.pl', ['--entree', E, '--sortie', S, '--table', T], Exit, Err), assertion(Exit == 0), assertion(Err == ""),
    lignes_json(S, [D]), valider_ligne(D, Es), assertion(Es == []),
    D.designations = [X], assertion(X.notations == ["11H(PAUL)", "73F22", "73F221"]),
    assertion(X.statut == "ambigu(['11H(PAUL)', '73F22', '73F221'], [designation_partielle(nom_seul), designation_partielle(prefixe_de_titre), reference('acts 27-28')])").

% --- une seule désignation incompatible suffit -------------------------------------------------------------------------------------------
test(d17_une_seule_designation_incompatible_suffit) :-                                                     % positif : une sur deux, dans les deux sens
    forall(member(Ch, ["Paul In Rome By Rubens (Ac 27-28)", "Barnabas in Rome By Rubens (Ac 13)"]),
           ( d17c(en, titre, Ch, S, _, _), assertion(Ch-S \= Ch-declare(_)), assertion(S = ambigu(_, _)) )).
test(d17_aucune_designation_incompatible_garde_le_declare) :-                                              % négatif
    forall(member(Ch-R, ["Barnabas At Antioch By Rubens (Ac 13)"-'acts 13', "Barnabas By Rubens (Ac 13)"-'acts 13',
                         "Paysage In Rome By Rubens (Ac 27-28)"-'acts 27-28']),
           ( d17c(en, titre, Ch, S, _, _), assertion(Ch-S == Ch-declare(reference(R))) )).
test(d17_toutes_incompatibles_ambigu_sur_tout) :-                                                          % limite
    d17c(en, titre, "Paul In Rome By Rubens (Gn 22)", S, Ns, _),
    assertion(S = ambigu(_, _)), assertion(Ns == ['11H(PAUL)', '71C131', '73F221']).

% --- propriété générale : titres construits, attendu calculé par un modèle écrit d'après § 7 ter D4, D17 et § 9 --------------------------
% Titre = nom [complément [complément à majuscule]] « (référence) ». Le modèle connaît le banc par les faits m_* ci-dessous.
m_personnage("paul", '11H(PAUL)').
m_personnage("saint paul", '11H(PAUL)').
m_personnage("barnabas", '11H(BARNABAS)').
m_personnage("saint barnabas", '11H(BARNABAS)').
m_libelle(en, "paul in rome", '73F221').
m_libelle(fr, "paul à rome", '73F221').
m_libelle(en, "barnabas in rome", '73E1').
m_libelle(fr, "barnabas à rome", '73E1').
m_libelle(en, "barnabas at antioch", '11H(BARNABAS)31').
m_libelle(fr, "barnabas à antioche", '11H(BARNABAS)31').
m_libelle(en, "judith and holofernes", '71U1').
m_libelle(fr, "judith et holopherne", '71U1').
m_reference("Ac 27-28", 'acts 27-28', '73F22').
m_reference("Ac 13", 'acts 13', '11H(BARNABAS)3').
m_reference("Gn 22", 'genesis 22', '71C131').
% les seuls couples « égale, ancêtre ou descendante » du banc, hors égalité
m_descend('73F221', '73F22').
m_descend('11H(BARNABAS)3', '11H(BARNABAS)').
m_descend('11H(BARNABAS)31', '11H(BARNABAS)3').
m_descend('11H(BARNABAS)31', '11H(BARNABAS)').
m_compatible(A, B) :- ( A == B ; m_descend(A, B) ; m_descend(B, A) ), !.

m_noms(en, ["Paul", "Saint Paul", "Barnabas", "Saint Barnabas", "Judith and Holofernes", "Landscape"]).
m_noms(fr, ["Paul", "Saint Paul", "Barnabas", "Saint Barnabas", "Judith et Holopherne", "Paysage"]).
m_connecteurs(en, ["in", "at", "by", "In", "At", "By"], ["In", "At", "By"]).
m_connecteurs(fr, ["à", "par", "À", "Par"], ["À", "Par"]).
m_lieux(en, ["Rome", "Antioch", "Ephesus", "Rubens"]).
m_lieux(fr, ["Rome", "Antioche", "Éphèse", "Rubens"]).

m_cas(c(La, Nom, C1, C2, Ref)) :-
    random_member(La, [en, fr]), m_noms(La, Noms), random_member(Nom, Noms),
    m_connecteurs(La, Tous, Majuscules), m_lieux(La, Lieux),
    random_between(0, 3, K),
    ( K =:= 0 -> C1 = "", C2 = ""
    ; random_member(A, Tous), random_member(B, Lieux), format(string(C1), " ~s ~s", [A, B]),
      ( K =:= 1 -> random_member(A2, Majuscules), random_member(B2, Lieux), format(string(C2), " ~s ~s", [A2, B2]) ; C2 = "" ) ),
    findall(R, m_reference(R, _, _), Rs), random_member(Ref, Rs).

% la désignation d'un segment : d(Fondement, Notation) ; un personnage passe avant un libellé (D1, D13)
m_entiere(_, F, d(designation_partielle(nom_seul), N)) :- m_personnage(F, N), !.
m_entiere(La, F, d(usage_conventionnel, N)) :- m_libelle(La, F, N).
m_segment(_, F, d(designation_partielle(nom_seul), N)) :- m_personnage(F, N), !.
m_segment(La, F, d(designation_partielle(prefixe_de_titre), N)) :- m_libelle(La, F, N).

% les désignations confrontées : la forme entière si elle est désignée ; sinon chaque découpe devant un complément
m_confrontees(La, Nom, C1, C2, Ds) :-
    atomics_to_string([Nom, C1, C2], Entier), string_lower(Entier, F),
    (   m_entiere(La, F, D0)
    ->  Ds = [D0]
    ;   findall(Seg, m_decoupe(Nom, C1, C2, Seg), Segs),
        findall(D, ( member(Seg, Segs), string_lower(Seg, Fs), m_segment(La, Fs, D) ), Ds)
    ).
m_decoupe(Nom, C1, _, Nom) :- C1 \== "".
m_decoupe(Nom, C1, C2, Seg) :- C2 \== "", string_concat(Nom, C1, Seg).

m_attendu(c(La, Nom, C1, C2, Ref), Statut, Ns) :-
    m_reference(Ref, R, NR), m_confrontees(La, Nom, C1, C2, Ds),
    (   member(d(_, N), Ds), \+ m_compatible(N, NR)
    ->  findall(N1, member(d(_, N1), Ds), N0), sort([NR|N0], Ns),
        findall(F, member(d(F, _), Ds), F0), sort([reference(R)|F0], Fond),
        Statut = ambigu(Ns, Fond)
    ;   Statut = declare(reference(R)), Ns = [NR]
    ).

m_titre(c(_, Nom, C1, C2, Ref), T) :- atomics_to_string([Nom, C1, C2, " (", Ref, ")"], T).

m_genre(Cas, Genre) :-
    Cas = c(La, Nom, C1, C2, Ref), m_reference(Ref, _, NR), m_confrontees(La, Nom, C1, C2, Ds),
    atomics_to_string([Nom, C1, C2], Entier), string_lower(Entier, F),
    (   C1 \== "", m_entiere(La, F, _) -> Genre = entiere_designee
    ;   member(d(_, N), Ds), \+ m_compatible(N, NR), member(d(_, M), Ds), m_compatible(M, NR) -> Genre = melange
    ;   member(d(_, N), Ds), \+ m_compatible(N, NR) -> Genre = incompatible
    ;   Ds \== [] -> Genre = compatible
    ;   Genre = rien
    ).

m_campagne(Graine) :-
    set_random(seed(Graine)),
    findall(Cas, ( between(1, 3000, _), m_cas(Cas) ), Cas_tous),
    findall(G, ( member(Cas, Cas_tous), m_genre(Cas, G) ), Gs0), sort(Gs0, Genres),
    assertion(Graine-Genres == Graine-[compatible, entiere_designee, incompatible, melange, rien]),
    findall(Graine-T-attendu(S, Ns)-obtenu(So, No),
            ( member(Cas, Cas_tous), Cas = c(La, _, _, _, _), m_titre(Cas, T), m_attendu(Cas, S, Ns),
              d17c(La, titre, T, So, No, _), So-No \== S-Ns ),
            Ecarts0),
    sort(Ecarts0, Ecarts), length(Ecarts, NbEcarts),
    ( Ecarts = [Premier|_] -> true ; Premier = aucun ),
    assertion(NbEcarts-Premier == 0-aucun),
    % aucune montée avec un complément unique (§ 10) : le nom seul ambigu le reste, hors forme entière désignée
    findall(La-T,
            ( member(Cas, Cas_tous), Cas = c(La, Nom, C1, "", Ref), C1 \== "", \+ m_genre(Cas, entiere_designee),
              atomics_to_string([Nom, " (", Ref, ")"], Seul), d17c(La, titre, Seul, ambigu(_, _), _, _),
              m_titre(Cas, T) ),
            Paires),
    assertion(Paires \== []),                                  % la propriété n'est pas vide
    findall(Graine-T, ( member(La-T, Paires), d17c(La, titre, T, declare(_), _, _) ), Montees),
    assertion(Montees == []).

test(d17_propriete_titres_construits_graine_fixee) :- m_campagne(20261222).
test(d17_propriete_titres_construits_graine_variable) :-
    ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G), integer(G) -> true ; G = 20261223 ),
    m_campagne(G).

:- end_tests(d17_clauses).

% ===============================================================================================================================
:- begin_tests(construction_reelle, [condition(exists_directory('/home/user/donnees/iconclass-data'))]).

test(table_construite_sur_le_vrai_iconclass_data) :-
    nouveau_dossier(Racine), atomic_list_concat([Racine, '/extrait.jsonl'], Ex), ecrire_extrait(Ex),
    atomic_list_concat([Racine, '/defauts.pl'], Df), ecrire_defauts(Df),
    atomic_list_concat([Racine, '/requete_extrait.rq'], Rq), ecrire_lignes(Rq, ["SELECT synthetique"]),
    atomic_list_concat([Racine, '/table'], T), make_directory_path(T),
    construire_table([sortie(T), iconclass('/home/user/donnees/iconclass-data'), extrait_l2(Ex), date_extrait('2026-12-20'),
                      requete_extrait(Rq), defauts(Df)]),
    manifeste(T, M), assertion(M.comptes.libelles_l1 > 40000), assertion(M.comptes.personnages > 200),
    assertion(M.sources.iconclass.commit \== ""),
    charger_table(T),
    designer(fr, sujet, "Genèse 22", designation(S, Ns, _, _, _)), assertion(S = declare(_)), assertion(Ns == ['71C131']),
    designer(en, "The Sacrifice of Isaac", designation(S2, Ns2, _, _, _)), assertion(S2 == designe_sous_hypothese(usage_conventionnel)), assertion(Ns2 == ['71C131']),
    designer(en, "Medusa", designation(S3, _, _, _, _)), assertion(S3 == non_resolu),
    delete_directory_and_contents(Racine).

:- end_tests(construction_reelle).
