# Ovide, Métamorphoses : éditions du domaine public, preuves de licence

Sections 1 à 5 : latin et anglais. Section 6 : français (ajoutée après la décision sur la version Nisard).

Date de consultation de toutes les sources en ligne : 22/12/2026. Copies des pages citées dans `brut/`.
Statut examiné pour les États-Unis et pour la règle « vie de l'auteur + 70 ans » (France, UE). Aucun autre pays
n'a été examiné. Ceci n'est pas un avis juridique.

## 1. Latin retenu : Hugo Magnus, Berlin, Weidmann, 1914

- Page de titre lue sur le scan (`brut/pages_magnus/mag_4.jpg`) : « P. OVIDI NASONIS METAMORPHOSEON LIBRI XV […] RECENSVIT
  APPARATV CRITICO INSTRVXIT HVGO MAGNVS […] BEROLINI APVD WEIDMANNOS MDCCCCXIV ».
- Scan : https://archive.org/details/metamorphoseonli00oviduoft (University of Toronto, Robarts ; non Google).
- Ce que dit le diffuseur (`brut/meta_metamorphoseonli00oviduoft.json`) : `possible-copyright-status: NOT_IN_COPYRIGHT`,
  `copyright-region: US`, `copyright-evidence: « […] no visible notice of copyright and date found; stated date is 1914;
  not published by the US government; Have not checked for notice of renewal in the Copyright renewal records. »`.
- Éditeur : Hugo Magnus, 1851-1924 (notice du même fichier). Mort depuis plus de 70 ans.
- États-Unis, œuvres publiées avant 1931 : domaine public d'après le tableau de durée reproduit par
  https://guides.library.cornell.edu/copyright/publicdomain (la ligne des œuvres étrangères renvoie à un cas
  particulier, non examiné).
- Transcription : établie ici. Point de départ : OCR automatique du scan (`_djvu.xml`) ; les 49 pages de vers des huit
  épisodes ont ensuite été lues en image par un seul lecteur et corrigées (`scripts/corrections_lat.tsv`). Le texte
  Perseus (Magnus 1892) a servi de repère pour localiser les vers et de contrôle des différences ; chaque leçon retenue
  est celle de l'image de 1914. Aucun droit n'est revendiqué sur cette transcription.
- Non repris : apparat critique, manchettes, titres courants.
- Non vérifié : les conditions d'utilisation générales d'Internet Archive (la page `about/terms` n'a rendu que son
  titre). Elles peuvent viser l'accès au service ; le statut déclaré de l'ouvrage est celui cité ci-dessus.

## 2. Anglais retenu : Henry T. Riley (1851 ; réimpressions 1893 et 1899), transcription Project Gutenberg 21765 et 26073

- Traducteur : « Henry Thomas Riley (1816-1878) […] originally published in 1851 as part of Bohn's Classical Library »
  (note du transcripteur, fin de `brut/pg21765.txt`). Livres I-VII : base McKay 1899 vérifiée contre Bell 1893 ;
  livres VIII-XV : Bell 1893 seul.
- Fiches https://www.gutenberg.org/ebooks/21765 et /26073 : « Copyright: Public domain in the USA ».
- En-tête des fichiers : « This eBook is for the use of anyone anywhere in the United States and most other parts of the
  world at no cost and with almost no restrictions whatsoever. […] If you are not located in the United States, you will
  have to check the laws of the country where you are located. »
- Licence jointe : « Creating the works from print editions not protected by U.S. copyright law means that no one owns a
  United States copyright in these works ».
- Condition (§ 1.C) : « we do not claim a right to prevent you from copying, distributing, performing, displaying or
  creating derivative works based on the work as long as all references to Project Gutenberg are removed. »
- Application : les fichiers de `SOURCES/` ne contiennent aucune mention de la marque. La provenance figure dans
  `SOURCES.tsv`, ce fichier et `brut/`. Pour redistribuer les seuls passages hors licence du diffuseur, ne pas y
  rajouter la marque. `brut/pg*.txt` sont les fichiers intacts, licence comprise.

## 3. Candidats écartés

### Latin

| Candidat | Constat | Décision |
|---|---|---|
| Perseus (Magnus 1892) | CC BY-SA 3.0 US selon la page, autre mention dans l'en-tête TEI (voir E3/SOURCES.tsv) | écarté (décision de remplacement) |
| Wikisource latine | licence du site : CC BY-SA 4.0 (`brut/lawikisource_rights.json`) | écartée ; édition source non examinée |
| The Latin Library (`ovid.met1.shtml`) | la page de crédits ne cite aucune édition pour les Métamorphoses ; « not intended for research purposes […] for personal or educational use » (`brut/tll_about.html`, `tll_cred.html`) | écartée |
| F. J. Miller, Loeb, 1916 (scan BYU `metamorphoses01ovid`) | publié en 1916, donc domaine public aux É.-U. d'après la même règle ; aucun champ de droits sur le scan ; texte « based on that of Ehwald, published by Messrs. Weidmann […] who have generously given permission to use it » (introduction) | second choix, non retenu : pas de déclaration du diffuseur ; dates d'Ehwald non vérifiées ; second volume non examiné |
| Project Gutenberg | aucune édition latine des Métamorphoses trouvée au catalogue (recherches « l.la ovid », « a.ovid ») | rien à retenir |

### Anglais

| Candidat | Constat | Décision |
|---|---|---|
| J. J. Howard, vers blancs, Londres, 1807 (Gutenberg 28621) | domaine public aux É.-U. (même en-tête) ; vers blancs ; pas de bornes en vers latins par fable | second choix : calage sur le contenu plus difficile |
| Garth, Dryden et al., 1717 (MIT Classics) | la page porte « © 1994-2009 » pour le site ; adaptation en vers | écarté |
| Brookes More 1922 (Perseus) | CC BY-SA et mention contradictoire | écarté (décision de remplacement) |
| F. J. Miller, prose, 1916 | mêmes réserves que ci-dessus ; OCR à corriger entièrement | non retenu |

## 4. Règles de bornes et écarts

- Latin : mêmes livres et numéros de vers que `E3/SOURCES.tsv`, lus sur la marge de l'édition de 1914.
- **97CC6 (I, 583-667)** : l'ancien passage Perseus était décalé d'un vers (numérotation du fichier). Le nouveau
  commence à « Inachus unus abest » (absent de l'ancien) et s'arrête à « speculatur in omnes » ; l'ancien ajoutait
  « Nec superum rector mala tanta Phoronidos ultra » (668).
- **97C1 (III, 138-252)** : le fichier Perseus n'a pas les vers 251-252 (« nec nisi finita […] satiata Dianae ») ;
  l'ancien passage débordait donc de deux vers sur Sémélé (« Rumor in ambiguo est […] » et le suivant).
- VIII 286 : vers mis entre crochets par Magnus, conservé avec ses crochets. XIV 671, 705, 739 : obèles † conservés.
  Livres X et XIV : guillemets „ “ de l'édition. « Naïdes » garde son tréma.
- Différences de leçons avec l'ancien texte (hors ponctuation, casse, u/v et assimilations courantes) :
  `VARIANTES_LAT.tsv` (46 vers), dont des différences de sens possibles.
- Anglais (prose) : phrases entières, depuis celle qui traduit le premier vers jusqu'à celle qui traduit le dernier,
  fables consécutives comprises. Pour 92B423, la phrase « I will relate the loves of the Sun » (vers 170) est exclue.
  Début et fin de chaque passage : `CONTROLES.tsv`. Le calage est
  fait à la main sur le contenu, par un seul lecteur. L'ancien passage anglais (More) débordait les bornes ; le nouveau
  les suit à la phrase près, donc certains volumes baissent (97CC6, 94P21).
- Riley glose et ajoute des mots (marqués d'accolades à l'impression, accolades retirées ici). Des faits tirés de cette
  version peuvent porter sur des ajouts du traducteur.

## 5. Point signalé, hors périmètre

La version française (Nisard, Wikisource) n'est pas concernée par la décision. Sa transcription est déclarée
CC BY-SA 4.0 dans `E3/SOURCES.tsv` : le critère appliqué ici au latin et à l'anglais l'écarterait.

Suite donnée : la version française est retranscrite depuis un scan (section 6).

## 6. Français retenu : collection Nisard, Paris, 1850, retranscrit depuis un scan

Date de consultation : 22/12/2026. Ceci n'est pas un avis juridique.

### Édition et scan

- Page de titre lue sur le scan (`brut/pages_nisard/nis_010_titre.jpg`) : « OVIDE, Œuvres complètes avec la traduction en
  français, publiées sous la direction de M. Nisard […] Paris, J. J. Dubochet, Le Chevalier et Comp., éditeurs […]
  Garnier frères, libraires […] 1850 ». Verso du faux titre : typographie de Firmin Didot frères.
- Scan : https://archive.org/details/oeuvrescomplte00ovid (exemplaire de l'Université d'Ottawa, numérisé à Toronto en
  2011 ; non Google ; 300 ppp).
- Traducteurs des Métamorphoses, lus dans la table (`brut/pages_nisard/nis_012_table.jpg`) : « traduction nouvelle par
  MM. Louis Puget, Th. Guiard, Chevriau et Fouquier ». La table ne dit pas qui a traduit quel livre.

### Droits

- La notice de l'item (`brut/meta_oeuvrescomplte00ovid.json`) n'a **aucun champ de droits**. La déclaration est au niveau
  de la collection « University of Ottawa » à laquelle il appartient (`brut/meta_collection_universityofottawa.json`,
  https://archive.org/details/universityofottawa) : « No restrictions beyond the underlying work's copyright status.
  Work likely in the public domain in Canada, however the University of Ottawa does not represent or guarantee this to
  be the case. Check each book for details. » La notice de cette collection porte `hidden: true`.
- Recoupement, même édition : HathiTrust donne `rightsCode: pd` (« Full view ») pour mdp.39015010347287 et
  nyp.33433074383153 (`brut/hathitrust_oclc23397329.json`, notice datée de 1850) ; Internet Archive donne
  `possible-copyright-status: NOT_IN_COPYRIGHT` (US) pour un tirage de 1876 des mêmes compositions
  (`brut/meta_ovideoeuvrescom00nasogoog.json`). Les images de ces copies ne sont pas la source du texte.
- Œuvre, États-Unis : publiée en 1850, donc avant 1931 : domaine public.
- Œuvre, règle « vie + 70 ans » (France, UE) : Théodore Guiard, 1814-1855 (https://www.idref.fr/034353429). D. Nisard,
  1806-1888 (notice MARC du scan). Pour Puget, Chevriau et Fouquier, **aucune date de décès établie** : IdRef a un
  « Chevriau (traducteur) » sans date (https://www.idref.fr/237077213) ; son « Puget, Louis (17..-18..) » est un officier
  de santé, homonymie non levée ; aucun des Fouquier listés n'est identifié comme le traducteur. Conclusion par
  déduction, non par document : un traducteur actif en 1850 n'a pas pu mourir en 1956 ou après, donc le délai de
  70 ans est écoulé.
- Transcription : établie ici à partir de l'OCR automatique du scan (`brut/nisard_djvu.xml`), puis des images des
  25 pages (`brut/pages_nisard/`), lues par un seul lecteur. Aucun droit n'est revendiqué.
- La transcription Wikisource (CC BY-SA 4.0) a servi à repérer les pages, à vérifier les bornes et à lister les
  différences ; chaque leçon retenue a été tranchée sur l'image. Elle n'est recopiée dans aucun passage. Le lecteur en
  avait vu des extraits (début et fin des passages) : la lecture n'est pas aveugle. Les leçons de Wikisource
  figurent, à titre de citation brève, dans `VARIANTES_FR.tsv`.
- La page Wikisource du fichier djvu de cette édition cite ce même scan comme source. Il n'est pas vérifié que les
  passages Wikisource en dérivent : la concordance des deux textes n'est donc pas une preuve indépendante.
- Non vérifié : les conditions générales d'Internet Archive ; l'année de la première parution de cette traduction
  (une notice de bibliothèque indique 1838).

### Candidats non retenus

| Candidat | Constat | Décision |
|---|---|---|
| Wikisource (transcription actuelle) | CC BY-SA 4.0 | remplacée (décision) |
| `ovideoeuvrescom00nasogoog` (Google, exemplaire d'Oxford) | titre daté 1876 (la notice dit 1850) ; `NOT_IN_COPYRIGHT` (US) ; page de garde : Google demande un usage non commercial des fichiers et le maintien du filigrane | témoin seulement (une page, pour les lettres cachées) |
| HathiTrust (deux exemplaires `pd`, numérisés par Google) | droits clairs ; images non récupérées | non nécessaire |
| Gallica | la BnF annonce une réutilisation non commerciale libre avec la mention « Source gallica.bnf.fr / BnF » et une licence payante pour l'usage commercial. **Lu seulement dans un résumé de recherche** (page https://gallica.bnf.fr/accueil/fr/html/conditions-dutilisation-de-gallica refusée, HTTP 403). Présence de cette édition non cherchée | non retenu : une source sans ces conditions existe |

### Règles d'établissement et limites

- Bornes : celles de la transcription remplacée (`E3/SOURCES.tsv`), à la phrase près. Les indices [paragraphe.phrase]
  ne sont pas reproduits ; un paragraphe de l'édition par ligne.
- Retirés : titres courants, appels de note, numéros romains de section, latin du bas de page, notes.
- Conservé : les graphies de l'édition (« cortége », « accens », « siége », « A » sans accent).
- Coquilles et lettres abîmées corrigées, et les 31 débuts de ligne cachés par la reliure à la page 323 (feuille 350,
  épisode 94P21) : `CORRECTIONS_IMPRESSION_FR.tsv`. Ces 31 débuts sont rétablis d'après le contexte (le tirage de 1876
  est coupé au même endroit).
- Différences avec Wikisource : `VARIANTES_FR.tsv`, 28 différences de mots ou de casse et graphie, 10 de ponctuation
  (8 lieux). La seule qui change le sens d'une phrase : page 321, « la Gorgone à la tête hérissée de serpents »
  (Wikisource : « à ta tête »).
- Mesure : 1151 lignes imprimées ; 688 diffèrent de l'OCR automatique après normalisation.
- Reproduction : `scripts/build_fr.py` avec `scripts/corrections_fr.tsv` (commande en tête du script).
- Aucune relecture indépendante de cette transcription à ce jour.
