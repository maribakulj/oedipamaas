% La configuration de la verticale 0.4 de K (docs/NOYAU_0_4.md, § 1 ; docs/SPECIFICATION_K.md, § 7), mode attestees_seules.
% Mêmes ressources, mêmes jugements et même historique que verticale.pl : seul le K nommé change (nom, mode), et la règle d'exhaustivité (non attestée).
% Des termes Prolog en forme canonique (aucun opérateur), lus par lire_k.pl avec le schéma `config` : une directive ou
% un terme hors liste est refusé (code 2). Les chemins sont ceux des données non fiables, hors du dépôt.

% --- ce qu'on construit --------------------------------------------------------------------------------------------------
config(nom_de_la_configuration, 'verticale_04_attestees').
config(pivot, wordnet30).
% le périmètre de ce K n'est pas l'intégralité de ses ressources (des sous-arbres de WordNet et de l'AAT, les lemmes d'un extrait) : le K déclare donc
% lexique_partiel/1 pour chacune de ses langues (NOYAU_0_4.md, point 13). Obligatoire : une configuration qui ne le dit pas est refusée.
config(perimetre_restreint, true).
config(familles_editoriales, [wordnet, thesaurus]).      % une lecture de ces ressources est une décision éditoriale (§ 3.1)
config(jugements, 'jugements_verticale.pl').             % relatif à ce fichier
config(redaction_fichier, 'configs/verticale_04_attestees.pl').
% l'historique des jugements de ce K nommé : un fichier HORS du dossier de sortie, en ajout seul, avec une chaîne d'empreintes (INV-J1).
% Déclaré mais absent, il est une violation INV-J1 ; il n'est créé que par `construire.pl --initialiser-historique`.
config(historique_jugements, '/home/user/donnees/k/historique/k_verticale_0_1.jugements.pl').
% l'ancre : la tête connue de la chaîne (le bloc 4), dans le dépôt. Une chaîne qui n'a pas ce bloc à ce rang est une violation INV-J1, même quand la
% sortie a été vidée. Après un ajout, la construction rapporte la nouvelle tête (« ANCRE A METTRE A JOUR ») : elle se reporte ici, par un commit.
historique_ancre(4, 'f54c4f47905e83ec65a843a7e13c12a8a802718deaaceef70dd613d72544db98').

% un K nommé propre à la verticale (non K0-d30) : ressources, statuts admis, postulats déclarés, périmètre, mode
k_nomme(k_verticale_0_4_attestees, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [tenir_implique_avec, bercer_est_un_tenir], iconographie_fr, attestees_seules).

% la règle d'exhaustivité par ressource et par langue (NOYAU_0_4.md, § 1.3) : aucun jugement ne l'atteste dans les jugements livrés, elle ne fonde donc aucun exhaustif.
regle_exhaustivite('regle:exhaustivite_wolf_fr_0_4', '0.4',
                   'les inventaires français de WOLF (OMW 1.4) sont complets',
                   'à établir par un relecteur : WOLF est un wordnet français dont la couverture n est pas garantie',
                   wolf, fr,
                   [wolf_n_est_pas_un_dictionnaire, lacunes_de_couverture_connues]).

regle_statut(statut_effectif_0_1, '0.1', 'sans jugement : proposee (méthode automatique ou rédaction), attestee (lecture d une ressource éditoriale) ; jugements de même périmètre qui s accordent : leur statut ; attestee et rejetee : contestee ; une adjudication prime sur les jugements qu elle cite, et sur eux seuls ; un autre périmètre ne s applique pas').

% la règle de passage de l'hyperonymie vers l'inclusion : une connaissance qualifiée, avec ses contre-exemples
regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1',
              'l hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion dans K_verticale_0_1',
              'WordNet définit le synset hyperonyme comme la classe plus générale ; l ordre noyau est l inclusion de classes',
              hyperonymie, inclusion,
              [instance_de_wordnet_n_est_pas_une_inclusion, hierarchie_documentaire_aat_n_est_jamais_une_inclusion,
               lexicalisation_n_est_pas_une_inclusion]).

% --- les ressources, avec leur licence ----------------------------------------------------------------------------------
ressource(wordnet30, '3.0', 'WordNet 3.0 license (Princeton University)', wordnet, 'https://wordnet.princeton.edu/ ; dict/data.noun de WordNet-3.0', '2026-11-23').
ressource(wolf, 'OMW 1.4 (fra)', 'CeCILL-C', wolf, 'Open Multilingual Wordnet 1.4, fra/wn-data-fra.tab (WOLF)', '2026-11-24').
ressource(dbnary_fr, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)', 'CC BY-SA 4.0', dbnary, 'https://kaiko.getalp.org/static/ontolex/latest/', '2026-11-28').
ressource(aat, 'explicit.zip, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'http://aatdownloads.getty.edu/VocabData/explicit.zip', '2026-11-28').
ressource(redaction, '0.1', 'propre au projet', redaction, 'oedipamaas/k/configs (écrit à la main)', '2026-11-29').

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

% les empreintes déclarées (MANIFESTE.json des ressources, ou manifeste de la base) : INV-R2
config(empreinte_declaree, d('/home/user/donnees/WordNet-3.0/dict/data.noun', '489f145e0f68877c0be5bd0eb4117adaaac52f38f6204eb8d85dbe2158b614cc')).
config(empreinte_declaree, d('/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab', '0e6a4761389f6bcf30872a477e5a6c00d6f4f1e5fc73b58d8bd7be68699dc648')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_ontolex.ttl.bz2', '405ede1470335cc53c623604e98a015c80b6e06b6a5fb5c7429d1368cbe31278')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_enhancement.ttl.bz2', 'd0918cfb7e55e44e57cdf292708dad74a5c65c98011cbe1e603bd86b91892df2')).
config(empreinte_declaree, d('/home/user/donnees/ressources/dbnary/fr_dbnary_lime.ttl.bz2', 'd8a7a058ca65c42f9d864e3274243f64a3e5ed5259c7a7163558993b0bb9af8b')).
config(empreinte_declaree, d('/home/user/donnees/ressources/aat/explicit.zip', '8330c9f3015d068a9d3fafc504d3711e76b952824dbedbeb8119955f46a764e5')).

% --- WordNet 3.0 : un sous-arbre, utile à l'iconographie (animaux symboliques et leurs hyperonymes jusqu'à la racine) --------
config(wordnet_fichier, '/home/user/donnees/WordNet-3.0/dict/data.noun').
config(wordnet_version, '3.0').
% « Paris » : des synsets qui sont des instances (@i) de WordNet (la ville, le prince troyen) : l'instance n'est jamais une inclusion
config(wordnet_graines, [lion, lamb, dragon, eagle, serpent, snake, unicorn, pelican, peacock, dove, ox, stag, sheep, wolf, fox, owl, bull, horse, 'Paris']).

% --- WOLF : les lexicalisations françaises de ces synsets -----------------------------------------------------------------
config(wolf_fichier, '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab').
config(wolf_version, 'OMW 1.4 (fra)').

% --- DBnary français : les entrées et les traductions de ces lemmes, par flux -----------------------------------------------
config(dbnary_dossier, '/home/user/donnees/ressources/dbnary').
config(dbnary_version, 'extraction du dump Wiktionnaire fr 20261101 (fichiers du 11/11/2026)').
config(dbnary_telechargement, '2026-11-28').
config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2').
config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2').
config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2').

% --- l'AAT : un sous-arbre, dans son espace propre (aat:), broader = hiérarchie documentaire ---------------------------------
config(aat_zip, '/home/user/donnees/ressources/aat/explicit.zip').
config(aat_version, 'explicit.zip, Last-Modified 17/10/2026').
config(aat_racines, ['300375725']).                       % legendary beings (êtres légendaires)
config(aat_profondeur, 2).
config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt').
config(aat_membre_sujets, 'AATOut_1Subjects.nt').
config(aat_membre_termes, 'AATOut_2Terms.nt').

% --- les individus : des identifiants, jamais des clés (§ 4) ---------------------------------------------------------------
% individu(Id, Source, Noms) ; « Pâris » et « Paris » ont la même clé du noyau et sont deux individus
individu('k:paris_berger', 'redaction:verticale_0_1', ['Pâris']).
individu('k:paris_ville', 'redaction:verticale_0_1', ['Paris']).
individu('k:jerome', 'redaction:verticale_0_1', ['Jérôme']).
individu('k:hieronymus', 'redaction:verticale_0_1', ['Hieronymus']).
individu('k:jerome_de_prague', 'redaction:verticale_0_1', ['Jérôme de Prague']).
individu('k:alexandros', 'redaction:verticale_0_1', ['Alexandros']).

% relation_individus(Etiquette, Espece, Id1, Id2, Source) : l'alias et la distinction, sur des identifiants
relation_individus(r_paris_distinct, distinction, 'k:paris_berger', 'k:paris_ville', 'redaction:verticale_0_1').
relation_individus(r_jerome_alias, alias, 'k:jerome', 'k:hieronymus', 'redaction:verticale_0_1').
relation_individus(r_jerome_distinct, distinction, 'k:jerome', 'k:jerome_de_prague', 'redaction:verticale_0_1').
% Pâris est aussi Alexandros : attesté, mais « Pâris » a la clé PARIS, qui est aussi celle de lemmes des ressources (« Paris », la ville) :
% rien n'est émis sur les clés (§ 7.1, règle 4) ; le compte des alias bloqués par un lemme le dit
relation_individus(r_paris_alexandros, alias, 'k:paris_berger', 'k:alexandros', 'redaction:verticale_0_1').

% --- les postulats de référence, avec leurs contre-exemples (§ 2.5) ----------------------------------------------------------
postulat(tenir_implique_avec, 'tenir quelque chose implique être avec cette chose',
         'postulat de signification du guide d annotation : tenir ⇒ avec', 'K*-0.1',
         [exemple_marie_tient_l_enfant], [avec_n_implique_pas_tenir]).
postulat(bercer_est_un_tenir, 'bercer est une façon de tenir',
         'postulat de signification du guide d annotation : bercer ⊑ tenir', 'K*-0.1',
         [exemple_marie_berce_l_enfant], [tenir_n_implique_pas_bercer]).
config(relation_postulat, rp(tenir_implique_avec, inclusion, [tenir, avec])).
config(relation_postulat, rp(bercer_est_un_tenir, inclusion, [bercer, tenir])).
