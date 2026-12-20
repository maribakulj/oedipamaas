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
                                         requete_extrait('SELECT synthetique'), defauts(Df), commit_iconclass('0123456789abcdef0123456789abcdef01234567') ]) :-
    atomic_list_concat([Racine, '/iconclass-data'], Ic),
    atomic_list_concat([Racine, '/extrait.jsonl'], Ex),
    atomic_list_concat([Racine, '/defauts.pl'], Df).

% le banc de travail : racine/{iconclass-data, extrait.jsonl, defauts.pl, table/}
etablir_banc(Racine, Table) :-
    nouveau_dossier(Racine),
    atomic_list_concat([Racine, '/iconclass-data'], Ic), make_directory_path(Ic), ecrire_iconclass(Ic),
    atomic_list_concat([Racine, '/extrait.jsonl'], Ex), ecrire_extrait(Ex),
    atomic_list_concat([Racine, '/defauts.pl'], Df), ecrire_defauts(Df),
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
    % § 7 bis : une notation absente de L1 n'est plus rejetée (le § 3 ne l'exige pas) ; elle est gardée et comptée à part
    assertion(C.l2_notation_absente_de_l1 =:= 1), assertion(C.libelles_l2 =:= 11).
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
    current_banc(_, T), manifeste(T, M),
    assertion(M.sources.iconclass.commit == "0123456789abcdef0123456789abcdef01234567"),
    assertion(M.sources.wikidata.date == "2026-12-20"), assertion(M.sources.wikidata.requete == "SELECT synthetique"),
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

test(usage_conventionnel_egalite_l1) :- d(fr, "Le Sacrifice d'Isaac", S, Ns), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71C131']).
test(usage_conventionnel_egalite_l2_alias) :- d(fr, "Le sacrifice d'Abraham", S, Ns), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71C131']).
test(egalite_apres_normalisation_date_et_article) :- d(fr, "Le Sacrifice d’Isaac, vers 1603.", S, Ns), assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['71C131']).
test(provenance_non_vide_et_source_dite) :-
    designer(fr, "Le Sacrifice d'Isaac", designation(_, _, Prov, _, _)),
    assertion(Prov \== []), assertion(memberchk(e(iconclass, '71C131', fr, _, '71C131'), Prov)), assertion(memberchk(e(wikidata, _, fr, _, '71C131'), Prov)).
test(declare_par_reference) :-
    d(fr, "Paysage (Gn 22)", S, Ns), assertion(S = declare(reference(_))), assertion(Ns == ['71C131']).
test(declare_reference_en_entier_francais_anglais) :-
    d(fr, "Genèse 22", S1, N1), d(en, "Genesis 22", S2, N2), assertion(S1 == S2), assertion(N1 == N2), assertion(S1 = declare(_)).
test(declare_versets) :- d(fr, "Matthieu 5,3-12", S, Ns), assertion(S = declare(_)), assertion(Ns == ['73C7711']).
test(reference_de_chapitre_plusieurs_notations_est_ambigue) :-
    d(fr, "Mt 5", S, Ns), assertion(S == ambigu(['73C7431', '73C7711'])), assertion(Ns == ['73C7431', '73C7711']).
test(reference_non_associee_ne_donne_pas_declare) :-
    d(fr, "Isaac (Gn 30)", S, Ns), assertion(S == non_resolu), assertion(Ns == []),
    d(fr, "Paysage (Ps. 3:1)", S2, _), assertion(S2 == non_resolu).
test(reference_inconnue_de_la_table_n_est_pas_une_reference) :- d(fr, "Isaac (Jo. 22)", S, _), assertion(S == non_resolu).
test(declare_toujours_avec_reference_dans_la_provenance) :-
    forall(member(T, ["Paysage (Gn 22)", "Ov., Mét. X, 104", "Ovide, Métamorphoses X 104"]),
           ( designer(fr, T, designation(S, _, P, _, _)), ( S = declare(_) -> assertion(P \== []) ; true ) )).
test(ovide_livre_et_vers) :- d(fr, "Ovide, Métamorphoses X 104", S, Ns), assertion(S = declare(_)), assertion(Ns == ['97A2']).
test(ovide_livre_seul_ambigu) :- d(fr, "Ov., Mét. X", S, Ns), assertion(S = ambigu(_)), assertion(Ns == ['97A2', '97A3']).
test(ambigu_garde_toutes_les_notations) :-
    d(fr, "Orphée et Eurydice", S, Ns),
    assertion(Ns == ['83(OVID, Metamorphoses X:1-85)', '94O213', '94O21'] ; Ns == ['83(OVID, Metamorphoses X:1-85)', '94O21', '94O213']),
    assertion(S = ambigu(Ns)).
test(ambigu_langue_en_garde_les_libelles_de_la_langue) :- d(en, "Orpheus and Eurydice", S, Ns), assertion(S = ambigu(Ns)), assertion(length(Ns, 2)).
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
test(libelle_l2_de_personnage_egalite_et_non_nom_seul) :-          % § 5 : l'égalité à un libellé L2 désigne sous hypothèse, personnage compris
    d(fr, "Saint Jérôme", S, Ns),
    assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['11H(JEROME)']).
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
    assertion(D.documents == 6), assertion(D.documents_sans_declaration == 2), assertion(D.declarations == 7),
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

test(s1_la_commande_de_figure_ne_charge_aucun_module_du_canal) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/socle'], Socle), atomic_list_concat([R, '/oedipamaas/sujets/'], Canal),
    findall(F, directory_member(Socle, F, [extensions([pl])]), Fs), assertion(Fs \== []),
    forall(member(F, Fs), xref_source(F, [silent(true)])),
    findall(P, ( member(F, Fs), xref_defined(F, _, imported(P)) ), Ps0),
    findall(P, ( member(F, Fs), prolog_xref:xref_uses_file(_, P, F) ), Ps1),
    append(Ps0, Ps1, Ps), forall(member(P, Ps), assertion(\+ sub_atom(P, 0, _, _, Canal))).
test(s1_aucun_fichier_du_socle_ne_nomme_le_canal) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/socle'], Socle),
    forall(( directory_member(Socle, F, [extensions([pl, py])]) ),
           ( lire_fichier(F, S), assertion(\+ sub_string(S, _, _, _, "oedipamaas/sujets")), assertion(\+ sub_string(S, _, _, _, "canal_sujets")) )).
test(le_canal_ne_charge_aucun_module_du_socle_ni_du_noyau) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/sujets'], Canal), atomic_list_concat([R, '/oedipamaas/socle'], Socle),
    forall(directory_member(Canal, F, [extensions([pl])]),
           ( xref_source(F, [silent(true)]),
             findall(P, ( xref_defined(F, _, imported(P)) ; prolog_xref:xref_uses_file(_, P, F) ), Ps),
             forall(member(P, Ps), assertion(\+ sub_atom(P, 0, _, _, Socle))) )).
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
:- begin_tests(construction_reelle, [condition(exists_directory('/home/user/donnees/iconclass-data'))]).

test(table_construite_sur_le_vrai_iconclass_data) :-
    nouveau_dossier(Racine), atomic_list_concat([Racine, '/extrait.jsonl'], Ex), ecrire_extrait(Ex),
    atomic_list_concat([Racine, '/defauts.pl'], Df), ecrire_defauts(Df),
    atomic_list_concat([Racine, '/table'], T), make_directory_path(T),
    construire_table([sortie(T), iconclass('/home/user/donnees/iconclass-data'), extrait_l2(Ex), date_extrait('2026-12-20'),
                      requete_extrait('SELECT synthetique'), defauts(Df)]),
    manifeste(T, M), assertion(M.comptes.libelles_l1 > 40000), assertion(M.comptes.personnages > 200),
    assertion(M.sources.iconclass.commit \== ""),
    charger_table(T),
    designer(fr, "Genèse 22", designation(S, Ns, _, _, _)), assertion(S = declare(_)), assertion(Ns == ['71C131']),
    designer(en, "The Sacrifice of Isaac", designation(S2, Ns2, _, _, _)), assertion(S2 == designe_sous_hypothese(usage_conventionnel)), assertion(Ns2 == ['71C131']),
    designer(en, "Medusa", designation(S3, _, _, _, _)), assertion(S3 == non_resolu),
    delete_directory_and_contents(Racine).

:- end_tests(construction_reelle).
