# Audit des licences : listes Joconde et archive publique `donnees/banc-graphes`

Rôle : `researcher_licences` (instruit et recommande ; la décision revient à la propriétaire). Date : 28/11/2026.
Je ne suis pas juriste : les passages d'interprétation juridique sont des lectures de textes de licence, marquées comme telles.
Étiquettes : **[local]** vérifié sur un fichier de `/home/user/donnees/` ; **[web 28/11]** page lue en ligne le 28/11/2026 ;
**[non vérifié]** affirmation que je n'ai pas pu confirmer.

Fichiers de support (tous dans `/home/user/donnees/audit_licences/`) :
`inventaire_licences.py` (inventaire par signatures, HEAD + historique) → `inventaire_fichiers.tsv`, `inventaire_resume.tsv`,
`inventaire_membres_tar.tsv`, `historique_blobs_hors_tete.tsv`, `historique_commits.txt`, `resume_par_dossier.tsv` (via `resume_par_dossier.py`) ;
`verifier_derivations.py` → `derivations.json` (contrôles C1 à C7) ; `joconde_droits.py` → `joconde_droits.tsv`.

---

## Partie 1. La licence des listes Joconde

### 1.1 Ce que déclarent les fichiers téléchargés et leur MANIFESTE

Méthode : `python3 -I joconde_droits.py <joconde_vocabulaires> joconde_droits.tsv`. Le Turtle d'Opentheso sépare les ressources par une ligne vide ;
chaque bloc est classé par son type (`skos:ConceptScheme`, `skos:Concept`, `foaf:Image`) et l'on relève `dcterms:rights`, `dc:rights`, `dcterms:license`, `cc:license`. Export du 28/11/2026 10:45 GMT (en-têtes `hdr-th*.txt`) **[local]**.

| Constat (mesuré) | Valeur |
|---|---|
| exports lus | 16 (th284 à th306), un `skos:ConceptScheme` chacun, 102 663 `skos:Concept` au total |
| `dcterms:rights "CC-BY-SA"` sur le `skos:ConceptScheme` | **13 exports** : th284, 285, 286, 287, 288, 289, 290, 291, 292, 294, 295, 298, 304 ; la chaîne est `CC-BY-SA` **sans version ni URL** |
| aucune déclaration sur le schéma | th302, th305, th306 |
| `dcterms:rights` sur un `skos:Concept` | **0 sur 102 663** |
| `dcterms:license`, `cc:license`, `dc:rights` | 0 (la seule occurrence de « licen » est un mot de définition, th305 ligne 168172) |
| `dcterms:rights` sur des nœuds `foaf:Image` | 2 320, sur 2 332 nœuds image (th305 : 2 194 ; th290 : 124 ; th289 : 1 ; th306 : 1) |
| dont `"Wikidata_rest"` | **2 188** (th305 : 2 187 ; th290 : 1), **toutes sur des `foaf:Image`**, jamais sur un concept (l'audit des langages, § 7.3 point 4, est confirmé au chiffre près) |
| dont `"Wikidata"` | 1 (th305) |
| autres valeurs sur images | 131 : crédits photographiques de musées ou d'auteurs (th290 : 123), dont 5 portant « utilisation soumise à autorisation » et quelques crédits qui citent une licence (« CC BY-SA » ×2 en th290, « CC-by » en th306, « cc » en th305) |

Conséquences : (a) la phrase de `MESURE_RESSOURCES_LEXICALES.md` § 10, « l'export Turtle ne porte aucun triplet de licence », est **inexacte** pour 13 listes ; (b) il n'existe **aucune déclaration par concept** ; (c) les 2 332 nœuds image sont des liens (URL), pas des licences de contenu.

`MANIFESTE.json` du dossier **[local]** : `licence` = « Licence ouverte Etalab (page « Télécharger les vocabulaires scientifiques… ») », date 28/11/2026, version « export Opentheso du jour ». Il ne consigne **ni l'URL de la page, ni les `dcterms:rights` des fichiers** (la discordance n'y figure pas). L'URL de la page n'est dans aucun champ (seulement le titre) ; elle figure dans la balise `og:url` de `page_telecharger_vocabulaires.html`.

### 1.2 Ce que dit la source officielle, et à quelle date

| Page (consultée le 28/11/2026) | Ce qu'elle dit | Date de la page |
|---|---|---|
| culture.gouv.fr, « Les vocabulaires scientifiques du Service des musées de France sur Opentheso » (`…/vocabulaires-scientifiques-du-service-des-musees-de-france/telecharger-les-vocabulaires-scientifiques-du-service-des-musees-de-france`) **[local + web 28/11]** | « Ces données sont mises à disposition sous **Licence ouverte Etalab**, compatible avec les standards des licences Open Data développées à l'étranger (Open Government Licence, ODC-BY, CC-BY 2.0). » « Les vocabulaires scientifiques… sont des données publiques, librement réutilisables sous licence ouverte. » Pied de page : « Sauf mention contraire, tous les contenus de ce site sont sous licence etalab-2.0 ». **Pas de mention de CC-BY-SA.** Les 16 listes y sont nommées (th284 à th306). | « Parution le 14 décembre 2021 » ; **aucune date de mise à jour** ; la page dit seulement « régulièrement actualisés sur Opentheso » |
| culture.gouv.fr, page mère « Vocabulaires scientifiques du Service des musées de France » **[web 28/11]** | Même formule « librement réutilisables sous licence ouverte » ; pas de CC-BY-SA | pas de date de mise à jour ; Garnier : parution 04/06/2020 |
| data.gouv.fr, « Vocabulaires du ministère de la Culture » (`/datasets/vocabulaires-du-ministere-de-la-culture-1`) **[web 28/11]** | Licence : « Licence Ouverte / Open Licence » ; producteur : ministère de la Culture ; mentionne les « seize listes » | dernière mise à jour **27/08/2025** |
| data.gouv.fr, « Collections des musées de France : base Joconde » (les notices, pas les listes) **[web 28/11]** | « Licence Ouverte / Open Licence version 2.0 » | mise à jour 25/11/2026 |
| referentiels.culture.fr (l'adresse que donne le ministère pour les listes) | **403 « Attack detected »** : la métadonnée de licence affichée par l'instance officielle n'a pas pu être lue **[local, MESURE § 1]** | — |
| opentheso.huma-num.fr (instance d'où viennent les fichiers) | l'API REST de description du thésaurus dépasse 10 Mo : **non exploitable** par mon outil ; la licence qu'elle afficherait n'est **pas vérifiée** | — |

Un précédent chez le même producteur **[web 28/11]** : le « Thésaurus de la désignation des objets mobiliers » (2014) est dit « Publié sous la licence Creative Commons CC-BY-SA » sur culture.gouv.fr (parution 30/04/2014), et « Licence Ouverte / Open Licence » sur data.gouv.fr (mise à jour 25/11/2014). Le ministère affiche donc déjà **deux licences pour un même vocabulaire selon la plateforme**. Hypothèse **[non vérifiée]** : les `CC-BY-SA` des schémas Joconde seraient un héritage de cette pratique ; je n'ai pas vérifié que th290 (DENO) dérive de ce thésaurus.

### 1.3 Les deux licences coexistent-elles ?

**D'où vient la valeur `CC-BY-SA`** : le code d'export d'Opentheso (`WriteRdf4j.java`, dépôt `MOM-CNRS/Opentheso`, branche `master`, lu le 28/11/2026) écrit `dcterms:rights` du `ConceptScheme` à partir du champ libre « rights » des métadonnées du thésaurus (`resource.getThesaurus().getRights()`), saisi par l'administrateur. C'est donc **une chaîne saisie à la main**, exportée telle quelle, sans version ni URL ; ce n'est pas une licence au sens juridique tant que le producteur ne la confirme pas. (Lecture du code par extraits **[web 28/11]** ; version exacte du code qui sert `opentheso.huma-num.fr` : **[non vérifié]**.)

**Verdict sur la coexistence** : ce n'est **pas** une coexistence organisée.
- Par concept : non (0 déclaration sur 102 663 concepts).
- Par vocabulaire : en apparence oui (13 listes déclarent BY-SA, 3 ne déclarent rien), mais la page du ministère couvre les 16 par une seule licence, et aucune page ne justifie la partition. Les trois listes sans déclaration (th302 rôles des auteurs, th305 entités auteurs, th306 localisation) ne sont pas exceptées par le ministère non plus.
- Donnée contre service : la page du ministère parle des **données** ; la mention `CC-BY-SA` est dans les **métadonnées du service** (Opentheso). Aucun texte ne dit laquelle prime. Les deux émanent du même producteur (`dcterms:publisher "Ministère de la culture et de la communication"`).
- Conclusion : **contradiction non résolue par les sources**. La résolution est un acte du ministère (Service des musées de France), pas une déduction.

### 1.4 « Wikidata_rest » et les obligations pour une base dérivée

**Ce que c'est.** Ce n'est pas une licence. C'est le **nom d'une source d'alignement d'Opentheso** : `database.sql` insère `alignement_source … 'alignement avec le vocabulaire Wikidata REST' … source_filter 'Wikidata_rest'` ; `AlignmentBean.java` récupère les images de la propriété P18 de Wikidata (URL `https://commons.wikimedia.org/wiki/Special:FilePath/<fichier>`) et appelle `imageService.addExternalImage(..., selectedAlignement, …)` ; `ImageService.addExternalImage(idConcept, idThesaurus, imageName, copyRight, uri, creator, idUser)` range le 4e argument dans `imageCopyright`, que l'export écrit en `dcterms:rights` du nœud `foaf:Image`. Le champ « copyright » de l'image contient donc **le nom de la source d'alignement**. Les 2 187 + 1 valeurs concernent des fichiers de Wikimedia Commons : 2 187 URL `commons.wikimedia.org` en th305 **[local]**. Lecture du code **[web 28/11, par extraits ; la ligne exacte du passage d'argument est une inférence de lecture]**.

**Ce que cela implique.**
- Il n'apporte **aucune information de licence** sur ces images : chaque fichier de Commons porte sa propre licence (domaine public, CC BY, CC BY-SA, etc. ; **[non vérifié]**, aucun fichier examiné).
- Les données structurées de Wikidata sont en CC0 (`Wikidata:Licensing`, **[web 28/11]**), donc les `skos:exactMatch` vers `wikidata.org` n'imposent rien ; la page ne traite pas des fichiers Commons.
- 131 autres images portent des crédits de musées ; 5 disent « utilisation soumise à autorisation » (th290, th305) : les **images ne sont pas librement réutilisables**.
- **Pour une base dérivée** : n'importer ni les 2 332 blocs `foaf:Image` ni leurs `dcterms:rights`. Sans images, aucune obligation ne découle de « Wikidata_rest ». Avec des images (même par URL stockée dans une base redistribuée), il faudrait l'auteur et la licence de chaque fichier Commons, et le partage à l'identique si c'est une CC BY-SA.

### 1.5 Obligations selon la licence retenue (lecture des textes, non-avis juridique)

| | Licence ouverte 2.0 (Etalab) | CC-BY-SA (version non précisée par les fichiers) |
|---|---|---|
| Attribution | oui : « au moins le nom du concédant » et « la date de dernière mise à jour » ; sans suggérer que le concédant cautionne la réutilisation **[web 28/11, texte Etalab]** | oui : crédit approprié, lien vers la licence, indication des modifications (deed CC BY-SA 4.0, **[web 28/11]** ; la version réellement visée n'est pas connue) |
| Partage à l'identique | **non** (pas de clause) | **oui** : « you must distribute your contributions under the same license » ; ou licence compatible listée |
| Base dérivée **publique** (liste de termes, hiérarchie, identifiants repris) | libre, avec attribution | la base dérivée, si elle est une adaptation, doit être diffusée sous la même licence (ou compatible). Qu'une table de correspondances ou des comptages soient des « adaptations » est **une question d'interprétation ouverte** ; des extraits de termes et d'identifiants en relèvent plus probablement |
| Usage interne, non diffusé | libre | pas d'obligation de partage (celle-ci naît de la diffusion) |
| Archive publique de **résultats** (comptages, taux de couverture, verdicts) | libre | non-problématique en l'état de ma lecture, sans certitude |

**Mon avis, à décider par la propriétaire** : (1) traiter les 13 listes comme **CC-BY-SA** pour toute diffusion publique de données dérivées (la couche « licence » de K prévoit déjà une couche à partage à l'identique pour DBnary et WoNeF, donc le coût est faible) ; (2) **écrire au Service des musées de France** pour obtenir une confirmation écrite de la licence des 16 listes et de la portée du `CC-BY-SA` des métadonnées ; (3) créditer dans tous les cas : « Ministère de la Culture, Service des musées de France, listes d'autorités Joconde, export Opentheso du 28/11/2026 », avec les deux licences déclarées ; (4) corriger `MESURE_RESSOURCES_LEXICALES.md` § 10 et le `MANIFESTE.json` du dossier (URL de la page, `dcterms:rights` constatés). Je n'ai modifié aucun de ces fichiers. À ce jour, **aucun fichier de l'archive ne contient de donnée des listes Joconde** (voir Partie 2, ligne Joconde), donc la contradiction n'a pas d'effet immédiat sur l'archive ; elle en aura sur la base dérivée.

---

## Partie 2. Audit de l'archive publique (`donnees/banc-graphes`)

### 2.1 Méthode et limites

- Worktree `/home/user/oedipamaas-donnees`, HEAD `f1fb37f` (= `origin/donnees/banc-graphes` en local), 1 066 fichiers, 133 453 687 octets, 18 commits.
- `python3 -I inventaire_licences.py /home/user/oedipamaas-donnees /home/user/donnees/audit_licences` : pour chaque fichier suivi (les `.gz` et les 176 membres de `surete_lecteur.tar.xz` sont ouverts), signatures **fortes** (balises VerbNet, identifiants WordNet `NNNNNNNN-p` ou clés de sens `mot%1:23:00::`, triplets `src:wolf`, arks `67717` de Joconde, URI Getty, …) et **faibles** (nom de la ressource). Même analyse sur les 75 blobs de l'historique absents de HEAD. Le nom des chemins compte aussi pour VerbNet, WOLF, WoNeF, WordNet.
- Les signatures fortes sont un **filet large** : elles donnent des candidats, que les contrôles C1 à C7 de `verifier_derivations.py` ont départagés. Le script repère par exemple 95 fichiers « WordNet » forts, dont beaucoup ne contiennent que des clés de sens.
- Limites : (i) un texte ou des données tierces sans signature (reformulés, sans nom) ne sont pas vus ; (ii) C7 (chevauchement avec des notices) ne compare qu'aux échantillons locaux : 25 679 notices Joconde (3 % de l'export POP du 24/11), 998 notices du Art Institute of Chicago, 15 123 du Cleveland Museum of Art, les définitions des 16 listes ; **pas Wikipédia**, pas les ~1 million d'autres notices Joconde ; (iii) « public » est la qualification du contrat : je n'ai pas interrogé GitHub ; le journal local de la branche de suivi indique que les 10 derniers états viennent de `update by push`, dont `5279353`.
- Aucun fichier de l'archive, du dépôt ou des ressources n'a été modifié ; aucun commit.

### 2.2 Tableau par ressource

Légende de la colonne « Conforme aujourd'hui ? » : **non** = les conditions de la licence (notice, attribution, partage) ne sont pas satisfaites ; **oui** = rien à satisfaire ou satisfait.
**Aucun fichier de l'archive (ni `README.md`, ni `MANIFESTE.json`) ne porte de notice de licence pour une ressource tierce, et l'archive n'a pas de fichier `LICENSE` pour ses propres contenus.**

| Ressource | Licence exacte et source vérifiée | Redistribution et conditions | Ce que contient l'archive à HEAD (mesuré) | Conforme aujourd'hui ? | Recommandation |
|---|---|---|---|---|---|
| **VerbNet 3.3** | Licence de l'University of Colorado : « VerbNet 3.0 (or 3.X) Copyright 2009 by University of Colorado. All rights reserved. » ; la page des téléchargements dit que la licence 3.0 « also applies to VerbNet 3.X versions » et que VerbNet « may be used in commercial applications » **[web 28/11]** : `verbs.colorado.edu/~mpalmer/projects/verbnet/license.3.0.txt` et `…/downloads.html`. La copie téléchargée (paquet NLTK `verbnet3`, « Distributed with permission of the author » d'après `index.xml` **[local]**) ne contient aucun fichier de licence. Texte intégral non relu (la lecture en ligne n'a donné qu'un résumé) | permise (usage, copie, modification, distribution, sans redevance) à condition que la notice de copyright et la clause de non-garantie figurent sur **toutes** les copies, que le nom de l'université ne serve pas à la publicité ; citation d'un des deux articles (Kipper et al. 2008 ; Kipper Schuler et al. 2009) demandée | `c3_contre_expertise/verbnet/verbnet3.3/` : **331 fichiers, 3 705 399 octets, identiques bit à bit** (SHA-256) à ceux de l'archive officielle **[local C1]** ; `c3_contre_expertise/roles_verbnet.json` : rôles VerbNet par verbe, dérivé (1 051 des 1 107 lignes de détail portent des rôles VerbNet) **[local C2]** | **non** (aucune notice) | **Garder en ajoutant une notice** (texte de la licence + copyright + citation) dans `c3_contre_expertise/verbnet/` et à la racine. Alternative : retirer du haut (reproductible depuis la ressource, identique à l'original). Je recommande de garder : la licence est permissive et la copie est utile à la reproduction |
| **WOLF** (OMW 1.4, `fra`) | **CeCILL-C** : texte de la licence dans `omw/omw-1.4/fra/LICENSE` et en-tête de `wn-data-fra.tab` (`# WOLF … http://alpage.inria.fr/~sagot/wolf-en.html CeCILL-C`) **[local]** ; la note de bas de page de Sagot et Fišer (2008) donne la même licence (vue seulement via un résumé de recherche) ; la page officielle de WOLF a répondu **503** le 28/11 | copie conforme : permise avec une copie de la licence et la notice de non-garantie (art. 5.3.1) ; copie modifiée : l'ensemble modifié reste sous CeCILL-C, avec notice des modifications (art. 5.3.2) ; combinaison avec un module distinct : autre licence possible, mais en conservant les notices de droits (art. 5.3.3 et 6.4) **[local, texte de la licence]** | `audit_langages/experience/resultats/s400/k_faits_py.pl` et `k_faits_pl.pl` (identiques, **154 035 octets chacun**) : 1 180 faits `k_sens` dont **706 paires (synset, lemme) retrouvées dans WOLF**, et **508 votes WOLF sur 508 retrouvés dans WOLF** ; `bancs_phase1/etude_ressources/` : `wolf_mwe_trouvees.tsv` (59 expressions, 59 dans WOLF), `presents.tsv` (1 413 lemmes, tous dans WOLF), `absents.tsv`, `candidats.tsv`, `propn.tsv` (statistiques de corpus croisées avec WOLF) **[local C3, C5]**. Le mot WOLF apparaît dans 143 fichiers (cas du banc, journaux, documents) : analyses, pas de redistribution | **non** (ni copie de la licence ni notice) | `k_faits_*.pl` : **retirer du haut** (ils sont des dérivés de WOLF et WoNeF, **absents de `RETIRES.tsv`** alors que `k_py.tsv`/`k_pl.tsv` y sont ; régénérables par `rejouer.sh`). Les petits TSV de `etude_ressources/` : **garder en ajoutant une notice** WOLF (attribution Sagot et Fišer, CeCILL-C). Pour l'historique : voir § 2.4 |
| **WordNet 3.0** | **Licence de Princeton** : « WordNet 3.0 Copyright 2006 by Princeton University. All rights reserved. » ; texte dans `/home/user/donnees/WordNet-3.0/LICENSE` **[local]** (la page web de Princeton a répondu 403) | usage, copie, modification, distribution « for any purpose and without fee or royalty », à condition que la notice de copyright et la clause de non-garantie « appear on ALL copies … including modifications » ; pas de publicité au nom de Princeton | `bancs_phase1/etude_ressources/echantillon.txt` : **259 lignes de synsets, glose anglaise identique à WordNet 3.0 dans 259 cas** (20 404 octets de gloses ; fichier de 35 595 octets) **[local C4]** ; identifiants (clés de sens `old%3:00:02::`, `wn30:NNNNNNNN-n`) dans `bancs_phase1/{dev,v1_avant_relecture,v2_k0_d30_retabli,v3}` (≈ 290 clés distinctes en `dev`, 433 identifiants `wn30:` en `v3`) et dans `k_faits_*.pl`. Les cas citent aussi des gloses WordNet en commentaire | **non** | **Garder en ajoutant une notice Princeton** (une notice de racine couvre aussi les identifiants). `echantillon.txt` : garder avec notice, ou retirer (régénérable) ; ce sont les seules gloses copiées |
| **WoNeF 0.1** | **Discordante** : « WoNeF is available under the CC-BY SA 3.0 FR license » (page d'accueil `wonef.pradet.me`, relue le 28/11 et copie locale `page_accueil.html`) **[web 28/11 + local]** ; « distributed under the LGPL-LR licence » (Pradet, de Chalendar, Baguenier Desormeaux, *WoNeF, an improved, expanded and evaluated automatic French translation of WordNet*, PDF ACL Anthology W14-0105, lu en entier le 28/11 ; rattachement à GWC 2014 repris de `MESURE` § 10, non lu dans le PDF) | CC BY-SA 3.0 FR : attribution (auteurs, licence) + partage à l'identique des adaptations ; texte de la licence CC 3.0 FR **non relu** ; LGPL-LR : texte **non relu**. Dans les deux cas la redistribution n'est pas interdite ; le choix entre les deux n'est pas fait | `k_faits_*.pl` : **656 votes WoNeF sur 656 retrouvés dans WoNeF** (3 versions confondues), un `k_source` « WoNeF … CC-BY-SA » (étiquette seule) **[local C3]** | **non** (pas d'attribution, SA non traité) | **Retirer du haut** (avec les `k_faits`) ; **décision à prendre** : traiter WoNeF comme CC BY-SA tant que l'auteur n'a pas répondu (position déjà prise dans `MESURE` § 10). Question à poser aux auteurs : quelle licence fait foi ? |
| **DBnary** | Données CC BY-SA 4.0, extracteurs MIT (« © DBnary Extractors by Gilles Sérasset … MIT Licence » ; bouton CC BY-SA 4.0) : `kaiko.getalp.org/about-dbnary/` **[web 28/11]** et `MANIFESTE.json` **[local]** | attribution + partage à l'identique pour les données | **aucune donnée DBnary** : 2 fichiers mentionnent le nom (`AUDIT_LANGAGES.md`, `chrono_turtle.tsv` = un temps de chargement) | oui (rien à satisfaire) | **Garder** (rien) |
| **AAT** (Getty) | **ODC-By 1.0** : « The data on this site is made available by the J. Paul Getty Trust under the Open Data Commons Attribution License (ODC-By) 1.0 … published sources … must be cited along with the J. Paul Getty Trust when the data is displayed » (`page_download_center.html` du 28/11 **[local]**) ; la page Getty « data-services » relue en ligne n'a rendu que son titre **[web 28/11, non exploitable]** | attribution (Getty Trust et sources citées) ; pas de partage à l'identique | **aucun identifiant ni terme AAT** ; mentions du nom dans `inference/catalogue*` (« Wiktionnaire / AAT : trade card »), `AUDIT_LANGAGES.md`, 13 mentions dans les membres de `surete_lecteur.tar.xz` | oui | **Garder** (rien) |
| **Iconclass** | **CC0 1.0** : fichier `LICENSE` du commit `0595358b…` **[local]** ; la page GitHub `iconclass/data` indique « CC0-1.0 license » **[web 28/11]** ; `iconclass.org/help/terms` est un texte provisoire sans licence | aucune condition (citation demandée dans le `README`, de courtoisie) | notations et libellés anglais/français : **1 601 chaînes égales à un libellé Iconclass (≥ 3 mots), dans 7 fichiers** (`roles_verbnet.json` 748, `composes.json` 747, `echantillons.json` 89, `actions_sens.json` 12, …) **[local C6]** ; notations dans presque tous les bancs | oui | **Garder** ; ajouter la citation demandée par le README dans la notice (facultatif) |
| **Listes Joconde** (16) | Voir Partie 1 : Licence ouverte Etalab (ministère) **contre** `CC-BY-SA` (métadonnées de 13 listes) | selon la licence ; en cas de doute, BY-SA | **aucune donnée** : 0 fichier avec arks `67717`, URL `data.culture.fr/thesaurus` ou identifiants `T5xx-n` ; 3 fichiers de documentation mentionnent « Joconde » | oui (rien à satisfaire) | **Garder** ; **décision à prendre** avant toute base dérivée (Partie 1.5) |
| **Garnier** (PDF et liste th285) | PDF : numérisation d'un ouvrage de 1984 (Le Léopard d'Or), **licence non confirmée** (`MANIFESTE` de `garnier/`, **[local]**) ; liste th285 : voir Joconde | PDF : ne rien redistribuer | **aucun** (0 fichier fort ; `sujet_garnier` n'apparaît pas à HEAD) | oui | **Garder** (rien) |
| **FrameNet 1.7** | CC BY 3.0 d'après le fichier `index.xml` du paquet NLTK `framenet_v17` **[local]** ; la page FrameNet affiche « CC BY 3.0 ? » avec un point d'interrogation et demande la citation **[web 28/11, incertain]** | attribution | noms de cadres (Catastrophe, Attack, …) dans `inference/catalogue.json` et `catalogue_source.py` (18 mentions) et 3 fichiers `evenements_etats.json` (1 mention chacun) ; aucune donnée copiée | oui en pratique (noms seuls) | **Garder** ; ajouter la ligne d'attribution à la notice |
| **NomBank, PropBank, ConceptNet, SentiWordNet, UD, Wikipédia/Wikidata** | NomBank/PropBank : « Distributed with permission » (NLTK) | — | **aucune donnée** (0 occurrence de NomBank/PropBank ; Wikidata et UD seulement nommés ; un nom de modèle Stanza `french gsd ud 2.5`) | oui | **Garder** |
| **Textes et notices de musées** (Joconde, Chicago, Cleveland ; Wikipédia non testée) | Joconde (notices) : Licence ouverte 2.0 (data.gouv.fr, mise à jour 25/11/2026 **[web 28/11]**) ; Chicago : « description CC BY 4.0, reste CC0 » ; Cleveland : CC0 (manifestes des échantillons locaux **[local]**) | — | **aucune suite commune de 12 mots ou plus** entre une chaîne de l'archive et ces échantillons ; 89 fichiers ont des segments communs de 7 mots (expressions courantes ou libellés Iconclass : « de part et d'autre de la », « the adoration of the magi the three ») **[local C7]**. Les textes du banc sont « écrits sans voir le libellé » par des agents (`PLAN_V1.md` ligne 327 de la branche de code), donc originaux **[non vérifié indépendamment ; la comparaison C7 va dans le même sens]** | oui | **Garder** (limite : voir § 2.1 ii) |

### 2.3 Ce qui demande une action rapide (du plus au moins urgent)

1. **`k_faits_py.pl` et `k_faits_pl.pl` sont toujours à HEAD** (308 070 octets) alors qu'ils dérivent de WOLF, WoNeF et WordNet ; ils ne figurent pas dans `RETIRES.tsv`. Les retirer du haut, comme leurs voisins, ou décider de les garder avec notices et partage à l'identique.
2. **Ajouter une notice de licences** à la racine de l'archive (et `c3_contre_expertise/verbnet/`) : VerbNet (texte Colorado), WordNet (texte Princeton), WOLF (CeCILL-C : copie du texte et non-garantie), WoNeF (en attente de décision), FrameNet, citation d'Iconclass. Aujourd'hui, 331 fichiers VerbNet (3,7 Mo) sont diffusés sans la notice que la licence exige. Je n'ai pas relu le texte intégral de VerbNet (résumé seulement) : le télécharger depuis l'URL de la licence.
3. **Décider du traitement de WoNeF** (BY-SA par prudence, ou question aux auteurs).
4. **Décider de la licence Joconde** : traiter BY-SA par prudence et écrire au Service des musées de France ; corriger `MESURE_RESSOURCES_LEXICALES.md` § 10 et le `MANIFESTE.json` de `joconde_vocabulaires/`.
5. **Décider d'une licence pour les contenus propres de l'archive** (aucun `LICENSE` aujourd'hui) ; cela conditionne le partage à l'identique des dérivés.

### 2.4 Faut-il réécrire l'historique de la branche ?

**Réponse : non, pas pour des raisons de licence, d'après ce que j'ai pu vérifier. La décision reste à la propriétaire.**

Ce que l'historique contient et que HEAD n'a plus (script : `historique_blobs_hors_tete.tsv`, 75 blobs ; **ajouté au commit `5279353`**, 28/11 16:39) :
- `audit_langages/experience/echantillon_complet/wolf.tab` (3 269 292 octets) : **copie des 102 671 paires de WOLF, soit 100 % de `wn-data-fra.tab`** (comparaison ensembliste **[local]**) ; sans en-tête de licence ni notice ;
- `…/echantillon/s400/wonef.xml` (124 488 octets, extrait de WoNeF, avec les gloses WordNet) ; `wn30_ids.txt` (1 294 249 octets, liste d'identifiants WordNet) ; les 18 « mutants » et `k_py.tsv`/`k_pl.tsv` (tables dérivées de WOLF/WoNeF) ;
- des versions antérieures de `bancs_phase1/dev` (18 blobs ; identifiants WordNet seulement).

Raisons de ne pas réécrire :
1. Les licences constatées (Princeton, CeCILL-C, Colorado, CC BY-SA 3.0 FR ou LGPL-LR) **autorisent la redistribution** sous conditions de notice, d'attribution et, pour WoNeF, de partage. Aucune ressource dont la licence interdit la redistribution n'est présente dans l'archive (FrameNet 1.5 « non commercial » et NomBank/PropBank « avec permission » n'y sont pas ; Garnier PDF non plus). Le manque est une **notice**, qu'on ajoute au haut de la branche ; l'effet sur les copies de l'historique est partiel (un fichier d'un vieux commit n'est pas accompagné de la notice) mais le défaut est réparable (**[non vérifié]** : la durée de grâce et l'effet de la réparation dépendent de chaque licence ; je ne les ai pas lues en entier).
2. Une réécriture ne reprend pas ce qui est déjà sorti : d'après la documentation GitHub (« Removing sensitive data from a repository », **[web 28/11]**), les clones d'autrui ne sont pas nettoyés, les forks gardent le commit, et les vues en cache et les pull requests le gardent tant que le support GitHub ne les purge pas.
3. Elle est irréversible et change les empreintes de `5279353` et de `f1fb37f` (cités dans `RETIRES.tsv`, le `MANIFESTE` et les rapports), et casse les références croisées.
4. Les fichiers qui poseraient le plus de questions (VerbNet) sont **encore à HEAD** : réécrire n'y changerait rien.

Quand reconsidérer : si le ministère, les auteurs de WoNeF ou un titulaire répondent avec une restriction (non-commercial, interdiction de redistribuer), ou si la propriétaire veut une archive sans copie intégrale de WOLF. L'étendue minimale serait alors **les deux derniers commits** (`5279353`, `f1fb37f` : les fichiers de `audit_langages/experience` n'existent pas avant) ; les versions antérieures de `bancs_phase1/dev` ne contiennent que des identifiants.

### 2.5 Reproduire

```
python3 -I /home/user/donnees/audit_licences/inventaire_licences.py /home/user/oedipamaas-donnees /home/user/donnees/audit_licences   # ~5 min (l'archive tar.xz est décompressée)
python3 -I /home/user/donnees/audit_licences/resume_par_dossier.py inventaire_fichiers.tsv resume_par_dossier.tsv
python3 -I /home/user/donnees/audit_licences/verifier_derivations.py /home/user/oedipamaas-donnees /home/user/donnees/ressources /home/user/donnees derivations.json
python3 -I /home/user/donnees/audit_licences/joconde_droits.py /home/user/donnees/ressources/joconde_vocabulaires joconde_droits.tsv
```

### 2.6 Ce qui reste non vérifié

- Texte intégral de VerbNet 3.x (résumé web seulement) ; texte des licences CC BY-SA 3.0 FR et LGPL-LR ; page officielle de WOLF (503) ; page Getty « data-services » (titre seul) ; licence affichée par `referentiels.culture.fr` / l'instance Opentheso d'Huma-Num (inaccessibles) ; licences individuelles des fichiers Wikimedia Commons ; version de la CC-BY-SA visée par les listes ; lien entre th290 et le thésaurus de 2014 ; statut « public » de la branche et contenu actuel du dépôt distant (non interrogé) ; originalité des textes du banc au-delà des échantillons comparés.
- Les autres branches du dépôt (`claude/*`, `main`) ne contiennent, par nom de fichier, que du code nommé `compiler_wordnet.py` et `roles_verbnet.py` ; je n'ai pas lu leur contenu.
