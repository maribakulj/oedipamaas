% La configuration de K pour la CI : la même chaîne que verticale.pl (docs/SPECIFICATION_K.md, § 7), mais sur les EXTRAITS REDISTRIBUABLES
% de tests/donnees_ci/ (outils/ci/extraire_donnees_ci.py), jamais sur les ressources intégrales.
% Des termes Prolog en forme canonique (aucun opérateur), lus par lire_k.pl avec le schéma `config`.
%
% LES CHEMINS SONT RELATIFS À LA RACINE DU DÉPÔT : la commande se lance depuis cette racine,
%     swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/ci.pl --sortie /chemin/de/sortie
% (la configuration lit ses chemins tels qu'écrits ; elle ne dépend donc d'aucun dossier de poste de travail).
%
% Ce que ce K n'est pas : un K qualifié. Ses jugements sont des essais (`fixture_*`) : le manifeste porte usage(tests). Il vérifie que la
% chaîne importer, transformer, qualifier, valider, compiler et charger fonctionne sur de vraies lignes de WordNet, de WOLF, de DBnary et de
% l'AAT, pas que les connaissances sont justes. Il est reconstruit à chaque exécution : pas d'historique des jugements à conserver.

% --- ce qu'on construit --------------------------------------------------------------------------------------------------
config(nom_de_la_configuration, 'ci 0.1').
config(pivot, wordnet30).
% un EXTRAIT des ressources (tests/donnees_ci/) : le périmètre n'est pas l'intégralité de ce que les ressources diraient ; le K déclare donc
% lexique_partiel/1 pour chacune des langues du noyau (NOYAU_0_4.md, point 13, INV-K6) ; donc vrai.
config(perimetre_restreint, true).
config(familles_editoriales, [wordnet, thesaurus]).      % une lecture de ces ressources est une décision éditoriale (§ 3.1)
config(jugements, 'jugements_ci.pl').                    % relatif à ce fichier
config(redaction_fichier, 'configs/ci.pl').
historique(aucun, 'configuration d essai de la CI : K jetable, reconstruit à chaque exécution, aucun jugement à conserver (INV-J1 concerne les K nommés)').

k_nomme(k_ci_0_1, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [tenir_implique_avec, bercer_est_un_tenir], iconographie_fr, attestees_seules).

regle_statut(statut_effectif_0_1, '0.1', 'sans jugement : proposee (méthode automatique ou rédaction), attestee (lecture d une ressource éditoriale) ; jugements de même périmètre qui s accordent : leur statut ; attestee et rejetee : contestee ; une adjudication prime sur les jugements qu elle cite, et sur eux seuls ; un autre périmètre ne s applique pas').

regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1',
              'l hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion dans K_ci_0_1',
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

% --- les postulats de référence, avec leurs contre-exemples (§ 2.5) ----------------------------------------------------------
postulat(tenir_implique_avec, 'tenir quelque chose implique être avec cette chose',
         'postulat de signification du guide d annotation : tenir ⇒ avec', 'K*-0.1',
         [exemple_marie_tient_l_enfant], [avec_n_implique_pas_tenir]).
postulat(bercer_est_un_tenir, 'bercer est une façon de tenir',
         'postulat de signification du guide d annotation : bercer ⊑ tenir', 'K*-0.1',
         [exemple_marie_berce_l_enfant], [tenir_n_implique_pas_bercer]).
config(relation_postulat, rp(tenir_implique_avec, inclusion, [tenir, avec])).
config(relation_postulat, rp(bercer_est_un_tenir, inclusion, [bercer, tenir])).
