% La configuration du K complet 0.1 : les mêmes ressources que la verticale, lues EN ENTIER (docs/SPECIFICATION_K.md, § 7, § 8 point 5).
% Des termes Prolog en forme canonique (aucun opérateur), lus par lire_k.pl avec le schéma `config`.
%
% Ce qui diffère de configs/verticale.pl, et rien d'autre :
%   - wordnet_extraction = tout, et les verbes et les adjectifs (les adverbes : non, voir plus bas) ;
%   - dbnary_entrees = toutes (toute entrée française, sans index de clés) ;
%   - aat_extraction = tout (l'AAT entier) ;
%   - AUCUN jugement (configs/jugements_complet.pl est vide) et un historique de jugements vide DÉCLARÉ (§ 6.3) : ce K n'a donc pas
%     `usage(tests)` (aucun relecteur d'essai) ; toutes ses relations ont leur statut automatique ;
%   - aucun individu ni relation entre individus (ce n'étaient que les exemples d'essai de la mécanique des alias et des distinctions) ;
%     les deux postulats du guide d'annotation, eux, sont ceux du K nommé.

% --- ce qu'on construit --------------------------------------------------------------------------------------------------
config(nom_de_la_configuration, 'complet 0.1').
config(pivot, wordnet30).
% K complet : il lit les ressources en entier, aucune n'est restreinte à un périmètre (NOYAU_0_4.md, point 13, INV-K6) ; donc faux.
config(perimetre_restreint, false).
config(familles_editoriales, [wordnet, thesaurus]).      % une lecture de ces ressources est une décision éditoriale (§ 3.1)
config(jugements, 'jugements_complet.pl').               % relatif à ce fichier : vide
config(redaction_fichier, 'configs/complet.pl').
% un historique de jugements vide, déclaré (§ 6.3 : « toute configuration déclare son historique, ou déclare qu'elle n'en a pas ») : la
% construction n'écrit ni chaîne ni ancre ; le manifeste porte historique_aucun(Raison)
historique(aucun, 'K de mesure d echelle (k_complet_0_1) : aucun jugement, ni d essai ni de relecture ; tout est au statut automatique de la regle du statut effectif').

% un K nommé propre au complet : ressources, statuts admis, postulats déclarés, périmètre, mode (le seul que le compilateur connaisse)
k_nomme(k_complet_0_1, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [tenir_implique_avec, bercer_est_un_tenir], iconographie_fr, attestees_seules).

regle_statut(statut_effectif_0_1, '0.1', 'sans jugement : proposee (méthode automatique ou rédaction), attestee (lecture d une ressource éditoriale) ; jugements de même périmètre qui s accordent : leur statut ; attestee et rejetee : contestee ; une adjudication prime sur les jugements qu elle cite, et sur eux seuls ; un autre périmètre ne s applique pas').

% la règle de passage de l'hyperonymie vers l'inclusion : une connaissance qualifiée, avec ses contre-exemples
regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1',
              'l hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion dans K_complet_0_1',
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

% licence(Ressource, Texte, Attribution, PartageIdentique, Redistribution)
licence(wordnet30, 'WordNet 3.0 license (Princeton University)', oui, non, avec_attribution).
licence(wolf, 'CeCILL-C', oui, oui, partage_identique).
licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique).
licence(aat, 'ODC-By 1.0', oui, non, avec_attribution).
licence(redaction, 'propre au projet', non, non, permise).

config(chemins_ressource, r(wordnet30, '/home/user/donnees/WordNet-3.0')).
config(chemins_ressource, r(wolf, '/home/user/donnees/ressources/omw')).
config(chemins_ressource, r(dbnary_fr, '/home/user/donnees/ressources/dbnary')).
config(chemins_ressource, r(aat, '/home/user/donnees/ressources/aat')).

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

% --- WordNet 3.0 : TOUT (les noms, les verbes et les adjectifs), avec l hyperonymie ------------------------------
config(wordnet_fichier, '/home/user/donnees/WordNet-3.0/dict/data.noun').
config(wordnet_version, '3.0').
config(wordnet_extraction, tout).
% les adverbes (data.adv) ne sont PAS lus : la catégorie `r` du noyau est la relation, non l'adverbe (importer_wordnet.pl)
config(wordnet_autres_fichiers, [f(v, '/home/user/donnees/WordNet-3.0/dict/data.verb'),
                                 f(a, '/home/user/donnees/WordNet-3.0/dict/data.adj')]).

% --- WOLF : tout le fichier -------------------------------------------------------------------------------------------------
config(wolf_fichier, '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab').
config(wolf_version, 'OMW 1.4 (fra)').

% --- DBnary français : toutes les entrées françaises et leurs traductions anglaises, par flux ------------------------------------
config(dbnary_dossier, '/home/user/donnees/ressources/dbnary').
config(dbnary_version, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)').
config(dbnary_telechargement, '2026-11-28').
config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2').
config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2').
config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2').
config(dbnary_entrees, toutes).

% --- l'AAT : entier, dans son espace propre (aat:), broader = hiérarchie documentaire ------------------------------------------------
config(aat_zip, '/home/user/donnees/ressources/aat/explicit.zip').
config(aat_version, 'explicit.zip, Last-Modified 17/10/2026').
config(aat_extraction, tout).
config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt').
config(aat_membre_sujets, 'AATOut_1Subjects.nt').
config(aat_membre_termes, 'AATOut_2Terms.nt').

% --- les postulats de référence, avec leurs contre-exemples (§ 2.5) : ceux du K nommé, comme dans la verticale --------------------------
postulat(tenir_implique_avec, 'tenir quelque chose implique être avec cette chose',
         'postulat de signification du guide d annotation : tenir ⇒ avec', 'K*-0.1',
         [exemple_marie_tient_l_enfant], [avec_n_implique_pas_tenir]).
postulat(bercer_est_un_tenir, 'bercer est une façon de tenir',
         'postulat de signification du guide d annotation : bercer ⊑ tenir', 'K*-0.1',
         [exemple_marie_berce_l_enfant], [tenir_n_implique_pas_bercer]).
config(relation_postulat, rp(tenir_implique_avec, inclusion, [tenir, avec])).
config(relation_postulat, rp(bercer_est_un_tenir, inclusion, [bercer, tenir])).
