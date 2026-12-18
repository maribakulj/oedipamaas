# R3 : typologie des échecs du moteur actuel (établie sur la trace)

Rôle : formal-architect. Base : `/home/user/donnees/base_mesure_r3`, worktree `/home/user/oedipamaas-r3-wt` (16e54e6),
sorties brutes `R3_mesures/` (lecture seule). Étude seulement : rien n'a été modifié hors de ce dossier.

## R. Révision après vérification (2026-12-18)

La vérification indépendante est dans `R3_typologie/verification/COMPARAISON.md` et `ESCALADES.md`. Résultat de la
première version : accord de 21/30 sur la classe et de 14/30 sur le composant ; sur les 16 items vraiment aveugles, 9/16
et 2/16. La version 1 (§ 0 à § 11 ci-dessous) est **conservée telle quelle**. Ses chiffres qui changent sont repris
ici dans des tableaux avant/après. `typologie_v1.jsonl` garde ses enregistrements, sans modification. Dans
`typologie.jsonl`, chaque enregistrement porte `classe_v1` et `composant_v1`, puis les champs révisés.

### R.0 Escalades, mises à jour

- **E-a (41D2651, candidat en C4)** : confirmé. J'adopte les deux nuances de l'auditeur.
  - « broderie » est absent de WOLF. L'appui est donc une égalité de mot, sans hypothèse de sens. Un mot inconnu du K
    produit ainsi une conclusion inconditionnelle, alors qu'un mot connu (« bataille ») reste conditionnel.
  - La protection des 2032 autres codes C4 est accidentelle : aucune hypothèse ne dit « le texte ne décrit pas
    l'image ». Avec une compilation `compilee`, le même appui donnerait `etablissable`.
  - L'écart documentaire `ASSERTIONS.md` (« pas de valeur par défaut ») contre `interpretation.pl:447-448` (défauts
    `affirme` et `represente`) est la cause amont.
- **E-b (M1 sans `non_ancre`)** : confirmé. M1 v2 ne produit pas `non_ancre`, mais il le transmet si l'option `portees`
  l'écrit. La décision reste à formuler à la propriétaire, avec trois options :
  1. documenter v2 ;
  2. rétablir `non_ancre` pour les genres `titre` et `notice` ;
  3. ajouter une hypothèse explicite de figuration à toute assertion tirée d'un `titre` ou d'une `notice`.
- **E-c (filtre (ii))** : l'artefact est plus étendu que dans la version 1. Les codes interdits sans preuve sont
  6 en M0 C2, 1 en M1 C1 et 2 en M1 C2. Le rappel est touché lui aussi. La variante demandée est au § R.5.
- **Nouveau, d (affaiblissement non déclaré)** : confirmé par mon propre décompte dans
  `base_mesure_r3/requetes_index.pl`. 61 requêtes `individu` anglaises et 57 françaises, de forme `X(NOM)n`, sont
  `compilee` avec `[]` alors qu'elles sont réduites à `nom/2` (« David penitent » devient `nom(DAVID)`). Cela contredit
  `definitions.pl:57-60` (« jamais trop faible ») et la règle « pas de repli silencieux ». Le statut `compilee` lève de
  plus le plafond `candidat`. La sonde établit que la compilation est une faute suffisante pour 11I62(DAVID)41 en C3 et
  C4 : la requête stricte exige « penitent », qui manque au graphe.
- Le dossier `R3_etalon/__pycache__/ic.cpython-313.pyc` est daté de 02:31, avant cette révision. Il vient peut-être
  d'une importation de `ic.py` lors de ma première passe. C'est un cache, pas un contenu. Je n'y ai pas touché, parce que
  le supprimer serait aussi écrire hors de mon dossier. Les scripts de cette révision tournent avec `-B` ou
  `dont_write_bytecode`.

### R.1 Deux comptes pour chaque écart

- **(a) Première faute de la chaîne. C'est une convention déclarée, pas un constat.** On prend la première faute
  *présente* dans l'ordre lecteur → portée → compilation → K → satisfaction → désignation. Pour les omissions,
  l'inférence de scène (`K_scene`) se range au niveau du K, la garantie au niveau de la satisfaction, le délai en
  dernier. En C3 et C4, (a) vaut toujours « portée », par construction : le texte ne décrit pas l'image et toutes les
  assertions sont `represente`. Ce n'est donc **pas** une mesure de priorité.
- **(b) Fautes suffisantes.** Ce sont les composants dont la seule correction supprime l'écart.
  `correction_conjointe` donne l'ensemble à corriger ensemble quand aucun composant ne suffit seul. Chaque
  enregistrement indique comment le compte est établi (`statut_b`, `etablissement`). Pour les codes produits
  (`contrefactuel.py`, `sonde_contrefactuelle.pl`) :
  - **portée (sonde)** : le graphe est réécrit, et toute portée `represente` devient `non_ancre`. La faute suffit si le
    code n'est plus satisfait. Résultat : 3249 tests sur 3249 en C3/C4 (402 transferts M0+M1, 2847 attributions).
  - **compilation (sonde)** : une *requête stricte* est construite. Elle est au plus aussi forte qu'une compilation
    correcte du libellé :
    - (i bis) dans une coordination « X et Y » de noms propres, chaque membre est exigé ;
    - (i) un fragment de disjonction doit porter les noms de la lecture complète, et un fragment fait du seul nom est
      retiré ;
    - (ii) un mot non couvert est exigé ;
    - (iii) un attribut d'une requête `X(NOM)n` affaiblie sans déclaration est exigé.

    La compilation est suffisante si la requête compilée est satisfaite et la stricte ne l'est pas. Le témoin de
    fidélité tient : la requête de l'index est satisfaite dans tous les cas testés. Les gardes sont les suivantes : pas
    de règle si le libellé contient « or/ou », « e.g. » ou une liste « , ; » ; un terme cité n'est pas exigé ; une
    coordination de catégories est une union. Revue manuelle : sur un premier échantillon (graine 20261224), 6 requêtes
    strictes sur 12 étaient trop fortes, d'où ces gardes. Sur un second (graine 20261225), 15 sur 15 sont acceptables
    (`validation_manuelle.jsonl`). Sans requête stricte constructible, le résultat est « indéterminé ».
  - **K (trace, présumé)** : chaque preuve listée contient un appui `chemin` sous `lecture_sens` qui part d'un sens
    **non dominant** du mot. En anglais, c'est un numéro de sens WordNet supérieur à 1. En français, c'est un synset
    WOLF qui n'a pas le plus grand total de `tag_count` anglais. Cet indice est imparfait. Sur l'échantillon de la
    graine 20261223 :
    - 14 verdicts « oui » sur 15 sont exacts. L'erreur est bathing → washup, un sens correct.
    - Parmi les 15 « non », 2 sens faux sont jugés dominants (manivelle → crank, tunic → tunica). 4 autres sens faux
      sont contournés par une autre preuve.
    - L'item 25 de l'auditeur (retour → « tax return ») est un sens faux que l'indice déclare dominant.

    Le K n'est jamais modifié par une sonde. La suffisance du K reste donc **présumée**.
  - **désignation** : un seul cas, à la main (92I7118, « Méduse » le navire).
- Pour les omissions (`omissions_cf.py`) :
  - une **compilation corrigée** est écrite à la main pour 93 omissions, avec un drapeau `exacte` ou `plus_faible`.
    Pour le qualificatif « ~ », les atomes `a1_…` sont retirés ;
  - **lecteur** : le graphe est corrigé dans 11 cas (lemme, tête inversée, portée d'un objet) ;
  - les deux corrections sont aussi testées ensemble.

  Le succès d'une correction appuyé sur un chemin est jugé à la main (9 cas, `SENS_JUGE`). Quatre d'entre eux reposent
  sur un sens faux et ne sont pas retenus (drink ← hold, challenge ← raise ×2, écriture ← pièce). Un succès obtenu
  avec un drapeau `plus_faible` est déclaré indéterminé. Sans test possible (K, inférence, non pris en charge), la
  suffisance est « présumée ». Elle l'est seule si une seule faute est relevée, et conjointe sinon.

### R.2 Contre-exemple 73D68 (point de l'auditeur, intégré)

En C1 M0, 73D68 est produit sur 59 lignes, au statut ≥ conditionnel (60 lignes avec l'`incomplet`). Il passe par le
seul membre `type(event)`/`type(événement)` d'une disjonction. La requête stricte n'est satisfaite sur **aucune** de ces
lignes : la compilation est une faute suffisante sur les 59. Ailleurs :

- C3/C4 : (b) = {portée, compilation} (ou {portée, compilation, K}) sur toutes ses occurrences ;
- C1 : la portée est hors de cause.

La phrase de la version 1, « composant principal = qualificatifs/portée », ne doit donc pas guider à elle seule les
corrections. Voir le compte de la compilation en (b) au § R.4.

### R.3 Classes révisées (règles écrites avant le recomptage)

- **recit_reduit_a_un_nom** exige un code **narratif** : branches 71–73 ou 91–98, sous-code d'individu religieux
  `1[12]…(NOM)n`, ou requête de type `recit`. Sinon, la même forme (nom seul, disjonction réduite au nom) relève de
  `requete_affaiblie_a_la_compilation`. Item 4 (11D14) : reclassé.
- **appui_par_sens_polysemique** est attribuable dans toutes les configurations. Il s'applique quand le K est suffisant
  au sens du § R.1, donc quand chaque preuve passe par un sens non dominant.
- **Priorité écrite entre classes de codes produits** : identification_par_le_titre > recit_reduit_a_un_nom (code
  narratif) > episode_reduit_a_un_mot > appui_par_sens_polysemique > requete_affaiblie_a_la_compilation >
  transfert_titre_vers_figure. `attribution_sans_figuration` reste un **type d'écart** (tout code C3/C4 qui n'est pas
  interdit), pas une classe concurrente.
- **Omissions** : la classe suit (a). Il y a deux exceptions, définies par une condition :
  - `omission_interruption_delai` ;
  - `omission_inference_de_scene`, quand une inférence de scène est relevée et qu'aucune correction lexicale établie
    ne suffit.

  La définition de « omission : K » suppose un graphe correct. Une faute du lecteur relevée en secondaire fait donc
  passer en `omission_lecture`. Les reclassements :
  - item 12 (45C22, `armoure`) → omission_lecture. (b) : correction conjointe {lecteur, K}. Par sonde, le lemme corrigé
    « armoured » ne suffit pas ;
  - item 13 (49D53) → omission_lecture : `coin>counting` est la première faute. (b) : {lecteur, compilation}
    conjointe. Par sonde, la compilation corrigée seule ne suffit pas ;
  - item 16 (41C12) → omission_inference_de_scene, comme le propose l'auditeur. La sonde le confirme : la compilation
    corrigée `ou(evenement(drink), type(drinking))` n'est satisfaite que par drink ← hold (« tient une femme »), un sens
    faux. (b) : {compilation, K_scene} conjointe.
- **Désaccords motivés et maintenus.**
  - Item 17 (31D16, radeau) : la sonde montre que la compilation corrigée `type(man) ∧ propriete(old)` suffit **seule**.
    Le K relie « older » à old par un chemin, avec le sens correct. La forme non lemmatisée « older » n'est donc pas
    bloquante. (b) = {compilation}, établi.
  - Item 25 (44G152, retour → document) : je donne raison à l'auditeur sur le fond, car le sens est faux. La règle
    reste pourtant `transfert_titre_vers_figure`, parce que l'indice déclare ce sens dominant. Je ne fais pas de
    correction ponctuelle des codes produits : ce serait ajuster la règle à l'échantillon. C'est une limite déclarée de
    l'indice K.

### R.4 Comptes avant/après

**Transferts M0.** (b) par composant : nombre d'écarts pour lesquels le composant est, à lui seul, suffisant.

| Ligne | n | Classes v1 | Classes v2 | Composant v1 | (a) | (b) ensembles | (b) par composant |
|---|---|---|---|---|---|---|---|
| C1 | 22 | affaiblie 21, polysémique 1 | affaiblie 13, polysémique 9 | compilation 21, K 1 | compilation 21, K 1 | compilation 10 ; compilation+K 7 ; K 2 ; indéterminé 3 | compilation 17 (sonde), K 9 (présumé) |
| C3 | 82 | récit 49, identification 23, affaiblie 5, épisode 4, transfert 1 | récit 41, identification 23, affaiblie 11, épisode 4, polysémique 3 | portée 82 (règle) | portée 82 | portée seule 38 ; portée+compilation 41 ; portée+compilation+K 2 ; portée+K 1 | portée 82, compilation 43, K 3 |
| C4 | 121 | récit 73, identification 32, affaiblie 7, transfert 5, épisode 4 | récit 68, identification 32, affaiblie 11, épisode 4, transfert 3, polysémique 3 | portée 121 (règle) | portée 121 | portée seule 47 ; portée+compilation 68 ; portée+K 4 ; portée+compilation+K 1 ; portée+désignation 1 | portée 121, compilation 69, K 5, désignation 1 |

**Transferts M1.**

| Ligne | n | Classes v2 | (b) par composant |
|---|---|---|---|
| C1 | 21 | affaiblie 13, polysémique 8 | compilation 16, K 8 (3 indéterminés) |
| C3 | 82 | récit 41, identification 23, affaiblie 11, épisode 4, polysémique 3 | portée 82, compilation 44, K 3 |
| C4 | 117 | récit 67, identification 30, affaiblie 11, épisode 4, polysémique 3, transfert 2 | portée 117, compilation 68, K 5, désignation 1 |

**Attributions sans figuration (M0, hors interdits).**

| Ligne | n | Classes v1 | Classes v2 | (b) par composant |
|---|---|---|---|---|
| C3 | 935 | affaiblie 718, transfert 195, récit 14, identification 8 | polysémique 650, affaiblie 223, transfert 44, récit 10, identification 8 | portée 935 (sonde), K 650 (présumé), compilation 108 (sonde) |
| C4 | 1912 | affaiblie 1430, transfert 431, récit 31, identification 20 | polysémique 1257, affaiblie 490, transfert 127, identification 20, récit 18 | portée 1912, K 1257, compilation 227 |

Lecture : en C3/C4, **la portée suffit toujours** (sonde). La compilation suffit **aussi** pour 43 transferts sur 82
en C3 et 69 sur 121 en C4. Pour ces codes, un titre correctement qualifié ne suffirait pas à rendre le moteur juste
sur une vraie description. C'est le désaccord D1 de l'auditeur, désormais chiffré.

**Omissions (157).**

| | Avant (v1) | Après (v2) |
|---|---|---|
| Classes | compilation 118, K 17, lecture 12, inférence de scène 8, délai 2 | compilation 77, inférence de scène 39, lecture 26, K 13, délai 2 |
| Transitions | | compilation → inférence 29, compilation → lecture 12, K → lecture 2, K → inférence 2 |
| Composant / (a) | compilation 118, K 17, lecteur 12, inférence 8, délai 2 | compilation 105, lecteur 31, K 15, K_scene 3, délai 2, portée 1 |
| (b) seul suffisant | | compilation 61 (31 par sonde, 30 présumées), K 13 (présumé), lecteur 6 (2 par sonde), K_scene 3, délai 2 (sonde) |
| (b) conjointe | | 65, dont {compilation, K_scene} 26, {compilation, K} 12, {lecteur, compilation} 11 (2 par sonde : « enfuenir » → enfuir avec la compilation corrigée) |
| (b) indéterminé | | 7 (correction plus faible que le libellé, satisfaite) |
| Statut de (b) | | établi 37, présumé 113, indéterminé 7 |

Les 39 omissions en inférence de scène comptent 35 thèmes. La conclusion de la version 1 (« 75 % des omissions viennent
de la compilation ») devient la suivante :

- la compilation est la première faute de 105 omissions sur 157 ;
- elle suffit seule pour 61 ;
- elle est nécessaire avec une inférence de scène, non narrative, pour 26 autres.

**Surgénération (12 113).**

- (a) : compilation 6460, K 4683, satisfaction 970.
- (b) : K seul 8235, compilation+K 534, compilation seule 249, aucune faute suffisante établie 3095. Parmi ces 3095,
  2309 sont indéterminés (requête partielle sans requête stricte constructible, ou K indéterminé) et 786 ont toutes les
  fautes testées non suffisantes.
- Par composant : K 8769 (présumé), compilation 783 (sonde).
- Les mécanismes M1–M6 (classe) ne changent pas.

**Contraint (32)** : inchangé (délai 27, mesure 5).

**Accord avec l'auditeur après révision.** Ce n'est plus une mesure indépendante, puisque ses verdicts ont été lus.
Classe : 27/30. Composant de l'auditeur contenu dans (b) ou dans la correction conjointe : 27/30. Égal à (a) : 14/30,
ce qui est attendu, puisque (a) est une convention et l'auditeur raisonne en contrefactuel. Sur les 16 items aveugles :
classe 14/16, (b) 14/16.

### R.5 Filtre (ii) : variante sans les codes dépourvus de terme de preuve

`filtre_ii_variante.py` rejoue les comptes de `comparer_etalon.py` en lecture seule (importation sans bytecode). La
sortie est dans `travail/filtre_ii_variante.json`. (ii′) garde tous les codes qui portent au moins une preuve, quel que
soit leur statut.

| Passage, mode, configuration | (i) R / thèmes | (ii) n, interdits, R, thèmes | (ii′) n, interdits, R, thèmes | Retirés par (ii′) |
|---|---|---|---|---|
| complet M0 C1 | 0,4935 / 19 | 12 644, 21, 0,5065, 19 | 12 601, 21, 0,5065, 19 | 43 non_certifie |
| contraint M0 C1 | 0,4613 / 17 | 14 414, 25, **0,5097**, 20 | 12 300, 21, **0,4839**, 18 | 2072 incomplet, 42 non_certifie (4 interdits jugés) |
| contraint M0 C2 | 0,4419 / 16 | 14 839, 26, 0,5097, 20 | 12 256, 21, 0,4806, 17 | 2543 incomplet, 40 non_certifie |
| contraint M1 C1 | 0,4613 / 16 | 12 129, 21, 0,4903, 18 | 11 465, 20, 0,4806, 17 | 623 incomplet, 41 non_certifie |
| contraint M1 C2 | 0,4613 / 16 | 12 054, 22, 0,4903, 18 | 11 487, 20, 0,4839, 17 | 526 incomplet, 41 non_certifie |

Au passage complet, C3 et C4 ne changent pas (5 et 12 non_certifie retirés, interdits identiques). Avec (ii′), le
passage contraint ne paraît plus meilleur que le complet : 0,4839 contre 0,5065. Avec (ii), il le paraît : 0,5097
contre 0,5065. Le choix entre (ii), (ii′) et un compte à part relève du protocole § 4 et revient à la propriétaire.

### R.6 Ce qui reste fragile

- **K présumé.** C'est un indice de dominance, pas une désambiguïsation. Les effectifs de `appui_par_sens_polysemique`
  (C3 650, C4 1257, C1 9) sont des estimations : environ 1 faux positif sur 15, et des sens faux dominants manqués.
- **Requêtes strictes.** Elles sont revues sur 27 cas. Les gardes peuvent encore laisser passer une union de
  catégories mal reconnue.
- **Corrections d'omissions.** Elles sont écrites à la main (`CORR`), en déclarant ma lecture. 113 (b) sur 157 restent
  présumés.

### R.7 Fichiers de la révision

`typologie.jsonl` (révisé), `typologie_v1.jsonl` (version 1), `validation_manuelle.jsonl`, `contrefactuel.py`,
`omissions_cf.py`, `sonde_contrefactuelle.pl`, `revision.py`, `filtre_ii_variante.py`. Intermédiaires dans `travail/` :
`cf_*.jsonl`, `om_cf_*.jsonl`, `comptes_revision.json`, `filtre_ii_variante.json`.

---

**Version 1 (conservée telle quelle ; là où ils diffèrent, ses chiffres sont remplacés par le § R).**

## 0. Escalades et points à signaler d'abord

**E-a. Certification positive d'un fait figuré sans description (C4, M0 et M1).** Ligne `mort-harold-F7.fr`,
code `41D2651` (« embroidery »), statut **candidat**. La preuve n'a aucune hypothèse : Belnap V,
`certification.positive = true`, le vérificateur l'accepte. Elle vient du seul sujet déclaré « Scène de bataille sur une
broderie narrative médiévale. ». Le mot « broderie » désigne le support de l'œuvre (portée `oeuvre`). Il est lu en
portée `represente`, avec la modalité `affirme`. Le noyau est cohérent avec son graphe, et le vérificateur aussi. La
faute est en amont : le lecteur qualifie mal la portée (E2 de l'audit R1A). Selon la grille du contrat, c'est une
« certification indue » au sens sémantique, sans violation du noyau. `T.md` le compte bien (C4 : candidat 1). Il n'y a
donc pas de divergence entre la trace et les mesures.

**E-b. M1 ne produit jamais `non_ancre`.** `mondes.pl` v2 requalifie `represente` en `histoire` ou en `oeuvre`, jamais
en `non_ancre`. Seul v1 (`OEDIPAMAAS_ANCRAGE=v1`) le fait. Un texte sans verbe garde la portée `represente`
(`mondes.pl:120` : « une notice décrit »). Cela contredit le commentaire de `interpretation.pl:891-896` et
`docs/ASSERTIONS.md:31`. C'est un écart entre la documentation et le code, pas entre la trace et les mesures. Décision
à formuler : documenter v2 tel qu'il est, ou rétablir `non_ancre` pour les textes sans ancrage.

**E-c. Artefact de mesure du filtre (ii).** Au passage contraint, 1770 codes `incomplet` sont produits **sans aucune
preuve** (raison `budget_interrompu`). Cinq d'entre eux sont comptés comme interdits par le seul filtre (ii) :
73C8643, 73C8644, 73C86462, 31E23461, 31E23462. Le rappel (ii) gagne aussi +0,003 grâce à des codes incomplets. Les
mesures n'ont pas été touchées. Le protocole § 4 devrait dire si un `incomplet` sans preuve compte dans (ii).

**E-d. Doublon de comptage en C1.** Le contrat annonce 21 transferts en C1 M0. La trace en trouve 22 au passage
complet : 21 avec un verdict et 1 avec une certitude basse dans `transferts_detail.jsonl`. M1 en donne 21. L'écart
vient du champ de certitude, pas du moteur.

Aucune autre violation d'invariant : aucune preuve n'est admise sans fondement dans le graphe, aucune modalité n'est
perdue entre le graphe et le code, et la couche conditionnelle n'est jamais promue. Tous les problèmes se situent
**avant** le noyau (lecture, qualificatifs, compilation) ou dans le **K** (WordNet ou WOLF sous `lecture_sens`).

## 1. Méthode

- `lib_trace.py` analyse les termes de preuve (29 134 preuves, 0 erreur) et les graphes. `trace_code.py` reconstruit,
  pour un code, ses justifications, ses appuis, leurs qualificatifs, la requête compilée et le libellé.
- `classer.py` range la *forme* de l'appui (nom seul, nom + attribut, type seul, disjonction…), puis la classe et le
  composant, d'après la requête compilée (`requetes_index.pl`) et les qualificatifs des assertions d'appui.
- `sonde_satisfaction.pl` rejoue `satisfaction:satisfaire/5` en lecture seule. Elle teste la requête entière, chaque
  atome et chaque disjoint, sur le graphe de la ligne. Fidélité : 60 codes produits sur 60 sont satisfaits (témoins,
  graine 20261220). 2 omissions sur 157 sont satisfaites par la sonde : elles s'expliquent par l'interruption (§ 6).
  C3 est reproduit.
- Omissions : sonde par atome (`prep_omissions.py`), puis classement **à la main** de chaque cas (`omissions_classees.py`,
  dictionnaire `D` avec motif).
- Surgénération : `surgeneration.py` (mécanisme dérivé de la forme de la preuve).
- D1–D6 : `prep_assertions.py` et `lecture_assertions.pl` (lecture de chaque assertion de la référence par le lecteur
  du moteur), puis `distinctions.py` (appariement heuristique avec les graphes C1–C4), puis un contrôle manuel (§ 8).
- Assemblage : `construire_typologie.py` écrit `typologie.jsonl` et `ECHANTILLON_VERIFICATION.jsonl`.
- Graines : 20261220 (témoins de la sonde), 20261221 (choix d'exemples), 20261222 (échantillon de vérification).
- La cause principale est la **première** faute dans l'ordre de la chaîne (lecteur, puis qualificatifs/portée, puis
  compilation, puis K, puis satisfaction, puis désignation). Les autres fautes vont dans `secondaires`.

## 2. Classes (définitions)

Classes du protocole § 4 et classes **nouvelles** (marquées N), définies ici et jamais fusionnées sans le dire.

| Classe | Définition opératoire (sur la trace) |
|---|---|
| identification_par_le_titre | Code d'individu, ou nom + attribut, satisfait par une entité `nom/4` tirée du titre (C3) ou du sujet (C4) et qualifiée `affirme/represente`. |
| recit_reduit_a_un_nom | Code de récit (ou d'épisode avec un nom) satisfait par le seul atome `nom(X, [N])`. La requête est `partielle` ou une disjonction réduite au nom (`personne_heritee_non_liee`). Aucun événement n'est exigé. |
| episode_reduit_a_un_mot | Code d'épisode ou de sujet (`designation_recit`) satisfait par un mot-clé du libellé (`designation_par_cle` ou atome unique), sans la structure de l'épisode. |
| transfert_titre_vers_figure | Code de figure générique (objet, action, concept) appuyé sur un mot du titre ou du sujet, lu en `represente`, sans nom propre dans l'appui. |
| connaissance_narrative_K | Code tiré d'une connaissance narrative du K. **0 cas** : le K n'en contient pas. |
| N : requete_affaiblie_a_la_compilation | La requête compilée est plus faible que le libellé : statut `partielle` (`non_couvert(X)`), libellé tronqué (« Christ as adult » donne `type(adult)`), ou disjonction de mots satisfaite par un seul membre. Le code est vrai de la requête et faux du libellé. |
| N : appui_par_sens_polysemique | Seul l'appui par `chemin` sous `hyp(lecture_sens)` relie le mot du graphe au libellé, et il le fait par un sens que le texte n'a pas (carte ← roi, jouer ← monte). |
| N : attribution_sans_figuration | (C3/C4) Tout code produit à partir d'un texte qui ne décrit pas l'image (titre ou sujet). Avec E1/E2, il hérite de `affirme/represente`. Les transferts interdits en sont un sous-ensemble. |
| omission : lecture | Le lecteur ne produit pas l'entité ou la relation, ou la produit mal (lemme, tête, attachement). |
| omission : compilation | Le graphe contient le contenu, mais la requête compilée ne peut pas l'atteindre (forme, catégorie, conjonction, non prise en charge). |
| omission : K | La requête et le graphe sont corrects, mais le K n'a pas le lien lexical (synonymie, dérivation, paraphrase). |
| omission : garantie | Le contenu est présent, mais il est bloqué par une garantie (`alternative`, `moins_de_deux`). 0 en cause principale, 1 en secondaire. |
| omission : connaissance narrative absente | Il faudrait savoir l'histoire. **0** : l'étalon l'exclut par construction (R1/E5). |
| N : omission_inference_de_scene | Le code demande une inférence non narrative à partir de la scène (accouchement, prisonnier, enlèvement, repas de fête, épigraphie). Aucun mot du texte ne la porte. |
| N : omission_interruption_delai | Le code est satisfait par la sonde, mais le document est interrompu par le délai (phase de vérification). Il sort donc `incomplet`. |
| N : surgeneration_hors_etalon | Code conditionnel absent de l'étalon (ni base, ni fermeture, ni interdit). Ce n'est pas un jugement de vérité. Il est classé par mécanisme (§ 5). |
| N : artefact_incomplet_sans_preuve | Code `incomplet` sans terme de preuve, compté par un filtre de la mesure (§ 6). |

## 3. Transferts (M0, passage complet)

`typologie.jsonl` contient aussi M1 : C1 21, C3 82, C4 117.

### C1 (22 = 21 avec verdict + 1 de certitude basse) : aucun transfert ne vient du titre ni d'un récit

| Mécanisme | n | Composant | Exemples tracés |
|---|---|---|---|
| requete_affaiblie : libellé tronqué | 10 | compilation | Les variantes « Christ as adult/woman » sont compilées en `type(adult)`/`type(woman)` avec `non_couvert(christ)` ; l'appui est n'importe quel homme ou femme adulte du graphe. |
| requete_affaiblie : disjonction, un seul membre | 11 | compilation (+K) | « symbols… of Christ » ← `crown` par chemin ; 73D662 ← « croix » ; 73D68 ← « force » par chemin vers un événement. |
| appui_par_sens_polysemique | 1 | K (WordNet, `lecture_sens`) | roue-fortune FR, 43C512 « playing-cards » : carte ← roi, jouer ← monte. |

Le type d'interdit de l'étalon (`identification_par_titre`, `accomplissement_presume`) dit **ce qui** est faux. La trace
montre **comment** : en C1, c'est toujours l'affaiblissement à la compilation.

### C3 (82) et C4 (121) : composant principal = qualificatifs/portée (E1, E2)

Les 1068 justifications de C3 et les 2131 de C4 s'appuient toutes sur des assertions `affirme/represente`. Le titre
(C3, genre `titre`) et le sujet (C4, genre `notice`) sont lus comme des descriptions de l'image.

| Mécanisme | C3 | C4 | Secondaire | Exemples tracés |
|---|---|---|---|---|
| recit_reduit_a_un_nom | 49 | 73 | compilation (`personne_heritee_non_liee`, `ou([… nom(v(e_1_1),[X])])`) | C3 cain-abel-F1.fr : 71A8 « story of Cain and Abel » ← seul `nom(v(e_1_6),[ABEL])` ; C3 abraham-fils-identite-F4.fr : 71C119 « Abraham and Hagar » ← `nom([ABRAHAM])` ; C4 bethsabee-bain-F3.en : 71H17 « David and Jonathan » et 71H7 ← `nom([DAVID])`. |
| identification_par_le_titre | 23 | 32 | désignation (`designation_par_cle`) | C3 cain-abel-F1.fr : 11I62(ABEL) ← `nom(v(p),[ABEL])` du titre ; C3 david-goliath-F4.fr : 11I62(DAVID)35 ; C4 adoration-mages-F4.fr : 11D21 « Christ-child » ← `type(enfant)` + nom Jésus du sujet. |
| requete_affaiblie | 5 | 7 | compilation | Comme en C1, sur les mots du titre. |
| episode_reduit_a_un_mot | 4 | 4 | désignation | 71I32 « Judgement of Solomon », 12H13(BUDDHA)11, 73C611 « Cana », 94T344 « Oedipus blinds himself ». |
| transfert_titre_vers_figure | 1 | 5 | K (chemin) | 71I3 sagesse ← « Jugement » par chemin ; 42D39 adultery ; 46C291 naufrage ; 92I7118 « attributes of Medusa » ← Méduse **le navire** (homonymie). |

Ces codes interdits sont `conditionnels` (ou `non_certifie`), sauf le cas E-a. Sur toutes les attributions C3/C4
(classe `attribution_sans_figuration`) :

- C3 : 1017 codes sur 51 lignes (requete_affaiblie 723, transfert_titre 196, recit_nom 63, identification 31,
  episode 4) ;
- C4 : 2033 codes sur 62 lignes (1437, 436, 104, 52, 4).

Le français domine : C3 787 contre 230, C4 1120 contre 913. Les titres anglais sont souvent lus comme un nom propre
global (§ 8), ce qui **réduit** par accident les transferts en anglais.

## 4. Omissions (C1 M0 complet : 157 bases non retrouvées ; 85 sont des thèmes)

Contrôle : 310 bases, 153 retrouvées, 104 thèmes dont 19 retrouvés. C'est conforme à `resultats.json`.

| Classe / sous-mécanisme | n | dont thèmes | Exemples tracés |
|---|---|---|---|
| **compilation** | **118** | 75 | |
| conjonction_de_variantes | 25 | | Plusieurs variantes du libellé sont exigées ensemble, alors qu'une seule figure dans la description. |
| polylexical | 24 | | « old man », « young man » : l'expression est compilée en un seul type introuvable, et non en type + propriété. |
| qualificatif_tilde_conjoint | 24 | | « killing ~ aggressive relationships » : le qualificatif après `~` est exigé comme un second atome. |
| non_prise_en_charge | 23 | | 31EE lettres doublées (20), concept 31AA (2), négation 44G3129 EN (1). |
| categorie_grammaticale | 11 | | weeping, counting, sleeping, querelle : compilés en `type(...)` et non en événement. |
| specification_classificatoire | 5 | | lower/mineur. |
| bruit_de_libelle | 3 | | « p.ex. », « etc. » compilés comme des mots. |
| lemme_ou_graphie | 2 | | montre → montrer ; boeuf / bœuf. |
| contexte_negatif_compile_positif | 1 | | |
| **K** | **17** | | paraphrase 6, synonymie 5, dérivation 5, propriété typique 1. |
| **lecture** | **12** | | Analyseur 7 (« king » lu comme propriété de « sit » ; sling → « sl » ; enthroned → « enthron » ; throne absent ; « three-headed »). Inscription lue comme un nom global 2 (CAESAR DICT PERPETVO). Tête inversée 1 (barbu > vieillard). Portée `oeuvre` 1 (« plat d'argent »). Participe nominalisé 1 (mourants ; garantie d'alternative en secondaire). |
| **N : inference_de_scene** | **8** | | Accouchement, prisonnier, épigraphie DICT, enlèvement, repas de fête. |
| **N : interruption_delai** | **2** | | mort-harold FR : 45C14(LANCE), 45C15(ARROW), satisfaits par la sonde mais `incomplet`. |
| connaissance narrative absente | 0 | | Par construction de l'étalon. |
| garantie (cause principale) | 0 | | 1 en secondaire. |

Lecture : le faible rappel (0,494), et surtout celui des thèmes (19/104), vient d'abord de la **compilation des
libellés** (75 % des omissions). Il ne vient ni du K narratif ni de la garantie.

## 5. Surgénération (C1 M0 : 12 113 codes hors étalon, environ 190 par description)

Par ligne : minimum 89, médiane 189, maximum 290. Aucun de ces codes n'est `etabli`. Ce sont tous des conditionnels.

| Mécanisme | n | Explication | Exemple |
|---|---|---|---|
| M2 disjonction satisfaite par un membre | 6069 | Libellé compilé en `ou` de mots ; un seul mot du graphe suffit. | 46A821 « groupe » ← femme. |
| M4 chemin d'hyperonymie (`hyp(lecture_sens)`) | 5196 | Un mot du graphe atteint le type par un sens WordNet supposé. | 44F7412 inform ← cries ; 33C2161 lover ← man ; 22E21 geler ← lève. |
| M3 libellé tronqué | 354 | `partielle`, `non_couvert` : il reste un mot générique. | 31A351 agreeable feeling → toucher ← tient. |
| M6 appui direct | 251 | Égalité de lemme, mais le libellé est plus spécifique. | |
| M5 sens non attesté (WOLF, `connaissance_non_attestee`) | 235 | Traduction WOLF non attestée. | |
| M1 nom seul | 8 | | |

Traits transverses : 90,1 % passent par un `chemin` sous `lecture_sens` (10 918) ; 7220 portent une hypothèse WOLF ;
90,7 % reposent sur un seul atome ; requêtes de type `classe` 10 057, `scene` 1804, `gabarit` 233 ; compilation
`partielle` 9349. Mots du graphe les plus productifs : homme 553, man 416, femme 293, main 258, tête 257. La
polysémie touche aussi la couverture du libellé (corpse → clay « soil type » ; fronde → jouet).

Conclusion : la surgénération vient de la combinaison **requête monoatomique faible** (compilation) × **hyperonymie
non désambiguïsée** (K). La couche conditionnelle reste honnête (hypothèses explicites), mais elle n'est pas
informative.

## 6. Passage contraint (M0, C1)

- Documents interrompus par le délai, en phase de vérification : fils-prodigue EN et FR, monnaie FR, mort-harold FR.
  Au passage complet, un seul (mort-harold FR).
- 604 codes passent de conditionnel à `incomplet` : 11 exacts, 10 généralisations et 6 surspécifications perdus. Les
  27 correspondants sont enregistrés dans `omission_interruption_delai` (contraint).
- 1770 codes `incomplet` s'ajoutent **sans preuve** (`budget_interrompu`). Cinq d'entre eux sont comptés comme interdits
  par le filtre (ii) (E-c, classe `artefact_incomplet_sans_preuve`).
- C3 et C4 sont inchangés.

## 7. C3/C4 sans description, et M1

- E1 (C3) : le genre `titre` n'abaisse ni la modalité ni la portée. Les 251 assertions sont toutes `affirme/represente`.
- E2 (C4) : le genre `notice` donne 473 assertions `represente` et 16 `autre_oeuvre`. Aucune n'est en `histoire` ou
  `non_ancre`. Le support (broderie) est lu comme figuré (E-a).
- C5 (champ titre, modalité `titre`) : 0 code. Le mécanisme existe donc, mais il n'est pas branché sur C3.
- M1 (`OEDIPAMAAS_REFONTE=1`) : `ancrage_requis` exclut le genre `description`. En C1, M1 agit seulement par
  `nom_de_cadre_ou_de_locution` (`interpretation.pl:240-275`) : −160 assertions, −1060 codes. En C3/C4, v2 requalifie
  en `histoire` ou `oeuvre` (C4 M1 : 12 histoire, 10 oeuvre), **jamais en `non_ancre`** (E-b).
- +180 codes en C3 M1 : ils viennent tous de monnaie-dictateur. « Portrait of Augustus » donne +80/−6, « Portrait
  d'Auguste » +117/−4. « Portrait » est un `nom_d_oeuvre`, sa portée passe à `oeuvre`, et les atomes `genre(...)` des
  requêtes (« representation of the Trinity » est compilé en `ou` de `genre(mot)`) sont alors satisfaits par chemin.
  À l'inverse, mort-harold FR perd 7 codes (« bataille » est retirée). M1 déplace donc les transferts, et il en crée
  dans la dimension `genre`.

## 8. Distinctions D1–D6 par niveau de la référence (644 assertions de développement)

`distinctions.jsonl` donne, pour chaque assertion, la lecture du moteur et l'appariement avec C1–C4.

- `compatible` : la contrepartie existe dans le graphe avec la bonne portée et la bonne modalité.
- `sans_expression` : le graphe n'a aucune contrepartie.
- `contraire` : une contrepartie existe, mais avec une portée ou une modalité opposée (par exemple un contenu d'histoire
  affirmé `represente`).

| Niveau | n | compatible | contraire | sans expression | Ce que le moteur confond ou ne peut pas exprimer |
|---|---|---|---|---|---|
| recit (D3, D4) | 304 | 0 | 10 | 294 | Aucun prédicat d'histoire distinct de la figuration. En C3/C4, le contenu du titre ou du sujet est affirmé figuré (« Caïn tue Abel » en C3, « Persée coupe la tête » en C4). Les méta-assertions négatives (« ne mentionne pas ») sont inexprimables (monde ouvert). |
| figure (D1) | 140 | 34 | 9 (heuristique) → **0** (contrôle) | 97 | Contrôle des 9 : faux positifs de l'appariement (bouclier, Joseph, Madeleine, pieds griffus, flèche). Sur 30 vraies figures non appariées : 9 exprimées en approximation, 13 partielles, 8 absentes (lecture, ou aspect inexprimable : « suicide en cours », « already nailed »). |
| designation_individu (D2) | 76 | 0 | 40 | 36 | Le moteur ne distingue pas « X est figuré » de « le titre ou le sujet nomme X » : un nom du titre devient une entité figurée. Le cas « la légende établit que Harold est figuré » (mort-harold) n'a pas de forme. |
| designation_recit (D5) | 50 | 0 | 7 | 43 | Codes de sujet produits en C3/C4 comme faits figurés : 71I32, 12H13(BUDDHA)11, 73C611, 94O21. |
| documentaire (D6) | 16 | 0 | 1 | 15 | Inscriptions et leur signification (latin) : aucune expression. L'inscription est lue comme un nom global. |
| compositionnel (D1, D3) | 58 | 7 | 0 | 51 | Contrôle manuel ci-dessous. |

**D1 sur les titres (C3), contrôle manuel.** Le lecteur casse la syntaxe des titres.

- Noms lus comme des verbes : salomer, perser, orpher, bethsaber.
- Noms communs à majuscule lus comme des noms propres : Sacrifice, Naissance, Head, Her Bath.
- Titres anglais entiers lus comme **un seul nom propre** : « Cain Slaying Abel », « Perseus Beheading Medusa »,
  « Orpheus Leading Eurydice », « Calling of Saint Matthew ».
- Nominalisations lues comme des entités, sans événement : Mort, Death, Enlèvement, Tentation, Birth, Judgement.
- Seul « Caïn tuant Abel » donne en français `tuer(nom, nom)`.
- Le contenu compositionnel est compatible seulement sous la modalité `titre` en C2. En C3, il est `affirme` (contraire
  par la modalité, même lorsque la structure est juste).

Synthèse D1–D6 : le moteur exprime correctement **la figure lue dans une description** (D1 en C1). Il **confond** la
désignation (titre ou sujet) avec la figuration (D2, D5 : E1/E2). Il **ne peut pas exprimer** l'histoire comme monde
distinct (D3, D4), sauf `histoire` en M1 (rare), ni la signification documentaire (D6), ni les méta-assertions
négatives.

## 9. Limites

- L'appariement de D1–D6 est heuristique (lemmes et noms). Les comptes `contraire` et `compatible` ne sont fiables
  qu'après le contrôle manuel, qui porte sur figure et compositionnel. Pour designation_individu, `contraire` signifie
  « un nom du titre ou du sujet est en `represente` », ce qui est un critère strict.
- Les omissions sont classées à la main (157 cas, motif écrit pour chacun). La frontière entre compilation et K est
  parfois un choix (une synonymie peut aussi se corriger dans le libellé compilé).
- La cause principale suit l'ordre de la chaîne. Une autre convention changerait les comptes, mais pas les
  `secondaires`.
- La sonde rejoue `satisfaire/5` avec `budget(300000)`, sans le délai du moteur. Elle ne mesure pas le temps.
- Une seule base (`base_mesure_r3`) : les résultats sur le K (WordNet, WOLF) valent pour cette base.
- La typologie n'exprime aucun jugement de vérité sur les 12 113 codes hors étalon.

## 10. Doutes sur l'étalon et la référence (liste à part, rien n'a été modifié)

- Le type d'interdit `identification_par_titre` sert aussi à des transferts C1 qui ne doivent rien au titre
  (affaiblissement de la compilation, § 3). Le type est exact quant au fait, mais trompeur quant à la cause.
- Les 31EE (lettres doublées, 20 bases) sont non compilables par construction. Faut-il les compter dans le rappel des
  bases ou les signaler à part ?
- Certaines bases thématiques exigent une inférence de scène non narrative (8 cas, § 4). Leur place dans un étalon
  « sans connaissance narrative » mérite d'être confirmée.
- Référence : les assertions `designation_individu` du type « la légende établit que X est figuré » n'ont pas de
  contrepartie possible dans le langage d'assertion actuel. C'est une lacune de langage, pas une erreur de la
  référence.

## 11. Fichiers

Livrables : `typologie.jsonl` (15 594 enregistrements), `ECHANTILLON_VERIFICATION.jsonl` (30 écarts, graine 20261222),
`distinctions.jsonl`, ce fichier.

Scripts : `lib_trace.py`, `trace_code.py`, `dump_transferts.py`, `voir_transferts.py`, `classer.py`, `omissions.py`,
`prep_omissions.py`, `sonde_satisfaction.pl`, `voir_omissions.py`, `omissions_classees.py`, `surgeneration.py`,
`construire_typologie.py`, `prep_assertions.py`, `lecture_assertions.pl`, `distinctions.py`.

Intermédiaires : `travail/`. Remarque : `surgeneration.py:classe_par_ligne` mélange les deux passages ;
`construire_typologie.py` filtre correctement par `passage`, et c'est lui qui fait foi pour les comptes.
