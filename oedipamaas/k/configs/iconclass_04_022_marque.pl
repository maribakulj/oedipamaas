% La configuration du K « Iconclass » 0.4 : le périmètre P1 de l'étude de périmètre (/home/user/donnees/k/etude_perimetre_fr/ETUDE.md), en mode COMPLET.
% Règle du pivot 0.2.2, PASSE 2 de la sortie à deux rangs : identique à iconclass_04_022.pl (passe 1, `cache`) sauf le nom,
% redaction_fichier et config(pivot_rang_2, visible_marque) ; et à la configuration de production iconclass_04_marque.pl sauf le
% nom, redaction_fichier et la règle du pivot. Pas une configuration de production.
% Des termes Prolog en forme canonique (aucun opérateur), lus par lire_k.pl avec le schéma `config`.
%
% Ce qui diffère de configs/complet.pl (mêmes ressources, mêmes licences, aucun jugement, aucun postulat) :
%   - le K nommé (k_iconclass_0_4) est en mode `complet` (toutes les relations non rejetées sont visibles, avec leur fondement ; un sens ouvert est le nœud ouvert(Id)) ;
%   - le périmètre est un EXTRAIT des ressources, par graines de lemmes : les lemmes (fr et en, noms, verbes, adjectifs) des libellés et des définitions de toutes
%     les notations Iconclass (graines_fichier, produit par outils/k/graines_iconclass.pl), les concepts que visent leurs lexicalisations, et leurs ancêtres
%     (hyperonymie, instance, hiérarchie documentaire) : perimetre_graines.pl. Le K déclare donc `perimetre_restreint` = true (NOYAU_0_4.md, point 13) :
%     lexique_partiel(fr) et lexique_partiel(en) ;
%   - les sens ouverts se cherchent dans les trois catégories (n, v, a : sens_ouverts_categories) ;
%   - la ressource `graines_iconclass` (le fichier de graines, de famille `redaction`) et son empreinte déclarée.

% --- ce qu'on construit --------------------------------------------------------------------------------------------------
config(nom_de_la_configuration, 'iconclass 0.4 pivot 0.2.2 marque').
config(pivot, wordnet30).
% un extrait des ressources, par graines de lemmes : le K déclare lexique_partiel/1 pour chacune de ses langues (NOYAU_0_4.md, point 13, INV-K6) ; donc vrai.
config(perimetre_restreint, true).
config(familles_editoriales, [wordnet, thesaurus]).      % une lecture de ces ressources est une décision éditoriale (§ 3.1)
config(jugements, 'jugements_complet.pl').               % relatif à ce fichier : vide
config(redaction_fichier, 'configs/iconclass_04_022_marque.pl').
% un historique de jugements vide, déclaré (§ 6.3 : « toute configuration déclare son historique, ou déclare qu'elle n'en a pas ») : la
% construction n'écrit ni chaîne ni ancre ; le manifeste porte historique_aucun(Raison)
historique(aucun, 'K du perimetre Iconclass (k_iconclass_0_4) : aucun jugement, ni d essai ni de relecture ; tout est au statut automatique de la regle du statut effectif').

% un K nommé propre au complet : ressources, statuts admis, postulats déclarés, périmètre, mode (le seul que le compilateur connaisse)
k_nomme(k_iconclass_0_4, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [], iconographie_fr, complet).

regle_statut(statut_effectif_0_1, '0.1', 'sans jugement : proposee (méthode automatique ou rédaction), attestee (lecture d une ressource éditoriale) ; jugements de même périmètre qui s accordent : leur statut ; attestee et rejetee : contestee ; une adjudication prime sur les jugements qu elle cite, et sur eux seuls ; un autre périmètre ne s applique pas').

% la règle de passage de l'hyperonymie vers l'inclusion : une connaissance qualifiée, avec ses contre-exemples
regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1',
              'l hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion dans K_iconclass_0_4',
              'WordNet définit le synset hyperonyme comme la classe plus générale ; l ordre noyau est l inclusion de classes',
              hyperonymie, inclusion,
              [instance_de_wordnet_n_est_pas_une_inclusion, hierarchie_documentaire_aat_n_est_jamais_une_inclusion,
               lexicalisation_n_est_pas_une_inclusion]).

% --- les ressources, avec leur licence ----------------------------------------------------------------------------------
ressource(wordnet30, '3.0', 'WordNet 3.0 license (Princeton University)', wordnet, 'https://wordnet.princeton.edu/ ; dict/data.noun, data.verb, data.adj de WordNet-3.0', '2026-11-23').
ressource(wolf, 'OMW 1.4 (fra)', 'CeCILL-C', wolf, 'Open Multilingual Wordnet 1.4, fra/wn-data-fra.tab (WOLF)', '2026-11-24').
ressource(dbnary_fr, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)', 'CC BY-SA 4.0', dbnary, 'https://kaiko.getalp.org/static/ontolex/latest/', '2026-11-28').
ressource(aat, 'explicit.zip, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'http://aatdownloads.getty.edu/VocabData/explicit.zip', '2026-11-28').
ressource(redaction, '0.1', 'propre au projet', redaction, 'oedipamaas/k/configs (écrit à la main)', '2026-12-06').
% les graines : les lemmes des libellés et des définitions d'Iconclass (donnees/base), produits par outils/k/graines_iconclass.pl ; famille `redaction` : un fichier
% du projet, sans entrée ni concept (INV-E1 ne s'y applique pas)
ressource(graines_iconclass, '0.4', 'CC0 1.0 (Iconclass, commit 0595358b0e6e1635f254124ca37db49091102614)', redaction, 'outils/k/graines_iconclass.pl sur /home/user/donnees/base (libelles_lus.pl, definitions_index.pl)', '2026-12-07').

% licence(Ressource, Texte, Attribution, PartageIdentique, Redistribution)
licence(wordnet30, 'WordNet 3.0 license (Princeton University)', oui, non, avec_attribution).
licence(wolf, 'CeCILL-C', oui, oui, partage_identique).
licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique).
licence(aat, 'ODC-By 1.0', oui, non, avec_attribution).
licence(redaction, 'propre au projet', non, non, permise).
licence(graines_iconclass, 'CC0 1.0 (Iconclass)', non, non, permise).

config(chemins_ressource, r(wordnet30, '/home/user/donnees/WordNet-3.0')).
config(chemins_ressource, r(wolf, '/home/user/donnees/ressources/omw')).
config(chemins_ressource, r(dbnary_fr, '/home/user/donnees/ressources/dbnary')).
config(chemins_ressource, r(aat, '/home/user/donnees/ressources/aat')).
config(chemins_ressource, r(graines_iconclass, '/home/user/donnees/k/iconclass_04/graines')).

% les empreintes déclarées (MANIFESTE.json des ressources ; pour les fichiers de WordNet qui n'ont pas de manifeste, la somme
% sha256 des octets du fichier de WordNet-3.0 téléchargé le 23/11) : INV-R2
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.noun', '489f145e0f68877c0be5bd0eb4117adaaac52f38f6204eb8d85dbe2158b614cc')).
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.verb', '7fff397e93b4fb152fdaee116747cf1c40d7badedccb4b63f5503e8e962d9102')).
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.adj', 'f24b635368be441501c9b8001e9271fd3b30b203f00d91e332979e6f8fe35646')).
config(empreinte_declaree, d('/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab', '0e6a4761389f6bcf30872a477e5a6c00d6f4f1e5fc73b58d8bd7be68699dc648')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_ontolex.ttl.bz2', '405ede1470335cc53c623604e98a015c80b6e06b6a5fb5c7429d1368cbe31278')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_enhancement.ttl.bz2', 'd0918cfb7e55e44e57cdf292708dad74a5c65c98011cbe1e603bd86b91892df2')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_lime.ttl.bz2', 'd8a7a058ca65c42f9d864e3274243f64a3e5ed5259c7a7163558993b0bb9af8b')).
config(empreinte_declaree, d('/home/user/donnees/ressources/aat/explicit.zip', '8330c9f3015d068a9d3fafc504d3711e76b952824dbedbeb8119955f46a764e5')).
% le fichier de graines (outils/k/graines_iconclass.pl ; son empreinte est dans graines.pl.sha256). Régénéré le 07/12 sur la base reconstruite après F1/S2
% (libelles_lus.pl da4e5bd9…, definitions_index.pl 6f8bef72… ; 61 598 graines) ; l'empreinte antérieure 76ae00c7… (61 625 graines) venait de la base
% d'avant la reconstruction, et le K mesuré en c5 (3dbbbbf) en dérive.
config(empreinte_declaree, d('/home/user/donnees/k/iconclass_04/graines/graines.pl', '483720be185a424dd516995b9b02ae5dcf2b63d60f04eb50ea941a4cd2405f35')).

% --- l'extraction par graines de lemmes (perimetre_graines.pl) -----------------------------------------------------------------------
config(graines_fichier, '/home/user/donnees/k/iconclass_04/graines/graines.pl').
% les sens ouverts (une lexicalisation d'une ressource lue en entier vers un concept hors de l'extrait) se cherchent dans les trois catégories
config(sens_ouverts_categories, [n, v, a]).

% --- WordNet 3.0 : la sélection (noms, verbes et adjectifs) : les synsets des graines et leurs ancêtres ----------------
config(wordnet_fichier, '/home/user/donnees/WordNet-3.0/dict/data.noun').
config(wordnet_version, '3.0').
config(wordnet_extraction, selection).
% les adverbes (data.adv) ne sont PAS lus : la catégorie `r` du noyau est la relation, non l'adverbe (importer_wordnet.pl)
config(wordnet_autres_fichiers, [f(v, '/home/user/donnees/WordNet-3.0/dict/data.verb'),
                                 f(a, '/home/user/donnees/WordNet-3.0/dict/data.adj')]).

% --- WOLF : les lignes des synsets de l'extrait ---------------------------------------------------------------------------------
config(wolf_fichier, '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab').
config(wolf_version, 'OMW 1.4 (fra)').

% --- DBnary français : les entrées françaises dont la clé est celle d'une entrée de l'extrait, et leurs traductions anglaises, par flux -----
config(dbnary_dossier, '/home/user/donnees/ressources/dbnary').
config(dbnary_version, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)').
config(dbnary_telechargement, '2026-11-28').
config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2').
config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2').
config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2').
config(dbnary_entrees, cles).
% la règle du pivot de traduction : un sens vers un sens, le rang 2 gardé sans relation (`pivot_rang_2` absent : `cache`) ; passe 1 de la
% sortie à deux rangs (docs/PIVOT_SENS_A_SENS.md, § 4)
% précision 0.2.2 : la détermination sur l'inventaire nominal complet de `wordnet_fichier` (à mesurer avant tout changement de production)
config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2).
% passe 2 seulement : le rang 2 visible, chaque relation de rang 2 marquée par rang_relation/2 (§ 3 bis) ; à employer avec la sortie qui
% lit la marque, jamais seule
config(pivot_rang_2, visible_marque).

% --- l'AAT : la sélection (les concepts des graines et leurs ancêtres), dans son espace propre (aat:), broader = hiérarchie documentaire ----
config(aat_zip, '/home/user/donnees/ressources/aat/explicit.zip').
config(aat_version, 'explicit.zip, Last-Modified 17/10/2026').
config(aat_extraction, selection).
config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt').
config(aat_membre_sujets, 'AATOut_1Subjects.nt').
config(aat_membre_termes, 'AATOut_2Terms.nt').

% --- aucun postulat : ceux de la verticale (tenir ⇒ avec, bercer ⊑ tenir) sont des exemples d'essai, non une connaissance de ce K (décision de l'orchestrateur du 07/12) ;
% k_nomme les déclare vides, et aucune relation_postulat n'est écrite (un nœud `tenir` serait d'ailleurs aussi un mot français qui a des sens : INV-K3)
