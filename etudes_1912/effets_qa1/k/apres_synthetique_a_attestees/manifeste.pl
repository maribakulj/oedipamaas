version_specification('0.2').
version_constructeur('construire 0.2 (verticale)').
mode(attestees_seules).
usage(tests).
k_nomme(k_synthetique_a_attestees,[wordnet30,wolf,dbnary_fr,aat,redaction],[attestee],[p_c_evrard,p_c_hildegarde,p_c_ivon,p_c_jovin,p_c_kerlan,p_c_landry,p_c_maelys,p_c_paris],essai,attestees_seules).
ressource(aat,'explicit.zip, Last-Modified 17/10/2026','ODC-By 1.0',thesaurus,'http://aatdownloads.getty.edu/VocabData/explicit.zip ; extrait','2026-12-06').
ressource(dbnary_fr,'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)','CC BY-SA 4.0',dbnary,'https://kaiko.getalp.org/static/ontolex/latest/ ; extrait','2026-12-06').
ressource(redaction,'0.1','propre au projet',redaction,'oedipamaas/k/configs (écrit à la main)','2026-12-06').
ressource(wolf,'OMW 1.4 (fra)','CeCILL-C',wolf,'Open Multilingual Wordnet 1.4, fra/wn-data-fra.tab (WOLF) ; extrait','2026-12-06').
ressource(wordnet30,'3.0','WordNet 3.0 license (Princeton University)',wordnet,'https://wordnet.princeton.edu/ ; extrait de dict/data.noun de WordNet-3.0','2026-12-06').
licence(aat,'ODC-By 1.0',oui,non,avec_attribution).
licence(dbnary_fr,'CC BY-SA 4.0',oui,oui,partage_identique).
licence(redaction,'propre au projet',non,non,permise).
licence(wolf,'CeCILL-C',oui,oui,partage_identique).
licence(wordnet30,'WordNet 3.0 license (Princeton University)',oui,non,avec_attribution).
fichier('f:aat:explicit.zip',aat,'explicit.zip','3ee1b0bf2f8357cfeabe43bc0c6a45c2b954a76ce579d8eea5610e0f0ef6303f',144863).
fichier('f:aat:explicit.zip!AATOut_1Subjects.nt',aat,'explicit.zip!AATOut_1Subjects.nt','8a5adc101f579415c532557dacddb825bb764b431b8a1954f5b02710c98a47cd',32123).
fichier('f:aat:explicit.zip!AATOut_2Terms.nt',aat,'explicit.zip!AATOut_2Terms.nt',f497cf7faf03718f7392058379600b38881b4037f0d485c2bf57a756fdf2cf1f,86341).
fichier('f:aat:explicit.zip!AATOut_HierarchicalRels.nt',aat,'explicit.zip!AATOut_HierarchicalRels.nt',ac946a5f68c5ba2cd110f62524a0ef5bfd92477e12f42bda1aa7df272f9cdb8a,26027).
fichier('f:dbnary_fr:fr_dbnary_enhancement.ttl.bz2',dbnary_fr,'fr_dbnary_enhancement.ttl.bz2','7713c23af4e1fa84ed41a2b37b74f391d46f1c88b7d99bc36463a68d6ba8cfcf',2880).
fichier('f:dbnary_fr:fr_dbnary_lime.ttl.bz2',dbnary_fr,'fr_dbnary_lime.ttl.bz2','637a0d5e94729bd68089843f200186d51ce54ead05d3b3a2b9766aa727092622',985).
fichier('f:dbnary_fr:fr_dbnary_ontolex.ttl.bz2',dbnary_fr,'fr_dbnary_ontolex.ttl.bz2',cb8db7c8844761e0adcf0960e3a4c27e8c2045dfe80b4fbbf3c0ae9d9800a206,20951).
fichier('f:redaction:jugements_synthetique_a.pl',redaction,'jugements_synthetique_a.pl','1c9f594195ebeef2bada2b1d441add2bf88759df979218995d9c105e931d3f05',5727).
fichier('f:redaction:synthetique_a_attestees.pl',redaction,'synthetique_a_attestees.pl',df7c30a9540c7dce9012398aefb9756cffbef3d16d00d48b9556458a65336204,15448).
fichier('f:wolf:wn-data-fra.tab',wolf,'wn-data-fra.tab',fd5b9ccd7897c02b2fde63000283f707f2afcd1a65b61e194fedf5824f604180,134367).
fichier('f:wordnet30:data.noun',wordnet30,'data.noun',b6fbdd861922676939c7425568c34997161d24c06a029edee5115755d113c74c,472245).
index('dbnary_ent.trie','extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)','8ec73ce4bd2bd469d15ba9393c65f5ef8e88c1cc8a26a621a560c51a01c43de4',281).
index('dbnary_trad.trie','extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)','7f3c10ab532027c02b1a27db703309b98a5ba7b37f62f184dbb74c0a39fe9573',629).
index('dbnary_enh.trie','extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)','5f93c87949d57a420bf9df6401e4b003a26c13c398f4213660ba3b8e207e5cd0',467).
index('dbnary_lien.trie','extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)','1083678830c0a8fecf4285c9c0431fa45403fc718e5af44015db905db5b34cbf',582).
index('aat_lien.trie','explicit.zip, Last-Modified 17/10/2026',f68b1ba7ebf75c572b25ac4464ead9a21ab85c67a9220cd7ddae9f6d03855c2c,310).
index('aat_lit.trie','explicit.zip, Last-Modified 17/10/2026',f7950526774ddbdb0758d4b57e57f43f30a5d2fdd3d89ce8f89435237e9fda62,287).
regle_statut(statut_effectif_0_1,'0.1','sans jugement : proposee (méthode automatique ou rédaction), attestee (lecture d une ressource éditoriale) ; jugements de même périmètre qui s accordent : leur statut ; attestee et rejetee : contestee ; une adjudication prime sur les jugements qu elle cite, et sur eux seuls ; un autre périmètre ne s applique pas').
regle_passage('regle:hyperonymie_vers_inclusion_0_1','0.1','l hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion dans K_synthetique_a_0_1','WordNet définit le synset hyperonyme comme la classe plus générale ; l ordre noyau est l inclusion de classes',hyperonymie,inclusion,[instance_de_wordnet_n_est_pas_une_inclusion,hierarchie_documentaire_aat_n_est_jamais_une_inclusion,lexicalisation_n_est_pas_une_inclusion]).
empreinte_jugements(d6f926a0e666d0fa68103f3672bc2d0be2f6c8ba37ed8ca390753d790af44be9).
empreinte_configuration('8c7ae568fd1c7a4c64d3bf38287f38d15a7df807deb9368d8f2fbcbeb703f665').
empreinte_code('2df57a4bacb0a0a0ee5228a2bbe819dcc89c28a44964053364c6f8afb2832ab1').
sortie('k.pl',b159a4a0ccc48957d3975e33623456a6bcfc6878177b61cfa8fc737008a29cf3,1778079).
sortie('violations.pl','3ee08059991dceda2f82d71a2fbf993d64e5ebdbc5b162e63d56a9fc0e1fa0f4',5893).
historique_aucun('configuration d essai de la campagne A').
sortie('jugements.pl','2f3260a8883fe8eee4bb253c6177a17ee99e6be71babab6f991f0bb13166cb01',5192).
violations(0,0,63).
signalement('INV-N1',55).
signalement('INV-N2',8).
comptes(aat_aretes_retenues,186).
comptes(aat_concepts_retenus,91).
comptes(aat_etiquettes_retenues,310).
comptes(aat_sens_ouverts,59).
comptes(compiler_alias,8).
comptes(compiler_alias_non_certains,0).
comptes(compiler_cles_ambigues_rapport,6).
comptes(compiler_designe,60).
comptes(compiler_distincts,6).
comptes(compiler_distincts_non_certains,0).
comptes(compiler_e1_langue_cle_liberes,16).
comptes(compiler_exhaustifs,0).
comptes(compiler_exhaustifs_designation,16).
comptes(compiler_exhaustivites_designation_non_conformes,0).
comptes(compiler_exhaustivites_non_conformes,0).
comptes(compiler_fondements,492).
comptes(compiler_hierarchie_documentaire,186).
comptes(compiler_hyperonymies_hors_domaine,0).
comptes(compiler_inclusions,0).
comptes(compiler_lexicalisations,406).
comptes(compiler_lexique_partiel,2).
comptes(compiler_mots_retenus,311).
comptes(compiler_postulats_retenus,0).
comptes(compiler_regle_exhaustivite_hors_domaine,0).
comptes(compiler_relations_d_individus_non_attestees,6).
comptes(compiler_sans_appui,299).
comptes(compiler_sens_ouverts,2028).
comptes(compiler_sens_ouverts_visibles,0).
comptes(construire_cles_de_l_extrait,497).
comptes(dbnary_dump_lu,1).
comptes(dbnary_entrees_ciblees,281).
comptes(dbnary_entrees_lues,307).
comptes(dbnary_entrees_retenues,281).
comptes(dbnary_liens_traduction_sens_lus,467).
comptes(dbnary_traductions_en_lues,629).
comptes(dbnary_traductions_retenues,582).
comptes(dbnary_traductions_sans_sens,181).
comptes(dbnary_triplets_lus,8191).
comptes(qualifier_jugements,26).
comptes(qualifier_qualifications,1010).
comptes(qualifier_relations_contestees,2).
comptes(transformer_alignements,290).
comptes(transformer_cles,1420).
comptes(transformer_formes_suspectes,0).
comptes(transformer_votes,172).
comptes(valider_violations,63).
comptes(wolf_lignes_entete,1).
comptes(wolf_lignes_hors_selection,4411).
comptes(wolf_lignes_lues,4562).
comptes(wolf_sens_ouverts,702).
comptes(wordnet_graines_trouvees,17).
comptes(wordnet_lignes_de_licence,29).
comptes(wordnet_sens_ouverts,348).
comptes(wordnet_synsets_lus,1128).
comptes(wordnet_synsets_retenus,94).
comptes('compiler_e1_liberes(en)',16).
comptes('compiler_mots_retenus_langue(en)',137).
comptes('compiler_mots_retenus_langue(fr)',174).
comptes('motif(\'http://www.w3.org/ns/lemon/vartrans#lexicalRel\')',34).
hors_extraction(dbnary_fr,'http://www.w3.org/ns/lemon/vartrans#lexicalRel','relation lexicale réifiée vers une entrée imbriquée sans identifiant stable (spec. § 8.5)',34).
anomalie(dbnary_fr,date_modification_posterieure,'dcterms:modified 2026-11-30Z posterieure au telechargement 2026-11-28 (gardee telle quelle)').
anomalie(construire,usage,tests).
obligation(aat,attribution).
obligation(dbnary_fr,attribution).
obligation(dbnary_fr,partage_a_l_identique).
obligation(wolf,attribution).
obligation(wolf,partage_a_l_identique).
obligation(wordnet30,attribution).
empreinte_k('90ffe0c4e48e4a5a1490c15e80e8e435c2412cc1ca54eb75d60733ebcc16d547').
