/*  TESTS DE MISE EN ŒUVRE de L1v, les variantes de nom attestées par Iconclass dans le canal des sujets (docs/CANAL_SUJETS.md, § 7 ter,
    D18), écrits par l'ingénieur qui l'a implémentée. Ils ne remplacent pas les tests de spécification, écrits par un autre ingénieur.

    Données SYNTHÉTIQUES (donnees_sujets/iconclass-data-l1v, l1v_variantes.tsv, l1v_defauts.pl) : libellés fictifs, à l'exception des formes
    d'exemple de la spécification (Waast, Saint-Maurice) ; aucune copie de la ressource réelle. L2 est vide (extrait_wikidata_vide.jsonl).

    Groupes : table (la construction, le manifeste, les refus) ; designation (étape 3, union, plafond, langue) ; reference (D4, D17) ;
    sans_l1v (rien ne change sans l'option) ; sans_montee (§ 3 ter : L1v n'ajoute que des notations ou une provenance) ;
    notations_apportees (§ 3 quater v0.5 : seule une notation APPORTÉE par L1v conduit à ambigu) ; chargement_refuse (v0.5 : après un
    échec de charger_table/1, aucune variante ne reste active) ; schema_et_commande.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module('../../oedipamaas/sujets/construction_table').
:- use_module('../../oedipamaas/sujets/table_sujets_lecture').
:- use_module('../../oedipamaas/sujets/designation').
:- use_module('../../oedipamaas/sujets/schema_sujets').
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

donnee(Nom, Chemin) :- dossier_des_tests(D), atomic_list_concat([D, '/donnees_sujets/', Nom], Chemin).
script(Nom, S) :- dossier_des_tests(D), atomic_list_concat([D, '/../../oedipamaas/sujets/', Nom], S).

commit(C) :- length(Cs, 40), maplist(=(0'a), Cs), atom_codes(C, Cs).

nouveau_dossier(D) :- tmp_file(l1v, D), make_directory(D).

% options de construction sur les fixtures ; Variantes = sans | avec(Fichier)
options(Sortie, Variantes, Defauts, Opts) :-
    donnee('iconclass-data-l1v', Ic), donnee('extrait_wikidata_vide.jsonl', L2), commit(C),
    Base = [sortie(Sortie), iconclass(Ic), extrait_l2(L2), commit_iconclass(C)],
    ( Variantes = avec(V) -> O1 = [variantes_l1v(V)] ; O1 = [] ),
    ( Defauts = avec(F) -> O2 = [defauts(F)] ; O2 = [] ),
    append([Base, O1, O2], Opts).

construire(Variantes, Defauts, Dossier) :-
    nouveau_dossier(Dossier), options(Dossier, Variantes, Defauts, Opts),
    avertissements_muets(construire_table(Opts)).

% les avertissements de construction (L2 vide, lignes ignorées) sont attendus : on ne les affiche pas
avertissements_muets(G) :-
    stream_property(Ancien, alias(user_error)),
    setup_call_cleanup(
        ( open_null_stream(Null), set_stream(Null, alias(user_error)) ),
        call(G),
        ( set_stream(Ancien, alias(user_error)), close(Null) )).

table_avec(Dossier) :- donnee('l1v_variantes.tsv', V), donnee('l1v_defauts.pl', D), construire(avec(V), avec(D), Dossier).
table_sans(Dossier) :- donnee('l1v_defauts.pl', D), construire(sans, avec(D), Dossier).

charger_avec :- table_avec(D), charger_table(D).
charger_sans :- table_sans(D), charger_table(D).

lire_manifeste(Dossier, M) :-
    directory_file_path(Dossier, 'table_sujets.manifeste.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)).

contenu(F, T) :- read_file_to_string(F, T, [encoding(utf8)]).

designe(Langue, Chaine, Statut, Notations, Provenance) :-
    designer(Langue, titre, Chaine, designation(Statut, Notations, Provenance, _, _)).

sources(Provenance, Sources) :- findall(S-Id, member(e(S, Id, _, _, _), Provenance), Sources).

% la fixture, avec une transformation des lignes (cas d'erreur)
variante_de_fixture(Transformation, Fichier) :-
    donnee('l1v_variantes.tsv', Src), contenu(Src, T),
    split_string(T, "\n", "", Ls0), exclude(==(""), Ls0, Ls1),
    call(Transformation, Ls1, Ls),
    nouveau_dossier(D), directory_file_path(D, 'v.tsv', Fichier),
    setup_call_cleanup(open(Fichier, write, O, [encoding(utf8)]), forall(member(L, Ls), format(O, "~s~n", [L])), close(O)).

remplacer_dans_la_ligne(N, Avant, Apres, Ls0, Ls) :-
    nth1(N, Ls0, L0, Reste),
    atomic_list_concat(Parts, Avant, L0), atomic_list_concat(Parts, Apres, L1), atom_string(L1, L),
    nth1(N, Ls, L, Reste).

seulement_l_entete([E|_], [E]).
ligne_repetee(Ls0, Ls) :- nth1(2, Ls0, L), append(Ls0, [L], Ls).
ligne_vide(Ls0, Ls) :- append(Ls0, [""], Ls).
% des lignes synthétiques en plus (autre libellé source que celles de la fixture)
ajouter_lignes(Specs, Ls0, Ls) :-
    commit(C),
    maplist({C}/[ligne(N, La, Forme), L]>>format(string(L), "~s\t~w\t~s\tautre libellé fictif\tV\tessai\ticonclass/data@~w", [N, La, Forme, C]), Specs, Plus),
    append(Ls0, Plus, Ls).

% une table dédiée : la fixture et ces lignes en plus
charger_avec_lignes(Specs) :-
    variante_de_fixture(ajouter_lignes(Specs), V), donnee('l1v_defauts.pl', Def), construire(avec(V), avec(Def), D), charger_table(D).

erreur_de_construction(Variantes, Erreur) :-
    nouveau_dossier(D), options(D, avec(Variantes), sans, Opts),
    catch(( avertissements_muets(construire_table(Opts)), Erreur = aucune ), error(Erreur, _), true),
    directory_files(D, Fs), exclude([F]>>memberchk(F, ['.', '..']), Fs, Restes),
    assertion(( Erreur == aucune ; Restes == [] )).

% --- la table ---------------------------------------------------------------------------------------------------------------------------
:- begin_tests(l1v_table).

test(le_manifeste_publie_la_ressource_et_les_comptes) :-
    table_avec(D), lire_manifeste(D, M),
    donnee('l1v_variantes.tsv', V), canal_sujets_commun:sha256_fichier(V, Sha),
    assertion(M.sources.variantes_l1v.sha256 == Sha),
    commit(C), format(string(Version), "iconclass/data@~w", [C]),
    assertion(M.sources.variantes_l1v.version_iconclass == Version),
    assertion(M.comptes.variantes_l1v_lignes_lues == 12),
    assertion(M.comptes.variantes_l1v == 10),
    assertion(M.comptes.variantes_l1v_ignorees.notation_absente_de_l1 == 1),
    assertion(M.comptes.variantes_l1v_ignorees.libelle_exclu_par_defaut == 1),
    findall(L-Motif, ( member(X, M.comptes.variantes_l1v_lignes_ignorees), L = X.ligne, Motif = X.motif ), Ignorees),
    assertion(Ignorees == [11-"notation_absente_de_l1", 12-"libelle_exclu_par_defaut"]).

test(la_table_porte_dix_variantes_et_se_charge, [all(F-Ns == ["Waast"-['11H(VEDASTUS)']])]) :-
    charger_avec, F = "Waast", findall(N, variante_de_forme("waast", e(_, _, _, _, N)), Ns).

test(construction_deterministe) :-
    table_avec(D1), table_avec(D2),
    forall(member(F, ['table_sujets.pl']),
           ( directory_file_path(D1, F, F1), directory_file_path(D2, F, F2), contenu(F1, T1), contenu(F2, T2), assertion(T1 == T2) )).

test(fichier_absent, [true(E = existence_error(file, _))]) :-
    erreur_de_construction('/tmp/l1v_fichier_qui_n_existe_pas.tsv', E).

test(version_differente, [true(E = domain_error(version_iconclass_l1, _))]) :-
    variante_de_fixture(remplacer_dans_la_ligne(3, 'data@aaaa', 'data@baaa'), F), erreur_de_construction(F, E).

test(commit_de_l1_inconnu, [true(E = existence_error(commit_iconclass, _))]) :-
    donnee('l1v_variantes.tsv', V), nouveau_dossier(D), options(D, avec(V), sans, Opts0),
    exclude([O]>>( O = commit_iconclass(_) ), Opts0, Opts),
    catch(( construire_table(Opts), E = aucune ), error(E, _), true).

test(entete_fautif, [true(E = syntax_error(entete_l1v))]) :-
    variante_de_fixture(remplacer_dans_la_ligne(1, 'langue', 'lang'), F), erreur_de_construction(F, E).

test(colonne_manquante, [true(E = domain_error(sept_champs_non_vides, _))]) :-
    variante_de_fixture(remplacer_dans_la_ligne(3, '\tessai', ''), F), erreur_de_construction(F, E).

test(champ_vide, [true(E = domain_error(sept_champs_non_vides, _))]) :-
    variante_de_fixture(remplacer_dans_la_ligne(3, '\tessai', '\t'), F), erreur_de_construction(F, E).

test(langue_fautive, [true(E = domain_error(langue_l1v, _))]) :-
    variante_de_fixture(remplacer_dans_la_ligne(3, '\tfr\t', '\tde\t'), F), erreur_de_construction(F, E).

test(classe_non_v, [true(E = domain_error(classe_v, _))]) :-
    variante_de_fixture(remplacer_dans_la_ligne(3, '\tV\t', '\tE\t'), F), erreur_de_construction(F, E).

test(notation_fautive, [true(E = domain_error(notation_l1v, _))]) :-
    variante_de_fixture(remplacer_dans_la_ligne(3, '11H(VEDASTUS)', 'saint'), F), erreur_de_construction(F, E).

test(aucune_ligne, [true(E = existence_error(variantes_l1v, _))]) :-
    variante_de_fixture(seulement_l_entete, F), erreur_de_construction(F, E).

test(ligne_vide_refusee, [true(E = domain_error(sept_champs_non_vides, _))]) :-
    variante_de_fixture(ligne_vide, F), erreur_de_construction(F, E).

test(ligne_en_double, [true(E = domain_error(ligne_l1v_unique, _))]) :-
    variante_de_fixture(ligne_repetee, F), erreur_de_construction(F, E).

test(variantes_non_declarees_au_manifeste, [throws(error(domain_error(variantes_declarees_au_manifeste, 10), _))]) :-
    table_avec(D), lire_manifeste(D, M0),
    del_dict(variantes_l1v, M0.sources, _, S), M = M0.put(sources, S),
    directory_file_path(D, 'table_sujets.manifeste.json', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), json_write_dict(O, M), close(O)),
    charger_table(D).

test(compte_de_variantes_incoherent, [throws(error(domain_error(variantes_conformes_au_manifeste, 10), _))]) :-
    table_avec(D), lire_manifeste(D, M0),
    M = M0.put(comptes/variantes_l1v, 9),
    directory_file_path(D, 'table_sujets.manifeste.json', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), json_write_dict(O, M), close(O)),
    charger_table(D).

% § 3 quater : le doublon se juge sur (notation, langue, forme NORMALISÉE), quel que soit le libellé source
test(doublon_de_forme_normalisee, [forall(member(Forme, ["WAAST", "waast", "L'Waast"])), true(E = domain_error(ligne_l1v_unique, _))]) :-
    variante_de_fixture(ajouter_lignes([ligne("11H(VEDASTUS)", fr, Forme)]), F), erreur_de_construction(F, E).

test(meme_forme_normalisee_autre_notation_admise, [true(E == aucune)]) :-
    variante_de_fixture(ajouter_lignes([ligne("92Z1", fr, "WAAST")]), F), erreur_de_construction(F, E).

:- end_tests(l1v_table).

% --- la désignation ----------------------------------------------------------------------------------------------------------------------
:- begin_tests(l1v_designation, [setup(charger_avec)]).

test(variante_seule, [nondet]) :-
    designe(fr, "Waast", S, Ns, P),
    S == designe_sous_hypothese(usage_conventionnel), Ns == ['11H(VEDASTUS)'],
    P == [e(iconclass_variante, 3, fr, "Waast", '11H(VEDASTUS)')].

test(deterministe, [true(N == 1)]) :- aggregate_all(count, designer(fr, titre, "Waast", _), N).

test(sans_langue_la_variante_vaut, [true(Ns == ['11H(VEDASTUS)'])]) :- designe(aucune, "Waast", _, Ns, _).

test(autre_langue_rien, [true(S-Ns == non_resolu-[])]) :- designe(en, "Waast", S, Ns, _).

test(variante_partagee_ambigu) :-
    designe(fr, "Doublon", S, Ns, P),
    assertion(S == ambigu(['11H(VEDASTUS)', '92Z1'], [usage_conventionnel])),
    assertion(Ns == ['11H(VEDASTUS)', '92Z1']),
    sources(P, Src), assertion(Src == [iconclass_variante-4, iconclass_variante-5]).

test(libelle_l1_entier_d_une_autre_notation_ambigu) :-
    designe(fr, "Morvan", S, Ns, P),
    assertion(S == ambigu(['92Z1', '92Z2'], [usage_conventionnel])),
    assertion(Ns == ['92Z1', '92Z2']),
    sources(P, Src), assertion(Src == [iconclass-'92Z2', iconclass_variante-6]).

test(libelle_l1_de_la_meme_notation_provenance_double) :-
    designe(fr, "Keranou", S, Ns, P),
    assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['92Z3']),
    sources(P, Src), assertion(Src == [iconclass-'92Z3', iconclass_variante-9]).

test(nom_d_un_autre_personnage_union) :-
    designe(fr, "Bruno", S, Ns, P),
    assertion(S == ambigu(['11H(BRUNO)', '92Z1'], [usage_conventionnel, designation_partielle(nom_seul)])),
    assertion(Ns == ['11H(BRUNO)', '92Z1']),
    sources(P, Src), assertion(Src == [iconclass-'11H(BRUNO)', iconclass_variante-7]).

test(nom_de_la_meme_notation_etape_2_inchangee) :-
    designe(fr, "Ivar", S, Ns, P),
    assertion(S == designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))),
    assertion(Ns == ['11H(IVAR)']),
    sources(P, Src), assertion(Src == [iconclass-'11H(IVAR)']).

% L1v n'est pas une clé de personnage : ni D2 (préfixe de saint), ni nom_seul
test(pas_de_prefixe_de_saint, [true(S == non_resolu)]) :- designe(fr, "Saint Waast", S, _, _).

test(saint_maurice_ne_designe_pas_le_personnage, [true(S == non_resolu)]) :- designe(fr, "Saint-Maurice", S, _, _).

% L1v n'est pas un libellé pour l'étape 4
test(pas_de_prefixe_de_titre, [true(S == non_resolu)]) :- designe(fr, "Waast par Rubens", S, _, _).

test(article_initial_des_deux_cotes, [true(Ns == ['11H(VEDASTUS)', '92Z1'])]) :- designe(fr, "Le Doublon", _, Ns, _).

test(notation_absente_ignoree, [true(S == non_resolu)]) :- designe(fr, "Absente", S, _, _).

test(exclusion_par_defaut_sur_le_couple_notation_langue) :-
    designe(fr, "Exclue", S, _, _), assertion(S == non_resolu),
    designe(en, "Kept", S2, Ns, _),
    assertion(S2 == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['92Z4']).

test(plafond_de_statut) :-
    forall(member(Ch, ["Waast", "Doublon", "Morvan", "Keranou", "Akéda", "Kept", "Vaast"]),
           ( designe(aucune, Ch, S, _, _),
             assertion(( S = designe_sous_hypothese(usage_conventionnel) ; S = ambigu(_, _) )) )).

:- end_tests(l1v_designation).

% --- la référence (D4, D17) --------------------------------------------------------------------------------------------------------------
:- begin_tests(l1v_reference, [setup(charger_avec)]).

test(variante_incompatible_ambigu) :-
    designe(fr, "Waast (Gn 22)", S, Ns, P),
    assertion(S == ambigu(['11H(VEDASTUS)', '71Z1'], [usage_conventionnel, reference('genesis 22')])),
    assertion(Ns == ['11H(VEDASTUS)', '71Z1']),
    assertion(memberchk(e(iconclass_variante, 3, fr, "Waast", '11H(VEDASTUS)'), P)).

test(segment_variante_avec_complement_comme_la_forme_entiere) :-
    designer(fr, titre, "Waast (Gn 22)", designation(S, Ns, P, _, _)),
    designer(fr, titre, "Waast by Rubens (Gn 22)", designation(S2, Ns2, P2, _, _)),
    assertion(S-Ns-P == S2-Ns2-P2), assertion(S = ambigu(_, _)).

test(variante_compatible_declare_inchange) :-
    designe(fr, "Akéda (Gn 22)", S, Ns, P),
    assertion(S == declare(reference('genesis 22'))), assertion(Ns == ['71Z1']),
    sources(P, Src), assertion(Src == [iconclass-'71Z1', iconclass-'71Z1']).

test(segment_variante_compatible_declare_inchange) :-
    designe(fr, "Akéda par Rubens (Gn 22)", S, _, P),
    assertion(S == declare(reference('genesis 22'))), assertion(\+ memberchk(e(iconclass_variante, _, _, _, _), P)).

test(hors_reference_le_segment_ne_designe_rien, [true(S == non_resolu)]) :- designe(fr, "Waast by Rubens", S, _, _).

% la désignation L1v est à part : elle ne rachète pas un libellé incompatible (aucune montée)
test(variante_ne_rachete_pas_un_libelle_incompatible) :-
    designe(fr, "Morvan (Gn 22)", S, Ns, _),
    assertion(S == ambigu(['71Z1', '92Z1', '92Z2'], [usage_conventionnel, reference('genesis 22')])),
    assertion(Ns == ['71Z1', '92Z1', '92Z2']).

test(variante_de_meme_notation_que_le_nom_rien_ne_change) :-
    designe(fr, "Ivar (Gn 22)", S, _, P),
    assertion(S == ambigu(['11H(IVAR)', '71Z1'], [designation_partielle(nom_seul), reference('genesis 22')])),
    assertion(\+ memberchk(e(iconclass_variante, _, _, _, _), P)).

test(reference_nue_sujet_non_confrontee, [true(S == declare(reference('genesis 22')))]) :-
    designer(fr, sujet, "Genèse 22", designation(S, _, _, _, _)).

:- end_tests(l1v_reference).

% § 3 quater : une notation de variante incompatible donne ambigu, même si une autre notation de l'union est compatible
:- begin_tests(l1v_reference_union, [setup(charger_avec_lignes([ ligne("92Z1", fr, "Akéda"),
                                                                 ligne("71Z1", fr, "le sacrifice d'Isaac"),
                                                                 ligne("92Z1", fr, "le sacrifice d'Isaac") ]))]).

test(variante_partagee_dont_une_notation_incompatible, forall(member(Ch, ["Akéda (Gn 22)", "Akéda par Rubens (Gn 22)"]))) :-
    designe(fr, Ch, S, Ns, P),
    assertion(S == ambigu(['71Z1', '92Z1'], [usage_conventionnel, reference('genesis 22')])),
    assertion(Ns == ['71Z1', '92Z1']),
    assertion(aggregate_all(count, member(e(iconclass_variante, _, _, "Akéda", _), P), 2)).

test(libelle_compatible_et_variante_incompatible_parmi_plusieurs) :-
    designe(fr, "Le sacrifice d'Isaac (Gn 22)", S, Ns, _),
    assertion(S == ambigu(['71Z1', '92Z1'], [usage_conventionnel, reference('genesis 22')])),
    assertion(Ns == ['71Z1', '92Z1']).

:- end_tests(l1v_reference_union).

% --- sans L1v : rien ne change -------------------------------------------------------------------------------------------------------------
:- begin_tests(l1v_absente).

test(manifeste_sans_cle_l1v) :-
    table_sans(D), lire_manifeste(D, M),
    assertion(\+ get_dict(variantes_l1v, M.sources, _)),
    assertion(\+ ( get_dict(K, M.comptes, _), atom_concat(variantes_l1v, _, K) )),
    directory_file_path(D, 'table_sujets.pl', F), contenu(F, T),
    assertion(\+ sub_string(T, _, _, _, "variante")).

test(la_table_avec_est_la_table_sans_plus_les_variantes) :-
    table_sans(D1), table_avec(D2),
    directory_file_path(D1, 'table_sujets.pl', F1), directory_file_path(D2, 'table_sujets.pl', F2),
    contenu(F1, T1), contenu(F2, T2),
    assertion(string_concat(T1, _, T2)).

test(les_variantes_ne_designent_rien) :-
    charger_sans,
    forall(member(Ch, ["Waast", "Doublon", "Akéda", "Kept"]),
           ( designe(aucune, Ch, S, _, _), assertion(S == non_resolu) )),
    designe(fr, "Waast (Gn 22)", S1, _, _), assertion(S1 == declare(reference('genesis 22'))),
    designe(fr, "Bruno", S2, _, _),
    assertion(S2 == designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul))).

% sur toutes les formes de la fixture, avec et sans référence : L1v ne fait que descendre ou remplir un non_resolu, et ne retire rien
test(aucune_montee_aucune_notation_retiree) :-
    Formes = ["Vaast", "Waast", "Doublon", "Morvan", "Bruno", "Ivar", "Keranou", "Akéda", "Absente", "Exclue", "Kept", "Maurice"],
    findall(C, ( member(F, Formes), member(Suffixe, ["", " (Gn 22)", " par Rubens", " par Rubens (Gn 22)"]),
                 string_concat(F, Suffixe, C) ), Chaines),
    charger_sans, findall(C-S-Ns, ( member(C, Chaines), designe(aucune, C, S, Ns, _) ), Avant),
    charger_avec, findall(C-S-Ns, ( member(C, Chaines), designe(aucune, C, S, Ns, _) ), Apres),
    length(Chaines, N), assertion(length(Avant, N)), assertion(length(Apres, N)),
    forall(( member(C-SA-NsA, Avant), memberchk(C-SB-NsB, Apres) ),
           ( assertion(subset(NsA, NsB)), assertion(rang(SB, RB)), rang(SA, RA), rang(SB, RB),
             assertion(( RA == 0 ; RB =< RA )) )).

% rang(+Statut, -Force) : l'échelle du § 5 (0 : non_resolu ; tout autre : du plus faible au plus fort)
rang(non_resolu, 0) :- !.
rang(ambigu(_, _), 1) :- !.
rang(designe_sous_hypothese(_, _), 2) :- !.
rang(designe_sous_hypothese(_), 3) :- !.
rang(declare(_), 4).

:- end_tests(l1v_absente).

% --- § 3 ter : pas de montée par L1v ----------------------------------------------------------------------------------------------------
% Cas construits (synthétiques) : des variantes ajoutées à la fixture, qui égalent une forme DÉJÀ désignée sans L1v par l'étape 4
% (« Keranou à Rome » : libellé 92Z3 + complément ; « Morvan à Rome » : libellé 92Z2 + complément, variante de 92Z1) ou par un alias L2
% d'un personnage (« Frère Bruno »).
ligne_en_plus(Notation, Forme, L) :-
    commit(C), format(string(Version), "iconclass/data@~w", [C]),
    atomics_to_string([Notation, "fr", Forme, "libellé fictif", "V", "essai", Version], "\t", L).

lignes_en_plus(Ls0, Ls) :-
    maplist([N-F, L]>>ligne_en_plus(N, F, L),
            ["92Z3"-"Keranou à Rome", "92Z1"-"Morvan à Rome", "11H(BRUNO)"-"Frère Bruno"], Plus),
    append(Ls0, Plus, Ls).

% table_montee(+Variantes) : construite et chargée ; L2 : un alias du personnage 11H(BRUNO)
charger_montee(Variantes) :-
    nouveau_dossier(D), directory_file_path(D, 'l2.jsonl', L2),
    setup_call_cleanup(open(L2, write, O, [encoding(utf8)]),
        format(O, "{\"qid\":\"Q1\",\"notation\":\"11H(BRUNO)\",\"langue\":\"fr\",\"libelle\":\"Frère Bruno\",\"type\":\"alias\"}~n", []),
        close(O)),
    options(D, Variantes, sans, Opts0),
    selectchk(extrait_l2(_), Opts0, Opts),
    avertissements_muets(construire_table([extrait_l2(L2)|Opts])),
    charger_table(D).

charger_montee_avec :- variante_de_fixture(lignes_en_plus, F), charger_montee(avec(F)).
charger_montee_sans :- charger_montee(sans).

usage_l1v(P) :- memberchk(e(iconclass_variante, _, _, _, _), P).

:- begin_tests(l1v_sans_montee, [setup(charger_montee_avec)]).

test(la_partielle_reste_partielle_et_recoit_la_provenance) :-
    designe(fr, "Keranou à Rome", S, Ns, P),
    assertion(S == designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))),
    assertion(Ns == ['92Z3']),
    sources(P, Src), assertion(Src == [iconclass-'92Z3', iconclass_variante-14]).

test(la_partielle_avec_une_autre_notation_est_ambigue_sur_l_union) :-
    designe(fr, "Morvan à Rome", S, Ns, P),
    assertion(S == ambigu(['92Z1', '92Z2'], [usage_conventionnel, designation_partielle(prefixe_de_titre)])),
    assertion(Ns == ['92Z1', '92Z2']),
    sources(P, Src), assertion(Src == [iconclass-'92Z2', iconclass_variante-15]).

test(alias_l2_d_un_personnage_les_deux_provenances) :-
    designe(fr, "Frère Bruno", S, Ns, P),
    assertion(S == designe_sous_hypothese(usage_conventionnel)), assertion(Ns == ['11H(BRUNO)']),
    sources(P, Src), assertion(Src == [iconclass_variante-16, wikidata-'Q1']).

test(alias_l2_avec_reference_les_deux_provenances) :-
    designe(fr, "Frère Bruno (Gn 22)", S, Ns, P),
    assertion(S == ambigu(['11H(BRUNO)', '71Z1'], [usage_conventionnel, reference('genesis 22')])),
    assertion(Ns == ['11H(BRUNO)', '71Z1']),
    sources(P, Src), assertion(Src == [iconclass-'71Z1', iconclass-'71Z1', iconclass_variante-16, wikidata-'Q1']),   % 71Z1 : fr et en
    designe(fr, "Frère Bruno par Rubens (Gn 22)", S2, Ns2, P2),
    assertion(S-Ns-P == S2-Ns2-P2).

% le statut d'une union partielle + usage est admis par le schéma fermé
test(union_avec_une_partielle_conforme_au_schema) :-
    designer(fr, titre, "Morvan à Rome", designation(S, _, _, _, _)), statut_en_chaine(S, Statut),
    P = _{source: "iconclass_variante", id: "15", langue: "fr", libelle: "Morvan à Rome"},
    valider_ligne(_{canal: "sujets", protocole_sujets: "1.0", document: "d", versions: _{table: "a", exclusions: "b", regles: "c"},
                    designations: [_{id: "d/sujet/1", declaration: "titre", chaine: "Morvan à Rome", forme_normalisee: "morvan à rome",
                                     statut: Statut, notations: ["92Z1", "92Z2"], regles: [], provenance: [P]}]}, Es),
    assertion(Es == []).

test(partielle_en_conflit_avec_la_reference_statut_inchange) :-
    designe(fr, "Keranou à Rome (Gn 22)", S, Ns, P),
    assertion(S == ambigu(['71Z1', '92Z3'], [designation_partielle(prefixe_de_titre), reference('genesis 22')])),
    assertion(Ns == ['71Z1', '92Z3']),
    assertion(usage_l1v(P)).

test(deterministe, forall(member(Ch, ["Keranou à Rome", "Morvan à Rome", "Frère Bruno", "Frère Bruno (Gn 22)"]))) :-
    aggregate_all(count, designer(fr, titre, Ch, _), N), assertion(N == 1).

% pour toute forme désignée sans L1v : même statut et mêmes notations, ou bien ambigu sur une liste strictement plus large ; la
% provenance d'avant est toujours gardée
test(toute_forme_designee_sans_l1v_garde_son_statut_ou_devient_ambigue) :-
    Bases = ["Vaast", "Waast", "Doublon", "Morvan", "Morvan à Rome", "Bruno", "Frère Bruno", "Ivar", "Keranou", "Keranou à Rome",
             "Akéda", "Kept", "Maurice"],
    findall(C, ( member(F, Bases), member(Suffixe, ["", " (Gn 22)", " par Rubens", " à Rome", " par Rubens (Gn 22)"]),
                 string_concat(F, Suffixe, C) ), Chaines),
    charger_montee_sans,
    findall(C-d(S, Ns, P), ( member(C, Chaines), designe(aucune, C, S, Ns, P), S \== non_resolu ), Avant),
    charger_montee_avec,
    length(Avant, NAvant), assertion(NAvant > 20),
    forall(member(C-d(S0, Ns0, P0), Avant),
           ( designe(aucune, C, S1, Ns1, P1),
             assertion(subset(P0, P1)),
             (   Ns1 == Ns0
             ->  assertion(C-S1 == C-S0)
             ;   assertion(S1 = ambigu(_, _)), assertion(subset(Ns0, Ns1))
             ) )).

:- end_tests(l1v_sans_montee).

% --- § 3 quater v0.5 : seule une notation APPORTÉE par L1v conduit à ambigu ----------------------------------------------------------
% Deux alias L2 SYNTHÉTIQUES, chacun sur 71Z1 (compatible avec Gn 22) et 92Z2 (incompatible) : « Binôme » reçoit une variante sur
% 92Z2 seule (notation déjà présente), « Paire » une variante sur 92Z2 et une sur 92Z1 (notation apportée, parmi plusieurs).
lignes_apportees(Ls0, Ls) :-
    maplist([N-F, L]>>ligne_en_plus(N, F, L), ["92Z2"-"Binôme", "92Z2"-"Paire", "92Z1"-"Paire"], Plus),
    append(Ls0, Plus, Ls).

charger_apportees(Variantes) :-
    nouveau_dossier(D), directory_file_path(D, 'l2.jsonl', L2),
    setup_call_cleanup(open(L2, write, O, [encoding(utf8)]),
        forall(member(Q-N-Lib, ["Q11"-"71Z1"-"Binôme", "Q12"-"92Z2"-"Binôme", "Q13"-"71Z1"-"Paire", "Q14"-"92Z2"-"Paire"]),
               format(O, "{\"qid\":\"~s\",\"notation\":\"~s\",\"langue\":\"fr\",\"libelle\":\"~s\",\"type\":\"alias\"}~n", [Q, N, Lib])),
        close(O)),
    options(D, Variantes, sans, Opts0),
    selectchk(extrait_l2(_), Opts0, Opts),
    avertissements_muets(construire_table([extrait_l2(L2)|Opts])),
    charger_table(D).

charger_apportees_avec :- variante_de_fixture(lignes_apportees, F), charger_apportees(avec(F)).
charger_apportees_sans :- charger_apportees(sans).

% suffixe_de_reference(Suffixe, FondementDeLUnion) : avec un complément, la désignation confrontée est la partielle (D17, union)
suffixe_de_reference(" (Gn 22)", [usage_conventionnel, reference('genesis 22')]).
suffixe_de_reference(" par Rubens (Gn 22)", [usage_conventionnel, designation_partielle(prefixe_de_titre), reference('genesis 22')]).

:- begin_tests(l1v_notations_apportees).

test(notation_deja_presente_sortie_identique,
     [forall(suffixe_de_reference(Suffixe, _)), true(Avec == Sans)]) :-
    string_concat("Binôme", Suffixe, Ch),
    charger_apportees_sans, designer(fr, titre, Ch, Sans),
    Sans = designation(S, _, _, _, _), assertion(S == declare(reference('genesis 22'))),
    charger_apportees_avec, designer(fr, titre, Ch, Avec).

test(notation_deja_presente_sans_reference_provenance_seule) :-
    charger_apportees_avec,
    designe(fr, "Binôme", S, Ns, P),
    assertion(S == ambigu(['71Z1', '92Z2'], [usage_conventionnel])),
    assertion(Ns == ['71Z1', '92Z2']),
    sources(P, Src), assertion(Src == [iconclass_variante-14, wikidata-'Q11', wikidata-'Q12']).

test(une_seule_notation_apportee_suffit, [forall(suffixe_de_reference(Suffixe, Fond))]) :-
    charger_apportees_avec,
    string_concat("Paire", Suffixe, Ch),
    designe(fr, Ch, S, Ns, P),
    assertion(S == ambigu(['71Z1', '92Z1', '92Z2'], Fond)),
    assertion(Ns == ['71Z1', '92Z1', '92Z2']),
    assertion(aggregate_all(count, member(e(iconclass_variante, _, _, "Paire", _), P), 2)).

test(deterministe, forall(member(Ch, ["Binôme (Gn 22)", "Binôme par Rubens (Gn 22)", "Paire (Gn 22)"]))) :-
    charger_apportees_avec,
    aggregate_all(count, designer(fr, titre, Ch, _), N), assertion(N == 1).

:- end_tests(l1v_notations_apportees).

% --- v0.5 : chargement refusé ---------------------------------------------------------------------------------------------------------
reecrire_manifeste(Dossier, M) :-
    directory_file_path(Dossier, 'table_sujets.manifeste.json', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), json_write_dict(O, M), close(O)).

% table_refusee(+Defaut, -Dossier) : une table avec variantes, rendue fautive
table_refusee(variantes_non_declarees, D) :-
    table_avec(D), lire_manifeste(D, M0),
    del_dict(variantes_l1v, M0.sources, _, S), reecrire_manifeste(D, M0.put(sources, S)).
table_refusee(compte_de_variantes, D) :-
    table_avec(D), lire_manifeste(D, M), reecrire_manifeste(D, M.put(comptes/variantes_l1v, 9)).
table_refusee(compte_de_libelles, D) :-
    table_avec(D), lire_manifeste(D, M), reecrire_manifeste(D, M.put(comptes/libelles_l1, 0)).
table_refusee(empreinte, D) :-
    table_avec(D), lire_manifeste(D, M), length(Cs, 64), maplist(=(0'0), Cs), string_codes(Sha, Cs),
    reecrire_manifeste(D, M.put((table)/sha256, Sha)).
table_refusee(manifeste_illisible, D) :-
    table_avec(D), directory_file_path(D, 'table_sujets.manifeste.json', F),
    setup_call_cleanup(open(F, write, O), format(O, "{", []), close(O)).
% un fait fautif APRÈS les variantes, l'empreinte du manifeste étant à jour : la lecture s'arrête, variantes déjà indexées
table_refusee(fait_fautif, D) :-
    table_avec(D), directory_file_path(D, 'table_sujets.pl', F),
    setup_call_cleanup(open(F, append, O, [encoding(utf8)]), format(O, "fait_inconnu(a).~n", []), close(O)),
    canal_sujets_commun:sha256_fichier(F, Sha0), atom_string(Sha0, Sha),
    lire_manifeste(D, M), reecrire_manifeste(D, M.put((table)/sha256, Sha)).
table_refusee(dossier_absent, '/tmp/l1v_dossier_qui_n_existe_pas').

defaut_de_table(D) :-
    member(D, [variantes_non_declarees, compte_de_variantes, compte_de_libelles, empreinte, manifeste_illisible, fait_fautif,
               dossier_absent]).

aucune_variante_active :-
    assertion(\+ variante_de_forme(_, _)),
    designe(fr, "Waast", S, Ns, _), assertion(S-Ns == non_resolu-[]).

:- begin_tests(l1v_chargement_refuse).

% ni la table refusée ni une table antérieure
test(aucune_variante_apres_un_echec, [forall(defaut_de_table(Defaut))]) :-
    charger_avec,
    assertion(once(variante_de_forme("waast", _))),
    table_refusee(Defaut, D),
    catch(( charger_table(D), E = aucune ), error(E, _), true),
    assertion(E \== aucune),
    aucune_variante_active.

test(la_table_suivante_se_charge_avec_ses_variantes, [true(Ns == ['11H(VEDASTUS)'])]) :-
    table_refusee(variantes_non_declarees, D),
    catch(charger_table(D), error(_, _), true),
    charger_avec, designe(fr, "Waast", _, Ns, _).

:- end_tests(l1v_chargement_refuse).

% --- le schéma et les commandes -----------------------------------------------------------------------------------------------------------
:- begin_tests(l1v_schema_et_commande).

ligne_avec_provenance(Id, _{canal: "sujets", protocole_sujets: "1.0", document: "d", versions: _{table: "a", exclusions: "b", regles: "c"},
                            designations: [_{id: "d/sujet/1", declaration: "titre", chaine: "Waast", forme_normalisee: "waast",
                                             statut: "designe_sous_hypothese(usage_conventionnel)", notations: ["11H(VEDASTUS)"], regles: [],
                                             provenance: [_{source: "iconclass_variante", id: Id, langue: "fr", libelle: "Waast"}]}]}).

test(numero_de_ligne_admis) :- ligne_avec_provenance("3", L), valider_ligne(L, Es), assertion(Es == []).

test(identifiant_non_numerique_refuse) :-
    ligne_avec_provenance("11H(VEDASTUS)", L), valider_ligne(L, Es), assertion(Es = [_|_]).

lancer(Script, Args, Exit) :-
    script(Script, S),
    process_create(path(swipl), [S|Args], [stdout(null), stderr(null), process(Pid), environment(['LANG'='C.UTF-8'])]),
    process_wait(Pid, exit(Exit)).

test(commandes_de_bout_en_bout) :-
    nouveau_dossier(Base), directory_file_path(Base, table, T), make_directory(T),
    donnee('iconclass-data-l1v', Ic), donnee('extrait_wikidata_vide.jsonl', L2), donnee('l1v_variantes.tsv', V), commit(C),
    lancer('construire_table.pl', ['--sortie', T, '--iconclass', Ic, '--extrait-l2', L2, '--commit-iconclass', C, '--variantes-l1v', V], E1),
    assertion(E1 == 0),
    directory_file_path(Base, 'e.jsonl', E), directory_file_path(Base, 's.jsonl', S),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
        format(O, "{\"id\":\"d1\",\"langue\":\"fr\",\"titre\":\"Waast\",\"sujet\":\"Morvan\"}~n", []), close(O)),
    lancer('commande_sujets.pl', ['--entree', E, '--sortie', S, '--table', T], E2),
    assertion(E2 == 0),
    contenu(S, Texte), atom_json_dict(Texte, Ligne, []),
    Ligne.designations = [D1, D2],
    assertion(D1.statut == "designe_sous_hypothese(usage_conventionnel)"),
    D1.provenance = [P1], dict_pairs(P1, _, Paires),
    assertion(Paires == [id-"3", langue-"fr", libelle-"Waast", source-"iconclass_variante"]),
    assertion(D2.notations == ["92Z1", "92Z2"]).

test(commande_de_construction_refuse_une_autre_version) :-
    nouveau_dossier(T),
    donnee('iconclass-data-l1v', Ic), donnee('extrait_wikidata_vide.jsonl', L2), donnee('l1v_variantes.tsv', V),
    lancer('construire_table.pl', ['--sortie', T, '--iconclass', Ic, '--extrait-l2', L2, '--commit-iconclass', 'cccc', '--variantes-l1v', V], E),
    assertion(E == 2),
    directory_files(T, Fs), assertion(msort(Fs, ['.', '..'])).

test(la_ressource_ne_peut_pas_etre_une_sortie) :-
    nouveau_dossier(T), donnee('l1v_variantes.tsv', Src),
    directory_file_path(T, 'table_sujets.pl', V), copy_file(Src, V),
    donnee('iconclass-data-l1v', Ic), donnee('extrait_wikidata_vide.jsonl', L2), commit(C),
    lancer('construire_table.pl', ['--sortie', T, '--iconclass', Ic, '--extrait-l2', L2, '--commit-iconclass', C, '--variantes-l1v', V], E),
    assertion(E == 2),
    contenu(Src, A), contenu(V, B), assertion(A == B).

:- end_tests(l1v_schema_et_commande).
