# Étude de la sélection contextuelle des sens (sans LLM à l'exécution)

> **Statut.** Étude préparatoire, 14/12/2026. Rôle : `researcher`. Elle met à jour et rend opératoire `docs/ETAT_DE_L_ART_C7.md`
> § 6 et `docs/EXPERIENCES_C7.md`, X7. Elle ne modifie ni le dépôt ni les données, et ne propose aucune décision à la place de la
> propriétaire : les décisions sont formulées au § 7 avec leurs options.
>
> **Cadre fixé par la propriétaire (14/12).** Poursuivre l'étude d'une sélection des sens qui tienne compte du contexte
> linguistique, des relations sémantiques et de la pertinence iconographique, sans attendre le classement par rang de traduction.
> Réserver la notion de **plausibilité** à une future méthode de sélection contextuelle dont les performances auront été évaluées
> indépendamment. Dans ce document, une méthode contextuelle est donc une **politique de classement** (une préférence au sens
> de `INTERPRETATIONS_ADMISSIBLES.md` § 4) : elle ordonne des sens déjà admissibles et n'en retire aucun. Le mot « plausible »
> n'apparaît que pour citer les classes RG1 à RG4 de l'étude du 07/12 (voir la question Q8).
>
> **Étiquettes de vérification.**
> - **[V]** : lu dans la source primaire (texte intégral extrait du PDF, ou page officielle).
> - **[S]** : vu dans un résumé, une page de recherche ou une source secondaire.
> - **[NV]** : non vérifié.
> - **[L]** : mesuré localement, avec le script cité au § 9.
> - **[C7]** : repris de `ETAT_DE_L_ART_C7.md`, non revérifié ici.
>
> Une référence marquée [S] ou [NV] n'a pas été confirmée dans son texte ; aucun chiffre n'est donné pour elle sans l'étiquette.

---

## 0. Recommandations (résumé)

1. **Traiter toute méthode contextuelle comme une politique de classement**, composable avec le rang de traduction cumulé. Elle prend en
   entrée les sens admissibles de K et le contexte de l'occurrence, et rend une permutation (avec ex æquo et abstention
   explicites). Elle ne lit ni les statuts ni les preuves du noyau. Toute **restriction** des sens admissibles reste hors de cette
   étude et demande la décision de la propriétaire (Q3).
2. **Commencer par un diagnostic, avant toute méthode** (X7.1). Les 60 sens fr du classement manuel de développement
   viennent de 10 textes seulement ; les 28 « absurdes » portent sur 13 mots distincts. Une lecture personnelle des raisons du classement y voit
   deux familles : des défauts d'inventaire ou d'alignement (par exemple « Angel Falls » pour *ange*, 5 occurrences) et des sens
   réels du mot, hors contexte (pièce d'échecs pour *cheval* et *chevalier*, 7 occurrences). Seule la seconde famille relève
   du contexte. La part de chacune détermine le plafond de toute méthode contextuelle.
3. **Le plafond publié est modeste en anglais général** : UKB, la meilleure méthode à base de connaissances, atteint 67,3 contre
   65,2 pour le premier sens (ALL, [V]), et **60,4 sans fréquences de sens**. Le gain vient de la combinaison d'un a priori de
   fréquence et d'un signal de contexte, non du contexte seul. Le rang de traduction cumulé joue ici le rôle de l'a priori : la
   politique contextuelle se compose avec lui, elle ne le remplace pas.
4. **Ordre des expériences, du moins cher au plus cher** : diagnostic ; a priori sans contexte et a priori de domaine ;
   domaines (WordNet Domains, domaines iconographiques tirés d'Iconclass) ; Lesk étendu ; PageRank personnalisé (UKB comme
   oracle externe, réimplémentation Prolog si le gain le justifie) ; cohérence entre occurrences ; préférences de sélection ;
   embeddings statiques (table précalculée, décision de licence préalable) ; combinaison, évaluée une seule fois.
5. **La pertinence iconographique est calculable à partir de données du projet** (libellés Iconclass fr/en, `definitions_index.pl`,
   K, corpus RKD/Wikidata, notices Joconde). Chaque signal a un risque de circularité qui se traite par des règles de
   partition (§ 3.5) : estimation sur `dev` seulement, *leave-notation-out*, annotations faites sans les codes.
6. **Un jeu indépendant est nécessaire** : environ 1 000 occurrences par langue, deux annotateurs isolés, jugement gradué de
   chaque sens candidat. Écart minimal détectable de l'ordre de 0,06 à 0,07 en exactitude du premier rang, à 80 % de puissance
   (§ 4.5). Le jeu manuel de développement (60 sens, 10 textes) ne sert qu'à déboguer : son IC bootstrap par texte pour la part
   d'absurdes est [25 % ; 66 %] [L].
7. **Aucun repli silencieux** : une politique qui n'a pas d'information (aucun mot de contexte, sens hors table) rend un
   ex æquo marqué `abstention`, jamais le premier sens.
8. **Prolog pour la politique et ses tables**. Les outils de préparation (lemmatisation des gloses, voisinages d'embeddings)
   peuvent être en Python, avec justification écrite (§ 2.8). UKB (C++, GPL v3) ne sert que d'oracle externe pour l'évaluation.

---

## 1. Ce que la mise à jour change par rapport à l'état de l'art C7 (§ 6)

**1.1 Le 67,3 d'UKB dépend des fréquences de sens.** Agirre, López de Lacalle et Soroa (2018) [V, tableau 3] :
- ppr_w2w, contexte étendu (au moins 20 mots), avec fréquences de sens (`dict_weight`) : **67,3** (ALL), contre **65,2** pour le
  premier sens ;
- la même configuration **sans fréquences** : **60,4** ;
- avec une phrase seule : 66,9 (avec fréquences) et 60,2 (sans).

Les 57,5 d'UKB avec gloses et les 53,2 d'UKB seul (Raganato et al. 2017, tableau 4) viennent d'une exécution où les fréquences
de sens n'étaient pas activées ; les auteurs d'UKB y voient une partie de l'écart de près de 10 points avec leur résultat
(« part of the decrease ») [V]. `ETAT_DE_L_ART_C7.md` § 6.1 cite 67,3 contre 65,2 sans cette précision : l'écart de 2,1 point
est ce que le **contexte ajoute au premier sens**, il n'est pas le score d'une méthode purement contextuelle. Pour Oedipamaas,
cela fixe l'architecture : le rang de traduction cumulé est l'équivalent de la fréquence, et la méthode contextuelle vient en plus.

**1.2 Lesk étendu est loin du premier sens.** Raganato et al. (2017) [V, tableaux 2 et 4] : Lesk_ext 48,7 (ALL) ; Lesk_ext+emb
63,7 ; premier sens 65,2 ; Babelfy 65,5. La variante avec embeddings utilise, dans l'implémentation évaluée, des définitions
supplémentaires de BabelNet (note 14 de l'article) : son score n'est donc pas celui d'une méthode réduite à WordNet.

**1.3 Les systèmes supervisés ne dépassent le premier sens que de quelques points** : 68,8 à 71,5 (ALL), contre 65,2 [V].

**1.4 Le premier sens n'est pas un a priori valable dans le domaine.**
- Koeling, McCarthy et Carroll (2005) [V], sur un échantillon de noms : (1) un sens prédominant acquis automatiquement sur un
  corpus de domaines mélangés est plus exact que celui dérivé de SemCor ; (2) acquis sur un texte du même domaine que la cible,
  il est meilleur « par une large marge ».
- McCarthy et al. (2004) [V] : un sens prédominant acquis sans aucun texte annoté donne 64 % de précision sur les noms de
  Senseval-2 (tous les mots), soit 5 points sous le premier sens de SemCor.
- `INTERPRETATIONS_ADMISSIBLES.md` § 4.3 le dit pour le projet : le premier sens de *cloak* ou de *crown* n'est pas celui d'une scène.

**1.5 Les plafonds d'accord entre annotateurs bornent toute mesure.** Table 2 de Jurgens (2013) [V] : accord par paires de 0,725
(Senseval-3, WordNet 1.7), 0,786 (SemCor), 0,673 à 0,853 selon l'étape (Senseval-2 lexical sample), α de Krippendorff de 0,349 à
0,815 selon le mode d'annotation graduée. Koeling et al. (2005) [V] : accord de 65 % sur leur échantillon de noms (60 % BNC, 65 % sport,
69 % finance). Breit (2020) [V] : accord de 37 % entre deux annotateurs non experts pour apparier des mots-clés Iconclass à des
concepts de l'AAT. **Conséquence** : le jeu indépendant doit autoriser plusieurs sens acceptables par occurrence, ce qui est la
position de D30, et mesurer l'accord avant d'interpréter un écart entre politiques.

**1.6 Les erreurs observées dans K ne sont pas toutes contextuelles** (voir § 3.2 et X7.1). C'est la contribution la plus
utile de l'étude du 07/12 pour ce sujet : sans séparer les défauts d'inventaire des sens réels hors contexte, on ne peut pas
dire ce qu'un modèle de contexte peut corriger.

**1.7 Précédents dans le domaine** (aucun n'est un jeu de référence réutilisable) :
- Sidhu, Klavans et Lin (2007) [V] : sélection du sens AAT de noms issus de descriptions d'œuvres (National Gallery of Art).
  Sur les termes **qui exigeaient une désambiguïsation** (96 termes du jeu de test), l'algorithme (chevauchement de définitions,
  SenseRelate, correspondance de noms) fait 50 % et 53 % (deux annotateurs), contre 42 % et 39 % pour la ligne de base (ordre des
  enregistrements AAT) ; top-3 : 63 % et 68 %. L'accord des deux annotateurs sur la tâche était de 85 %.
- Breit (2020) [V] : les mots-clés (« Subjects ») d'Iconclass sont désambiguïsés vers l'AAT à partir de trois contextes : le
  texte entre parenthèses du mot-clé, les mots-clés frères de la même notation, et les mots-clés frères hérités. Évaluation :
  100 mots-clés anglais à candidats multiples (242 correspondances possibles), jugés par deux annotateurs non experts d'accord à
  37 %. Résultat : précision 0,76, rappel 0,46 (vérité en union) ; précision 0,59, rappel 0,54
  (vérité en intersection) ; la ligne de base « tout accepter » a un F1 de 0,73 en union, que le système ne bat pas. Ce précédent
  montre à la fois le signal exploitable (les voisins dans l'arbre Iconclass) et la difficulté de l'évaluation.

---

## 2. Familles de méthodes sans LLM à l'exécution

Pour chaque famille : le principe, les chiffres publiés, les ressources, le langage, la licence et le coût. « Politique » signifie
une politique de classement au sens du § 5.1.

### 2.0 Tableau de synthèse

| Famille | Chiffres publiés (en) | Chiffres publiés (fr) | Ressources exigées | Langage | Licence | Coût |
|---|---|---|---|---|---|---|
| Lesk étendu, gloses | 48,7 ; avec embeddings 63,7 (ALL) [V] | aucun trouvé [NV] | gloses : WordNet 3.0 (117 659) [L] ; fr : DBnary-fr (710 965 sens avec définition) [L] | Prolog | WordNet : Princeton ; DBnary : CC BY-SA 4.0 | faible |
| UKB, PPR | 67,3 avec fréquences ; 60,4 sans (ALL) [V] | SyntagRank 69,57, Babelfy 67,41, premier sens 59,31 (XL-WSD, noms) [C7] | graphe WordNet (117 659 synsets, 377 592 pointeurs) [L] ; dictionnaire = `sens/4` de K | Prolog ; UKB (C++) en oracle | UKB : GPL v3 [V] | moyen |
| Graphes enrichis par les gloses | UKB avec gloses 57,5 contre 53,2 sans (sans fréquences) [V] ; Babelfy 65,5 [V] | SyntagRank (voir ci-dessus) | liens de gloses désambiguïsées (Princeton) [NV] ; libellés Iconclass (§ 3) | Prolog | Princeton : [NV] ; BabelNet exclu par défaut | moyen |
| Domaines | très haute précision pour un sous-ensemble significatif de mots, à Senseval-2, sans chiffre relevé [S] ; sens prédominant par domaine [V] | aucun trouvé [NV] | WordNet Domains ; pointeurs de domaine de WordNet (6 437 synsets) [L] ; domaines iconographiques (§ 3) | Prolog (tables) | WordNet Domains : CC BY 3.0 [V] | faible |
| Cohérence entre occurrences | 98 % (homographes) ; 70 % (sens fins) [V] | aucun trouvé [NV] | aucune ressource ; passe collective | Prolog | sans objet | faible |
| Rôles (VerbNet, FrameNet) | 44,3 % contre 28,5 % au hasard (verbe-objet) [V] | Verb∋Net 2 827 verbes [C7] ; pas de chiffre de WSD | restrictions de sélection de VerbNet 3.3 (1 038) [L] ; analyse en dépendances | Prolog | VerbNet : licence Colorado ; FrameNet 1.7 : CC BY 3.0 [L] ; Verb∋Net : CC BY-SA 4.0 [C7] | moyen |
| Embeddings statiques | Lesk_ext+emb 63,7 (ALL) [V] | contexte2vec 0,43 contre premier sens 0,30 (verbes, FrenchSemEval) [V] | vecteurs fastText 300 d ; table de voisinage précalculée | Python (préparation), Prolog (table) | CC BY-SA 3.0 [V] | moyen à élevé |

### 2.1 Lesk étendu et chevauchement de gloses

- **Principe.** Lesk (1986) compte le chevauchement lexical entre la définition de chaque sens candidat et le contexte
  [V : DOI 10.1145/318723.318728]. Banerjee et Pedersen (2003, IJCAI, p. 805-810) l'étendent aux gloses des synsets reliés
  [S, par la bibliographie de Raganato et al.]. Basile, Caputo et Semeraro (2014, COLING) remplacent l'égalité des mots par une
  similarité distributionnelle [S].
- **Chiffres en anglais** (Raganato et al. 2017, tableaux 2 et 4 [V]) : Lesk_ext, F1 par jeu de Senseval-2, Senseval-3, SemEval-2007,
  SemEval-2013, SemEval-2015 : 50,6 ; 44,5 ; 32,0 ; 53,6 ; 51,0, soit 48,7 sur ALL (7 253 instances, ambiguïté moyenne 5,8) ;
  Lesk_ext+emb : 63,0 ; 63,7 ; 56,7 ; 66,2 ; 64,6, soit 63,7 ; premier sens : 66,8 ; 66,2 ; 55,2 ; 63,0 ; 67,8, soit 65,2.
- **Chiffres en français.** Aucune mesure publiée de Lesk sur WOLF ou sur le Wiktionnaire n'a été trouvée [NV].
- **Ressources.**
  - Gloses anglaises : WordNet 3.0, 117 659 synsets, tous avec glose [L].
  - Gloses françaises : WOLF n'a **aucune glose** (102 671 lignes `fra:lemma`, rien d'autre) [L]. DBnary-fr contient 710 965 sens
    avec 710 986 définitions et des exemples, dans le dump du 11/11/2026 [L], mais ces sens ne sont pas des synsets : K ne les
    relie à WordNet que par le pivot de traduction. Le chevauchement français se fera donc sur les définitions DBnary, ou sur
    les gloses anglaises du synset avec les lemmes de traduction.
  - Contexte : lemmes et catégories fournis par les analyseurs déjà utilisés (UDPipe, Stanza). Les modèles UDPipe sont en CC BY-NC-SA 4.0
    d'après l'inventaire du 29/11 [L, `INVENTAIRE_29_11.md` E8] : ce n'est pas une dépendance nouvelle.
- **Langage.** Prolog : intersection d'ensembles de lemmes (`library(ordsets)`), pondération par idf. La table des gloses lemmatisées
  est un outil de préparation : lemmatiser 117 659 gloses est un travail unique, hors moteur. Il peut être écrit en Python ou
  réalisé avec le pipeline Prolog existant ; la justification est qu'il s'agit d'un outil d'import, pas d'un composant du moteur.
- **Licence.** L'algorithme est libre. Les gloses de WordNet portent la licence de Princeton (notice sur toute copie) ; une table
  dérivée des définitions DBnary est sous CC BY-SA 4.0 (partage à l'identique).
- **Coût.** Faible : quelques jours-agent d'implémentation, calcul négligeable. Le risque propre à la méthode est la circularité avec
  l'annotation : si les annotateurs voient les gloses WordNet pour juger, ils sont influencés par le texte même qui sert de
  signal (risque R-gloses, § 4.3).
- **Rôle dans le moteur.** Politique de classement ; score = chevauchement pondéré, ex æquo explicites.

### 2.2 UKB : PageRank personnalisé sur WordNet

- **Principe.** Un contexte (les lemmes du texte) initialise un vecteur de redémarrage ; on itère le PageRank sur le graphe lexical
  et on classe les sens candidats de chaque mot par score. Agirre et Soroa (2009, EACL) [S], Agirre, López de Lacalle et Soroa (2014, *Computational
  Linguistics* 40(1), p. 57-84 [V pour la référence]).
- **Chiffres en anglais** [V : Agirre et al. 2018, tableaux 1 et 3 ; ALL puis Senseval-2, Senseval-3, SemEval-2007, SemEval-2013,
  SemEval-2015] :
  - UKB avec fréquences, contexte étendu : **67,3** ; 68,8 ; 66,1 ; 53,0 ; 68,8 ; 70,3 ;
  - mêmes réglages sans fréquences : 60,4 ; 64,2 ; 54,8 ; 40,0 ; 64,5 ; 64,5 ;
  - premier sens : 65,2 ; 66,8 ; 66,2 ; 55,2 ; 63,0 ; 67,8 ;
  - Babelfy : 65,5 ; Chaplot et Salakhutdinov (2018) : 66,9 [S, tels que rapportés par Agirre et al.].
- **Chiffres en français.** XL-WSD, test français (1 160 instances, noms seulement) : SyntagRank 69,57 ; Babelfy 67,41 ; premier sens
  59,31 [C7]. Aucun chiffre pour UKB avec un wordnet français n'a été trouvé [NV]. Le « premier sens » français d'XL-WSD vient de
  BabelNet ; sa définition exacte n'a pas été relue [NV].
- **Interface de l'outil** [V : `src/README` d'UKB] :
  - un dictionnaire texte `mot (id_concept(:poids)?)+`, avec poids normalisés par mot ;
  - un graphe d'arêtes `u:… v:… w:…`, compilé en binaire ;
  - `--allranks` rend **tous** les candidats avec leur score, du meilleur au pire ;
  - `--dict_weight` (par défaut depuis la version 3.0) injecte les poids du dictionnaire.

  Cette interface correspond à une politique : le dictionnaire est `sens/4` de K, ses poids sont le rang de traduction, la sortie
  est un classement complet.
- **Ressources.** Graphe WordNet 3.0 : 117 659 synsets et 377 592 pointeurs [L]. Relations de gloses désambiguïsées de Princeton :
  utiles d'après Agirre et al. 2018 (« toujours utiles ») [V], mais le fichier et sa licence ne sont pas vérifiés [NV]. Pour le
  français, le dictionnaire est celui de K (lemme français vers synset) et le graphe reste celui de WordNet : c'est la définition
  même de K, avec les erreurs d'alignement de WOLF et de DBnary.
- **Langage.**
  - *Évaluation et oracle indépendant* : UKB lui-même (C++). Il sert de seconde implémentation, indépendante du code Prolog.
  - *Moteur* : réimplémentation en Prolog, qui ne reprend pas le code d'UKB. Un PPR complet coûte environ 30 itérations × 377 592
    relaxations, soit 11 millions d'opérations ; `ppr_w2w` en demande un par mot cible. C'est une **estimation de l'ordre de grandeur,
    non mesurée** : X7.5 la mesure. La variante par sous-graphe local (Navigli et Lapata 2010, TPAMI 32(4), p. 678-692 [S] ;
    option `dfs` d'UKB) ramène le calcul à quelques milliers de nœuds.
- **Licence.** UKB est en **GPL v3** [V : README du dépôt et article de 2018]. Le dépôt du projet a une licence MIT pour le code
  (`STRUCTURE_LICENCES.md` § 1.1) : **aucun code d'UKB ne doit être copié** dans le moteur ; l'appel comme programme séparé, pour
  l'évaluation, est sans effet sur la licence du dépôt.
- **Coût.** Moyen : un oracle externe (installation hors dépôt, construction du graphe), puis la réimplémentation si le gain le justifie.
- **Rôle dans le moteur.** Politique de classement.

### 2.3 Graphes enrichis par les gloses et par les libellés

- **Gloses.** Raganato et al. : UKB avec les gloses désambiguïsées comme arêtes 57,5 contre 53,2 sans (ALL, même absence de
  fréquences) [V]. Moro, Raganato et Navigli (2014, TACL 2:231-244) : Babelfy, sous-graphe le plus dense sur BabelNet, 65,5 (ALL) [V
  pour la référence ; le score vient de Raganato et al.].
- **SyntagNet** (Maru et al. 2019, EMNLP-IJCNLP) : 88 019 combinaisons lexico-sémantiques désambiguïsées à la main, reliant 20 626
  synsets de WordNet 3.0 [S] ; SyntagRank (Scozzafava et al. 2020) 69,57 en français [C7]. **Licence [NV]** : la page de téléchargement n'a pas
  répondu (503). BabelNet est exclu par défaut : sa licence n'est pas vérifiée ici et l'étude C7 l'écarte.
- **Graphe enrichi par les libellés d'Iconclass.** C'est l'analogue du graphe de gloses, dans le domaine : des arêtes entre les
  sens des mots qui apparaissent dans le même libellé ou dans une chaîne notation-parente (§ 3.3, signal S3). Il est évalué comme une
  ressource supplémentaire de la même politique PPR (X7.5), contre WordNet seul.
- **Ressources, langage, licence.** Tables de relations en Prolog ; les libellés Iconclass sont sous CC0 [L, audit] ; les arêtes
  tirées de WordNet suivent la licence de Princeton. Coût moyen.

### 2.4 Domaines

- **WordNet Domains.** Magnini et Cavaglià (LREC 2000) annotent chaque synset de WordNet avec des étiquettes de domaine
  [S pour la référence ; la description vient de Bentivogli et al.]. La hiérarchie révisée contient **164 étiquettes** (Bentivogli,
  Forner, Magnini, Pianta 2004) [V] ; le site officiel dit « environ deux cents » [S]. Elle est indépendante de la langue [V].
  Magnini, Strapparava, Pezzulo et Gliozzo (2002, *Natural Language Engineering* 8(4):359-373, DOI 10.1017/S1351324902003029) : à Senseval-2,
  l'information de domaine désambiguïse avec une très haute précision pour un sous-ensemble significatif de mots (paraphrase du résumé)
  [S : notice FBK ; le texte du PDF est restreint]. Aucun chiffre n'a pu être relevé.
- **Licence : CC BY 3.0 Unported** [V : phrase de la page FBK, « WordNet Domains is distributed under a Creative Commons Attribution
  3.0 Unported License »]. La version alignée sur WordNet 3.0 et le format du fichier de téléchargement **n'ont pas pu être
  vérifiés** (page de téléchargement : HTTP 502) [NV]. Cette ressource ne figure pas dans l'audit des licences.
- **Couverture de WordNet seul.** Les pointeurs de domaine thématique (`;c`) existent sur 6 437 synsets de 117 659 (5,5 %), pour 6 654 pointeurs : 4 098 noms
  sur 82 115 (5,0 %), 1 225 verbes sur 13 767, 1 079 adjectifs, 35 adverbes [L]. Ils ne suffisent pas à classer les sens des noms courants.
- **Français.** La hiérarchie est indépendante de la langue : on l'applique aux synsets, donc aux sens français de K, sans
  ressource française nouvelle, au prix des erreurs d'alignement de K.
- **Domaine propre à l'iconographie.** Les 164 étiquettes (ARCHITECTURE, ART, RELIGION, SPORT…) ne suivent pas les divisions
  d'Iconclass. Le § 3 propose des **domaines iconographiques** tirés des divisions et sous-divisions d'Iconclass, construits sur le
  même principe.
- **Sens prédominant par domaine.** McCarthy et al. (2004) [V] et Koeling et al. (2005) [V] : acquérir le sens prédominant d'un mot
  à partir d'un corpus brut du domaine, avec un thésaurus distributionnel et une similarité WordNet. C'est la seule méthode
  de la famille qui s'appuie sur nos propres textes (notices Joconde, cartels).
- **Langage.** Prolog (faits `domaine(Synset, Etiquette)` et vote pondéré). Les tables de préparation (comptes sur corpus) :
  Python ou Prolog, au choix de l'implémentation.
- **Coût.** Faible pour WordNet Domains et pour les domaines iconographiques ; moyen pour le sens prédominant par domaine.

### 2.5 Cohérence entre les occurrences d'un même texte

- **Un sens par discours** (Gale, Church et Yarowsky 1992 [V]) : sur 54 paires d'occurrences de noms polysémiques dans un même article de
  l'encyclopédie Grolier, 51 partagent le sens (94 %) ; en supposant 60 % de mots monosémiques, « 98 % ». Les sens sont de
  niveau homographe (neuf mots).
- **Il ne tient pas pour les sens fins.** Martínez et Agirre (2000) [V, résumé] : 70 % pour des sens fins de WordNet, contre 99 %
  rapportés pour des ambiguïtés à deux sens. Ils citent Krovetz (1998, *More Than One Sense Per Discourse*, Senseval workshop) pour
  le même constat sur SemCor et DSO [S, par cette citation].
- **Méthodes collectives.** Babelfy (sous-graphe le plus dense), Tripodi et Pelillo (2017, *Computational Linguistics* 43(1):31-70 ; jeu
  évolutionnaire où chaque mot révise son choix d'après ses voisins) [V pour le résumé ; chiffres non relevés], Navigli et Lapata
  (2010) [S].
- **Statut dans le projet.** « Un sens par discours » et « même lemme, même sens » **ne sont pas des exclusions**
  (`INTERPRETATIONS_ADMISSIBLES.md` § 4.3) ; une préférence couplée « même lemme, même sens » **reste permise : elle ordonne** (même
  document, § 3.4, qui parle du couplage entre la description et la définition ; je l'étends ici, par analogie, aux occurrences d'un
  même texte, ce qui est à confirmer). La cohérence est donc une politique de seconde passe : un bonus pour les sens
  compatibles avec les sens préférés des autres occurrences.
- **Mesure descriptive préalable** (X7.6) : dans notre domaine, quelle part des paires d'occurrences d'un même lemme dans un même
  texte reçoit le même sens acceptable ? Si elle est basse, la politique reste à poids faible ou est abandonnée.
- **Langage et coût.** Prolog ; faible.

### 2.6 Contraintes de sélection des rôles : VerbNet, FrameNet

- **Principe.** Les arguments d'un verbe portent des types attendus (animé, concret, organisation…). Un sens de l'argument qui satisfait le
  type est préféré. Resnik (1997, SIGLEX) [V] mesure l'association entre un verbe et les classes de WordNet de ses arguments, sur le
  Brown corpus analysé (Penn Treebank). Résultats, sur dix tirages et les cas ambigus : verbe-objet **44,3 %** contre 28,5 % pour le choix
  au hasard ; verbe-sujet 40,8 % contre 29,1 % ; adjectif-nom 35,3 % contre 29,1 %. Les auteurs rappellent que le premier sens de
  SemCor fait 58,2 % contre 26,8 % au hasard et que la méthode « est loin de ce qu'on obtient en supervisé ». Cette méthode ne
  désambiguïse qu'une partie des occurrences, celles qui sont dans une relation à un verbe.
- **Ressources locales** [L : lecture de `ressources/x/`] :
  - VerbNet 3.3 : 331 fichiers de classes, dont 329 contiennent des restrictions de sélection ; 1 038 restrictions. Les plus fréquentes : `animate` (330,
    toutes positives), `organization` (179), `concrete` (110), `location` (58), `loc` (55) ;
  - FrameNet 1.7 : 1 222 fichiers de cadres, 13 573 fichiers d'unités lexicales ; licence CC BY 3.0 d'après l'index NLTK du paquet [L] ;
  - pour le français : Verb∋Net, 2 827 verbes, CC BY-SA 4.0 ; DICOVALENCE [C7].
- **Garde-fous du projet.** `INTERPRETATIONS_ADMISSIBLES.md` § 4.5 : une personnification, une allégorie, un objet qui s'anime violent les
  restrictions sans que la lecture soit mal formée. Aucune restriction de VerbNet n'est donc une exclusion : **préférence seulement**,
  tant qu'une restriction ne porte pas son domaine de validité. La famille `nr-` est le banc de contre-exemples.
- **Ce qu'il faut pour s'en servir.** Une analyse en dépendances (les analyseurs existants) ; une table verbe → rôle → type
  de VerbNet (français : Verb∋Net) ; une correspondance entre les types (`animate`, `concrete`…) et des synsets, écrite une fois
  et versionnée. La couverture réelle sur nos textes n'est pas connue : X7.7 la mesure d'abord.
- **Langage et coût.** Prolog ; moyen (la table de correspondance des types).

### 2.7 Petits modèles hors ligne : embeddings statiques

- **Ce qu'ils permettent.** Une similarité entre le contexte et les gloses (Lesk avec embeddings), ou entre un sens et un contexte, sans
  modèle de langue à l'exécution. Lesk avec embeddings (Basile et al. 2014 [S], implémentation évaluée par Raganato et al.) : 63,7 sur ALL, **contre 48,7
  pour Lesk_ext** [V] : le gain est de 15 points, mais l'implémentation évaluée utilise aussi des définitions de BabelNet (Raganato et al., note 14) [V].
- **Ce qu'ils exigent.**
  - Des vecteurs : fastText, 300 dimensions, pour le français et l'anglais ; **CC BY-SA 3.0** [V : fasttext.cc]. Citation :
    Grave, Bojanowski, Gupta, Joulin et Mikolov, *Learning Word Vectors for 157 Languages*, LREC 2018. La taille des fichiers
    français n'a pas été relevée [NV].
  - Un vecteur par sens : la moyenne des vecteurs des mots de sa glose (ou de ses lemmes voisins dans le graphe). Pour le français,
    la glose française est celle de DBnary, ou les lemmes de traduction.
  - Un lemmatiseur pour les gloses et les textes (déjà disponible).
- **Deux réalisations possibles dans un moteur Prolog autonome.**
  1. *Table précalculée* : un outil de préparation (Python avec numpy, présent localement) calcule, pour chaque sens de K, la liste
     de ses n lemmes les plus proches avec leur score ; le moteur Prolog fait un recouvrement d'ensembles. Aucune dépendance numérique à
     l'exécution.
  2. *Produit scalaire en Prolog* : environ 60 000 lemmes de graines (K) × 300 flottants : l'ordre de grandeur est de plusieurs centaines de
     mégaoctets en termes Prolog (estimation, non mesurée). Il sortirait du Prolog pur (extension native ou
     tables très volumineuses) : le choix du langage reviendrait à la propriétaire (`ARCHITECTURE_LANGAGES.md` § 5) et une dépendance serait à distribuer.

  Je recommande la réalisation 1, qui garde le moteur autonome. La justification du langage de l'outil de préparation est
  l'accès à numpy pour une opération d'algèbre linéaire unique ; l'outil ne fait pas partie du moteur.
- **Licence.** Les vecteurs sont sous CC BY-SA 3.0 : une table de voisinage en dérive (partage à l'identique). K a déjà des couches à
  partage à l'identique (DBnary), mais c'est une **décision de licence pour la propriétaire** (Q6).
- **Modèles supervisés en français.** Segonne, Candito et Crabbé (2019, IWCS) [V] : FrenchSemEval, 3 199 occurrences de 66 verbes,
  3,83 sens par verbe en moyenne, sens du Wiktionnaire ; entraînés sur des exemples du Wiktionnaire (littéraires) et testés sur
  l'actualité et Wikipédia : premier sens 0,30, AWE (moyenne de vecteurs de mots) 0,40, context2vec 0,43 ; avec 10 exemples du jeu lui-même par sens : 0,70 ; 0,70 ; 0,74.
  L'accord des annotateurs du jeu : plus de 70 %, kappa 0,68. Enseignement : un modèle appris exige des exemples de sens du **même domaine**, que nous n'avons pas ; le jeu indépendant ne pourra
  donc pas servir à l'entraîner sans perdre son indépendance. Licence du jeu FSE : la fiche du jeu sur Hugging Face annonce GPL-3.0
  et ailleurs une licence LGPL, à vérifier à la source [S].
- **Base de comparaison neuronale (évaluation seule).** ConSeC et EWISER sont en CC BY-NC-SA 4.0 [C7] ; AMuSE-WSD de même [C7].
  Pour une borne supérieure d'évaluation, ils exigeraient l'accord de la propriétaire (nouvelle dépendance, usage non commercial) ; ils
  ne seraient ni distribués ni utilisés à l'exécution.

### 2.8 Justification des langages (résumé)

| Élément | Langage | Justification |
|---|---|---|
| Politiques de classement et leurs tables | Prolog | règle par défaut (`ARCHITECTURE_LANGAGES.md` § 5) |
| Outil de préparation : lemmatisation des gloses, comptes sur corpus | Prolog si possible, sinon Python | import de ressources, hors moteur |
| Outil de préparation : voisinages d'embeddings | Python (numpy) | algèbre linéaire, hors moteur |
| UKB comme oracle | C++ (programme externe) | indépendance de l'oracle : seconde implémentation |
| Harnais d'évaluation (A@1, bootstrap) | Python | indépendance de l'évaluateur vis-à-vis du moteur |

---

## 3. La pertinence iconographique

### 3.1 Définition opératoire

On distingue trois questions sur un sens *s* d'un mot *w* dans un texte *T* :
- **E1, lexicale** : *s* est-il un sens de *w* dans la langue ? Un échec relève de l'inventaire ou de l'alignement de K (« Angel Falls »
  pour *ange*).
- **E2, contextuelle** : *s* convient-il à ce texte ? Un échec est un sens réel hors contexte (pièce d'échecs pour *cheval* dans une
  scène de cavalerie).
- **E3, iconographique** : *s* est-il le genre de sens que le vocabulaire des descriptions d'œuvres et des libellés Iconclass emploie ?
  C'est un a priori de domaine, indépendant de *T*, qui complète le rang de traduction (calqué sur un usage général).

Je propose de nommer **pertinence iconographique de *s*** un **score déterministe**, calculé à partir de tables versionnées
(signaux S1 à S6 ci-dessous) et recalculable à l'identique : c'est ce qui le rend vérifiable. Il n'est pas une plausibilité : il
n'acquiert pas ce nom tant que la politique qui l'emploie n'a pas été évaluée sur le jeu indépendant (§ 4.8).

### 3.2 Ce que montrent les données du projet [L]

**K (`/home/user/donnees/k/iconclass_04/k.pl`, lu en texte, jamais chargé).**
- 271 724 faits de sens (`fondement_k(sens(…))`) : fr 155 619 (95 686 vers un synset WordNet, 3 635 vers l'AAT, 56 298 sens ouverts) ; en
  115 940 (79 737 WordNet, 21 488 AAT, 14 715 ouverts). 165 faits n'ont pas été lus par l'expression régulière du script (variantes
  de langue comme `en-GB`).
- 25 586 inclusions issues de l'hyperonymie de WordNet ; 15 908 arêtes de hiérarchie documentaire de l'AAT ; 95 686 votes WOLF/DBnary.
- Nombre de sens par mot dans K, parmi les mots qui ont au moins un sens (tous types de nœuds confondus) :

| Langue, catégorie | Mots | Avec ≥ 2 sens | Moyenne | Médiane | p90 | Max |
|---|---|---|---|---|---|---|
| fr, noms | 24 027 | 16 884 (70 %) | 5,50 | 3 | 13 | 146 |
| fr, verbes | 3 996 | 2 498 (63 %) | 3,89 | 2 | 8 | 102 |
| fr, adjectifs | 2 986 | 1 588 (53 %) | 2,68 | 2 | 6 | 34 |
| en, noms | 53 158 | 15 237 (29 %) | 1,55 | 1 | 3 | 33 |
| en, verbes | 7 951 | 4 515 (57 %) | 2,58 | 2 | 5 | 59 |
| en, adjectifs | 6 854 | 2 993 (44 %) | 1,89 | 1 | 3 | 27 |

  L'ambiguïté française est nettement plus grande que l'ambiguïté anglaise : elle vient de la construction de K (WOLF et DBnary
  ajoutent des sens, les sens ouverts comptent), non d'une propriété de la langue. C'est le problème de fond (§ 1.6).
- Les graines de K (61 598 couples langue-catégorie-lemme) viennent des libellés et des définitions d'Iconclass : K est *déjà* biaisé
  par le vocabulaire d'Iconclass (circularité (c) du § 3.4).

**Définitions Iconclass (`/home/user/donnees/base/definitions_index.pl`, version 0.3 de la base).** Le fait `sens(Notation, Langue,
Mot, Synsets, Origines)` donne, pour chaque mot d'un libellé, la liste de ses sens WordNet retenus par `compilation.pl`
(`bilingue`, `hierarchie`, `unique`, `aucun`), donc **une désambiguïsation des mots des libellés par le contexte (le libellé de
l'autre langue et les ancêtres de la notation) existe déjà**. `PLAN_V1.md` § 0 la dit **non jugée**. Comptes : 121 576 entrées fr
(31 332 sans sens) et 115 193 en (22 138 sans sens) ; parmi celles qui ont au moins un sens, 76,5 % (fr) et 74,6 % (en) en ont
au moins deux, en moyenne 5,20 (fr) et 4,54 (en). Les 187 443 sens « bilingue », 41 338 « hiérarchie », 21 675 « unique » et 65 329 « aucun » de
`PLAN_V1.md` ne sont pas revérifiés ici.

**Corpus RKD et Wikidata (`/home/user/donnees/corpus/`).** 96 908 œuvres, dont 65 450 en `dev` (46 140 RKD, 19 310 Wikidata) et 31 458 en
`test` ; titres : 96 643 en anglais, 8 518 en français ; dans `dev`, 5 983 œuvres ont un titre français, 13 021 codes distincts et 165 453
occurrences de code (2,5 par œuvre). Licences : RKD ODC-By 1.0, Wikidata CC0. Ce sont des **titres courts**, non des descriptions.

**Notices Joconde (`joconde/tirage3.jsonl`, 25 679 notices, 3 % du CSV POP, Licence Ouverte v2.0).** `domaine` renseigné dans 25 663
notices (par exemple « archéologie;paléolithique »), `sujet_garnier` dans 10 955 (par exemple « représentation animalière (biche,
avant-train, de profil, gauche, motif angulaire, poisson) »), `description` dans 8 779, `precisions_sujet` dans 5 199. Les cartels
du *Art Institute of Chicago* (998, description sous CC BY 4.0) et du *Cleveland Museum of Art* (15 123, CC0) ont une description
et aucun code.

**Classement manuel de développement** (`classement_manuel.json`, lu seul). Les 60 sens français viennent de **10 cas** (textes ; le
cas `mn-012` en fournit 15, `co-014` 13), et plusieurs sont des variantes d'un même texte. 28 sont absurdes, répartis sur 13 mots
distincts. IC de Wilson à 95 % de la part d'absurdes : [34,6 % ; 59,1 %] ; IC bootstrap par cas : [25,0 % ; 66,2 %] [L : `bootstrap_dev.py`].
Lecture personnelle des raisons du classement, **non adjudiquée** : sens réels hors contexte (E2) sûrs pour 14 des 28 (pièce
d'échecs ×7, *frapper* « assaut militaire » ×2, *grâce* ×2, *charge*, *offrir*, *eau*) ; défaut d'inventaire (E1) sûr pour 5 (« Angel
Falls » ×5) ; 9 restent ambigus entre les deux (*bague* « baguage d'oiseau » ×4, *remettre* ×2, *maçon*, *bataille*, *sacrifice* « baseball »).
C'est une indication pour X7.1, non un résultat.

### 3.3 Signaux concrets

Chaque signal est une **table versionnée** ; aucun n'utilise les codes de l'œuvre analysée au moment de l'exécution.

| # | Signal | Définition calculable | Données | Langage |
|---|---|---|---|---|
| S1 | **Sens des libellés Iconclass** | pour un sens *s*, la fréquence pondérée (idf) des libellés où *s* est le sens retenu pour un de leurs mots ; une variante améliorée désambiguïse les mots du libellé par leurs voisins, leurs ancêtres et la traduction (Lesk, PPR sur le libellé) | `definitions_index.pl` (sens/5), K (graines), `notations.txt` | Prolog |
| S2 | **Domaine iconographique** | étiquette = division ou sous-division d'Iconclass (par exemple 11 religion chrétienne, 25 nature, 31 l'homme, 7 Bible, 9 histoire antique et mythologie) ; profil d'un synset = distribution des divisions de ses libellés (S1) ; profil d'un texte = somme des profils des sens de ses mots peu ambigus ; score = affinité (log-vraisemblance ou cosinus) | arbre d'Iconclass (40 716 notations) + S1 | Prolog |
| S3 | **Co-occurrence de sens dans les libellés** | arêtes entre les sens de mots d'un même libellé ou d'une même chaîne parent-enfant, pondérées par PMI ; sert d'enrichissement du graphe de la politique PPR | idem | Prolog |
| S4 | **Association titre-code dans le corpus** | pour un mot, la distribution des divisions d'Iconclass des œuvres dont le titre le contient, estimée sur `dev` seulement ; renforce S2 par l'usage réel plutôt que par la rédaction éditoriale | corpus RKD + Wikidata (`dev`) | comptes en préparation, tables en Prolog |
| S5 | **Champs `domaine` et `sujet_garnier` de Joconde** | sens prédominant par domaine (McCarthy et al. 2004, Koeling et al. 2005) appris sur les descriptions, conditionné par `domaine` ; au moment de l'exécution, le champ est un contexte s'il est fourni, sinon on l'infère par S2 | notices Joconde (Licence Ouverte 2.0) | comptes en préparation, tables en Prolog |
| S6 | **Facette de l'AAT** | pour un mot d'objet, la facette (objets, matériaux, styles, activités) du concept AAT candidat, en concurrence avec les sens WordNet ; sélection de sens AAT par définitions et par noms préférés (Sidhu et al. 2007) | AAT dans K (7 068 concepts, 34 276 étiquettes, 15 908 arêtes) | Prolog |

### 3.4 Risques de circularité, par signal

Quatre circularités à distinguer :
- **(a) avec la référence d'annotation** : la référence de sens dépend du signal ;
- **(b) avec l'évaluation du codage** : le signal est construit à partir des codes ou des libellés que l'évaluation cherche à
  retrouver, si bien que le sens favorisé est celui qui active le code ;
- **(c) avec K** : les candidats viennent des mots d'Iconclass (les graines), si bien que les sens proches du vocabulaire Iconclass
  sont déjà sur-représentés ;
- **(d) avec les bancs de développement** : les cas sont écrits par des agents qui connaissaient les libellés.

| Signal | (a) annotation | (b) codage | (c) K | (d) bancs | Garde-fou principal |
|---|---|---|---|---|---|
| S1 | nulle si les annotateurs ne voient ni notation ni libellé | **forte** : un sens est favorisé parce qu'un libellé le porte | forte | moyenne | *leave-notation-out* : recalculer sans les libellés des notations de référence du texte, de leurs ancêtres et de leurs descendants |
| S2 | nulle | **forte** (même source) | forte | moyenne | idem ; profil du texte calculé à partir de ses mots, jamais de ses codes |
| S3 | nulle | forte | forte | moyenne | idem |
| S4 | nulle | **forte avec le corpus `test`** : mêmes codes, même distribution | faible | nulle | estimer sur `dev`, déduplication par identifiant d'œuvre et par empreinte de titre (les séries de titres très proches fuient d'un côté à l'autre) ; `test` scellé |
| S5 | **à surveiller** : `sujet_garnier` désigne souvent l'objet représenté, donc le mot lui-même ; un sens qui en est voisin est favorisé de façon quasi tautologique | faible | faible | moyenne si les notices ont servi aux bancs | rapporter **avec** et **sans** les champs de métadonnées ; partition par identifiant de notice |
| S6 | nulle | faible | moyenne | nulle | rapporter l'effet séparément |

### 3.5 Règles anti-circularité

- **R1.** La référence de sens est annotée **sans les codes** ni les libellés Iconclass (cohérent avec `QUALIFICATION_HUMAINE.md` § 2 :
  l'annotateur juge à partir du texte seul).
- **R2.** Les signaux sont estimés sur des partitions **disjointes** des textes d'évaluation, par identifiant et par empreinte de contenu.
  Les parties `test` du corpus et les bancs scellés ne servent jamais à estimer.
- **R3.** *Leave-notation-out* pour S1 à S3 dès qu'une mesure porte sur le codage.
- **R4.** Aucun signal ne lit, à l'exécution, les codes de références du texte analysé.
- **R5.** Un signal **ordonne** seulement : il ne crée ni hypothèse, ni statut, ni exclusion.
- **R6.** Chaque signal est évalué par **ablation** (effet par rapport au rang de traduction seul), jamais seulement en combinaison.

---

## 4. Protocole d'évaluation indépendant

### 4.1 Objet

Mesurer, sur des occurrences de mots polysémiques en contexte, si une politique de classement met en tête un sens acceptable, avec des
annotateurs isolés et des textes distincts des bancs de développement et de qualification. Le protocole est publié et
**figé avant l'annotation** (jeu, métriques, seuils, analyse).

### 4.2 Unités et textes

- **Unité** : une occurrence (texte, position, lemme, catégorie, langue) dont K admet **au moins deux sens**. Les sens candidats sont
  *exactement* ceux que K rend sous la configuration d'évaluation (empreinte de K consignée), sens ouverts et AAT compris.
- **Textes** : notices et cartels réels (Joconde, Chicago, Cleveland ; descriptions visuelles et textes savants s'ils existent), en
  français et en anglais, tirés au hasard dans des strates : langue (moitié-moitié), genre (au moins 15 % chacun,
  comme `QUALIFICATION_HUMAINE.md` § 1), catégorie (noms 70 %, verbes 20 %, adjectifs 10 % comme cible), classe d'ambiguïté (2-3 sens, 4-9, 10 et plus).
- **Disjonction** : l'orchestrateur fournit la liste d'exclusion (identifiants et empreintes de contenu) de tous les bancs de développement et de
  qualification ; je n'ai pas ouvert les références scellées, donc je ne peux pas la produire. Les notices déjà passées dans `joconde/entree.jsonl`
  (2 977) sont exclues par précaution.
- **Taille cible** : 1 000 occurrences par langue (environ 170 textes à 6 occurrences en moyenne), soit 2 000 occurrences et environ
  11 000 jugements (candidats) par annotateur ; version minimale : 400 par langue.

### 4.3 Annotation

- **Présentation** : pour chaque occurrence, le texte entier avec le mot marqué, puis les sens candidats **dans un ordre aléatoire fixé par
  une graine**, sans rang, sans provenance, sans score. Chaque sens est décrit par sa glose WordNet et ses lemmes anglais et français ;
  en français, par la définition DBnary quand elle existe. Les annotateurs ne voient ni les notations, ni les libellés, ni le
  moteur, ni ses sorties, ni le travail de l'autre annotateur (règles de `ORGANISATION_AGENTS.md` § 4).
- **Étiquettes par sens candidat** (graduées, comme en WSsim, Erk et al. 2013 [V] ; avec plusieurs sens possibles, comme Jurgens 2013 [V]) :
  **A** acceptable ; **P** possible (le texte ne tranche pas) ; **N** non acceptable ; **I** indécidable (texte ou sens obscur).
  Plus, par occurrence : **M** « aucun sens de K ne convient » (sens manquant), et, pour chaque N placé par une politique en première position, le
  **type d'erreur** : E1 (défaut d'inventaire), E2 (sens réel, hors contexte), E3 (sens réel, hors du champ iconographique).
- **Annotateurs** : deux agents annotateurs (rôle `semantic-annotator`) dans des dossiers de brouillon **distincts**, puis un
  troisième pour arbitrer les désaccords A/N ; **un sous-échantillon de 25 %** (environ 2 750 jugements) annoté aussi par un humain pour
  mesurer l'accord agent-humain, comme dans `QUALIFICATION_HUMAINE.md` § 3. Un guide d'annotation est essayé sur un sous-ensemble **à part**,
  jamais sur le jeu.
- **Accord** : α de Krippendorff ordinal (A > P > N) par langue, par catégorie et par classe d'ambiguïté ; pour les ensembles de
  sens acceptables, α avec la distance MASI (Passonneau 2006 [NV]). Seuil de recevabilité : α ≥ 0,67 (règle de
  `QUALIFICATION_HUMAINE.md`) ; en dessous, la catégorie n'est pas qualifiable et le guide se revoit sur une autre partie. Plafond à
  garder en tête : 0,65 à 0,80 d'accord observé pour des sens fins de WordNet [V : Jurgens 2013, table 2].
- **Risque R-gloses** : les gloses montrées servent aussi de signal à Lesk. On rapporte les résultats de la famille Lesk **séparément**, et
  on évalue la sensibilité en cachant les gloses à un sous-échantillon d'occurrences.

### 4.4 Métriques

Soit *r(o)* le classement d'une politique pour l'occurrence *o* ; les ex æquo comptent pour leur espérance sur tous les ordres
possibles (un classement entièrement à égalité est équivalent au hasard, pas à un premier sens).

| Métrique | Définition | Ce qu'elle dit |
|---|---|---|
| **A@1** | part des occurrences dont le sens de tête est A (version indulgente : A ou P) | exactitude du sens préféré |
| **N@1** | part des occurrences dont le sens de tête est N | le dommage : la preuve mise en avant repose sur un sens inacceptable |
| **Rappel de A@k** (k = 1, 2, 3) | part des sens A de l'occurrence qui sont dans les k premiers | pertinent pour D30 : on garde tous les sens, mais on veut les acceptables d'abord |
| **NDCG@3** | gains A = 2, P = 1, N = 0 | qualité du début de classement |
| **Abstention et exactitude sélective** | part d'ex æquo totaux, et A@1 sur les occurrences non abstenues | une politique qui s'abstient honnêtement vaut mieux qu'une qui devine |
| **Calibration** (si la politique rend un score) | écart de calibration attendu sur des classes de score | **condition** pour employer le mot plausibilité (§ 4.8) |
| **Effet sur les preuves** (sur le banc de développement, puis sur la qualification par l'orchestrateur) | part des conclusions dont la **première preuve ne contient aucun sens N** ; rang moyen de la meilleure preuve tout-A ; **et l'invariant : l'ensemble (conclusion, statut) est identique pour toutes les politiques** (comme `q4d` du 07/12) | l'effet sur ce que l'on montre, sans changer ce qui est établi |
| **Effet sur la précision du codage** | précision et rappel du **sous-ensemble de codes mis en avant** (codes dont la meilleure preuve n'utilise que des sens de tête), contre l'ensemble complet, qui reste inchangé | le gain de sélectivité : sur le banc du 07/12, les codes par texte positif passent de 257 à 62 avec un filtre de rang ≤ 1, mais avec perte de conclusions ; une politique de classement doit montrer la sélectivité **sans** la perte |

### 4.5 Taille et puissance statistique [L : `puissance.py`]

Test apparié (McNemar), approximation de Connor, bilatéral. *d* = part des occurrences où les deux politiques diffèrent (hypothèse : 0,3 ; elle
sera réestimée sur le pilote). Nombre d'occurrences appariées pour détecter un écart *δ* d'exactitude, avant effet de plan :

| δ \ d | 0,20 | 0,30 | 0,40 |
|---|---|---|---|
| 0,05 (α 0,05, puissance 0,8) | 626 | 940 | 1 254 |
| 0,08 (α 0,05, puissance 0,8) | 243 | 366 | 489 |
| 0,10 (α 0,05, puissance 0,8) | 155 | 234 | 312 |
| 0,15 (α 0,05, puissance 0,8) | 68 | 103 | 138 |
| 0,05 (α 0,01, puissance 0,9) | 1 186 | 1 781 | 2 376 |
| 0,08 (α 0,01, puissance 0,9) | 461 | 693 | 926 |
| 0,10 (α 0,01, puissance 0,9) | 293 | 442 | 591 |

Les occurrences d'un même texte ne sont pas indépendantes : l'effet de plan est 1 + (m − 1)ρ, soit 1,4 pour m = 5 occurrences par
texte et ρ = 0,10, ou 2,0 pour ρ = 0,25. Écart minimal détectable (α 0,05, puissance 0,8, *d* = 0,3) :

| Occurrences | effet de plan 1,0 | 1,4 | 2,0 |
|---|---|---|---|
| 60 | 0,194 | 0,228 | 0,269 |
| 400 | 0,076 | 0,090 | 0,108 |
| 600 | 0,063 | 0,074 | 0,088 |
| 1 000 (par langue) | 0,048 | 0,057 | 0,068 |
| 1 200 | 0,044 | 0,052 | 0,063 |
| 2 000 (deux langues fusionnées) | 0,034 | 0,041 | 0,048 |


- **Choix proposé** : 1 000 occurrences par langue pour la **comparaison principale** (politique contre rang de traduction), pour
  détecter 0,07 d'écart par langue avec un effet de plan de 2,0, avec correction de Holm sur au plus 8 comparaisons préinscrites.
  Les deux langues fusionnées (2 000 occurrences) descendent à 0,048 avec le même effet de plan.
- **Intervalles** : bootstrap apparié **par texte** (10 000 rééchantillonnages, graine fixée) ; le test de McNemar sert de contrôle de sensibilité.
  Les 60 sens du jeu de développement n'ont d'intérêt que pour déboguer : à 60 occurrences, l'écart minimal détectable est de 0,19 à 0,27.
- **Accord** : avec 85 % d'accord brut et trois classes, la simulation donne un α moyen de 0,76, avec un intervalle empirique à 95 %
  de [0,65 ; 0,87] pour 100 éléments, [0,69 ; 0,82] pour 300, [0,72 ; 0,81] pour 600, [0,73 ; 0,79] pour 1 500 [L].
- **Effet sur le codage** : la qualification prévue (environ 60 textes, 300 couples) détecte, pour *d* de 0,05 à 0,20 de paires discordantes,
  0,04 à 0,07 sans effet de plan, 0,05 à 0,10 avec un effet de plan de 2 [L]. Elle ne permet pas de mesurer l'effet *propre* d'une
  politique sur la précision du codage si le classement ne change que la mise en avant : cet effet sera descriptif, sur le banc de
  développement.
- **Coût d'annotation** : environ 22 000 jugements d'agents (2 langues × 2 annotateurs × 5 500) et environ 2 750 jugements humains.

### 4.6 Lignes de base

| Code | Ligne de base | Définition |
|---|---|---|
| B0 | **aléatoire** | espérance sur tous les ordres : 1/|S| pour A@1 par occurrence |
| B1 | **premier sens** | rang de fréquence de WordNet (`tag_cnt` de `cntlist`, RG1) ; en français, rang du synset parmi ceux que K donne au mot, par fréquence décroissante (définition de l'étude du 07/12) |
| B2 | **rang de traduction cumulé** (DBnary + WordNet) | première politique de l'interface de préférence, en cours de finalisation |
| B3 | **classement historique** | la politique `historique` (`docs/POLITIQUE_PREFERENCE.md` § 4.1) : `msort` des candidats `(L-Hs)-Ap`, soit le moins d'hypothèses d'abord, puis l'ordre standard des termes ; ce n'est pas l'appui de rang minimal (définition corrigée le 16/12, `docs/BILAN_QUESTIONS_OUVERTES_1612.md`, C8 ; la supposition initiale est conservée au § 7, Q9) |
| B4 | **meilleure combinaison sans contexte** | B2 plus provenance (WOLF et DBnary, WOLF seul) et désalignement, pour isoler ce que le contexte apporte réellement |
| B5 | **borne neuronale** (évaluation seule) | seulement avec l'accord de la propriétaire (Q2) |
| — | **plafond d'accord** | accord des annotateurs : une politique ne peut pas être « meilleure » que lui sans que la référence soit mise en cause |

### 4.7 Analyse préinscrite

- Les comparaisons principales sont déclarées avant l'annotation : au plus 8 (une par famille de § 2, plus la combinaison) ; correction de Holm.
- Critère de succès (proposé, à ratifier) : borne inférieure de l'IC à 95 % de ΔA@1 (politique contre B2) strictement positive **et** Δ ≥ 0,05.
  Critère d'abandon : borne supérieure de l'IC < 0,03.
- Le jeu est employé **une seule fois par configuration figée** ; on consigne chaque consultation. Les poids de la combinaison sont
  réglés sur le développement, jamais sur le jeu. Si le jeu est consulté trop souvent, il cesse d'être indépendant : on en tire un nouveau.
- Les résultats sont rapportés par langue, genre, catégorie, classe d'ambiguïté et par type d'erreur (E1, E2, E3), avec les
  mesures défavorables.

### 4.8 Conditions pour employer le mot « plausibilité »

Proposition, à confirmer par la propriétaire (Q8). Une méthode peut être dite « plausibilité » si, simultanément :
1. elle a été évaluée sur le jeu indépendant, selon ce protocole préinscrit ;
2. elle rend un score calibré sur ce jeu (écart de calibration attendu rapporté ; Liu et Liu 2023 montrent que les probabilités brutes des systèmes de WSD ne sont pas fiables [C7]) ;
3. son gain contre B2 vérifie le critère du § 4.7 dans chaque langue ;
4. ses performances sont stables entre genres, et son accord avec la référence humaine du sous-échantillon est publié.

---

## 5. Interface de préférence et expériences ordonnées (X7 mise à jour)

### 5.1 Une méthode contextuelle est une politique de classement

**Contrat proposé** (à aligner sur l'interface en cours de conception ; le point 1 est une exigence nouvelle) :

1. **La politique reçoit le contexte, pas seulement les candidats** : l'occurrence (document, position, lemme, catégorie, langue), les lemmes
   et dépendances du texte, les autres occurrences, et les métadonnées facultatives. Le rang de traduction n'a pas besoin de contexte ; une
   politique contextuelle en a besoin, et l'interface actuelle ne le prévoit peut-être pas [NV : je n'ai pas lu la conception en cours].
2. **Sortie** : une **permutation** des sens admissibles (même ensemble, même cardinal), avec scores, ex æquo permis, et un marqueur
   `abstention` quand la politique n'a aucune information.
3. **Invariants** (tests métamorphiques) :
   - I1 l'ensemble des sens est inchangé ;
   - I2 déterminisme : à scores égaux, l'ordre canonique fixe départage ;
   - I3 la politique ne lit ni les statuts, ni les preuves, ni les références ;
   - I4 les hypothèses `lecture_sens` d'une preuve et leurs natures sont inchangées ;
   - I5 l'ensemble (conclusion, statut, hypothèses) est identique pour toute politique : seul l'ordre de présentation et d'examen change ;
   - I6 pas de repli silencieux : l'abstention est dite ;
   - I7 traçabilité : identifiant de politique, version, empreintes des tables et des ressources.
4. **Composition** : `composer(P1, P2)` lexicographique (P2 départage les ex æquo de P1) ou pondérée ; la forme se choisit par X7.9. Le rang de
   traduction cumulé est le *a priori* ; une politique contextuelle y ajoute.

### 5.2 Classement, exclusion démontrée, restriction : trois choses

| | Effet sur l'ensemble des sens admissibles | Décision |
|---|---|---|
| **Classement** (politique de préférence) | aucun | cette étude ; pas de décision de la propriétaire hors des questions Q1 à Q9 |
| **Exclusion démontrée** (`INTERPRETATIONS_ADMISSIBLES.md` § 4.2) | retire des sens, chacun avec une contrainte citée et sa source | déjà prévue ; hors du périmètre |
| **Restriction statistique** (seuil, top-k, « n'élimine que les sens très improbables », l'option C de l'ancien X7) | retire des sens sans démonstration | **décision de la propriétaire** (Q3) |

Ce que coûte une restriction, d'après l'étude du 07/12 [L, `LISEZMOI.md`] : un filtre « rang de sens ≤ 1 » ne garde que 5 des 19 conclusions fr (9 des
14 perdues sont de référence `établie`) ; « rang de traduction ≤ 1 » en garde 16 mais perd 2 conclusions `établie` ; le filtre RG3 « plausibles et douteux » en garde
18 sur 19 et perd 1 `établie`. En anglais, le rang ≤ 1 perd 5 des 31 conclusions. Un classement ne change aucune de ces conclusions (`q4d`).

**Un usage non exclusif du classement sous budget** : l'ordre d'examen. Si le calcul est borné, le moteur examine d'abord les sens de tête ; les
classes non examinées sont rapportées `incomplet` (règles f1 à f3 de `INTERPRETATIONS_ADMISSIBLES.md` § 3.7), jamais écartées. C'est de la préférence
au sens du § 4.1 du même document, et cela ne transforme aucune conclusion conditionnelle en inconditionnelle.

### 5.3 Expériences ordonnées

Les seuils sont ceux du § 4.7 sauf mention. Le coût est une estimation d'ordre de grandeur (jours-agent, hors annotation commune).

| # | Expérience | Hypothèse | Mesure | Critère d'arrêt | Coût | Articulation avec l'interface |
|---|---|---|---|---|---|---|
| **X7.0** | **Jeu indépendant et harnais** : liste d'exclusion, guide, pilote, annotation, évaluateur Python, tests métamorphiques I1 à I7 | le jeu atteint α ≥ 0,67 par catégorie | accord, taille, strates | arrêt si α < 0,67 après deux révisions du guide : on demande un autre dispositif d'annotation | élevé (annotation) ; mutualisé | prérequis de toutes |
| **X7.1** | **Diagnostic des erreurs** de B2 et de B3 sur le jeu : part de N@1 de type E1, E2, E3 | au moins la moitié des N@1 de B2 sont de type E2 ou E3 (les seuls que le contexte peut corriger) | N@1 par type, par langue | si E2 + E3 < 30 % : la priorité est la qualité de l'inventaire et de l'alignement de K, non le contexte ; les expériences X7.3 à X7.8 sont suspendues | faible (analyse) | aucune politique ; oriente les suivantes |
| **X7.2** | **A priori sans contexte** : rang de traduction, provenance (WOLF et DBnary), désalignement, rang de fréquence ; en plus, sens prédominant par domaine appris sur Joconde, Chicago, Cleveland (S5) | un a priori de domaine bat B2 d'au moins 0,05 en A@1 | ΔA@1, N@1 | arrêt si l'IC contient 0 sur les deux langues | faible à moyen | politiques sans contexte ; composent avec B2 |
| **X7.3** | **Domaines** : WordNet Domains (si la version 3.0 est disponible), pointeurs `;c` de WordNet, domaines iconographiques (S2) | l'affinité de domaine corrige les sens d'un autre domaine (échecs, chute d'eau, baseball) | A@1, rappel de A@2, par catégorie | arrêt si pas de gain sur les occurrences à candidats de domaines différents | faible | politique à contexte de document (profil du texte) |
| **X7.4** | **Lesk étendu** en anglais (gloses WordNet) et en français (définitions DBnary ou gloses du synset), pondération idf | le recouvrement discrimine les sens d'objets et d'actions dans les notices | A@1, abstention, NDCG@3 | arrêt si inférieur à B2 + 0,03 sur les deux langues, ou si sensible au masquage des gloses (R-gloses) | faible | politique à contexte local (fenêtre ou phrase) |
| **X7.5** | **PPR** : (a) UKB externe comme oracle, graphe WordNet, dictionnaire = K, poids = B2 ; (b) enrichissements (gloses [NV], S3) ; (c) réimplémentation Prolog en sous-graphe | le contexte graphique apporte au-delà de l'a priori : ΔA@1 ≥ 0,05 contre B2 ; la réimplémentation reproduit l'ordre d'UKB | ΔA@1 ; temps par occurrence ; corrélation de rang avec UKB (τ) | (a) arrêt si ΔA@1 < 0,03 : on ne réimplémente pas ; (c) arrêt si le temps dépasse un budget fixé avec l'orchestrateur | moyen à élevé | politique à contexte de document ; UKB reste un outil d'évaluation |
| **X7.6** | **Cohérence entre occurrences** : (i) mesure descriptive de l'identité de sens entre occurrences d'un même lemme dans un même texte ; (ii) bonus de cohérence en seconde passe | l'identité de sens atteint au moins 85 % sur nos textes | taux d'identité ; ΔA@1 de la seconde passe | arrêt si (i) < 85 % : poids nul ; ΔA@1 < 0,02 : abandon | faible | politique de seconde passe, composée avec une première |
| **X7.7** | **Préférences de sélection** : VerbNet (en), Verb∋Net (fr), types ramenés aux synsets | un type attendu départage les sens d'un argument de verbe | couverture (part des occurrences concernées) ; A@1 sur ce sous-ensemble ; N@1 sur les personnifications de la famille `nr-` | arrêt si la couverture est < 10 % des occurrences du jeu ou si N@1 augmente sur `nr-` | moyen | politique ; jamais exclusion (`INTERPRETATIONS_ADMISSIBLES.md` § 4.5) |
| **X7.8** | **Embeddings statiques** (table de voisinage précalculée, § 2.7) | Lesk avec embeddings dépasse X7.4 d'au moins 0,05 | ΔA@1 contre X7.4 et X7.3 ; taille de la table | arrêt si ΔA@1 < 0,03, ou **sans la décision de licence Q6** | moyen à élevé | politique à contexte local ; table sous CC BY-SA |
| **X7.9** | **Combinaison** : composition lexicographique et pondérée des politiques retenues ; poids réglés sur le développement ; **évaluation unique** sur le jeu ; calibration | la combinaison dépasse la meilleure politique seule et B4 | A@1, N@1, calibration, effet sur les preuves (invariant I5) | arrêt si ΔA@1 < 0,03 contre la meilleure politique seule | moyen | `composer/2` ; **seule étape où la plausibilité peut être discutée** (§ 4.8) |
| **X7.10** | **Effet sur les preuves et sur le codage**, banc de développement puis qualification | le classement met en tête une preuve sans sens N pour une part plus grande de conclusions (contre 0/19 pour la première preuve du moteur et 16/19 pour le rang de traduction cumulé, le 07/12) | part de conclusions à première preuve sans sens N ; précision du sous-ensemble mis en avant ; invariant I5 | arrêt immédiat si I5 est violé | faible | politique en production |
| **X7.11** | **Borne neuronale** (évaluation seule), si la propriétaire l'accorde | un modèle appris donne une borne supérieure, qui situe les politiques sans LLM | A@1 | sans objet | moyen | aucune ; aucun modèle distribué |

**Ancien X7 et nouvelle correspondance.** A (UKB, premier sens témoin) devient X7.2 à X7.5 ; B (petit modèle de désambiguïsation) devient X7.11, en évaluation seule ; C
(éliminer les sens très improbables) n'est **plus une expérience** : c'est la restriction du § 5.2, soumise à la décision Q3. On peut seulement
en simuler le coût, comme M1 l'a fait le 07/12.

---

## 6. Ressources : licences et vérification

| Ressource | Licence | Vérification | Remarque |
|---|---|---|---|
| WordNet 3.0 | licence de Princeton (notice sur toute copie) | [L] `LICENSE` et audit du 28/11 | redistribuable avec notice |
| WOLF (OMW 1.4 fra) | CeCILL-C | [L] en-tête du fichier, audit | une version modifiée reste sous CeCILL-C |
| DBnary (fr, en) | CC BY-SA 4.0 ; extracteurs MIT | [L] manifeste, audit | partage à l'identique pour les tables dérivées |
| WoNeF | CC BY-SA 3.0 FR **ou** LGPL-LR (discordance) | [L] audit | non utilisé ici ; décision en attente |
| WordNet Domains | **CC BY 3.0** | [V] page FBK ; version 3.0 et format [NV] | **absent de l'audit des licences** |
| fastText (vecteurs 157 langues) | **CC BY-SA 3.0** | [V] fasttext.cc | table dérivée sous partage à l'identique |
| UKB | **GPL v3** | [V] README et article | appel comme programme séparé ; ne pas copier le code dans un dépôt MIT |
| NLTK (Lesk) | Apache 2.0 | [C7] | non nécessaire : Lesk se réécrit en Prolog |
| VerbNet 3.3 | licence de l'Université du Colorado (notice) | [L] audit ; texte intégral non relu | notice obligatoire |
| FrameNet 1.7 | CC BY 3.0 | [L] index NLTK ; page officielle illisible | à confirmer à la source |
| Verb∋Net | CC BY-SA 4.0 | [C7] | |
| Iconclass | **CC0 1.0** | [L] `LICENSE`, audit | |
| AAT (Getty) | ODC-By 1.0 | [L] manifeste de K | |
| Corpus RKD / Wikidata | ODC-By 1.0 / CC0 | [L] `manifeste.json` du corpus | |
| Notices Joconde | Licence Ouverte v2.0 | [L] manifeste ; audit | |
| Listes d'autorités Joconde | **contradictoire** : Licence ouverte Etalab (ministère) ou CC-BY-SA (métadonnées de 13 listes) | [L] audit | n'utiliser que les champs de notices, non les définitions des listes, tant que la question n'est pas tranchée |
| Cartels Chicago / Cleveland | CC BY 4.0 (descriptions) / CC0 | [L] manifestes | |
| UDPipe (modèles) | CC BY-NC-SA 4.0 | [L] inventaire du 29/11 | déjà dans le pipeline |
| XL-WSD, SemEval-2013, FrSemCor | CC BY-NC ; [NV] ; contradictoire | [C7] | évaluation interne seule ; hors domaine |
| FrenchSemEval | GPL-3.0 ou LGPL (fiche contradictoire) | [S] | à vérifier à la source |
| SyntagNet | [NV] | page inaccessible | |
| BabelNet | [NV ici] | non consultée | exclue par défaut |

---

## 7. Questions à la propriétaire

**Q1. Qui annote le jeu indépendant ?**
- (a) Deux agents isolés plus un arbitre, avec un quart du jeu relu par un humain *(proposition de l'étude : le coût humain est borné à environ 2 750 jugements)*.
- (b) Deux annotateurs humains pour tout le jeu (le coût passe à environ 22 000 jugements humains au total ; le protocole humain du 25/11 en prévoit 300 couples).
- (c) Un dispositif mixte : les humains sur le français, les agents sur l'anglais.

**Q2. Une borne neuronale d'évaluation est-elle autorisée ?**
- (a) Non : on se limite aux politiques sans modèle appris.
- (b) Oui, à titre d'évaluation seule, avec un modèle sous licence non commerciale (ConSeC, EWISER ou AMuSE-WSD [C7]) : aucune distribution, aucune dépendance du moteur.
- (c) Oui, mais seulement sur un sous-ensemble (par exemple l'anglais).

**Q3. Une restriction des sens admissibles est-elle jamais envisageable ?** Toute restriction statistique est hors de cette étude.
- (a) Jamais : classement et exclusions démontrées seulement *(cohérent avec la contrainte « n'écarte jamais définitivement »)*.
- (b) Seulement comme ordre d'examen sous budget, avec classes non examinées rapportées `incomplet` (§ 5.2).
- (c) Une restriction nommée, sous forme d'hypothèse déclarée (`lecture_sens`), jamais silencieuse : à décider après X7.9, et seulement si le coût mesuré est acceptable.

**Q4. Quels textes pour le jeu ?** Les notices Joconde, les cartels de Chicago et de Cleveland (licences compatibles, § 6), ou d'autres sources
(descriptions visuelles, textes savants) ? Et qui détient la liste d'exclusion (identifiants et empreintes de tous les bancs de développement et de qualification) ?

**Q5. Quelle granularité pour la métrique principale ?**
- (a) Le synset de K (fin, accord plus bas).
- (b) Le synset avec **sens acceptables multiples** : A ou P (proposition).
- (c) Les supersens (fichiers lexicaux de WordNet, comme les supersens de FrSemCor), plus robustes à l'accord, avec la mesure fine en complément.

**Q6. Licences des tables dérivées.** Une table de voisinage dérivée de fastText (CC BY-SA 3.0) et des tables dérivées de DBnary (CC BY-SA 4.0) exigent le
partage à l'identique. Les accepte-t-on dans la couche à partage à l'identique de K, ou limite-t-on les ressources à celles sans partage à l'identique ? WordNet Domains
(CC BY 3.0) demande en outre d'être ajouté à l'audit des licences.

**Q7. Quel usage des corpus ?** Le corpus RKD et Wikidata (`dev` seulement) et les notices Joconde peuvent fournir des signaux (S4, S5).
- (a) Oui, avec la partition par identifiant et par empreinte (R2) ;
- (b) Non : seuls les libellés Iconclass et K servent, pour limiter la circularité.

**Q8. Vocabulaire.** Les classes RG1 à RG4 de l'étude du 07/12 s'appellent « plausible », « douteux », « absurde » ; elles se fondent sur des rangs, non sur un contexte. Faut-il
les renommer (par exemple « rang 1 », « rangs 2-3 », « rang ≥ 4 ») pour réserver « plausibilité » ? Et les quatre conditions du § 4.8 définissent-elles bien
« évaluée indépendamment » ?

**Q9. Le « classement historique ».** J'ai supposé qu'il s'agit de l'ordre d'émission du moteur c5 (la preuve émise en premier est celle d'appuis de rang minimal), avec le rang de
fréquence comme ordre de repli. Est-ce bien cela ?

> **Réponse (16/12, `docs/BILAN_QUESTIONS_OUVERTES_1612.md`, C8).** Non : `historique` range par `msort` de `(L-Hs)-Ap`
> (nombre d'hypothèses, puis ordre standard des termes), sans rang ni repli par fréquence. B3 est cette politique.

**Q10. Ordre et budget.** L'étude recommande de commencer par X7.0 (le jeu) et X7.1 (le diagnostic), qui coûtent le plus et qui décident du reste. Souhaite-t-elle les
lancer avant la fin du classement par rang de traduction (cela ne les retarde pas, mais les mesures de B2 attendront sa version finale) ?

---

## 8. Limites et points non vérifiés

- **Lecture des erreurs de développement.** La séparation E1/E2 du § 3.2 est ma lecture, non adjudiquée, des raisons écrites par un autre agent ; le jeu de développement est petit
  (10 cas, variantes d'un même texte). Elle motive X7.1, rien de plus.
- **Hypothèses chiffrées.** *d* = 0,3 de paires discordantes, ρ = 0,10 à 0,25 d'intra-classe, 6 occurrences par texte : hypothèses de conception, à réestimer sur le pilote. Les seuils de succès
  (0,05 ; 0,03 ; 85 %) sont des propositions.
- **Non revérifiés ici.** XL-WSD et SemEval-2013 en français [C7] (le PDF d'AAAI a répondu 520). WordNet Domains : version alignée sur WordNet 3.0, taille et format (page
  de téléchargement : 502) ; Magnini et al. 2002 (texte restreint) ; Krovetz 1998 ; Passonneau et al. 2006 (MASI) ; Navigli et Lapata 2010 (chiffres) ; chiffres de Tripodi et Pelillo
  2017 ; licences de SyntagNet, de BabelNet, de FrenchSemEval et du fichier de gloses de Princeton ; les licences exactes de l'implémentation de Basile et al. 2014 et du code de
  Breit 2020. Dror et al. (2018, ACL, *The Hitchhiker's Guide to Testing Statistical Significance in NLP*) est cité comme repère sur les tests de signification : seules ses métadonnées ont été lues.
- **Coûts** : ordres de grandeur, jamais mesurés ; en particulier le coût du PPR en Prolog (11 millions d'opérations par PPR complet) et la taille des vecteurs en termes Prolog.
- **Origine des chiffres** : les comptages viennent des scripts du § 9, les chiffres de la littérature des textes cités (avec leur étiquette) ; aucun chiffre n'est donné de mémoire.
- **K n'a pas été chargé** : lecture en texte seulement (expressions régulières ; 165 faits non lus), conformément à la consigne. Les comptes de sens par mot incluent les sens ouverts et AAT.
- **Interface de préférence** : la conception en cours n'a pas été lue (elle n'est pas dans la branche `origin/main`) ; § 5.1 est une exigence à confronter à elle.

---

## 9. Reproductibilité

Les scripts sont dans le brouillon `/home/user/donnees/etudes/selection_contextuelle_1412/` ; ils ne lisent les
données qu'en lecture seule, avec `python3 -I`.

| Script | Commande | Sortie | Ce qu'il produit |
|---|---|---|---|
| `stat_k.py` | `python3 -I stat_k.py /home/user/donnees/k/iconclass_04/k.pl` | `stat_k.txt` | comptes de faits de sens, sens par mot (§ 3.2) |
| `stat_defs.py` | `python3 -I stat_defs.py /home/user/donnees/base/definitions_index.pl` | `stat_defs.txt` | candidats par mot de libellé (§ 3.2) |
| `stat_wn_graphe.py` | `python3 -I stat_wn_graphe.py /home/user/donnees/WordNet-3.0/dict` | `stat_wn_graphe.txt` | synsets, pointeurs, pointeurs de domaine (§ 2.2, § 2.4) |
| `bootstrap_dev.py` | `python3 -I bootstrap_dev.py …/etude_hypotheses_kic/classement_manuel.json` | `bootstrap_dev.txt` | IC bootstrap par cas (§ 3.2) |
| `puissance.py` | `python3 -I puissance.py` | `puissance.txt` | puissance, écart minimal détectable, simulation de α (§ 4.5) |

Autres mesures locales, faites en ligne de commande : décompte des sens et définitions de `fr_dbnary_ontolex.ttl.bz2`
(`bzcat … | awk`, 710 965 sens, 710 986 définitions, 656 867 lignes d'exemple) ; décompte des `SELRESTR` de VerbNet 3.3 (`grep`) ;
décompte des notices Joconde par champ (Python) ; lecture des `LICENSE`. Les PDF cités sont conservés dans `src/` du brouillon, avec leur texte extrait (`pdftotext`).

---

## 10. Sources

**Vérifiées dans le texte [V] ou la page officielle**
1. Raganato, Camacho-Collados, Navigli, *Word Sense Disambiguation: A Unified Evaluation Framework and Empirical Comparison*, EACL 2017, p. 99-110. https://aclanthology.org/E17-1010/ (tableaux 2, 3, 4).
2. Agirre, López de Lacalle, Soroa, *The risk of sub-optimal use of Open Source NLP Software: UKB is inadvertently state-of-the-art in knowledge-based WSD*, arXiv:1805.04277, 2018. https://arxiv.org/abs/1805.04277 (tableaux 1 à 3).
3. Gale, Church, Yarowsky, *One Sense Per Discourse*, atelier DARPA Speech and Natural Language, 1992. https://aclanthology.org/H92-1045/
4. Martínez, Agirre, *One Sense per Collocation and Genre/Topic Variations*, EMNLP-VLC 2000, p. 207-215. https://aclanthology.org/W00-1326/
5. McCarthy, Koeling, Weeds, Carroll, *Finding Predominant Word Senses in Untagged Text*, ACL 2004. https://aclanthology.org/P04-1036/
6. Koeling, McCarthy, Carroll, *Domain-Specific Sense Distributions and Predominant Sense Acquisition*, HLT-EMNLP 2005. https://aclanthology.org/H05-1053/
7. Resnik, *Selectional Preference and Sense Disambiguation*, atelier SIGLEX 1997. https://aclanthology.org/W97-0209/
8. Bentivogli, Forner, Magnini, Pianta, *Revising the WordNet Domains Hierarchy: semantics, coverage and balancing*, atelier COLING 2004. https://aclanthology.org/W04-2214/
9. Segonne, Candito, Crabbé, *Using Wiktionary as a Resource for WSD: the Case of French Verbs*, IWCS 2019, p. 259-270. https://aclanthology.org/W19-0422/
10. Sidhu, Klavans, Lin, *Concept Disambiguation for Improved Subject Access Using Multiple Knowledge Sources*, LaTeCH 2007, p. 25-32. https://aclanthology.org/W07-0904/
11. Breit, *Interlinking Iconclass Data with Concepts of Art & Architecture Thesaurus*, AI4HI 2020, p. 11-15. https://aclanthology.org/2020.ai4hi-1.2/
12. Jurgens, *Embracing Ambiguity: A Comparison of Annotation Methodologies for Crowdsourcing Word Sense Labels*, NAACL-HLT 2013. https://aclanthology.org/N13-1062/ (table 2).
13. Erk, McCarthy, Gaylord, *Measuring Word Meaning in Context*, *Computational Linguistics* 39(3):511-554, 2013. https://aclanthology.org/J13-3003/
14. Agirre, López de Lacalle, Soroa, *Random Walks for Knowledge-Based Word Sense Disambiguation*, *Computational Linguistics* 40(1):57-84, 2014 (référence). https://aclanthology.org/J14-1003/
15. Moro, Raganato, Navigli, *Entity Linking meets Word Sense Disambiguation: a Unified Approach*, TACL 2:231-244, 2014 (référence et résumé). https://aclanthology.org/Q14-1019/
16. Tripodi, Pelillo, *A Game-Theoretic Approach to Word Sense Disambiguation*, *Computational Linguistics* 43(1):31-70, 2017, DOI 10.1162/COLI_a_00274 (résumé). https://arxiv.org/abs/1606.07711
17. Lesk, *Automatic sense disambiguation using machine readable dictionaries…*, SIGDOC 1986, DOI 10.1145/318723.318728 (notice Crossref).
18. UKB : dépôt et `src/README`, GPL v3. https://github.com/asoroa/ukb
19. fastText, vecteurs de mots pour 157 langues, licence CC BY-SA 3.0. https://fasttext.cc/docs/en/crawl-vectors.html ; Grave, Bojanowski, Gupta, Joulin, Mikolov, LREC 2018, arXiv:1802.06893.
20. WordNet Domains, FBK, licence CC BY 3.0. https://nlplab.fbk.eu/tools-and-resources/lexical-resources-and-corpora/wordnet-domains (la page https://wndomains.fbk.eu/download.html a répondu 502).

**Vues dans un résumé ou une source secondaire [S]**
21. Banerjee, Pedersen, *Extended gloss overlaps as a measure of semantic relatedness*, IJCAI 2003, p. 805-810 (référence relevée dans [1]).
22. Basile, Caputo, Semeraro, *An Enhanced Lesk Word Sense Disambiguation Algorithm through a Distributional Semantic Model*, COLING 2014 (référence relevée dans [1]).
23. Magnini, Cavaglià, *Integrating Subject Field Codes into WordNet*, LREC 2000 (référence relevée dans [8]) ; Magnini, Strapparava, Pezzulo, Gliozzo, *The Role of Domain Information in Word Sense Disambiguation*, *Natural Language Engineering* 8(4):359-373, 2002, DOI 10.1017/S1351324902003029 (notice DBLP et résumé FBK).
24. Krovetz, *More Than One Sense Per Discourse*, atelier SENSEVAL, 1998 (cité dans [4]).
25. Navigli, Lapata, *An Experimental Study of Graph Connectivity for Unsupervised Word Sense Disambiguation*, IEEE TPAMI 32(4):678-692, 2010, DOI 10.1109/TPAMI.2009.36.
26. Maru, Scozzafava, Martelli, Navigli, *SyntagNet*, EMNLP-IJCNLP 2019, p. 3534-3540. https://aclanthology.org/D19-1359/
27. Dror, Baumer, Shlomov, Reichart, *The Hitchhiker's Guide to Testing Statistical Significance in Natural Language Processing*, ACL 2018. https://aclanthology.org/P18-1128/ (métadonnées lues seulement).

**Étude C7 et documents du dépôt** : `docs/ETAT_DE_L_ART_C7.md` (§ 6, XL-WSD, SemEval-2013, FrSemCor, ConSeC, EWISER, AMuSE-WSD, SyntagRank) ; `docs/EXPERIENCES_C7.md` (X7) ; `docs/NOYAU_0_4.md` ;
`docs/INTERPRETATIONS_ADMISSIBLES.md` (§ 3.7, § 4) ; `docs/PLAN_V1.md` (§ 0) ; `docs/QUALIFICATION_HUMAINE.md` ; `docs/ORGANISATION_AGENTS.md` ; `oedipamaas/socle/compilation.pl` (`sens_de_mot/5`).

**Données locales** : `/home/user/donnees/bancs_phase1/v3/etude_hypotheses_kic/` (`LISEZMOI.md`, `classement_manuel.json`) ; `/home/user/donnees/k/iconclass_04/` ;
`/home/user/donnees/base/definitions_index.pl` ; `/home/user/donnees/corpus/` ; `/home/user/donnees/joconde/` ; `/home/user/donnees/cartels/` ; `/home/user/donnees/audit_licences/` (`RAPPORT.md`,
`STRUCTURE_LICENCES.md`, `INVENTAIRE_29_11.md`) ; `/home/user/donnees/ressources/` (DBnary, OMW, VerbNet, FrameNet) ; `/home/user/donnees/WordNet-3.0/`.
