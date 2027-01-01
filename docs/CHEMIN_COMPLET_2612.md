# Un chemin complet vers un code fiable : première étape (26/12/2026, v0.4, après la revue, la contre-vérification et la vérification de la PR #152)

Chantier principal décidé par la propriétaire le 26/12 (réorganisation acceptée) : un chemin complet, d'une description réelle
en français ou en anglais à un code Iconclass publiable, sur un périmètre étroit, avec son passage justificatif. Cette étape
n'emploie aucune notice neuve et ne lance aucune campagne : elle rejoue des textes déjà consommés et lit des sorties
existantes. Rien n'est activé en production, aucune famille n'est approuvée.

Les arbitrages des 25 et 26/12 restent en vigueur (seuils J1, J2, V1 ; pas de clôture arbitraire ; hors ligne, sans LLM ;
moteur généraliste). L'audit externe du 26/12 est une source d'idées ; ses constats repris ici ont été reproduits par le
projet (vérification de l'audit externe du 26/12, fichiers privés).

Données, scripts et sorties : `/mnt/project-files/chemin_2612/` (privé). Ce document ne contient aucun texte de notice.

## 1. La configuration de départ C0

> **Réserve (27/12).** La base de C0 (`base_ref_2612d`) lisait les libellés avec UDPipe 1, contre D18 bis, qui prévoit Stanza.
> Les comptes du § 2 sont ceux de cette configuration. C0 a été remesurée au commit `960998de` sur une base Stanza
> (`base_ref_2712s`) : la structure des obstacles ne change pas, FAMILLE bloque toujours 100 % des codes. Dans la case
> « compilée × mot égal » de T-c5 (jugements par modèle), on a fr 62,6 % sous Stanza contre 67,9 % sous UDPipe, écart tranché, et
> en 63,4 % contre 64,8 %, écart non tranché. La suite (P-1, P-2) se fait sur base Stanza. Détail :
> `docs/mesures/RESERVE_ANALYSEUR_LIBELLES_2712.md`.

| élément | identité |
|---|---|
| code | `main` au commit `b5d2d0874b6744ba1be5ef0ba294fb53269df797` (après #145, #147, #149) ; `regles` sha256:f997fa3a… |
| base | `base_ref_2612d/base/` (variante A, registre C14 1.1.0) ; requêtes sha256:c036cf1f… ; Iconclass 0595358b… ; WordNet 3.0 |
| K | passe 1, règle du pivot 0.2.2 : archive `pivot_022_2612/p1_022` (k.pl 70bf2635…, empreinte citée 6a613fae…) |
| politique | `codage:familles_justifiees([])` (codage.pl 32b670a9…) ; protocole 1.8 ; mode opérationnel (`second_rang: non_calcule`) |
| lecteur | UDPipe, english-ewt 2.5 (784bd0fa…), french-gsd 2.5 (3b10b4c8…) |
| exécution | `commande_parallele.pl`, 3 fils, délai 30 s (`chemin_2612/lancer.sh`) |

**Rejeu.** Les 400 textes T-c5 et les 300 notices réelles de la mesure du pivot 0.2.2 (déjà consommées) ont été rejoués sur
C0. Sur les documents complets des deux côtés, les ensembles de codes, les statuts, les classes et les preuves sont
identiques. **Les conditions nécessaires ne le sont pas toujours** : sur T-c5 (400 documents), 30 codes d'un document passent de
`necessaire: true, calculee` à `null, interrompue` sur C0, avec `complet_diagnostic` ; sur les notices (287 documents complets
des deux côtés), 63 codes de 2 documents font de même. L'écart vient du délai, il touche le diagnostic des conditions
nécessaires et non la décision, mais le rejeu n'est pas déterministe à l'octet. Les documents interrompus dépendent aussi
du temps (13 sur 300 sur C0). Comparaison : `chemin_2612/rejeu/` (script et résultat).
Les sorties de C0 se réconcilient avec leurs manifestes (documents, statuts, sha256).

**Écart connu.** Le K de production refait le 26/12 (`k_production_2612/passe1`, k.pl 813f0ca2…) n'a pas la même empreinte que
p1_022. Il donne les mêmes sorties sur les 42 documents de la vérification de l'audit. Sa différence n'est pas expliquée ici :
C0 garde p1_022, qui est archivé et restauré.

**Ce que la sortie ne dit pas.** La sortie donne le nombre de familles justifiées (« aucune famille justifiée »), jamais
leur identité ni leur empreinte. Deux politiques différentes de même taille ne se distinguent donc pas (§ 3.4).

## 2. Tous les obstacles cumulés, par code

**Méthode** (`chemin_2612/outil/`, spécification et 43 tests). Pour chaque code d'un document complet et pour chaque preuve
acceptée, on prend l'ensemble des obstacles qui empêchent la certification : ceux du code (définition non compilée en
entier, famille non justifiée, aucune preuve acceptée) et ceux de la preuve (une classe par hypothèse). On ne garde que les
ensembles minimaux et l'on ne mélange jamais deux preuves : lever un ensemble L d'obstacles débloque un code si L contient
l'ensemble entier d'une de ses preuves.

Classes d'hypothèses : `SENS_CONTEXTE` (sens supposé dans le texte), `LEX_SENS_TEXTE`, `LEX_SENS_LIBELLE`, `LEX_SENS_COMMUN`
(sens non attesté d'un mot du texte, du libellé, ou du mot qu'ils partagent), `LEX_INCLUSION` (inclusion non attestée),
`INVENTAIRE` (inventaire non clos), `DESIGNATION`, `IDENTITE`. Les natures non prévues restent comptées à part
(`negation_non_etablie` : 144 codes T-c5 et 45 notices ; `negation_autre_sens` : 8 notices).

### 2.1 Ce que montrent les comptes

| corpus, langue | documents complets | codes | définition partielle | plus petit ensemble : 2 | 3 | 4 | 5 et plus |
|---|---|---|---|---|---|---|---|
| T-c5, en | 100 | 5 449 | 78 % | 291 | 2 137 | 2 967 | 54 |
| T-c5, fr | 300 | 27 531 | 81 % | 67 | 672 | 2 999 | 23 793 |
| notices, en | 195 | 29 647 | 79 % | 1 859 | 12 610 | 14 847 | 331 |
| notices, fr | 92 | 7 955 | 84 % | 7 | 133 | 717 | 7 098 |

1. **La famille bloque 100 % des codes.** Aucun code n'a un seul obstacle. Aucun n'a zéro obstacle.
2. **Le français cumule les obstacles lexicaux.** Les sens français ne sont pas attestés, ni ceux du texte ni ceux du
   libellé. 86 % des codes français de T-c5 ont 5 obstacles ou plus, et 89 % sur les notices. En anglais, les sens de
   WordNet sont des faits du K. Les obstacles anglais sont donc le sens en contexte, l'inventaire, la désignation et
   l'inclusion.
3. **Les cellules à deux ou trois obstacles sont peu nombreuses et bien identifiées :**

| levier (en plus de la famille) | T-c5 en | T-c5 fr | notices en | notices fr | précision sur T-c5 (E11 pondérée ; justes / faux bruts) |
|---|---|---|---|---|---|
| `INVENTAIRE` (+ `LEX_SENS_COMMUN` en fr) : mot égal, définition compilée | 146 codes, 80 doc. | 508, 227 doc. | 774, 175 doc. | 101, 46 doc. | en 68 % (37 / 17) ; fr 61 % (23 / 16) |
| `DESIGNATION` : nom propre, définition compilée | 19, 12 doc. | 47, 39 doc. | 91, 39 doc. | 7, 7 doc. | en 63 % (12 / 7) ; fr 64 % (7 / 4) |
| `SENS_CONTEXTE` : un sens choisi dans le texte | 127, 68 doc. | 1 (avec les sens fr : 1 327) | 1 043, 190 doc. | 377 | en 6,6 % (1 / 16) ; fr 3,1 % (5 / 33) |

   Les jugements E11 sont ceux d'une version antérieure : 1 510 des 2 518 se joignent à C0. Ce sont des estimations
   descriptives, pas des bornes. Sur notices réelles, la case « compilée × mot égal » vaut 31 % en anglais (12 / 39) et 48 %
   en français (28 / 58), d'après le banc (§ 7.7 du protocole).
4. **Lever le sens en contexte par décret serait faux.** Une preuve qui ne tient qu'à un sens choisi est juste une fois
   sur quinze en anglais. Ce verrou ne se lève pas par une mesure, il se lève par une meilleure lecture.
5. **Causes des faux dans les deux meilleures cellules** (jointure avec le diagnostic des 160 erreurs) :
   - **mot égal :**
     - anglais, 17 faux : « et » compilé en « ou » (D1) 3 ; contexte de l'arbre non hérité (D2) 3 ; sens du mot du texte
       (S1) 4 ; négation non vue (T1) 1 ; mention prise pour une figuration (T2) 3 ; hors diagnostic 3 ;
     - français, 16 faux : D1 5, D2 4, S1 4, T2 3.
   - **nom propre :** sur 11 faux, 7 viennent d'un nom mal rattaché (N1, homonyme ou nom composé pris pour l'individu).
6. **Le reste est dans les fichiers :** `cardinalite.tsv` (type de preuve, genre, compilation), `ensembles.tsv` et
   `leviers.tsv` (tous les sous-ensembles d'obstacles).

### 2.2 Ce que cela veut dire pour le chemin

Retirer des obstacles ne suffit pas. Même si l'on levait d'un coup la famille et l'inventaire, la meilleure cellule serait
juste à 61-68 % sur T-c5, et à 31-48 % sur notices, pour une exigence de 92 % (J1, J2) puis 95 % (V1). **La contrainte
principale est la justesse, pas le volume.** En anglais, la cellule du mot égal porte environ 4 codes par notice et couvre 90 %
des notices complètes. Les hypothèses restantes ne sont pas des formalités, elles font leur travail : le sens du mot du texte
(S1) est l'erreur même que l'hypothèse d'inventaire signale.

## 3. Trois décisions séparées

Spécification de sortie, à implémenter sur branche après revue. Chaque code porte trois décisions, chacune avec ses preuves
et son statut. Elles se lisent séparément et ne se fondent jamais en un seul verdict.

### 3.1 D-1, la dérivation est-elle valide ?

- **Établie par :**
  - une preuve vérifiée par le vérificateur indépendant ;
  - des hypothèses et des contradictions explicites ;
  - un calcul complet, ou une interruption déclarée ;
  - les lectures admissibles traitées sans perte.
- **Statuts :** `etablie` (sans hypothèse), `conditionnelle` (avec la liste des hypothèses), `inconnue`, `contredite`,
  `incomplete` (interruption). Chaque statut garde ses raisons.
- **Témoin exposé** (point confirmé par la vérification de l'audit) : pour chaque atome de la requête, le champ source, les
  décalages de caractères du passage, le référent, la portée des opérateurs (négation, modalité, citation), l'assertion du
  graphe, la règle et la provenance. Le terme Prolog complet reste à côté.
- **Type de preuve :** `mot_egal`, `chemin_de_sens`, `couverture`, `designation`, `alias`, `egalite`, `mixte`. Un indicateur
  `sans_lien_lexical` est vrai quand la preuve ne cite aucun chemin ni aucune couverture : un nom, un alias ou une égalité ne se
  classe plus en « mot égal ».

### 3.2 D-2, la définition est-elle fidèle et le lexique justifié ?

- **Établie par :**
  - une famille de constructions justifiée pour ce **schéma exact**, dans cette langue (§ 3.4) ;
  - **toutes les versions linguistiques présentes du libellé établissent le code** (VER-26, option A conservatoire, en vigueur ;
    `docs/ARCHITECTURE_MULTILINGUE.md`, § 2) : une version qui ne l'établit pas, y compris une version non formalisée, donne
    `non_justifiee` avec la raison `version_non_etablie(Langue)`. L'option C de VER-26 (fidélité par version) est spécifiée
    et programmée depuis le 31/12, sans attestation active : `docs/VERSIONS_LIBELLE.md` ;
  - des liens lexicaux attestés, ou permis par une clôture qualifiée dans un périmètre explicite (arbitrage du 26/12, § 3) ;
  - une couverture garantie des lectures en jeu.
- **Statuts :** `justifiee`, `non_justifiee` (avec la liste des raisons : famille, compilation partielle, renforcée, liens non
  attestés), `inconnue`.
- **Ce qu'on garde visible :** la preuve reste visible quand la fidélité manque. Une suffisante renforcée reste au plus
  « établissable » (F-28).

### 3.3 D-3, la publication est-elle autorisée par une mesure ?

- **Établie par :**
  - une politique de publication identifiée : un identifiant, une empreinte, un périmètre (langue, genre, schéma, vue, et nature d'hypothèse admise s'il y en a une) et les
    versions compatibles de K, de la base, du lecteur, du compilateur, du vérificateur et de l'évaluation ;
  - une mesure qualifiée de ce périmètre, au niveau B ou A (QC-1), avec ses jugements étiquetés (modèle, ou relu par un
    humain).
- **Statuts :** `autorisee`, `refusee` (avec sa raison), `non_evaluee`. Une politique inconnue, ou dont les versions ne
  concordent pas, donne `non_evaluee`.
- **Étiquette publiée,** calculée à partir des trois décisions, jamais saisie à la main :
  - `prouve` seulement si D-1 = `etablie`, D-2 = `justifiee` (toutes versions comprises, VER-26) et D-3 = `autorisee` ;
  - une autre étiquette pour un code sous hypothèse, si la propriétaire l'admet (§ 5).
- **Rapport avec « certifié ».** Les jalons QC-4 (J1, J2, V1) portent sur des **codes certifiés**. Un code est certifié quand
  son statut est `etabli` au sens des règles en vigueur, VER-26 comprise ; un code conditionnel est `exploitable: false`.
  Cette spécification garde ce sens. **`prouve` est plus strict** : il exige en plus le reste de D-2 et D-3. Un code `etabli`
  sans politique de publication reste certifié, sans être `prouve`. Les jalons continuent de porter sur les codes certifiés.
  La mesure qui autorise D-3 porte sur la population de la strate : des codes certifiés pour `prouve`, des codes conditionnels
  pour une strate sous hypothèse (§ 5). Savoir si ces derniers compteraient dans les jalons est une question ouverte (Q-P3).

### 3.4 Invariants (à tester indépendamment)

- **I-1. La publication ne touche pas au statut logique.** D-3 ne modifie ni ne masque D-1 ni D-2. Retirer la politique laisse
  D-1 et D-2 identiques à l'octet.
- **I-2. Une hypothèse n'est jamais prouvée.** Un code dont D-1 n'est pas `etablie` ne porte jamais l'étiquette `prouve`, sous
  aucune politique.
- **I-3. La politique fait partie de l'identité de la sortie.** `versions.politique = {identifiant, empreinte, familles
  approuvées avec leurs signatures}`. Changer la seule liste des familles change l'empreinte (point confirmé par la
  vérification de l'audit).
- **I-4. Une approbation ne vaut que pour son périmètre.** Une approbation (anglais, description, schéma S) laisse non
  autorisés une notice française, un autre schéma et un autre K, sauf mention expresse.
- **I-5. La signature d'une famille est le schéma exact** (point confirmé). Aujourd'hui, `famille/3` (requetes_iconclass.pl)
  donne `classe/1/[[type]]` à « un lion », à « un lion et un agneau » (deux variables) et à deux types sur la même variable. La
  nouvelle signature garde :
  - le nombre d'atomes et leur foncteur ;
  - le partage des variables (renommage canonique) ;
  - l'imbrication des disjonctions et des conjonctions.
  
  Elle abstrait seulement les mots. F1 compilée est sûre pour l'instant, car ses requêtes n'ont qu'un atome. Elle ne le serait
  plus dès que le compilateur produirait des conjonctions (PR 142, `complement/3`). D'où cet ordre : signature d'abord,
  justification ensuite.
- **I-6. Pas de justification avant la lecture** (choix de ce fil et du coordinateur, réversible ; ce n'est pas un critère
  décidé par la propriétaire). Aucune famille n'est justifiée avant la correction de l'identité niée et de
  la confusion œuvre/figure (fil « Distinguer figuré et simplement mentionné »). 48C514 relève de F2 : la justifier
  aujourd'hui certifierait un faux connu.

## 4. Périmètres candidats

Le verdict franc vient d'abord : **aucun périmètre ne tient aujourd'hui.** Aucun n'atteint le niveau B (92 %) d'après les
données existantes, même avec une projection optimiste des corrections en cours. Deux périmètres ont peu d'obstacles et des
erreurs surtout réparables. Ce sont les seuls qui rendent le chemin praticable.

### P-1. Nom commun nu, mot égal, définition à un atome, en français et en anglais

- **Description :**
  - le mot du texte est celui du libellé ;
  - la requête est `∃x type(x, W)` (schéma exact F1) ;
  - la définition est compilée en entier ;
  - le contexte des ancêtres est hérité (F-25).
- **Obstacles à lever ensemble :**
  - la famille F1, sous la nouvelle signature ;
  - l'inventaire (*corrigé le 1/1 : distinct de l'égalité de sens, « le sens du mot égal » (S1) ; `docs/HYPOTHESE_MEME_SENS.md`, § 1*) ;
  - en français, le sens non attesté du mot partagé ;
  - et des corrections de lecture : D1, D2, T1, T2.
- **Volume (C0, bornes supérieures avant VER-26) :** en anglais, 146 codes sur 100 textes T-c5 et 774 sur 195 notices. En français, 508 sur 300 et 101 sur
  92 notices. Ces volumes comptent quelques requêtes hors du schéma F1 ; au seul atome `type`, il reste 145 et 766 en anglais,
  469 et 97 en français.
- **Le français exige un obstacle de plus.** Sans admettre aussi le sens non attesté du mot partagé (`LEX_SENS_COMMUN`, une
  connaissance non attestée), la cellule française ne garde que 15 codes sur T-c5 et 0 sur les notices.
- **Justesse :**
  - aujourd'hui : 68 % et 61 % sur T-c5, 31 % et 48 % sur notices ;
  - projection : si D1, D2, T1 et T2 étaient corrigés sans perte, environ 84-85 % sur T-c5 (comptes bruts, très petits
    échantillons) ;
  - le diagnostic par substitution du banc (`substitution_2612/RAPPORT_SUBSTITUTION_2612.md`, 26/12) confirme l'ordre : sur
    53 faux, la définition fidèle en écarte seule 33 (« et » en « ou » ou alternative gardant un terme seul 14, complément ou
    qualificatif omis 10, nom propre sans sa classe 6, nom relationnel 3) ; elle regagne aussi 28 oublis. La fidélité des
    définitions est la première correction de P-1, avant la lecture. Les justes qu'une définition plus stricte perdrait ne sont
    pas mesurés ;
  - reste : le sens du mot (S1) et quelques faux sans diagnostic.
- **Dépend de :**
  - la PR 142 et `complement/3` (fil des rôles) ;
  - l'héritage des ancêtres ;
  - la négation et la mention (PR 139, fil figuration) ;
  - la signature des familles (ce fil) ;
  - et, pour S1, soit une clôture qualifiée dans un périmètre (option A de l'arbitrage de clôture du 26/12, CLO-26), soit la
    question du § 5.
- **J1 :** en anglais, le nombre de codes par notice serait suffisant (couverture 90 % des notices complètes) si la justesse
  atteignait le seuil ; elle ne l'atteint pas. Le rappel de J1 (10 %) n'est pas évalué ici. Ces volumes et cette couverture sont
  des **bornes supérieures, avant VER-26** (§ 5) : ils peuvent tomber jusqu'à zéro.

### P-2. Personnage désigné par son nom, en français et en anglais

- **Description :** saints, figures bibliques et mythologiques, personnages nommés (11H, 11D, 9x). La preuve passe par une
  désignation.
- **Obstacles à lever ensemble :**
  - la famille ;
  - la désignation : homonymes, noms composés (N1), nom relationnel (PR 132) ;
  - l'identité niée (« n'est pas saint Georges ») ;
  - la mention (« le catalogue mentionne »).
- **Volume (bornes supérieures avant VER-26) :** 19 codes en anglais et 47 en français sur T-c5 ; 91 et 7 sur notices. C'est trop peu pour J1 seul.
- **Justesse :** 63-64 % sur T-c5. 7 des 11 faux viennent de N1.
- **Dépend de :**
  - la portée de la négation 0.2 (fil figuration) ;
  - la désignation relationnelle (campagne B) ;
  - la série de cas opposés (fil « Fixer le sens… »).
- **Intérêt :** c'est le meilleur terrain pour montrer ce que le raisonnement apporte : la négation, l'identité et les rôles
  (« Abraham sacrifie Isaac »).

### P-3. P-1 et P-2 réunis, une seule politique

- **Volume** (bornes supérieures, avant VER-26) **:** en anglais, 165 codes sur T-c5 et 866 sur 178 des 195 notices ; en français, 62 et 7, ou 555 et 108 si l'on
  admet aussi le sens du mot partagé. P-2 ajoute peu de volume et ne change pas la justesse mesurée (en 68,0 % puis 67,2 % ;
  fr 60,9 % puis 61,1 %). Son intérêt est ailleurs : la négation et l'identité s'y testent.
- **Mesure :** elle se fait sur notices neuves, une fois P-1 et P-2 corrigés séparément.

**Précision d'ensemble** de toutes les preuves acceptées, tous obstacles levés (levier « tout » sur T-c5) : 8,0 % en anglais et
6,2 % en français. C'est la mesure défavorable de référence.

**Sans voie :**
- le sens en contexte (`SENS_CONTEXTE`) : 3-7 % de justes ;
- les inclusions non attestées ;
- les définitions partielles, qui portent 78 à 84 % des codes.

Le rappel dépend surtout des définitions : 59 des 130 oublis E11 viennent d'abord de la compilation. C'est le chantier des
rôles, mesuré par le banc.

## 5. Questions pour la propriétaire (non tranchées)

**Q-P1.** Un code qui dépend encore d'une hypothèse de sens, mais dont la fiabilité est mesurée au seuil convenu, peut-il être
publié sous une étiquette distincte de « prouvé » ? Dans les trois options, D-1 reste `conditionnelle` avec ses hypothèses
listées, et rien n'est jamais présenté comme prouvé ni compté comme certifié sans décision (Q-P3).

**Ce que l'hypothèse admise tolère, sans toucher à D-2.** D-2 (§ 3.2) ne change jamais : un code dont un lien n'est pas
attesté reste `non_justifiee`, avec sa raison. Ce qui change, c'est la règle d'étiquette de D-3 : une politique sous
hypothèse **tolère seulement les raisons de refus de D-2 qui correspondent aux natures qu'elle admet**. Retirer la politique
laisse donc D-1 et D-2 identiques (I-1). Correspondances proposées :
- l'inventaire du mot égal tolère l'absence de couverture garantie des lectures de ce mot ;
- la désignation tolère l'absence de garantie du rattachement du nom à l'individu ;
- le sens non attesté du mot partagé (Q-P2) tolère l'absence d'attestation de ce seul lien ;
- sous B, chaque autre nature admise tolère de même la seule raison qu'elle nomme (par exemple, une inclusion non attestée).
Aucune autre raison n'est tolérée : famille non justifiée, définition partielle, VER-26 et plafond F-28 refusent toujours.
Sans cela, « sous hypothèse » couvrirait aussi les définitions partielles, qui portent 78 à 84 % des codes. La strate d'un code
porte l'**ensemble** de ses natures d'hypothèse (par exemple inventaire et sens commun en français), pas une seule.

**Les volumes qui suivent sont des bornes supérieures** : C0, verrou de famille supposé levé, codes compilés et complets
(T-c5 / notices), **avant VER-26**. L'outil de compte n'a pas d'obstacle de version. Une version d'un libellé qui n'établit
pas le code (par exemple une version italienne ou allemande non formalisée, non vérifié ici) rendrait ces codes `non_justifiee`,
et les volumes pourraient tomber jusqu'à zéro.

- **A. Non : seuls les codes sans hypothèse.**
  - Aujourd'hui : **0 code**, dans les deux langues.
  - Inventaire clos dans le périmètre de l'étude de clôture (P1) : **0 en français**. En anglais, 7 codes observés sur les
    400 textes. Ils viennent de mots anglais à un seul synset, pas de P1 (erratum).
  - Autre voie, sans clôture : l'option B de CLO-26, des liens employés seulement dans des preuves qui tolèrent une inclusion.
    Sa seule forme démontrée est la preuve par identité, qui donne 647 codes en borne supérieure sur les 400 textes du banc de
    l'étude, justes à 61-68 %, au prix d'une modification du noyau.
  - A est la plus sûre des trois options, mais presque vide.
- **B. Oui, pour toute nature d'hypothèse, strate par strate.**
  - D-3 n'autorise qu'une strate (langue, genre, schéma, ensemble des natures d'hypothèse) dont la mesure passe le seuil : niveau B pour J1
    et J2, A pour V1, que les codes comptent ou non dans les jalons. La nature d'hypothèse fait partie du périmètre de la
    politique (§ 3.3), sans quoi une strate pourrait mêler des natures.
  - Une population juste à 3-7 %, comme le sens choisi en contexte, **ne passerait pas le seuil**.
  - Aujourd'hui, aucune strate ne passe : la meilleure est à 61-68 % sur T-c5 et à 31-48 % sur notices.
- **C. Oui, seulement pour l'inventaire du mot égal et la désignation.**
  - Jamais un sens choisi en contexte, jamais une connaissance non attestée. Mêmes seuils et même définition de la strate que B.
  - Anglais : P-1 et P-2 donnent au plus 165 codes sur T-c5 et 866 sur notices, justes à 67 % sur T-c5. Publiables seulement
    le jour où leur mesure atteindra le seuil.
  - Français : **C laisse P-1 hors publication.** Le mot partagé y a un sens non attesté, que C exclut. Il reste au plus 62 codes
    sur T-c5 et 7 sur notices (surtout P-2). Avec un inventaire clos, l'hypothèse d'inventaire tombe, mais le sens non attesté
    reste.

**Q-P2.** Faut-il admettre aussi, en français, le sens non attesté du mot que partagent le texte et le libellé ? Cela élargit C :
il y aurait alors au plus 555 codes sur T-c5 et 108 sur notices, justes à 61 % sur T-c5 (30 justes, 20 faux bruts). C'est une
connaissance lexicale non attestée, donc une question de principe (attestation du 24/12).

**Q-P3.** Un code publié sous hypothèse compterait-il dans les jalons J1, J2 et V1, qui portent sur des codes certifiés ?
  - **Non :** les jalons restent sur les codes certifiés (statut `etabli`), et les codes sous hypothèse sont comptés à part.
    C'est le statu quo.
  - **Oui :** au même niveau de précision que le jalon (B pour J1 et J2, A pour V1). L'objet des jalons change alors.

Cette décision revient à la propriétaire ; ce fil ne propose pas de réponse.

**Avis, réexaminé après la revue.** A est la plus sûre et presque vide. B, strate par strate et avec la nature d'hypothèse
dans la strate, n'est pas moins sûre que C : elle est plus large. C est la plus étroite des deux options qui publient. En
français, C ne débloque presque rien sans Q-P2. Dans les deux langues, aucune strate n'atteint aujourd'hui le seuil. Aucune
option ne produit donc de code publiable avant que les corrections du § 4 portent la justesse au seuil. Les trois questions
attendent la première remesure de P-1 et P-2, et aucune carte n'est posée d'ici là.

## 6. Suite de ce fil

- **Implémentation de I-3, I-5 et du témoin exposé (§ 3.1)** : faite sur une branche locale, hors de cette PR. Sur T-c5, la sortie
  est identique à celle de C0 une fois retirés les champs ajoutés. Restent l'adaptation de 23 tests existants au protocole 1.9,
  des tests indépendants et une revue Opus ciblée (sortie et codage : modification critique). Elle sera proposée dans une PR
  à part.
- **Ne pas justifier de famille** avant I-5 et I-6.
- **Remesurer P-1 et P-2 sur C0,** puis sur notices neuves, à chaque correction des fils dont ils dépendent. Ajouter la série
  commune de cas opposés comme contrôle de non-régression, jamais comme mesure de justesse.
- **Diagnostic par substitution** (fil du banc) sur les faux des deux cellules.
