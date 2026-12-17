% La configuration de la couche C de la campagne A (SPEC_CAMPAGNE_A.md, § 3.2) : la configuration NÉGATIVE (adjudication du 17/12, lot A6 bis) : la configuration complète, avec les deux clôtures non conformes à INV-X2.
% ELLE NE DOIT PAS SE CONSTRUIRE EN UN K CHARGEABLE : construction attendue avec le code 1, violations primaires INV-X2 sur exactement r_clo_fr_gaudric et r_clo_en_solenn.
% C'EST UN K D'ESSAI, JAMAIS UN K DE PRODUCTION : ses individus, ses relations et ses clôtures sont fabriqués pour exercer la chaîne
% (individus, relations d'individus, jugements d'essai, clôtures déclarées, postulats) ; leur proportion n'a aucune valeur de population, aucun
% individu n'est réel, et aucune exhaustivité réelle ne se déduit de leur présence. Les jugements viennent de relecteurs d'essai
% (`fixture_campagne_a`, `fixture_campagne_b`) : le manifeste porte usage(tests) et aucun code tiré de ce K n'est exploitable. Une clôture
% « attestée » ici est une attestation D'ESSAI ; une clôture « postulée » est un postulat nommé, jamais une attestation.
% Composition (ksa_cas.pl, section « couche C », lot A1) : 30 individus ; 12 relations d'alias (8 attestées, 2 proposées, 2 contestées) ; 8 distinctions (6 attestées,
% 2 proposées) ; 4 groupes d'homonymes ; 2 noms qui sont aussi des lemmes de l'extrait de CI ; 19 déclarations de clôture de désignation (17 conformes : 6 attestées, 6 postulées,
% 2 par les deux, 3 proposées ; et 2 non conformes à INV-X2 ; soit 13 relations jugées rd/4 et 8 postulats rp/3) ; 3 conflits F-2 déclarés (alias non certain contre distinction attestée), qui NE SONT PAS compilés (G-1).
% Les chemins sont relatifs à la racine du dépôt (comme ci.pl) :
%     swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/synthetique_a_inv_x2.pl --sortie /home/user/donnees/campagne_a/KSA-2/couche_c/inv_x2
% Sorties de construction : sous /home/user/donnees/, jamais dans le dépôt.

config(nom_de_la_configuration, 'synthetique_a inv_x2').
config(pivot, wordnet30).
config(perimetre_restreint, true).
config(familles_editoriales, [wordnet, thesaurus]).
config(jugements, 'jugements_synthetique_a_inv_x2.pl').
config(redaction_fichier, 'configs/synthetique_a_inv_x2.pl').
historique(aucun, 'configuration d essai de la campagne A').

% un K nommé d'essai : mêmes ressources que ci.pl (l'extrait de CI), les postulats de clôture déclarés, le périmètre `essai`, le mode
k_nomme(k_synthetique_a_inv_x2, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [p_c_evrard, p_c_hildegarde, p_c_ivon, p_c_jovin, p_c_kerlan, p_c_landry, p_c_maelys, p_c_paris], essai, complet).

regle_statut(statut_effectif_0_1, '0.1', 'sans jugement : proposee (méthode automatique ou rédaction), attestee (lecture d une ressource éditoriale) ; jugements de même périmètre qui s accordent : leur statut ; attestee et rejetee : contestee ; une adjudication prime sur les jugements qu elle cite, et sur eux seuls ; un autre périmètre ne s applique pas').

regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1',
              'l hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion dans K_synthetique_a_0_1',
              'WordNet définit le synset hyperonyme comme la classe plus générale ; l ordre noyau est l inclusion de classes',
              hyperonymie, inclusion,
              [instance_de_wordnet_n_est_pas_une_inclusion, hierarchie_documentaire_aat_n_est_jamais_une_inclusion,
               lexicalisation_n_est_pas_une_inclusion]).

% --- les ressources, avec leur licence : des EXTRAITS (tests/donnees_ci/*/LICENCES.md) ------------------------------------------
ressource(wordnet30, '3.0', 'WordNet 3.0 license (Princeton University)', wordnet, 'https://wordnet.princeton.edu/ ; extrait de dict/data.noun de WordNet-3.0', '2026-12-06').
ressource(wolf, 'OMW 1.4 (fra)', 'CeCILL-C', wolf, 'Open Multilingual Wordnet 1.4, fra/wn-data-fra.tab (WOLF) ; extrait', '2026-12-06').
ressource(dbnary_fr, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)', 'CC BY-SA 4.0', dbnary, 'https://kaiko.getalp.org/static/ontolex/latest/ ; extrait', '2026-12-06').
ressource(aat, 'explicit.zip, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'http://aatdownloads.getty.edu/VocabData/explicit.zip ; extrait', '2026-12-06').
ressource(redaction, '0.1', 'propre au projet', redaction, 'oedipamaas/k/configs (écrit à la main)', '2026-12-06').

% licence(Ressource, Texte, Attribution, PartageIdentique, Redistribution)
licence(wordnet30, 'WordNet 3.0 license (Princeton University)', oui, non, avec_attribution).
licence(wolf, 'CeCILL-C', oui, oui, partage_identique).
licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique).
licence(aat, 'ODC-By 1.0', oui, non, avec_attribution).
licence(redaction, 'propre au projet', non, non, permise).

config(chemins_ressource, r(wordnet30, 'tests/donnees_ci/wordnet')).
config(chemins_ressource, r(wolf, 'tests/donnees_ci/wolf')).
config(chemins_ressource, r(dbnary_fr, 'tests/donnees_ci/dbnary')).
config(chemins_ressource, r(aat, 'tests/donnees_ci/aat')).

% les empreintes déclarées : celles des extraits (tests/donnees_ci/MANIFESTE.json) ; tests/test_donnees_ci.py les recontrôle
config(empreinte_declaree, d('tests/donnees_ci/wordnet/dict/data.noun', 'b6fbdd861922676939c7425568c34997161d24c06a029edee5115755d113c74c')).
config(empreinte_declaree, d('tests/donnees_ci/wolf/wn-data-fra.tab', 'fd5b9ccd7897c02b2fde63000283f707f2afcd1a65b61e194fedf5824f604180')).
config(empreinte_declaree, d('tests/donnees_ci/dbnary/fr_dbnary_ontolex.ttl.bz2', 'cb8db7c8844761e0adcf0960e3a4c27e8c2045dfe80b4fbbf3c0ae9d9800a206')).
config(empreinte_declaree, d('tests/donnees_ci/dbnary/fr_dbnary_enhancement.ttl.bz2', '7713c23af4e1fa84ed41a2b37b74f391d46f1c88b7d99bc36463a68d6ba8cfcf')).
config(empreinte_declaree, d('tests/donnees_ci/dbnary/fr_dbnary_lime.ttl.bz2', '637a0d5e94729bd68089843f200186d51ce54ead05d3b3a2b9766aa727092622')).
config(empreinte_declaree, d('tests/donnees_ci/aat/explicit.zip', '3ee1b0bf2f8357cfeabe43bc0c6a45c2b954a76ce579d8eea5610e0f0ef6303f')).

% --- WordNet 3.0 : un sous-arbre, utile à l'iconographie (animaux symboliques et leurs hyperonymes jusqu'à la racine) --------
config(wordnet_fichier, 'tests/donnees_ci/wordnet/dict/data.noun').
config(wordnet_version, '3.0').
config(wordnet_graines, [lion, lamb, dragon, eagle, serpent, unicorn]).

% --- WOLF : les lexicalisations françaises de ces synsets -----------------------------------------------------------------
config(wolf_fichier, 'tests/donnees_ci/wolf/wn-data-fra.tab').
config(wolf_version, 'OMW 1.4 (fra)').

% --- DBnary français : les entrées et les traductions de ces lemmes, par flux -----------------------------------------------
config(dbnary_dossier, 'tests/donnees_ci/dbnary').
config(dbnary_version, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)').
config(dbnary_telechargement, '2026-11-28').
config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2').
config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2').
config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2').

% --- l'AAT : un sous-arbre, dans son espace propre (aat:), broader = hiérarchie documentaire ---------------------------------
config(aat_zip, 'tests/donnees_ci/aat/explicit.zip').
config(aat_version, 'explicit.zip, Last-Modified 17/10/2026').
config(aat_racines, ['300375725']).                       % legendary beings (êtres légendaires)
config(aat_profondeur, 2).
config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt').
config(aat_membre_sujets, 'AATOut_1Subjects.nt').
config(aat_membre_termes, 'AATOut_2Terms.nt').


% --- les individus, 30 : des identifiants, jamais des clés ----------------------------------------------------------------------------
% (un nom par individu ; « Pâris » et « Paris » ont la même clé du noyau et sont deux individus ; « Lion » et « Dragon » sont aussi des lemmes de l'extrait)
individu(i01, 'redaction:synthetique_a_0_1', ['Aldovrand']).
individu(i02, 'redaction:synthetique_a_0_1', ['Berenguer']).
individu(i03, 'redaction:synthetique_a_0_1', ['Cadoc']).
individu(i04, 'redaction:synthetique_a_0_1', ['Dagobert']).
individu(i05, 'redaction:synthetique_a_0_1', ['Erwan']).
individu(i06, 'redaction:synthetique_a_0_1', ['Faustine']).
individu(i07, 'redaction:synthetique_a_0_1', ['Gontran']).
individu(i08, 'redaction:synthetique_a_0_1', ['Hildegarde']).
individu(i09, 'redaction:synthetique_a_0_1', ['Ivon']).
individu(i10, 'redaction:synthetique_a_0_1', ['Jovin']).
individu(i11, 'redaction:synthetique_a_0_1', ['Kerlan']).
individu(i12, 'redaction:synthetique_a_0_1', ['Landry']).
individu(i13, 'redaction:synthetique_a_0_1', ['Maelys']).
individu(i14, 'redaction:synthetique_a_0_1', ['Nolwenn']).
individu(i15, 'redaction:synthetique_a_0_1', ['Ozanne']).
individu(i16, 'redaction:synthetique_a_0_1', ['Perrine']).
individu(i17, 'redaction:synthetique_a_0_1', ['Lion']).
individu(i18, 'redaction:synthetique_a_0_1', ['Solenn']).
individu(i19, 'redaction:synthetique_a_0_1', ['Tiphaine']).
individu(i20, 'redaction:synthetique_a_0_1', ['Dragon']).
individu(i21, 'redaction:synthetique_a_0_1', ['Pâris']).
individu(i22, 'redaction:synthetique_a_0_1', ['Paris']).
individu(i23, 'redaction:synthetique_a_0_1', ['Gaudric']).
individu(i24, 'redaction:synthetique_a_0_1', ['Gaudric']).
individu(i25, 'redaction:synthetique_a_0_1', ['Evrard']).
individu(i26, 'redaction:synthetique_a_0_1', ['Evrard']).
individu(i27, 'redaction:synthetique_a_0_1', ['Ysoline']).
individu(i28, 'redaction:synthetique_a_0_1', ['Ysoline']).
individu(i29, 'redaction:synthetique_a_0_1', ['Valdemar']).
individu(i30, 'redaction:synthetique_a_0_1', ['Wulfran']).

relation_individus(r_alias_i10_i11, alias, i10, i11, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i11_i12, alias, i11, i12, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i13_i14, alias, i13, i14, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i15_i16, alias, i15, i16, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i16_i17, alias, i16, i17, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i17_i18, alias, i17, i18, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i19_i20, alias, i19, i20, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i29_i30, alias, i29, i30, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i03_i04, alias, i03, i04, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i05_i06, alias, i05, i06, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i07_i08, alias, i07, i08, 'redaction:synthetique_a_0_1').
relation_individus(r_alias_i08_i09, alias, i08, i09, 'redaction:synthetique_a_0_1').

relation_individus(r_dist_i03_i04, distinction, i03, i04, bible).
relation_individus(r_dist_i05_i06, distinction, i05, i06, bible).
relation_individus(r_dist_i07_i08, distinction, i07, i08, bible).
relation_individus(r_dist_i21_i22, distinction, i21, i22, bible).
relation_individus(r_dist_i23_i24, distinction, i23, i24, bible).
relation_individus(r_dist_i25_i26, distinction, i25, i26, bible).
relation_individus(r_dist_i01_i02, distinction, i01, i02, bible).
relation_individus(r_dist_i27_i28, distinction, i27, i28, bible).

% --- les clôtures de désignation : relations jugées, et postulats complets cités par le K nommé ------------------------------------------------------
% config(relation_exhaustivite_designation, rd(Etiquette, Langue, Cle, Individus)) : « les individus de cette clé, dans cette langue, sont exactement cette liste »
% config(relation_postulat, rp(P, exhaustivite_designation, [Langue, Cle, Individus])) : la même assertion, tenue pour vraie par un postulat nommé
config(relation_exhaustivite_designation, rd(r_clo_fr_aldovrand, fr, 'ALDOVRAND', [i01])).
config(relation_exhaustivite_designation, rd(r_clo_en_berenguer, en, 'BERENGUER', [i02])).
config(relation_exhaustivite_designation, rd(r_clo_fr_dagobert, fr, 'DAGOBERT', [i04])).
config(relation_exhaustivite_designation, rd(r_clo_en_faustine, en, 'FAUSTINE', [i06])).
config(relation_exhaustivite_designation, rd(r_clo_fr_ysoline, fr, 'YSOLINE', [i27, i28])).
config(relation_exhaustivite_designation, rd(r_clo_en_gaudric, en, 'GAUDRIC', [i23, i24])).
config(relation_exhaustivite_designation, rd(r_clo_fr_landry, fr, 'LANDRY', [i12])).
config(relation_exhaustivite_designation, rd(r_clo_en_maelys, en, 'MAELYS', [i13])).
config(relation_exhaustivite_designation, rd(r_clo_fr_nolwenn, fr, 'NOLWENN', [i14])).
config(relation_exhaustivite_designation, rd(r_clo_en_ozanne, en, 'OZANNE', [i15])).
config(relation_exhaustivite_designation, rd(r_clo_fr_perrine, fr, 'PERRINE', [i16])).
config(relation_exhaustivite_designation, rd(r_clo_fr_gaudric, fr, 'GAUDRIC', [i23])).
config(relation_exhaustivite_designation, rd(r_clo_en_solenn, en, 'SOLENN', [i18, i19])).
config(relation_postulat, rp(p_c_hildegarde, exhaustivite_designation, [fr, 'HILDEGARDE', [i08]])).
config(relation_postulat, rp(p_c_ivon, exhaustivite_designation, [en, 'IVON', [i09]])).
config(relation_postulat, rp(p_c_paris, exhaustivite_designation, [fr, 'PARIS', [i21, i22]])).
config(relation_postulat, rp(p_c_evrard, exhaustivite_designation, [en, 'EVRARD', [i25, i26]])).
config(relation_postulat, rp(p_c_jovin, exhaustivite_designation, [fr, 'JOVIN', [i10]])).
config(relation_postulat, rp(p_c_kerlan, exhaustivite_designation, [en, 'KERLAN', [i11]])).
config(relation_postulat, rp(p_c_landry, exhaustivite_designation, [fr, 'LANDRY', [i12]])).
config(relation_postulat, rp(p_c_maelys, exhaustivite_designation, [en, 'MAELYS', [i13]])).

% --- les postulats de clôture, avec leurs contre-exemples (INV-P1) ; ce sont des postulats d'essai, jamais des attestations ----------------------------------
postulat(p_c_hildegarde, 'toutes les personnes nommees HILDEGARDE en fr sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_hildegarde], [contre_exemple_p_c_hildegarde]).
postulat(p_c_ivon, 'toutes les personnes nommees IVON en en sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_ivon], [contre_exemple_p_c_ivon]).
postulat(p_c_paris, 'toutes les personnes nommees PARIS en fr sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_paris], [contre_exemple_p_c_paris]).
postulat(p_c_evrard, 'toutes les personnes nommees EVRARD en en sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_evrard], [contre_exemple_p_c_evrard]).
postulat(p_c_jovin, 'toutes les personnes nommees JOVIN en fr sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_jovin], [contre_exemple_p_c_jovin]).
postulat(p_c_kerlan, 'toutes les personnes nommees KERLAN en en sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_kerlan], [contre_exemple_p_c_kerlan]).
postulat(p_c_landry, 'toutes les personnes nommees LANDRY en fr sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_landry], [contre_exemple_p_c_landry]).
postulat(p_c_maelys, 'toutes les personnes nommees MAELYS en en sont dans la liste declaree', 'postulat de cloture d essai de la campagne A : jamais une attestation empirique', ksa_2, [cas_p_c_maelys], [contre_exemple_p_c_maelys]).
