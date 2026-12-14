:- encoding(utf8).
/*  La politique de préférence : les tests de l'IMPLÉMENTATION (oedipamaas/socle/preference.pl, outils/preference/, l'option
    preference(Nom), versions.preference). Les tests de la CONCEPTION (T1 à T11 : statuts, choix, budget, contrat de
    cle_candidat/4, métamorphiques) sont dans test_preference_spec.pl, écrits d'après docs/POLITIQUE_PREFERENCE.md seul. Ici :

      pref_registre       le registre (noms, versions, données), les constantes déclarées par le module et par le constructeur de
                          l'index (les deux déclarations, séparées pour que modifier l'un ne périme pas l'autre, sont les mêmes)
      pref_categorie      la catégorie de l'atome recopiée dans preference.pl est celle de satisfaction:categorie/3, sur chaque forme
      pref_construction   le constructeur de l'index sur des ressources minuscules inventées : WordNet (data, index.sense), DBnary
                          (ontolex, lime), les rangs fr et en, les comptes, l'en-tête, l'empreinte du code, le déterminisme
      pref_preparation    preparer_politique/3 : historique sans index ; index absent, périmé, de convention ou de définition
                          inconnues ; la dérogation ; le .qlf ; la description (versions.preference) validée par le protocole
      pref_cle            cle_candidat/4 de rang_traduction_cumule sur l'index construit : fr, en, repliement des clés, sens sans
                          rang, lien non lexical ; la politique n'est pas appelable sans préparation
      pref_options        l'option preference(Nom) du noyau (un nom inconnu est refusé), et l'identité de historique
    Les ressources sont des fichiers inventés (aucune donnée réelle) ; la construction sur les vraies ressources est un travail de
    l'outil (outils/preference/construire_rangs.pl), mesuré à part.  */
:- use_module('../../oedipamaas/socle/preference', []).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/empreinte_code').
:- use_module('../../outils/preference/rangs_construction').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(error)).
:- use_module(library(yall)).

:- prolog_load_context(directory, D), asserta(dossier_pref(D)).
racine_pref(R) :- dossier_pref(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

% --- les ressources inventées --------------------------------------------------------------------------------------------------------

ecrire_texte(Chemin, Texte) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), format(S, "~w", [Texte]), close(S)).

ecrire_bz2(Chemin, Texte) :-
    file_name_extension(Brut, bz2, Chemin), ecrire_texte(Brut, Texte),
    process_create(path(bzip2), ['-f', '-q', Brut], [process(P)]), process_wait(P, exit(0)).

% WordNet : deux synsets nominaux pour « flibber » (le sens 1 est 00000200), « Flob » (casse) dans le premier, un adjectif
data_noun("  1 Echantillon invente.\n  2 Format du fichier data.noun.\n\
00000100 03 n 02 flibber 0 Flob 0 000 | premier synset\n\
00000200 03 n 01 flibber 0 000 | second synset\n").
data_verb("  1 Echantillon invente.\n\
00000300 29 v 01 glorp 0 000 | verbe\n").
data_adj("  1 Echantillon invente.\n\
00000400 00 a 01 zorgon 0 000 | adjectif\n").
data_adv("  1 Echantillon invente.\n\
00000500 02 r 01 vite 0 000 | adverbe\n").
index_sense("flibber%1:03:00:: 00000200 1 5\nflibber%1:03:00:: 00000100 2 3\nflob%1:03:00:: 00000100 1 1\n\
glorp%2:29:00:: 00000300 1 2\nzorgon%3:00:00:: 00000400 1 0\nvite%4:02:00:: 00000500 1 0\n").

dbnary_ontolex("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .\n\
@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .\n\
@prefix lexinfo: <http://www.lexinfo.net/ontology/2.0/lexinfo#> .\n\
@prefix lexvo: <http://lexvo.org/id/iso639-3/> .\n\
@prefix ontolex: <http://www.w3.org/ns/lemon/ontolex#> .\n\
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .\n\n\
dbn-fra:machin__nom__1 a ontolex:LexicalEntry, ontolex:Word ;\n    rdfs:label \"machin\"@fr ;\n    lexinfo:partOfSpeech lexinfo:noun ;\n    ontolex:sense dbn-fra:__ws_1_machin__nom__1 .\n\n\
dbn-fra:__tr_eng_1_machin__nom__1 a dbnary:Translation ;\n    dbnary:isTranslationOf dbn-fra:machin__nom__1 ;\n    dbnary:targetLanguage lexvo:eng ;\n    dbnary:writtenForm \"flibber\"@en .\n\n\
dbn-fra:__tr_eng_2_machin__nom__1 a dbnary:Translation ;\n    dbnary:isTranslationOf dbn-fra:machin__nom__1 ;\n    dbnary:targetLanguage lexvo:eng ;\n    dbnary:writtenForm \"flob\"@en .\n\n\
dbn-fra:truc__verbe__1 a ontolex:LexicalEntry, ontolex:Word ;\n    rdfs:label \"truc\"@fr ;\n    lexinfo:partOfSpeech lexinfo:verb ;\n    ontolex:sense dbn-fra:__ws_1_truc__verbe__1 .\n\n\
dbn-fra:__tr_eng_1_truc__verbe__1 a dbnary:Translation ;\n    dbnary:isTranslationOf dbn-fra:truc__verbe__1 ;\n    dbnary:targetLanguage lexvo:eng ;\n    dbnary:writtenForm \"glorp\"@en .\n").

dbnary_lime("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .\n\
@prefix dcterms: <http://purl.org/dc/terms/> .\n\
@prefix lime: <http://www.w3.org/ns/lemon/lime#> .\n\
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .\n\n\
<http://kaiko.getalp.org/dbnary/fra/> a lime:Lexicon ;\n    dbnary:wiktionaryDumpVersion \"20261101\" ;\n    dcterms:created \"2026-11-11\"^^xsd:date ;\n    dcterms:modified \"2026-11-11\"^^xsd:date .\n").

:- dynamic ressources_pref/2.        % ressources_pref(Dossier, Configuration) : écrites une fois pour le fichier

ressources(Dossier, Cfg) :-
    (   ressources_pref(Dossier, Cfg) -> true
    ;   tmp_file(pref_ressources, Dossier), make_directory_path(Dossier),
        directory_file_path(Dossier, 'wn', Wn), directory_file_path(Dossier, 'dbnary', Db),
        directory_file_path(Wn, 'data.noun', N), data_noun(TN), ecrire_texte(N, TN),
        directory_file_path(Wn, 'data.verb', V), data_verb(TV), ecrire_texte(V, TV),
        directory_file_path(Wn, 'data.adj', A), data_adj(TA), ecrire_texte(A, TA),
        directory_file_path(Wn, 'data.adv', R), data_adv(TR), ecrire_texte(R, TR),
        directory_file_path(Wn, 'index.sense', I), index_sense(TI), ecrire_texte(I, TI),
        directory_file_path(Db, 'fr_dbnary_ontolex.ttl.bz2', DO), dbnary_ontolex(TO), ecrire_bz2(DO, TO),
        directory_file_path(Db, 'fr_dbnary_lime.ttl.bz2', DL), dbnary_lime(TL), ecrire_bz2(DL, TL),
        findall(config(empreinte_declaree, d(F, H)),
                ( member(F, [N, V, A, R, I, DO, DL]), sha256_fichier(F, H) ), Emp),
        Cfg = [ config(wordnet_version, '3.0'), config(wordnet_dossier, Wn),
                config(wordnet_fichiers, [f(n, 'data.noun'), f(v, 'data.verb'), f(a, 'data.adj'), f(r, 'data.adv')]),
                config(wordnet_index_sense, 'index.sense'),
                config(dbnary_dossier, Db), config(dbnary_version, 'extraction essai du dump 20261101'),
                config(dbnary_telechargement, '2026-11-28'), config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2'),
                config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2') | Emp ],
        assertz(ressources_pref(Dossier, Cfg))
    ).

base_vide(Base) :- tmp_file(pref_base, Base), make_directory_path(Base).

% une base où l'index est construit (une fois, partagée : les tests ne la modifient pas)
:- dynamic base_construite/2.
base_indexee(Base, Comptes) :-
    (   base_construite(Base, Comptes) -> true
    ;   ressources(_, Cfg), base_vide(Base),
        rangs_construction:construire_index(Cfg, Base, [comptes(Comptes)]),
        assertz(base_construite(Base, Comptes))
    ).

% Un sens de l'index : le nœud est 100000000 * préfixe + décalage
noeud(n, O, N) :- N is 100000000 + O.

:- begin_tests(pref_registre).

test(historique_v1_sans_donnees) :-
    preference:politique(historique, V, D), assertion(V == 1), assertion(D == aucune).
test(rang_traduction_cumule_v1_a_un_index) :-
    preference:politique(rang_traduction_cumule, V, D), assertion(V == 1), assertion(D == index(rangs_sens)).
test(politique_connue_seulement_les_declarees) :-
    assertion(preference:politique_connue(historique)),
    assertion(preference:politique_connue(rang_traduction_cumule)),
    assertion(\+ preference:politique_connue('Historique')),
    assertion(\+ preference:politique_connue(inconnue)).
test(historique_est_une_cle_constante) :-
    preference:cle_candidat(historique, ctx(fr, fr), candidat(type(x, t), appui(a, b, c, couverture(w, s, [])), [], 0), C1),
    preference:cle_candidat(historique, ctx(en, en), candidat(genre(t), appui(a, b, c, cle), [h], 1), C2),
    assertion(C1 == C2).
test(constantes_du_module_et_du_constructeur_sont_les_memes) :-
    preference:definition_de_l_index(D1), rangs_construction:definition_construite(D2), assertion(D1 == D2),
    preference:convention_noeuds(C1), rangs_construction:convention_construite(C2), assertion(C1 == C2).
test(la_politique_de_l_index_est_declaree) :-
    preference:politique_de_l_index(P), preference:politique(P, _, index(rangs_sens)).
test(le_registre_est_la_seule_liste_de_politiques_de_production, [true(Noms == [historique, rang_traduction_cumule])]) :-
    findall(N, preference:politique(N, _, _), Noms0), msort(Noms0, Noms1),
    % les tests (test_preference_spec.pl) enregistrent des politiques adverses : seules celles de production sont comptées ici
    include([N]>>memberchk(N, [historique, rang_traduction_cumule]), Noms1, Noms).

:- end_tests(pref_registre).

:- begin_tests(pref_categorie).

% la catégorie de l'atome, locale à preference.pl (qui n'importe pas le noyau), est celle du noyau pour toute forme d'atome
atome_de_chaque_forme(type(e1, t)). atome_de_chaque_forme(genre(t)). atome_de_chaque_forme(propriete(e1, t)).
atome_de_chaque_forme(evenement(e1, t)). atome_de_chaque_forme(relation(e1, t, e2)).

test(categorie_locale_egale_a_celle_du_noyau) :-
    forall(atome_de_chaque_forme(A),
           (   satisfaction:categorie(A, Cn, _), preference:categorie_de_l_atome(A, Cp)
           ->  assertion(Cn == Cp)
           ;   assertion(\+ satisfaction:categorie(A, _, _))   % le noyau n'a pas cette forme : le module la refuse aussi
           )).
test(forme_inconnue_est_une_erreur, [throws(error(domain_error(atome_lexical, _), _))]) :-
    preference:categorie_de_l_atome(forme_inconnue(x), _).

:- end_tests(pref_categorie).

:- begin_tests(pref_construction).

test(wordnet_les_lemmes_et_les_numeros_de_sens) :-
    ressources(_, Cfg), memberchk(config(wordnet_dossier, Wn), Cfg),
    directory_file_path(Wn, 'data.noun', F), importer_wordnet:lemmes_de_synsets(n, F, Ls),
    assertion(Ls == [lemme(100, flibber), lemme(100, 'Flob'), lemme(200, flibber)]),
    directory_file_path(Wn, 'index.sense', FI), importer_wordnet:numeros_de_sens(FI, Ss),
    assertion(memberchk(sens(flibber, 1, 200, 1, 5), Ss)),
    assertion(memberchk(sens(flibber, 1, 100, 2, 3), Ss)),
    length(Ss, N), assertion(N == 6).

test(dbnary_les_traductions_vers_l_anglais) :-
    ressources(_, Cfg), tmp_file(pref_interm, Interm), make_directory_path(Interm),
    nb_setval(pref_trads, []),
    importer_dbnary:traductions_fr_en(Cfg, Interm, preference_enregistrer, Version),
    nb_getval(pref_trads, Ts0), msort(Ts0, Ts),
    assertion(Version == 'extraction essai du dump 20261101'),
    assertion(Ts == [t(machin, noun, flibber), t(machin, noun, flob), t(truc, verb, glorp)]),
    delete_directory_and_contents(Interm).

test(le_calcul_fr_et_en_sur_des_listes) :-
    Lemmes = [lemme(n, 100, 'Flob'), lemme(n, 100, flibber), lemme(n, 200, flibber), lemme(n, 300, 'New_York')],
    Sens = [sens(flob, 1, 100, 1, 0), sens(flibber, 1, 100, 2, 0), sens(flibber, 1, 200, 1, 0), sens(new_york, 1, 300, 1, 0)],
    Trads = [trad(machin, noun, flibber), trad(machin, noun, flob), trad(machin, noun, 'New York'), trad(truc, verb, flibber)],
    rangs_construction:calculer_rangs(Lemmes, Sens, Trads, Rangs, Comptes),
    noeud(n, 100, N1), noeud(n, 200, N2), noeud(n, 300, N3),
    assertion(memberchk(rang_sens(fr, n, machin, N2, 1, trad(flibber)), Rangs)),
    assertion(memberchk(rang_sens(fr, n, machin, N1, 2, trad(flibber)), Rangs)),
    assertion(memberchk(rang_sens(fr, n, machin, N3, 1, trad('New York')), Rangs)),
    % « flob » ne compare pas à « Flob » (correspondance exacte, casse comprise) : aucun fait fr n'en vient
    assertion(\+ memberchk(rang_sens(fr, n, machin, N1, 1, trad(flob)), Rangs)),
    % une traduction de verbe ne donne aucun rang de nom
    assertion(\+ ( member(rang_sens(fr, n, truc, _, _, _), Rangs) )),
    assertion(memberchk(rang_sens(en, n, flibber, N2, 1, lemme), Rangs)),
    assertion(memberchk(rang_sens(en, n, flob, N1, 1, lemme), Rangs)),
    assertion(memberchk(rang_sens(en, n, 'new york', N3, 1, lemme), Rangs)),
    % le compte des traductions sans lemme WordNet exact : « flob » (casse) et la traduction du verbe
    memberchk(traductions_sans_lemme_wordnet_exact-Sans, Comptes), assertion(Sans == 2).

test(le_plus_petit_numero_puis_le_plus_petit_lemme) :-
    Lemmes = [lemme(n, 100, abc), lemme(n, 100, abd)],
    Sens = [sens(abc, 1, 100, 3, 0), sens(abd, 1, 100, 3, 0)],
    Trads = [trad(m, noun, abd), trad(m, noun, abc)],
    rangs_construction:calculer_rangs(Lemmes, Sens, Trads, Rangs, _),
    noeud(n, 100, N),
    assertion(memberchk(rang_sens(fr, n, m, N, 3, trad(abc)), Rangs)).

test(un_lemme_sans_numero_de_sens_est_une_erreur, [throws(error(wordnet_lemme_sans_numero_de_sens(_, _, _), _))]) :-
    rangs_construction:calculer_rangs([lemme(n, 100, abc)], [sens(autre, 1, 100, 1, 0)], [], _, _).

test(un_calcul_vide_est_une_erreur, [throws(error(existence_error(rangs, calcul), _))]) :-
    rangs_construction:calculer_rangs([], [], [], _, _).

test(la_construction_ecrit_l_index_et_son_empreinte_sans_qlf) :-
    % le .qlf est produit par le moteur, avec l'empreinte qui le lie à la source (preference.pl) : jamais par le constructeur
    base_indexee(Base, Comptes),
    forall(member(N, ['rangs_sens.pl', 'rangs_sens.code.empreinte']),
           ( directory_file_path(Base, N, F), assertion(exists_file(F)) )),
    directory_file_path(Base, 'rangs_sens.qlf', Q), assertion(\+ exists_file(Q)),
    memberchk(rangs-NR, Comptes), assertion(NR > 0),
    memberchk(duree_s-D, Comptes), assertion(number(D)).

test(l_index_construit_donne_les_rangs_attendus) :-
    base_indexee(Base, _), directory_file_path(Base, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_faits(S, Faits), close(S)),
    noeud(n, 100, N1), noeud(n, 200, N2),
    include([rang_sens(_, _, _, _, _, _)]>>true, Faits, Rangs),
    assertion(memberchk(rang_sens(fr, n, machin, N2, 1, trad(flibber)), Rangs)),
    assertion(memberchk(rang_sens(fr, n, machin, N1, 2, trad(flibber)), Rangs)),
    assertion(memberchk(rang_sens(en, n, flob, N1, 1, lemme), Rangs)),
    % le verbe : « truc » -> glorp, synset 00000300
    N3 is 200000000 + 300,
    assertion(memberchk(rang_sens(fr, v, truc, N3, 1, trad(glorp)), Rangs)),
    % l'adjectif et l'adverbe viennent de WordNet (en seulement : aucune traduction n'en parle)
    N4 is 300000000 + 400, N5 is 400000000 + 500,
    assertion(memberchk(rang_sens(en, a, zorgon, N4, 1, lemme), Rangs)),
    assertion(memberchk(rang_sens(en, r, vite, N5, 1, lemme), Rangs)).

lire_faits(S, Fs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Fs = [] ; Fs = [T|R], lire_faits(S, R) ).

test(l_en_tete_porte_la_provenance) :-
    base_indexee(Base, _), directory_file_path(Base, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_faits(S, Faits), close(S)),
    memberchk(index_rangs(definition(Def), parametres(Ps), ressources(Rs), convention_noeuds(Conv), couverture(Cv)), Faits),
    assertion(Def == 1), assertion(Conv == wn30_pos_offset),
    assertion(memberchk(casse(exacte), Ps)), assertion(memberchk(minimum(plus_petit_numero_puis_lemme), Ps)),
    assertion(memberchk(ressource(wordnet30, '3.0', _, _), Rs)),
    assertion(memberchk(ressource(dbnary_fr, 'extraction essai du dump 20261101', _, _), Rs)),
    % les fichiers lus : data.noun, data.verb, data.adj, data.adv, index.sense (WordNet) ; ontolex et lime (DBnary)
    memberchk(ressource(wordnet30, _, _, Fw), Rs), length(Fw, NFw), assertion(NFw == 5),
    memberchk(ressource(dbnary_fr, _, _, Fd), Rs), length(Fd, NFd), assertion(NFd == 2),
    assertion(memberchk(couverture(fr, n, _), Cv)).

test(la_construction_est_deterministe) :-
    ressources(_, Cfg), base_vide(B1), base_vide(B2),
    rangs_construction:construire_index(Cfg, B1, []), rangs_construction:construire_index(Cfg, B2, []),
    directory_file_path(B1, 'rangs_sens.pl', F1), directory_file_path(B2, 'rangs_sens.pl', F2),
    sha256_fichier(F1, H1), sha256_fichier(F2, H2), assertion(H1 == H2).

test(une_empreinte_declaree_differente_arrete_la_construction, [throws(error(k_lecture('INV-R2', _, _), _))]) :-
    ressources(_, Cfg0), base_vide(B),
    selectchk(config(empreinte_declaree, d(F, _)), Cfg0, Cfg1),
    Cfg = [config(empreinte_declaree, d(F, 'sha256:faux'))|Cfg1],
    rangs_construction:construire_index(Cfg, B, []).

test(une_ressource_absente_arrete_la_construction, [throws(error(_, _))]) :-
    ressources(_, Cfg0), base_vide(B),
    selectchk(config(wordnet_dossier, _), Cfg0, Cfg1),
    rangs_construction:construire_index([config(wordnet_dossier, '/nulle/part')|Cfg1], B, []).

test(lire_configuration_refuse_un_terme_etranger, [throws(error(domain_error(terme_de_configuration, _), _))]) :-
    tmp_file(pref_cfg, F), ecrire_texte(F, "autre(terme).\n"),
    rangs_construction:lire_configuration(F, _).

test(la_configuration_du_depot_se_lit_et_declare_ses_empreintes) :-
    racine_pref(R), directory_file_path(R, 'outils/preference/config_rangs.pl', F),
    rangs_construction:lire_configuration(F, Cfg),
    findall(P, member(config(empreinte_declaree, d(P, _)), Cfg), Ps), length(Ps, N), assertion(N == 7).

:- end_tests(pref_construction).

% le rappel de traductions_fr_en/4 (Lab, Cat, DbCat, Forme)
preference_enregistrer(Lab, Cat, _, Forme) :- nb_getval(pref_trads, L), nb_setval(pref_trads, [t(Lab, Cat, Forme)|L]).

:- begin_tests(pref_preparation).

test(historique_ne_lit_aucun_index_et_ne_le_demande_pas) :-
    base_vide(B), preference:preparer_politique(historique, B, D),
    assertion(D.politique == "historique"), assertion(D.version == 1), assertion(D.index == null).
test(politique_inconnue_est_une_erreur, [throws(error(existence_error(politique_de_preference, nulle), _))]) :-
    base_vide(B), preference:preparer_politique(nulle, B, _).
test(index_absent_est_perime, [throws(error(index_perime([rangs_sens-absent_de_la_base], _), _))]) :-
    base_vide(B), preference:preparer_politique(rang_traduction_cumule, B, _).
test(le_refus_nomme_la_commande_de_reconstruction) :-
    base_vide(B),
    catch(preference:preparer_politique(rang_traduction_cumule, B, _), error(index_perime(_, T), _), true),
    assertion(sub_string(T, _, _, _, "construire_rangs.pl")), assertion(sub_string(T, _, _, _, "Aucun repli")).
test(index_sans_empreinte_est_perime, [throws(error(index_perime([rangs_sens-_], _), _))]) :-
    base_vide(B), copie_de_l_index(B), directory_file_path(B, 'rangs_sens.code.empreinte', E), delete_file(E),
    preference:preparer_politique(rang_traduction_cumule, B, _).
test(index_modifie_est_perime, [throws(error(index_perime([rangs_sens-_], _), _))]) :-
    base_vide(B), copie_de_l_index(B), directory_file_path(B, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "rang_sens(fr, n, intrus, 100000100, 1, trad(x)).~n", []), close(S)),
    preference:preparer_politique(rang_traduction_cumule, B, _).

% une copie de l'index construit dans une base à part (sans .qlf : le .pl fait foi)
copie_de_l_index(B) :-
    base_indexee(Src, _),
    forall(member(N, ['rangs_sens.pl', 'rangs_sens.code.empreinte']),
           ( directory_file_path(Src, N, F), directory_file_path(B, N, T), copy_file(F, T) )).

test(index_a_jour_est_prepare_et_decrit) :-
    base_vide(B), copie_de_l_index(B),
    preference:preparer_politique(rang_traduction_cumule, B, D),
    assertion(D.politique == "rang_traduction_cumule"), assertion(D.version == 1),
    I = D.index, assertion(I.fichier == "rangs_sens.pl"), assertion(I.definition == 1),
    assertion(I.convention_noeuds == "wn30_pos_offset"),
    assertion(\+ get_dict(perime, I, _)),
    assertion(is_list(I.ressources)), length(I.ressources, NR), assertion(NR == 2),
    assertion(is_dict(I.parametres)),
    assertion(string(I.sha256)), string_length(I.sha256, Len), assertion(Len == 64),
    protocole_accepte(D).

% la description est celle que le protocole accepte (versions.preference) : c_preference/3 ne rend aucune erreur
protocole_accepte(D) :-
    findall(E, protocole:c_preference('versions/preference', D, E), Es), assertion(Es == []).

test(la_description_historique_est_acceptee_par_le_protocole) :-
    base_vide(B), preference:preparer_politique(historique, B, D), protocole_accepte(D).
test(le_protocole_refuse_une_description_incomplete) :-
    findall(E, protocole:c_preference('versions/preference', _{politique: "historique", version: 1}, E), Es),
    assertion(Es \== []).
test(le_protocole_refuse_une_version_non_entiere) :-
    findall(E, protocole:c_preference('versions/preference', _{politique: "historique", version: "1", index: null}, E), Es),
    assertion(Es \== []).

test(la_derogation_sert_l_index_perime_et_le_marque) :-
    base_vide(B), copie_de_l_index(B), directory_file_path(B, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "rang_sens(fr, n, intrus, 100000100, 1, trad(x)).~n", []), close(S)),
    setup_call_cleanup(setenv('OEDIPAMAAS_INDEX_PERIME', accepter), preference:preparer_politique(rang_traduction_cumule, B, D),
                       unsetenv('OEDIPAMAAS_INDEX_PERIME')),
    assertion(string(D.index.perime)), assertion(sub_string(D.index.perime, 0, _, _, "accepté malgré")),
    protocole_accepte(D).
test(la_derogation_ne_fait_pas_exister_un_index_absent, [throws(error(existence_error(file, _), _))]) :-
    base_vide(B),
    setup_call_cleanup(setenv('OEDIPAMAAS_INDEX_PERIME', accepter), preference:preparer_politique(rang_traduction_cumule, B, _),
                       unsetenv('OEDIPAMAAS_INDEX_PERIME')).
test(une_autre_valeur_de_derogation_est_une_erreur, [throws(error(domain_error(_, _), _))]) :-
    base_vide(B), copie_de_l_index(B), directory_file_path(B, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "rang_sens(fr, n, intrus, 100000100, 1, trad(x)).~n", []), close(S)),
    setup_call_cleanup(setenv('OEDIPAMAAS_INDEX_PERIME', oui), preference:preparer_politique(rang_traduction_cumule, B, _),
                       unsetenv('OEDIPAMAAS_INDEX_PERIME')).

% un index d'une autre définition ou d'une autre convention : refusé, même signé par l'empreinte du code
index_signe(B, Def, Conv) :-
    directory_file_path(B, 'rangs_sens.pl', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).~n", []),
          format(S, "index_rangs(definition(~q), parametres([]), ressources([]), convention_noeuds(~q), couverture([])).~n", [Def, Conv]),
          format(S, "rang_sens(en, n, flibber, 100000200, 1, lemme).~n", []) ),
        close(S)),
    racine_pref(R),
    directory_file_path(R, 'oedipamaas/socle/preference.pl', Code), sha256_fichier(Code, Sha),
    ecrire_empreinte_produit(B, rangs_sens, R, ['oedipamaas/socle/preference.pl'-Sha], [], []).

test(convention_de_noeuds_differente_est_refusee, [throws(error(index_rangs_convention_noeuds(autre, wn30_pos_offset), _))]) :-
    base_vide(B), index_signe(B, 1, autre), preference:preparer_politique(rang_traduction_cumule, B, _).
test(definition_inconnue_est_refusee, [throws(error(index_rangs_definition(2, 1), _))]) :-
    base_vide(B), index_signe(B, 2, wn30_pos_offset), preference:preparer_politique(rang_traduction_cumule, B, _).
test(historique_ignore_un_index_de_convention_differente) :-
    base_vide(B), index_signe(B, 2, autre), preference:preparer_politique(historique, B, D), assertion(D.index == null).

:- end_tests(pref_preparation).

:- begin_tests(pref_cle).

% l'index construit est servi par preparer_politique/3 (copie sans .qlf) ; la clé lit rangs_sens:rang_sens/6
preparer_index_de_test :-
    base_indexee(Src, _),
    preference:preparer_politique(rang_traduction_cumule, Src, _).    % en cache si l'index chargé est déjà celui de Src

ctx(fr, ctx(fr, fr)).
ctx(en, ctx(en, fr)).

cle(LT, Atome, Lien, Cle) :-
    preparer_index_de_test, ctx(LT, Ctx),
    preference:cle_candidat(rang_traduction_cumule, Ctx, candidat(Atome, appui(_, _, _, Lien), [], 0), Cle).

test(fr_le_sens_de_plus_petit_rang_vient_avant) :-
    noeud(n, 200, N2), noeud(n, 100, N1),
    cle(fr, type(e, t), chemin(machin, [N2, parent]), C2), cle(fr, type(e, t), chemin(machin, [N1, parent]), C1),
    assertion(C2 == r(0, 1)), assertion(C1 == r(0, 2)), assertion(C2 @< C1).
test(fr_la_couverture_est_rangee_comme_un_chemin) :-
    noeud(n, 200, N2),
    cle(fr, type(e, t), couverture(machin, N2, []), C), assertion(C == r(0, 1)).
test(fr_un_sens_sans_rang_vient_apres_les_sens_ranges) :-
    N is 100000000 + 999,
    cle(fr, type(e, t), chemin(machin, [N]), C), assertion(C == r(1, 0)),
    cle(fr, type(e, t), chemin(machin, [100000100]), C2), assertion(C2 @< C).
test(fr_un_mot_inconnu_de_l_index_est_sans_rang) :-
    noeud(n, 200, N2), cle(fr, type(e, t), chemin(introuvable, [N2]), C), assertion(C == r(1, 0)).
test(fr_la_categorie_de_l_atome_est_celle_de_la_cle) :-
    N3 is 200000000 + 300,
    cle(fr, evenement(e, t), chemin(truc, [N3]), C), assertion(C == r(0, 1)),
    % la même clé sous la catégorie du nom : aucun rang
    cle(fr, type(e, t), chemin(truc, [N3]), C2), assertion(C2 == r(1, 0)).
test(en_la_langue_du_texte_choisit_la_table_en) :-
    noeud(n, 100, N1), noeud(n, 200, N2),
    cle(en, type(e, t), chemin(flibber, [N2]), C2), cle(en, type(e, t), chemin(flibber, [N1]), C1),
    assertion(C2 == r(0, 1)), assertion(C1 == r(0, 2)).
test(en_la_casse_est_repliee_par_les_cles_de_k) :-
    noeud(n, 100, N1),
    cle(en, type(e, t), chemin('FLOB', [N1]), C), assertion(C == r(0, 1)).
test(un_lien_non_lexical_a_la_cle_neutre) :-
    forall(member(L, [cle(a), alias(a, b), egal(a, b)]),
           ( cle(fr, type(e, t), L, C), assertion(C == r(0, 0)) )).
test(la_cle_est_close_et_determinee) :-
    noeud(n, 200, N2), preparer_index_de_test,
    findall(C, preference:cle_candidat(rang_traduction_cumule, ctx(fr, fr),
                                       candidat(type(e, t), appui(_, _, _, chemin(machin, [N2])), [], 0), C), Cs),
    assertion(Cs == [r(0, 1)]), Cs = [C0], assertion(ground(C0)).
test(le_contexte_etendu_est_lu_de_meme) :-
    noeud(n, 200, N2), preparer_index_de_test,
    preference:cle_candidat(rang_traduction_cumule, ctx(fr, fr, autre(champ)),
                            candidat(type(e, t), appui(_, _, _, chemin(machin, [N2])), [], 0), C),
    assertion(C == r(0, 1)).
test(un_contexte_mal_forme_est_une_erreur, [throws(error(domain_error(contexte_de_preference, _), _))]) :-
    preparer_index_de_test,
    preference:cle_candidat(rang_traduction_cumule, nul, candidat(type(e, t), appui(_, _, _, cle(a)), [], 0), _).
test(un_atome_hors_forme_est_une_erreur, [throws(error(domain_error(atome_lexical, _), _))]) :-
    noeud(n, 200, N2), preparer_index_de_test,
    preference:cle_candidat(rang_traduction_cumule, ctx(fr, fr), candidat(autre, appui(_, _, _, chemin(machin, [N2])), [], 0), _).

test(sans_preparation_la_politique_a_index_n_est_pas_appelable, [throws(error(politique_non_preparee(rang_traduction_cumule), _))]) :-
    % l'état de préparation est retiré pour ce test, puis rétabli : l'ordre des tests ne compte pas
    preparer_index_de_test,
    findall(index_pret(N, C), retract(preference:index_pret(N, C)), Sauve),
    catch(preference:cle_candidat(rang_traduction_cumule, ctx(fr, fr), candidat(type(e, t), appui(_, _, _, chemin(m, [1])), [], 0), _),
          E, true),
    forall(member(index_pret(N, C), Sauve), assertz(preference:index_pret(N, C))),
    ( nonvar(E) -> throw(E) ; fail ).

:- end_tests(pref_cle).

:- begin_tests(pref_options).

% un K minuscule : une requête, un témoin ; l'option est lue par le noyau (satisfaction.pl, options_valides)
monde_minimal(K, G, Q) :-
    K = k_de_test, G = g_de_test, Q = requete(r1, vrai).

test(un_nom_de_politique_inconnu_est_refuse, [throws(error(options_invalides(_), _))]) :-
    monde_minimal(K, G, Q), satisfaction:satisfaire(K, G, Q, [preference(nulle)], _).
test(deux_options_preference_sont_refusees, [throws(error(options_invalides(_), _))]) :-
    monde_minimal(K, G, Q), satisfaction:satisfaire(K, G, Q, [preference(historique), preference(historique)], _).
test(un_nom_qui_n_est_pas_un_atome_est_refuse, [throws(error(options_invalides(_), _))]) :-
    monde_minimal(K, G, Q), satisfaction:satisfaire(K, G, Q, [preference("historique")], _).
test(la_commande_nomme_les_options_de_la_preference) :-
    racine_pref(R), directory_file_path(R, 'oedipamaas/socle/oedipamaas.pl', F),
    read_file_to_string(F, T, []), assertion(sub_string(T, _, _, _, "--preference")).

:- end_tests(pref_options).
