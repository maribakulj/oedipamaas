# Étude de licences et de pertinence avant intégration : O5, O6 et D7

> Rôle : `researcher` (études bibliographiques et analyses de ressources). Date : 15/12/2026.
> Décisions de la propriétaire visées : F-16 « O5 et O6 : étude de licences et de pertinence avant intégration » ; F-18 « D7 : étude des licences ».
>
> **Ce document n'est pas un avis juridique.** Il lit des textes de licence et des pages officielles, et en tire des interprétations
> d'ingénieur. Avant toute diffusion de K, de la table E3 ou des annotations, une relecture par un juriste (propriété intellectuelle,
> droit français et européen des bases de données et de l'exploration de textes et de données) est nécessaire. Les points où cette
> relecture est la plus utile sont dans la section 8.
>
> **Étiquettes.**
> - **[V]** : lu dans la source primaire citée (texte de licence, page officielle, article) pendant cette étude.
> - **[S]** : vu dans un résumé de moteur de recherche ou une source secondaire.
> - **[I]** : interprétation de l'auteur de l'étude, non établie par une source.
> - **[NV]** : non vérifié.
> - **[B]** : repris des documents du dépôt (bilan, études du 14/12), non revérifié ici.
> - **[L]** : mesuré localement (script et fichiers cités en section 9).
>
> Aucune ressource lourde n'a été téléchargée. Les seuls fichiers de données récupérés pèsent au total moins de 1,2 Mo
> (statistiques DBnary, fichier OMW `wn-wikt-fra.tab`, textes de licence, trois articles), chacun dans un dossier neuf sous
> `/home/user/donnees/ressources/` avec un `MANIFESTE.json` (section 9). Les requêtes web étaient formulées en termes généraux.

---

## 1. Synthèse

### 1.1 Table de synthèse

Les colonnes « MIT », « K dérivé » et « entraînement » donnent mon interprétation [I] à partir du texte de la licence [V] ; elles ne
valent pas avis juridique. « SA » désigne le partage à l'identique.

| Ressource | Licence et version (preuve) | MIT (code) | Redistribution de K dérivé | Annotations produites, usage pour entraîner | Pertinence (pivot, couverture fr, sélection) | Recommandation |
|---|---|---|---|---|---|---|
| **O5 : DBnary anglais** (dump 20261201) | CC BY-SA 4.0 d'après le site de DBnary [V] ; **CC BY 4.0** d'après les métadonnées Zenodo (deux versions relues) [V] : discordance ; extracteurs MIT [V]. Source : Wiktionnaire anglais, CC BY-SA 4.0 et GFDL [V] | oui : le code n'est pas une adaptation des données [I] | oui, en couche SA séparée, avec attribution [I] | les codes seuls : aucun contenu DBnary [I] ; les preuves qui citent des faits DBnary portent attribution et SA [I] | **modérée, conditionnelle** : 131 930 traductions en→fr rattachées à un sens du Wiktionnaire, non à un synset [L] ; ne corrige pas le pivot sans un alignement de sens (O3) qui n'existe pas | **Intégrable sous conditions** : couche SA, licence clarifiée par écrit, intégration après O4 et mesure d'un alignement |
| **O6a : WOLF** (OMW 1.4, déjà dans K) | CeCILL-C v1 [V] | oui, comme fichier séparé (art. 5.3.3) [V][I] | oui ; les modifications de WOLF restent sous CeCILL-C [V] | rien à signaler [I] | déjà mesurée : 49,5 % de couples faux seuls [B] | **Déjà intégré, conforme** sous les conditions de la CeCILL-C |
| **O6b : 30 autres wordnets d'OMW** (sans français) | 31 paquets dans `index.toml` : 11 CC BY, 8 de type Princeton, 7 CC BY-SA, 2 MIT, 1 Apache-2.0, 1 ODC-By, 1 CeCILL-C [V] ; « tous permettent la redistribution » [V] | oui | oui pour les 23 sans SA (notices) ; les 7 CC BY-SA en couche SA | idem | **faible et indirecte** : aucun n'est français ; ils ne serviraient qu'à voter par triangulation via les traductions DBnary fr→X (hypothèse [I], jamais mesurée) | **Licence : intégrable sous conditions. Pertinence : non démontrée. À ne pas intégrer maintenant** (mesure préalable de la triangulation) |
| **O6c : Wiktionnaire dans OMW** (`wns/wikt/wn-wikt-fra.tab`) | CC BY-SA 3.0 et GFDL [V] ; 27 150 lignes [L] | oui | couche SA | idem | **faible** : extraction automatique ancienne, même source que DBnary, même pivot | **À écarter** (redondant avec DBnary, sans maintenance) |
| **O6d : WoNeF** (absent d'OMW) | **trois énoncés discordants** [V] : CC BY-SA (TALN 2013), LGPL-LR (GWC 2014), CC BY-SA 3.0 FR (site actuel) | oui, quelle que soit la lecture [I] | **bloquée tant que la licence n'est pas confirmée** | idem | **élevée pour O7** : seule source française indépendante de WOLF, noms, verbes, adjectifs ; la version à haute précision est petite (15 625 couples, 93,3 %) | **Intégrable sous conditions** : usage interne et mesure d'abord ; diffusion après confirmation écrite des auteurs |
| **D7 : fastText** (vecteurs 157 langues, `cc.fr.300`, `cc.en.300`) | CC BY-SA 3.0 [V] ; code MIT [V] | oui pour le code ; la table dérivée est SA [I] | table de voisinage en couche SA ; BY-SA 3.0 admet une adaptation sous une version ultérieure [V] | idem ; provenance des corpus (Common Crawl, Wikipédia) non relevée en détail [I] | **inconnue** : gain de la famille « embeddings » à mesurer (X7.8, arrêt si ΔA@1 < 0,03) ; fichiers de 1,3 à 4,5 Go [V] | **Intégrable sous conditions, non prioritaire** : seulement si X7.3/X7.4 montrent un besoin ; sinon à écarter |
| **D7 : DBnary français** (déjà dans K) | CC BY-SA 4.0 [B][V] | idem O5 | idem O5 | idem O5 | mesurée : 81,6 % de couples faux quand DBnary est seul [B] | **Déjà intégré** ; couche SA à isoler |

### 1.2 Recommandations en une phrase par ressource

1. **O5** : intégrable sous conditions ; ne pas la lire en production avant d'avoir écrit un alignement sens DBnary vers synset et mesuré son gain sur l'échantillon qualifié.
2. **O6** : WOLF seul est français et déjà intégré ; les autres wordnets d'OMW n'apportent rien directement au français ; le fichier OMW issu du Wiktionnaire est à écarter. Le vrai candidat français « nouveau » est **WoNeF**, dont la licence est à clarifier.
3. **D7** : la table E3 elle-même (jugements par sens) ne dérive de rien si elle ne porte que des identifiants de synsets et des jugements ; elle dérive de DBnary dès qu'elle reprend des définitions DBnary. Elle peut être distribuée sans SA à condition de ne contenir aucun texte ni lien issu d'une ressource SA, ce qui est une règle de conception à décider (question Q3).

### 1.3 Les trois informations qui changent la décision

- **DBnary est annoncé sous deux licences différentes** par ses propres canaux : CC BY-SA 4.0 (pages du site) et CC BY 4.0 (Zenodo, deux versions relues). Le Wiktionnaire, source des données, est sous CC BY-SA : une extraction ne peut, à mon avis, être plus permissive que sa source [I]. Il faut traiter DBnary comme SA et demander confirmation à son auteur.
- **WoNeF** a trois énoncés de licence (section 5.3). Sa diffusion est bloquée tant qu'ils ne sont pas réconciliés.
- **Aucun des textes de licence lus n'interdit l'usage pour entraîner un modèle ni l'usage commercial** (pas de clause NC dans CC BY, CC BY-SA, CeCILL-C, MIT, Apache, ODC-By, ni dans les licences de type Princeton) [V pour les textes lus ; I pour la conclusion]. Seuls les modèles UDPipe (CC BY-NC-SA 4.0) et plusieurs jeux d'évaluation sont non commerciaux [B][V]. Le risque pour l'entraînement vient donc du partage à l'identique, qui peut s'étendre aux preuves et peut-être aux données dérivées, et des modèles NC (section 7).

---

## 2. Cadre commun

### 2.1 Ce que dit CC BY-SA 4.0 (texte officiel relu) [V]

Texte : <https://creativecommons.org/licenses/by-sa/4.0/legalcode>. Copie locale avec empreinte : `ressources/cc_by_sa_4_0_legalcode_20261215/`.

- **Octroi** (art. 2(a)(1)) : licence mondiale, gratuite, non exclusive et irrévocable pour reproduire et partager le matériel, et pour produire, reproduire et partager du matériel adapté. **Aucune clause d'usage non commercial** ni d'exclusion de l'apprentissage automatique.
- **Exceptions** (art. 2(a)(2)) : « lorsque des exceptions et limitations s'appliquent à votre usage, la licence ne s'applique pas et vous n'avez pas à respecter ses conditions ».
- **Attribution** (art. 3(a)) : conserver les mentions fournies par le concédant ; l'attribution peut se faire « de toute manière raisonnable », par exemple par un lien.
- **Partage à l'identique** (art. 3(b)) : si vous partagez du *Adapted Material* que vous produisez, la licence de l'adaptateur doit être une licence CC de mêmes éléments, de cette version ou d'une version ultérieure, ou une licence « BY-SA Compatible » ; on ne peut imposer de conditions supplémentaires ni de mesures techniques effectives.
- ***Adapted Material*** (art. 1) : matériel soumis au droit d'auteur « dérivé de ou fondé sur » le matériel concédé, dans lequel celui-ci est traduit, altéré, arrangé, transformé ou autrement modifié d'une manière qui exige l'autorisation du titulaire.
- **Droit sui generis des bases de données** (art. 4) : le droit d'extraire et de réutiliser une partie substantielle du contenu est octroyé ; mais « si vous incluez tout ou partie substantielle du contenu dans une base de données sur laquelle vous avez un droit sui generis, **cette base de données (non ses éléments individuels) est du matériel adapté** » pour l'application du partage à l'identique.

**Interprétation [I].** Deux niveaux se distinguent. (a) Les *éléments* (un couple lemme-traduction, une définition) sont des faits ou des textes courts ; la licence les atteint à travers le droit d'auteur éventuel et le droit sui generis. (b) La *base* K dérivée contient une partie substantielle de DBnary : d'après l'art. 4, la base K (pas chaque élément) est alors du matériel adapté et, partagée, doit être sous CC BY-SA. C'est le risque que `ETUDE_RESSOURCES_LEXICALES.md` § 6 note déjà (« imposer cette licence à K entier »). La parade du dépôt, une couche séparable, correspond à cette lecture.

### 2.2 Code MIT et données

Le dépôt applique déjà la règle « chaque extrait garde la licence de sa ressource » (`tests/donnees_ci/LICENCES.md`) [B]. Rien dans les textes lus ne fait d'un programme MIT qui *lit* un fichier de données une adaptation de ces données [I]. La contrainte porte sur le fichier de K compilé et sur les extraits distribués, pas sur le code. Condition pratique : un `NOTICES` (ou `SOURCES`) par version de K, déjà recommandé en `ETUDE_RESSOURCES_LEXICALES.md` § 6.3 [B].

### 2.3 Apprentissage automatique et partage à l'identique

- **Position de Creative Commons** [S : page « Using CC-Licensed Works for AI Training », <https://creativecommons.org/using-cc-licensed-works-for-ai-training-2/>, lue par résumé] : les licences CC ne s'appliquent que lorsque le droit d'auteur exige une permission ; si une exception ou limitation s'applique, les termes de la licence ne s'appliquent pas ; ces exceptions varient selon les juridictions. Pour CC BY-SA et CC BY-NC-SA, si des modèles ou des sorties fondés sur du contenu SA sont partagés publiquement, les développeurs devraient utiliser la licence de l'œuvre d'origine. Le guide pratique de CC dit lui-même qu'il suppose l'interprétation juridique la plus restrictive.
- **Analyse académique** [V pour le résumé exécutif : Szkalej et Senftleben, *Mapping the Impact of Share Alike/Copyleft Licensing on Machine Learning and Generative AI*, Institut de droit de l'information (IViR), Université d'Amsterdam, 12/06/2024, CC BY 4.0, copie locale `ressources/ivir_sharealike_ml_20261215/`] : le rapport conclut que les notions d'« adapted material » et de modification technique posent « des problèmes importants » pour appliquer le partage à l'identique aux modèles entraînés, aux jeux de données constitués et aux sorties ; en droit de l'UE, si les exceptions de fouille de textes et de données (directive 2019/790) l'emportent sur la licence, les développeurs sont libres d'employer le matériel CC pour l'entraînement.
- **Directive 2019/790, art. 4** [S : <https://www.legislation.gov.uk/eudr/2019/790/article/4>, résumé] : exception pour les reproductions et extractions d'œuvres accessibles licitement aux fins de fouille de textes et de données, avec possibilité de réserve de droits par les titulaires. L'art. 3 (organismes de recherche) et l'art. 7 (impossibilité de déroger à l'art. 3 par contrat), ainsi que la transposition française, **n'ont pas pu être relus** [NV] (EUR-Lex a refusé la requête).
- **Interprétation [I].** L'exception de fouille couvre, au mieux, les actes d'extraction faits pour entraîner un modèle. Elle ne couvre pas la *redistribution* d'une ressource dérivée (K, table E3, jeu d'annotations avec preuves). Pour K et les preuves, ce sont donc bien les conditions de la licence qui s'appliquent.

### 2.4 Les annotations produites

Une annotation Iconclass d'une description est une notation (Iconclass est sous CC0 [B]) rattachée à un texte. Elle ne reprend aucun contenu de DBnary, de WOLF ou de fastText [I]. En revanche, la **preuve vérifiable** qui l'accompagne cite des couples (lemme, synset), des définitions, des sources : ce sont des extraits de ressources, avec leurs licences [I]. Si le jeu d'annotations destiné à l'entraînement contient la preuve, il porte l'attribution de chaque ressource citée et, pour les extraits SA, le partage à l'identique de cette partie. Si le jeu ne contient que les codes et les textes sources, il en est libre, sous réserve des licences des textes (Joconde : Licence Ouverte 2.0 ; Chicago : CC BY 4.0 ; Cleveland : CC0 [B]).

---

## 3. O5 : DBnary, édition anglaise

### 3.1 Identité, version, format [V sauf mention]

- **Projet** : DBnary, extraction du Wiktionnaire en RDF (OntoLex), Gilles Sérasset, Université Grenoble Alpes (LIG, Getalp). Page : <https://kaiko.getalp.org/about-dbnary/>. Extracteurs : <https://github.com/serasset/dbnary>, licence MIT.
- **Cadence** : une extraction par dump du Wiktionnaire, deux fois par mois d'après Zenodo ; versions passées archivées avec DOI. Dernière archive Zenodo « toutes langues » vue : version 20260601 (publiée le 01/06/2026), DOI 10.5281/zenodo.21496349, 1,8 Go, édition anglaise 699 Mo ; les fichiers « latest » et les statistiques de cette étude portent sur le dump 20261201, plus récent que cette archive. Éditions : « 28 » sur le site, « 26 » sur la page Zenodo (écart sans conséquence).
- **Fichiers « latest »** (consultés le 15/12/2026) : `en_dbnary_ontolex.ttl.bz2` 213 Mo, `en_dbnary_enhancement.ttl.bz2` 11 Mo, `en_dbnary_lime.ttl.bz2` 7,1 Mo, `en_dbnary_morphology` 9,3 Mo, `en_dbnary_etymology` 121 Mo, `en_dbnary_exolex_ontolex` 353 Mo, `en_dbnary_exolex_lime` 36 Mo, `en_dbnary_statistics` 20 Ko ; fichiers datés du 14/12/2026. Pour K, seuls `ontolex`, `enhancement` et `lime` serviraient (environ 231 Mo compressés), comme pour le français aujourd'hui [I].
- **Citation** : Sérasset, *DBnary: Wiktionary as a Lemon-Based Multilingual Lexical Resource in RDF*, Semantic Web Journal, 2015 [S : page de la revue vue dans les résultats ; volume et pages non relevés, [NV]].

### 3.2 Chiffres de l'édition anglaise [L : `en_dbnary_statistics.ttl`, dump 20261201]

| Mesure | Anglais | Français (pour comparaison) |
|---|---|---|
| Entrées lexicales | 1 528 739 | 628 538 |
| Sens lexicaux | 1 281 590 | 711 878 |
| Traductions, toutes langues | 3 669 792 | 1 465 702 |
| Traductions vers (anglais→français) ou depuis le français (français→anglais) | **131 930** (en→fr) | **196 154** (fr→en) |
| Traductions avec glose textuelle | 3 555 983 | 268 554 |
| Traductions sans glose | 104 195 | 941 610 |
| Traductions avec numéro de sens | 9 | 8 073 |
| Alignement automatique traduction→sens (`dbnary_tversky`), F1 / précision / rappel | 0,776 / 0,763 / 0,789 (hasard : 0,163) | 0,833 / 0,821 / 0,845 (hasard : 0,297) |

Lecture [I] : l'édition anglaise rattache presque toutes ses traductions à un sens par une **glose textuelle** (97 % des traductions), alors que le Wiktionnaire français, qui sert à K aujourd'hui, en a surtout *sans* glose (941 610 sur 1 465 702). C'est un atout de l'édition anglaise pour un alignement sens à sens. Les valeurs de précision de l'alignement sont celles que DBnary publie dans son propre fichier de statistiques ; l'échantillon et le protocole d'évaluation ne sont pas dans ce fichier [NV]. Elles ne remplacent pas une mesure sur nos couples.

### 3.3 Licence

- **Site de DBnary** : « Data derived from Wiktionary under CC BY-SA 4.0 » (pages `about-dbnary` et page d'accueil) ; extracteurs « under MIT Licence » [V].
- **Zenodo** : le champ licence des deux enregistrements relus (version 20241201, DOI 10.5281/zenodo.17575105 ; version 20260601, DOI 10.5281/zenodo.21496349) affiche « Creative Commons Attribution 4.0 International », **sans partage à l'identique** [V].
- **Page du dépôt de code** : licence MIT pour le code ; aucun énoncé sur la licence des données [V].
- **Une recherche** a aussi fait ressortir un énoncé plus ancien du site (CC BY-SA 3.0) ; je ne l'ai pas retrouvé sur les pages relues : [S, ancien].
- **Source des données** : le Wiktionnaire. Conditions d'utilisation de la Fondation Wikimedia, version du 07/06/2023, art. 7.1 : les textes sont publiés sous CC BY-SA 4.0 **et** GFDL, le réutilisateur pouvant se conformer à l'une ou aux deux ; art. 7.7 : attribution par lien vers la page, vers une copie stable ou par liste d'auteurs [V : <https://foundation.wikimedia.org/wiki/Policy:Terms_of_Use>]. Une extraction du Wiktionnaire faite en 2013 est décrite par OMW comme « double licence CC BY-SA 3.0 Unported et GFDL » [V : `wns/wikt/LICENSE`].
- **Passage de 3.0 à 4.0** : le texte de CC BY-SA 3.0 Unported permet de redistribuer une adaptation sous « une version ultérieure de cette licence de mêmes éléments » (art. 4(b)(ii)) [V : `ressources/cc_by_sa_3_0_legalcode_20261215/`] ; l'affichage de CC BY-SA 4.0 par DBnary est donc cohérent avec une source en 3.0 [I].

**Conclusion licence [I].** Les données de DBnary dérivent d'un texte CC BY-SA ; une extraction ne peut pas faire disparaître le partage à l'identique de sa source. L'étiquette « CC BY 4.0 » de Zenodo est très probablement une simplification de métadonnées. Tant que l'auteur n'a pas confirmé, **traiter DBnary anglais comme CC BY-SA 4.0**, et lui écrire (question Q1).

### 3.4 Conditions et compatibilité

| Point | Constat |
|---|---|
| Attribution | oui : DBnary (Sérasset, UGA/LIG/Getalp, <https://kaiko.getalp.org/about-dbnary/>), le Wiktionnaire et ses contributeurs (renvoi à la page ou liste d'auteurs), version du dump, lien vers CC BY-SA 4.0 [V pour les exigences] |
| Partage à l'identique | oui pour toute adaptation partagée [V] ; K et la table dérivée en couche SA [I] |
| Non commercial | non [V] |
| Compatibilité avec le code MIT | oui, comme pour le français [I] |
| Redistribution de K dérivé | autorisée si la couche DBnary reste séparable et sous CC BY-SA 4.0, avec `NOTICES` [I] |
| Usage pour entraîner | non interdit par la licence [V] ; effet du SA sur les modèles : non tranché (section 2.3) |
| Maintenance | active (deux extractions par mois, 2 500 commits sur le dépôt de code) [V] |

### 3.5 Pertinence pour le problème mesuré

Rappel des mesures du dépôt [B] : 56,6 % des couples de K sont faux ; DBnary seul, 81,6 % ; WOLF seul, 49,5 % ; les deux, 28,3 % ; pour DBnary seul, de 36,6 % (pivot à un synset) à 91,4 % (quatre synsets ou plus) ; sur les 284 appuis DBnary faux d'un couple faux, 212 viennent du pivot ou de la casse, 72 de la traduction.

- **Pivot polysémique.** DBnary anglais donne un lien de *sens anglais du Wiktionnaire* vers un mot français. Ce sens n'est pas un synset WordNet [V : les statistiques ne parlent que de sens DBnary]. Pour que ce lien discrimine entre les synsets d'un pivot polysémique, il faut un **alignement sens DBnary anglais vers synset** (recouvrement de définitions, par exemple). Cet alignement est l'objet de O3 (« demande un alignement de sens déterministe qui n'existe pas encore » [B]). Sans lui, l'édition anglaise ne confirme qu'un couple de lemmes (lemme français, lemme anglais), donc ne corrige pas le défaut principal [I].
- **Ce qu'elle apporterait sans alignement [I].** Un vote de réciprocité : le couple (lemme français, lemme anglais) est-il attesté aussi dans le sens en→fr ? Les deux Wiktionnaires sont tenus par des communautés différentes, mais ne sont pas indépendants (même fondation, contenus recopiés possibles). **Non mesuré.**
- **Ce qu'elle apporterait avec un alignement [I].** Des définitions anglaises par sens, le même type de ressource que les gloses de WordNet : un recouvrement définition-glose dirait quels synsets du pivot sont compatibles avec la glose de la traduction. C'est la seule voie plausible vers la correction du pivot ; sa qualité est inconnue (le F1 de 0,776 de DBnary porte sur l'alignement traduction→sens, non sur sens→synset).
- **Couverture française.** 131 930 traductions en→fr contre 196 154 fr→en déjà lues : un apport de couples nouveaux est possible mais **non mesuré** ; il augmenterait aussi le nombre de couples faux de la strate « DBnary seul » si on les ajoute sans filtre [I].
- **Sélection des sens (chantier C).** Les définitions anglaises par sens servent aussi à Lesk (X7.4) pour l'anglais ; l'étude de sélection contextuelle compte déjà 710 965 sens français avec définition pour le français [B].

### 3.6 Risques

- Licence discordante (Q1).
- Alignement sens→synset inexistant : intégrer l'anglais sans lui ajoute du bruit [I].
- Taille (231 Mo compressés lus), volume en Prolog à estimer [NV].
- Dépendance à un seul mainteneur (UGA/Getalp) ; l'archive Zenodo en atténue le risque.
- Circularité avec le Wiktionnaire français déjà lu (mêmes contributeurs et recopies) [I].

### 3.7 Recommandation O5

**Intégrable sous conditions.** (1) Couche CC BY-SA 4.0 séparée, avec `NOTICES`, comme celle de DBnary français. (2) Confirmation écrite de la licence de DBnary (Zenodo contre site). (3) Pas de lecture en production avant : l'étude O4 (échantillon stratifié), puis un prototype d'alignement sens DBnary → synset mesuré contre les jugements P1/P2 déjà gelés. La licence ne bloque pas ; c'est la pertinence qui conditionne, et elle est aujourd'hui non démontrée. Arrêt proposé à décider par l'orchestrateur et la propriétaire (je ne fixe pas de seuil ici).

---

## 4. O6 : les wordnets d'Open Multilingual Wordnet

### 4.1 Ce qu'est OMW aujourd'hui [V]

- **Dépôt de données** : <https://github.com/omwn/omw-data> ; son `README` précise que les données brutes (`wns/`) sont celles d'OMW 1.2 avec de petites corrections, qu'elles s'accompagnent de données extraites automatiquement du Wiktionnaire et du CLDR pour plus de 150 langues, et qu'il faut citer Bond et Foster (2013) *et* chaque wordnet.
- **Texte d'`index.toml`** : « Please consult the LICENSE files included with the individual wordnets. Note that all permit redistribution. » Citation de référence : Bond et Paik (2012), *A survey of wordnets and their licenses*, GWC 2012 ; Bond et Foster (2013), *Linking and extending an open multilingual wordnet*, ACL 2013, p. 1352-1362.
- **Cygnet** (avril 2026) : reformulation expérimentale d'OMW (47 langues), Hall Maudslay et Bond, LREC 2026 : <https://aclanthology.org/2026.lrec-1.628/> [V pour le résumé]. Elle change le format ; je suppose que les licences restent celles des wordnets sources [I] ; la page de l'annonce renvoie à l'onglet « Wordnets » de <https://cygnet.maudslay.eu/> pour les licences, que je n'ai pas pu lire [NV]. Précédente étude du dépôt : OMW 2 « n'apporte aucune amélioration au français » [B].
- **Écart de dénombrement** : le bilan parle de « 29 wordnets OMW » [B] ; `index.toml` en liste **31 paquets** (hors variantes anglaises de WordNet et deux wordnets en « extras ») [L]. Je ne sais pas à quelle version d'OMW renvoie le chiffre du bilan [NV].

### 4.2 Les 31 paquets et leurs licences [V : `index.toml`, copie locale `ressources/omw_data_index_toml_20261215/`]

| Licence déclarée dans `index.toml` | Paquets |
|---|---|
| CC BY 3.0 (11) | albanais (Albanet), bulgare (BTB-WN), catalan, basque, galicien, espagnol (MCR), finnois (FinnWordNet), croate, italien (MultiWordNet), islandais, suédois (WordNet-SALDO) |
| Type Princeton, `LICENSE` du dossier (8) | chinois (COW), danois (DanNet), hébreu, japonais, norvégien nynorsk, norvégien bokmål, polonais (plWordNet), thaï |
| CC BY-SA (7) | arabe (3.0), lituanien (3.0), néerlandais (4.0), slovaque (3.0), slovène (3.0), portugais (version non indiquée), roumain (version non indiquée) |
| MIT (2) | indonésien, malais (Wordnet Bahasa) |
| Apache-2.0 (1) | grec |
| ODC-By (1) | ItalWordNet |
| **CeCILL-C v1 (1)** | **français : WOLF** |

Relu directement dans les fichiers `LICENSE` : le français (CeCILL-C), `wikt` (CC BY-SA 3.0 et GFDL), `cldr` (licence Unicode et licence WordNet), chinois COW et CWN, japonais, thaï, hébreu (licence de type Princeton : « any purpose and without fee or royalty », avis sur toutes les copies), polonais (licence plWordNet fondée sur celle de Princeton, avec un paragraphe « Commercial use »), danois (idem), norvégien (idem), MCR (**plusieurs licences ouvertes selon les modules**, « Make sure you are doing so under the terms stated in the license applying to each of the involved modules ») [V]. Les licences de l'islandais, du roumain et du portugais n'ont pas été relues dans leur fichier ; seule l'entrée d'`index.toml` fait foi [NV pour les fichiers].

**Interprétation [I].** Aucune licence de la liste n'est non commerciale. Les sept CC BY-SA forment la seule couche à partage à l'identique ; le néerlandais en 4.0 est de même version que DBnary, les quatre en 3.0 admettent l'adaptation sous une version ultérieure [V pour la règle 3.0]. Le « notice-on-every-copy » des licences de type Princeton est une obligation d'attribution à respecter par un fichier `NOTICES`.

### 4.3 Les « autres » wordnets français : il n'y en a pas dans OMW

`index.toml` ne contient **qu'un seul paquet français : WOLF** (`omw-fr`, CeCILL-C v1, citation Sagot et Fišer 2008, LREC) [V]. **WoNeF n'est pas dans OMW** [V par absence dans `index.toml` ; I pour la conclusion]. Le seul autre apport « français » d'OMW est le fichier extrait du Wiktionnaire (`wn-wikt-fra.tab`, 27 150 lignes [L], 849 205 octets) et un fichier CLDR de 18 Ko ; l'en-tête du premier dit : `# Wiktionary fra http://wiktionary.org/ CC BY-SA`. Ces fichiers sont des extractions automatiques de 2013 [I d'après la citation Bond et Foster 2013 de `wikt/citation.bib`, non de date explicite].

### 4.4 WOLF (déjà intégré)

- **Licence** : CeCILL-C v1 (texte : <http://www.cecill.info/licenses/Licence_CeCILL-C_V1-en.html>, copie locale `ressources/omw_fra_licence_cecill_c_20261215/`) [V].
- **Conditions lues** [V] : art. 5.3.3 : un *logiciel dérivé* (combinaison du logiciel avec un module lié) peut être distribué sous une autre licence si les mentions de droits sont reproduites ; si la création du dérivé a exigé la modification du code source, le *logiciel modifié* reste sous CeCILL-C, avec ses contributions identifiées et son code accessible. Art. 6.4 : ne pas retirer les mentions de propriété intellectuelle, indiquer l'usage du logiciel et sa soumission à la licence dans un texte aisément accessible. Aucune clause non commerciale ; le mot « commercial » n'apparaît que dans la clause de garantie.
- **Interprétation [I]** : une ressource de données n'est pas un « logiciel » au sens littéral de la CeCILL-C, mais l'usage du dépôt (`tests/donnees_ci/wolf/LICENCES.md`) est prudent : fichier séparé, modifications notées, licence jointe. Ce traitement convient pour K.
- **Version** : WOLF 1.0b4 est la dernière version annoncée ; aucune version postérieure n'a été trouvée [B] ; une recherche de nouvelle version (2024-2025) n'en a pas montré [S]. L'hébergement est historique.
- **Pertinence mesurée** [B] : 49,5 % de faux pour WOLF seul ; 34,7 % de sens parasites sur l'échantillon de l'étude lexicale ; les lacunes (absents, noms propres, expressions) sont des lacunes de la ressource.

### 4.5 Pertinence des wordnets non français d'OMW

- **Direct.** Aucun n'apporte un couple (lemme français, synset). **Couverture française nulle.**
- **Indirect, par triangulation [I, hypothèse non mesurée].** C'est la méthode même de WOLF (alignement de corpus parallèles désambiguïsé par les wordnets d'autres langues [B]). Variante possible : un lemme français a, dans DBnary français, des traductions vers d'autres langues (compte du dump 20261201 [L] : italien 90 464, allemand 86 147, portugais 43 325, russe 34 153, finnois 24 506, japonais 22 798, grec 16 686, turc 10 935, « autres » 940 529, dont l'espagnol, le catalan, le néerlandais, que le fichier de statistiques ne détaille pas). Si la traduction espagnole d'un lemme français appartient, dans le wordnet espagnol (MCR), à un des synsets du pivot anglais, ce synset est un candidat mieux soutenu. C'est une *corroboration par intersection de synsets* ; son gain, son bruit (les mêmes erreurs de pivot se reproduisent d'une langue à l'autre) et sa couverture sont inconnus.
- **Limite connue [B].** Les erreurs de WOLF, WoNeF, BabelNet et ConceptNet sont systématiques (polysémie du pivot) et se recopient d'une ressource à l'autre ; une triangulation par traduction partage ce défaut.
- **Coût** : chaque wordnet est un fichier `.tab` de quelques Mo (WOLF : 3,27 Mo [V]) ; ce n'est pas la taille qui coûte, mais l'écriture et la mesure du vote.

### 4.6 Recommandation O6

- **WOLF** : déjà intégré ; conforme sous les conditions de la CeCILL-C.
- **Wordnets non français** : *licence* : intégrable sous conditions (notices ; couche SA séparée pour les sept CC BY-SA) ; *pertinence* : non démontrée. **À ne pas intégrer maintenant.** Si la propriétaire veut tester la triangulation, se limiter d'abord à un sous-ensemble **sans partage à l'identique** (espagnol, catalan, italien, finnois, suédois : CC BY 3.0) pour que l'expérience ne crée pas de couche SA supplémentaire [I].
- **Fichier Wiktionnaire d'OMW** : à écarter (même source que DBnary, extraction ancienne, pas de définition ni de sens, SA).
- **OMW 2 / Cygnet** : même contenu pour le français ; aucun gain [B].

---

## 5. D7 : la table E3 dérivée (DBnary, fastText, WoNeF)

### 5.1 Ce que D7 demande

Le bilan (D-4) formule : « **D7.** Les licences d'une table E3 dérivée (DBnary, fastText, WoNeF) » ; la recommandation (F-18) est « une étude de licences ». La table E3 est une table de jugements sur des **sens** (« un emploi iconographique connu existe », « représentable, littéral et usuel », etc. : D1) ; elle est sans effet sur les conclusions (invariant I8) [B]. Les trois ressources nommées sont celles dont une table E3 *calculée* (D1 (d), D2, D3) pourrait dériver : les définitions DBnary pour un signal de recouvrement (Lesk, X7.4), les vecteurs fastText pour un signal par plongements (X7.8), WoNeF pour l'attestation française des couples (O7).

### 5.2 Qu'est-ce qui rend une table E3 « dérivée » [I]

| Contenu de la table E3 | Dérive de | Licence plausible |
|---|---|---|
| Jugements humains ou d'agents sur des sens, avec identifiant de synset et étiquette (oui, non, abstention) | rien de DBnary, fastText, WoNeF ; elle dérive de WordNet (identifiants) et des jugements | licence choisie par la propriétaire ; notice Princeton si des gloses WordNet sont jointes |
| Idem plus la définition ou le lemme de traduction DBnary montrés aux annotateurs | extrait de DBnary | la partie reprise est CC BY-SA 4.0 |
| Signal calculé par recouvrement de définitions DBnary | table dérivée de DBnary | couche CC BY-SA 4.0 [I] |
| Signal par voisinage de plongements fastText | table dérivée de vecteurs CC BY-SA 3.0 | couche CC BY-SA (3.0, ou 4.0 par « version ultérieure ») [I] |
| Attestation d'un couple par WoNeF | extrait de WoNeF | selon la licence confirmée (5.3) |

**Règle de conception à décider (Q3)** : une table E3 qui ne porte que des identifiants et des jugements, et dont les signaux dérivés vivent dans des couches séparées, peut rester libre de SA. C'est cohérent avec I8 (E3 n'est jamais une hypothèse ni une exclusion) [I].

### 5.3 WoNeF

- **Identité** [V] : Pradet, de Chalendar, Baguenier Desormeaux, *WoNeF, an improved, expanded and evaluated automatic French translation of WordNet*, GWC 2014 (<https://aclanthology.org/W14-0105.pdf>) ; version antérieure TALN 2013 : Pradet, Baguenier-Desormeaux, de Chalendar, Danlos, *WoNeF : amélioration, extension et évaluation d'une traduction française automatique de WordNet* (<https://aclanthology.org/F13-1006.pdf>).
- **Trois énoncés de licence, tous relus** :
  1. TALN 2013, conclusion : « WoNeF est disponible librement au format XML DEBVisDic sur http://wonef.fr/ sous la licence CC-BY-SA » (version non précisée) [V].
  2. GWC 2014, introduction et conclusion : « distributed under the LGPL-LR licence » et « freely available on http://wonef.fr/ under the LGPLLR licence » [V].
  3. Site actuel (`wonef.fr` renvoie par 301 vers <https://wonef.pradet.me/>) : « WoNeF is available under the CC-BY SA 3.0 FR license » ; trois versions ; fichier XML au format DEBVisDic ; aucune date de publication [V].
- **Lecture [I].** Deux énoncés sur trois disent CC BY-SA ; le plus récent des articles dit LGPL-LR ; le site est le plus récent des trois en date d'accès mais sans date de mise à jour. Rien n'indique une double licence. Les deux licences autorisent l'usage interne, l'usage commercial et la redistribution ; elles diffèrent par l'étendue du copyleft (SA sur toute adaptation partagée pour CC BY-SA ; copyleft faible, limité à la ressource modifiée, pour la famille LGPL, texte de la LGPL-LR non relu [NV]). Le texte légal de CC BY-SA 3.0 FR n'a pas été relu [NV].
- **Chiffres** [V : GWC 2014, tableau 3] : haute précision, 15 625 couples (littéral, synset), P 93,3 %, R 51,5 % ; haute F-mesure, 88 736 couples, P 68,9 %, R 73,0 %, F 70,9 % ; haute couverture, 109 447 couples, P 60,5 %, R 74,3 %. Parties du discours : noms, verbes, adjectifs, adverbes ; pour les verbes, les sélecteurs retenus sont « unicité et monosémie ». Évaluation sur un étalon de référence propre au projet.
- **Maintenance** : article de 2014 ; aucune version datée sur le site ; [NV] pour la suite. Le dépôt considère WoNeF « non maintenu depuis 2014 (non vérifié) » [B].
- **Pertinence.** Seule source française indépendante de WOLF pour corroborer un couple ; indépendance partielle (traduction automatique par dictionnaires bilingues, non par corpus alignés) [B]. Pour O7 (verbes et adjectifs, WOLF seul) c'est la seule piste identifiée. Limites : la version à haute précision est petite (15 625 couples), les autres versions sont plus bruitées que WOLF [B] ; WoNeF repose sur un pivot anglais, donc le même risque de polysémie ; elle n'a jamais été mesurée sur nos couples.
- **Recommandation.** **Intégrable sous conditions.** Pour *mesurer* (usage interne, développement), toute lecture de la licence convient [I]. Pour *distribuer* K ou la table E3 avec des extraits de WoNeF : écrire aux auteurs (question Q2) ; en attendant, ne pas incorporer WoNeF aux fichiers distribués ; la couche WoNeF, si elle existe, sera CC BY-SA ou LGPL-LR selon la réponse.

### 5.4 fastText

- **Identité** [V] : Grave, Bojanowski, Gupta, Joulin, Mikolov, *Learning Word Vectors for 157 Languages*, LREC 2018, arXiv:1802.06893 ; page <https://fasttext.cc/docs/en/crawl-vectors.html>.
- **Licence** [V] : « The word vectors are distributed under the Creative Commons Attribution-Share-Alike License 3.0. » (<https://creativecommons.org/licenses/by-sa/3.0/legalcode>). Code de fastText : MIT ; dépôt archivé (lecture seule) depuis le 19/03/2024 [V : <https://github.com/facebookresearch/fastText>]. La page des vecteurs ne donne pas de licence pour le code.
- **Entraînement** [V] : sur Common Crawl et Wikipédia ; CBOW avec poids de position, n-grammes de caractères de longueur 5, fenêtre 5, 10 négatifs ; dimension 300.
- **Taille** [V : en-têtes HTTP du 15/12/2026, rien n'a été téléchargé] : `cc.fr.300.vec.gz` 1 287 757 366 octets, `cc.fr.300.bin.gz` 4 496 886 212 octets, `cc.en.300.vec.gz` 1 325 960 915 octets.
- **Conditions [V pour le texte de la licence ; I pour l'application]** : attribution ; adaptation partagée sous BY-SA 3.0 ou version ultérieure de mêmes éléments (art. 4(b)) ; pas de NC.
- **Question de fond [I].** Une table de voisinage (« les n lemmes les plus proches de chaque sens, avec score ») est-elle une *adaptation* des vecteurs ? Le texte de licence ne le dit pas ; le rapport d'IViR juge la notion d'adaptation problématique pour des modèles et des jeux de données. Prudence : la traiter comme une adaptation SA. Les corpus d'entraînement (Common Crawl, texte web de droits variés) ne sont pas couverts par la licence des vecteurs, qui est celle du producteur [I] ; je n'ai pas relevé de déclaration de droits pour eux [NV].
- **Pertinence** [B] : l'étude de sélection note que Lesk avec plongements gagne 15 points sur Lesk étendu en anglais, mais avec une implémentation qui utilise aussi BabelNet ; en français, le seul chiffre trouvé concerne les verbes de FrenchSemEval (context2vec 0,43 contre 0,30 pour le premier sens). Le plan X7.8 s'arrête si ΔA@1 < 0,03 « ou sans la décision de licence Q6 ».
- **Recommandation.** **Intégrable sous conditions, non prioritaire.** La mesure préalable (X7.3, X7.4) dira si une seule politique de plongements est nécessaire. Si oui : la table dérivée forme une couche CC BY-SA séparée, la préparation (Python, numpy) reste hors moteur, la licence des vecteurs et la version sont inscrites au `NOTICES`. Alternative sans SA (à décider) : des plongements entraînés sur des corpus CC0/CC BY (libellés Iconclass, Wikidata) ; leur pertinence est probablement plus faible [I].

### 5.5 DBnary (français, déjà intégré)

Voir la section 3 pour la licence. Le dépôt a déjà isolé l'extrait de CI sous CC BY-SA 4.0 avec attribution et notice de modification (`tests/donnees_ci/dbnary/LICENCES.md`) [B]. La licence discordante (Zenodo) concerne aussi le français : question Q1.

### 5.6 Autres ressources mentionnées par l'étude de sélection contextuelle (§ 6)

Reprises pour que la propriétaire voie l'ensemble ; les cases [V] sont celles que j'ai relues aujourd'hui, les autres sont reprises de l'étude [B].

| Ressource | Licence | Statut de la vérification | Recommandation |
|---|---|---|---|
| WordNet 3.0 | licence de Princeton, notice sur toute copie | [B] | intégré |
| Open English WordNet | CC BY 4.0 | [B] | hors périmètre |
| WordNet Domains | CC BY 3.0 Unported [V : <https://nlplab.fbk.eu/tools-and-resources/lexical-resources-and-corpora/wordnet-domains>] ; version alignée sur WordNet 3.0, format et taille : non indiqués par la page [NV] | page lue ; absent de l'audit des licences [B] | intégrable (attribution) ; à ajouter à l'audit ; vérifier la version avant de s'y fier |
| UKB (PageRank personnalisé) | GPL v3 [V : <https://github.com/asoroa/ukb>] | lu ; version et date de dernière publication non visibles | **oracle externe seulement** ; ne rien copier dans un dépôt MIT ; réimplémentation indépendante en Prolog |
| UDPipe 1, modèles UD 2.5 | CC BY-NC-SA 4.0 [V : LINDAT, UD 2.5 Models for UDPipe, 2019-12-06, via résultat de recherche] ; DECISIONS D7 [B] | traitement NC confirmé ; la page LINDAT détaillée a répondu 503 | voir 7.3 ; hors périmètre de D7 mais lié à « usage pour entraîner » |
| UD French-GSD | CC BY-SA 4.0 depuis UD 2.5 (UD 2.19 : même licence) [S : <https://universaldependencies.org/treebanks/fr_gsd>] | secondaire | à confirmer dans le fichier `LICENSE` de la version utilisée |
| Stanza (modèles) | « Open Data Commons Attribution License v1.0 » selon la page de performance de Stanza ; « apache-2.0 » selon la fiche Hugging Face [S] : discordance | secondaire | à clarifier avant de fonder la V1 sur Stanza (voir 7.3) |
| VerbNet 3.3, FrameNet 1.7, Verb∋Net, FrenchSemEval, XL-WSD, SyntagNet, BabelNet | VerbNet : licence de l'Université du Colorado de type permissif [S] ; autres : voir l'étude de sélection | non revérifiées ; contradictions déjà relevées [B] | hors périmètre ; BabelNet exclu par défaut |
| Iconclass | CC0 1.0 [B] | | intégré |
| Corpus RKD, Wikidata, Joconde, cartels | ODC-By 1.0, CC0, Licence Ouverte 2.0, CC BY 4.0 / CC0 [B] | | selon Q7 de l'étude de sélection |

---

## 6. Pertinence : synthèse par rapport au problème mesuré

| Ressource | Pivot polysémique | Couverture française | Sélection des sens |
|---|---|---|---|
| DBnary anglais (O5) | **non sans alignement sens→synset** ; avec lui, potentiellement oui [I] | possible (131 930 couples en→fr), non mesurée | définitions anglaises par sens pour Lesk |
| Autres wordnets OMW (O6b) | possible par triangulation [I], non mesurée | aucune directement | nulle |
| Fichier Wiktionnaire d'OMW (O6c) | non | marginale, redondante | nulle |
| WoNeF (O6d, D7) | partage le même pivot ; indépendant de WOLF | oui, notamment verbes et adjectifs (O7), faible sur la version précise | non |
| fastText (D7) | non | n'ajoute aucun couple | signal éventuel (X7.8), gain non établi |

**Ce que ces ressources ne règlent pas [I].** Les erreurs de K viennent surtout d'« un autre sens du mot » (61 %) ou d'« un sens voisin » (28 %) [B], et la règle de pivot rattache un lemme français à tous les synsets de sa traduction anglaise. Les ressources étudiées ajoutent des *témoins de couples* ; seul un alignement de *sens* (O3) corrige le mécanisme. La recommandation du bilan « O4 puis O1, O2 comme variante mesurée ; O5/O6 seulement après O4 » reste cohérente avec cette lecture.

---

## 7. Risques

### 7.1 Licences

1. **Discordances** : DBnary (CC BY-SA 4.0 ou CC BY 4.0), WoNeF (trois énoncés), Stanza (ODC-By ou Apache), UD (changement de licence de GSD en 2.5), `index.toml` de deux wordnets sans version CC (portugais, roumain). Chacune a un test : confirmation écrite ou lecture du fichier de licence de la version utilisée.
2. **Contagion du partage à l'identique** : K compilé qui mêle une couche SA et des couches libres devient, d'après l'art. 4 de CC BY-SA 4.0, du matériel adapté si une partie substantielle de DBnary y entre [I]. Parade : couches séparables, un `NOTICES`, des fichiers de K distincts par licence.
3. **Preuves dans le jeu d'entraînement** : si les preuves vérifiables sont distribuées avec les annotations, elles portent des extraits de ressources SA ; si seuls les codes le sont, le problème disparaît [I].
4. **Modèles non commerciaux** : les modèles UDPipe 1 sont CC BY-NC-SA 4.0 [B][V]. Une V1 « utilisable pour entraîner un modèle », éventuellement commercial, qui lit les textes avec UDPipe 1, utilise un modèle NC : l'usage est discutable [I]. Le dépôt prévoit déjà de réentraîner sur GSD et EWT (CC BY-SA 4.0) ou de passer à Stanza [B] ; ce changement est sur le chemin critique de la V1, indépendamment de O5/O6.
5. **Cadre juridique non relu** : directive 2019/790 art. 3 et 7, transposition française, droit sui generis des bases de données (protection de DBnary et de K), texte de la LGPL-LR, texte de CC BY-SA 3.0 FR [NV].

### 7.2 Techniques et de maintenance

- WOLF et WoNeF ne sont plus maintenus (aucune version depuis 1.0b4 et 2014) [B] ; leurs erreurs sont systématiques et se recopient [B].
- DBnary est actif, mais ses données changent à chaque dump : il faut un extrait daté, gelé, avec empreinte (comme le fait le dépôt) [B].
- OMW est un agrégat hétérogène ; les identifiants de synsets sont ceux de WordNet 3.0 pour WOLF ; les autres paquets sont aussi alignés sur 3.0 (`requires = omw-en 2.0` dans `index.toml`) [V].

### 7.3 Un point annexe, mais qui touche « usage pour entraîner »

La question que pose F-18 sur l'usage des annotations pour l'entraînement ne se limite pas aux ressources lexicales : **la chaîne d'analyse** (modèles UDPipe, modèles Stanza) fixe elle aussi des conditions. Le résultat d'une analyse (CoNLL-U) n'est pas, en soi, du matériel adapté du modèle [I], mais l'exécution d'un modèle NC pour produire un jeu destiné à un usage commercial pose la question de l'usage « principalement tourné vers un avantage commercial » ; je n'ai pas relu la définition de « NonCommercial » de CC BY-NC-SA 4.0 dans cette étude [NV]. À soumettre au juriste.

---

## 8. Questions qui reviennent à la propriétaire

**Q1. DBnary : quelle licence appliquer, et qui contacte l'auteur ?**
Options : (a) traiter DBnary comme CC BY-SA 4.0, couche SA séparée, et demander confirmation à l'auteur (recommandé) ; (b) se fonder sur Zenodo (CC BY 4.0) : non recommandé, car la source du Wiktionnaire est SA ; (c) renoncer aux ressources SA.

**Q2. WoNeF : écrire aux auteurs ?** Options : (a) oui, demander la licence applicable à chaque version (haute précision, haute F-mesure, haute couverture) et si CC BY-SA 3.0 FR et LGPL-LR sont offertes en double licence ; (b) l'utiliser seulement en interne pour mesurer l'apport à O7, sans diffusion ; (c) l'écarter. Recommandation : (b) puis (a) si l'apport est établi.

**Q3. La table E3 et les annotations : quelle séparation ?** Options : (a) la table E3 ne contient que des identifiants et des jugements, les signaux calculés (recouvrement DBnary, plongements) sont des couches séparées et facultatives ; (b) une seule table, tout sous CC BY-SA ; (c) pas de signal calculé issu d'une ressource SA. Corollaire : le **jeu d'annotations destiné à l'entraînement** comprend-il les preuves ? Options : (a) codes et textes seuls ; (b) preuves incluses, avec `NOTICES` et couche SA identifiée ; (c) deux versions du jeu.

**Q4. Position sur le partage à l'identique.** Les couches SA (DBnary, éventuellement fastText, WoNeF si CC BY-SA, sept wordnets OMW) sont-elles acceptées dans la distribution de K, séparées de la couche libre ? Options : (a) oui, avec `NOTICES` ; (b) non : seulement des ressources sans SA ; (c) oui pour DBnary seul. Cette question est celle de la Q6 de l'étude de sélection, étendue à O5 et O6.

**Q5. Relecture juridique.** Faut-il commander une relecture par un juriste avant la V1 (points de la section 7.1.5 et 7.3) ? Sans elle, ce rapport ne permet pas d'affirmer que les annotations sont libres de contraintes pour l'entraînement.

**Q6. O5 : seuil de gain avant intégration.** Quel gain mesuré (par exemple en part de couples faux de la strate « DBnary seul ») justifie la couche SA supplémentaire de l'édition anglaise ? Je ne fixe pas de seuil.

**Q7. O6 : tester la triangulation par wordnets étrangers ?** Option : une expérience limitée à un sous-ensemble sans SA (espagnol, catalan, italien, finnois, suédois), seulement après O4. Ou : renoncer.

**Q8. fastText.** Options : (a) renoncer à X7.8 ; (b) l'exécuter avec fastText, la table en couche CC BY-SA ; (c) des plongements entraînés sur des corpus sans SA.

**Q9. Chaîne d'analyse de la V1.** UDPipe 1 (NC) est-il exclu de la V1 diffusée, au profit de Stanza (après clarification de la licence de ses modèles) ou de modèles UDPipe réentraînés sur GSD et EWT ? (Décision D7 de `DECISIONS.md`, option A, avec « faire confirmer la lecture des licences avant toute diffusion » [B].)

---

## 9. Méthode, reproductibilité et limites

### 9.1 Ce qui a été fait

1. Lecture de `BILAN_NOYAU_0_4.md` (branche `origin/claude/n04-docs`, sections D-4, D-ter, F-16, F-18), de `ETUDE_SELECTION_CONTEXTUELLE.md` (§ 6 et § 7), de `ETUDE_RESSOURCES_LEXICALES.md` (§ 3, § 4, § 6), de `docs/INSTALLATION.md`, de `DECISIONS.md` (D7 sur UDPipe), de `tests/donnees_ci/LICENCES.md` et des `LICENCES.md` de `dbnary/`, `wolf/`, `wordnet/`.
2. Lecture des pages officielles (sites, dépôts, enregistrements Zenodo) et des textes de licence (CC BY-SA 4.0 et 3.0, CeCILL-C v1, conditions d'utilisation de Wikimedia, fichiers `LICENSE` d'OMW).
3. Récupération de petits fichiers (aucun téléchargement lourd), chacun dans un dossier neuf sous `/home/user/donnees/ressources/` avec `MANIFESTE.json` (URL, date, SHA-256, taille) :
   - `dbnary_statistiques_en_fr_20261214/` : `en_dbnary_statistics.ttl.bz2` (20 830 octets, SHA-256 `9eea92a0…0f00f`), `fr_dbnary_statistics.ttl.bz2` (1 437 octets, `582bafc4…a2c2e`) et leurs versions décompressées ;
   - `omw_wikt_cldr_fra_20261215/` : `wn-wikt-fra.tab` (849 205 octets, `c49931c4…bdb`), `LICENSE`, `citation.bib` ;
   - `omw_data_index_toml_20261215/`, `omw_fra_licence_cecill_c_20261215/`, `cc_by_sa_4_0_legalcode_20261215/`, `cc_by_sa_3_0_legalcode_20261215/`, `wonef_gwc2014_20261215/`, `wonef_taln2013_20261215/`, `ivir_sharealike_ml_20261215/`.
   Les fichiers ont été traités comme données non fiables : lus en texte, jamais exécutés ; les scripts Python tournent avec `python3 -I`, hors des dossiers de données.
4. Script de dénombrement (en ligne, non conservé comme fichier) : lecture de `index.toml` avec `tomllib` (31 paquets, regroupement par licence) ; lecture des observations RDF de `*_dbnary_statistics.ttl` par expressions régulières (comptes de la section 3.2). Script des manifestes : `/home/user/donnees/etudes/licences_o5_o6_d7/outils/manifestes.py`.
5. En-têtes HTTP seuls (pas de corps) pour les tailles de fastText.

### 9.2 Dossier d'étude

`/home/user/donnees/etudes/licences_o5_o6_d7/` : ce rapport et `outils/manifestes.py`. Aucun fichier du dépôt n'a été modifié ; aucune référence scellée n'a été ouverte.

### 9.3 Limites

- Ce n'est pas un avis juridique. Les colonnes « MIT », « K dérivé » et « entraînement » sont des interprétations.
- Plusieurs pages ont été lues par un modèle de résumé (WebFetch) ou par résultats de recherche : les citations entre guillemets viennent soit du texte des fichiers lus directement (licences CC, CeCILL-C, articles WoNeF extraits avec `pdftotext`, `LICENSE` d'OMW, `index.toml`), soit d'un résumé de page ; les premières sont marquées [V] avec leur fichier local, les secondes sont signalées [S] quand le résumé est la seule source.
- Les chiffres de DBnary sont ceux du fichier de statistiques du dump 20261201 ; ils n'ont pas été recalculés sur les données complètes.
- Non relus : le texte de la LGPL-LR, CC BY-SA 3.0 FR, la directive 2019/790 (art. 3, 7), la transposition française, la définition de « NonCommercial » de CC, les licences complètes de VerbNet 3.3, FrameNet 1.7, Verb∋Net, MCR (par module), les licences de l'islandais, du roumain et du portugais dans leur fichier, les conditions du Common Crawl, l'onglet « Wordnets » de Cygnet.
- Aucun chiffre de pertinence nouveau n'a été mesuré sur K ; ceux de la section 6 sont des lectures des mesures P1 du bilan [B].

---

## 10. Références

Toutes consultées le 15/12/2026 ; [V], [S] comme défini plus haut.

**Licences**
- CC BY-SA 4.0, texte : <https://creativecommons.org/licenses/by-sa/4.0/legalcode> [V].
- CC BY-SA 3.0 Unported, texte : <https://creativecommons.org/licenses/by-sa/3.0/legalcode> [V].
- CeCILL-C v1 : <http://www.cecill.info/licenses/Licence_CeCILL-C_V1-en.html> ; copie lue : <https://raw.githubusercontent.com/omwn/omw-data/main/wns/fra/LICENSE> [V].
- Conditions d'utilisation de la Fondation Wikimedia (7 juin 2023) : <https://foundation.wikimedia.org/wiki/Policy:Terms_of_Use> [V].
- Licence de WordNet 3.0 : <https://wordnet.princeton.edu/license-and-commercial-use> [B ; adresse indiquée par `index.toml`].
- CC, « Using CC-Licensed Works for AI Training » : <https://creativecommons.org/using-cc-licensed-works-for-ai-training-2/> [S].
- Szkalej, K., Senftleben, M., *Mapping the Impact of Share Alike/Copyleft Licensing on Machine Learning and Generative AI*, IViR, Université d'Amsterdam, 12/06/2024 : <https://ivir.nl/publicaties/download/Share-Alike-and-ML.pdf> [V pour le résumé exécutif].
- Directive (UE) 2019/790, art. 4 : <https://www.legislation.gov.uk/eudr/2019/790/article/4> [S].

**DBnary**
- Page du projet : <https://kaiko.getalp.org/about-dbnary/> ; fichiers : <https://kaiko.getalp.org/static/ontolex/latest/> ; dépôt de code : <https://github.com/serasset/dbnary> [V].
- Zenodo : <https://zenodo.org/records/21496349> (version 20260601, DOI 10.5281/zenodo.21496349) ; <https://zenodo.org/records/17575105> (version 20241201, DOI 10.5281/zenodo.17575105) [V].
- Sérasset, G., « DBnary: Wiktionary as a Lemon-Based Multilingual Lexical Resource in RDF », *Semantic Web Journal*, 2015 : <https://content.iospress.com/articles/semantic-web/sw147> [S, détails bibliographiques non vérifiés].

**OMW, WOLF, WoNeF**
- Bond, F., Foster, R., « Linking and extending an open multilingual wordnet », ACL 2013, p. 1352-1362 : <https://aclanthology.org/P13-1133/> [citation relue dans `index.toml`].
- Bond, F., Paik, K., « A survey of wordnets and their licenses », GWC 2012, p. 64-71 [citation relue dans `index.toml`].
- Sagot, B., Fišer, D., « Building a free French wordnet from multilingual resources », LREC 2008 [citation relue dans `index.toml`].
- Dépôt omw-data : <https://github.com/omwn/omw-data> ; `index.toml` : <https://raw.githubusercontent.com/omwn/omw-data/main/index.toml> [V].
- Hall Maudslay, R., Bond, F., « Cygnet: Refactoring the Open Multilingual Wordnet », LREC 2026 : <https://aclanthology.org/2026.lrec-1.628/> [V pour le résumé].
- Pradet, Q., de Chalendar, G., Baguenier Desormeaux, J., « WoNeF, an improved, expanded and evaluated automatic French translation of WordNet », GWC 2014 : <https://aclanthology.org/W14-0105.pdf> [V].
- Pradet, Q., Baguenier-Desormeaux, J., de Chalendar, G., Danlos, L., « WoNeF : amélioration, extension et évaluation d'une traduction française automatique de WordNet », TALN 2013 : <https://aclanthology.org/F13-1006.pdf> [V].
- Site de WoNeF : <https://wonef.fr/> (redirige vers <https://wonef.pradet.me/>) [V].

**fastText**
- Grave, E., Bojanowski, P., Gupta, P., Joulin, A., Mikolov, T., « Learning Word Vectors for 157 Languages », LREC 2018, arXiv:1802.06893 ; page : <https://fasttext.cc/docs/en/crawl-vectors.html> ; dépôt : <https://github.com/facebookresearch/fastText> [V].

**Autres**
- WordNet Domains, FBK : <https://nlplab.fbk.eu/tools-and-resources/lexical-resources-and-corpora/wordnet-domains> [V].
- UKB : <https://github.com/asoroa/ukb> [V].
- UDPipe 1 (modèles UD 2.5) : <https://ufal.mff.cuni.cz/node/1802> ; <https://lindat.mff.cuni.cz/repository/items/41f05304-629f-4313-b9cf-9eeb0a2ca7c6> [S].
- UD French-GSD : <https://universaldependencies.org/treebanks/fr_gsd> [S].
- Stanza, performance et licence des paquets de langue : <https://stanfordnlp.github.io/stanza/performance> ; <https://huggingface.co/stanfordnlp/stanza-fr/blob/main/README.md> [S].
