# Le sens d'un mot de libellé fixé par l'arbre, puis confronté au texte (note de conception 0.2, 26/12)

**Statut.** Spécification, écrite par l'architecte formel. Rien n'est implémenté ni branché. Le noyau, le vérificateur,
l'oracle et l'interpréteur de référence ne changent pas. **Origine.** La PR #137 (`docs/mesures/REJEU_B2_LESK_2512.md`,
§ 5, branche `claude/rejeu-lesk-resultat`) montre que, dans une `couverture`, le sens du mot du libellé n'est pas fixé,
si bien que tout sens du texte convient. *Révision 0.2 (26/12), après la revue indépendante de la PR #137* : les
couvertures ne sont pas « la moitié des erreurs de sens », mais 9 sur 55 (15 avec les mixtes), et trois des cinq
exemples de la PR #137 sont des `chemin` depuis un autre mot du texte. Le § 6 compte ce que chaque côté, libellé ou
texte, peut corriger ; **le côté texte pèse plus, et doit être mené en parallèle**, non après. **Cadre.** Les principes 1.1 et 1.2 (`docs/PRINCIPES_INTERPRETATION.md`, § 3) ;
les arbitrages Q-A à Q-H (`docs/ETAPE2_SENS_LIBELLES.md`, § 10.1, branche `claude/etape2-sens-libelles`) ; le voisinage N
du même document (§ 4.9.2), repris tel quel.

## 1. En quoi cette voie diffère de C-trad

**La cause de l'échec.** C-trad supposait qu'un mot et sa traduction désignent le même synset : 32 retraits faux sur
200 (§ 8.1). Dans 4 cas, ⊥ avait été retiré alors que l'inventaire français n'avait pas le bon sens ; dans 28, le sens
retiré était **voisin** d'un sens gardé (hyponyme 17, hyperonyme 5, taxon 3, sœur 2, autre 1). La prémisse était fausse
de façon **systématique** : une traduction tombe souvent à un niveau voisin.

| | C-trad | ici |
|---|---|---|
| ce qui est rapproché | un mot et sa traduction, supposés identiques | le mot du libellé et les mots de son contexte dans l'arbre, de **la même version**, qui ne sont jamais supposés identiques à lui |
| la relation | l'identité du synset | le voisinage N (§ 4.9.2), qui contient les cinq relations des 28 échecs |
| cause 1 : ⊥ retiré | oui | **impossible** : ⊥ reste dans le domaine sous l'hypothèse (F5, § 2.3) |
| cause 2 : un voisin du sens gardé est retiré | oui, 28 fois | **impossible par construction** : aucun sens n'est fixé si un autre sens inventorié du mot lui est voisin (F2, § 2.2) |
| effet d'une erreur | un sens retiré du domaine | aucun code retiré sous D-1 (A) : un rang (P1, § 3) |

**La cause de C-trad ne se reproduit donc pas.** Une cause voisine reste possible, **P_arbre** : « le bon sens est
celui que WordNet relie au contexte ». Elle est fausse quand Iconclass range un mot par un lien thématique que WordNet
ignore (un objet sous le meuble qui le porte). L'effet ordinaire est qu'aucun sens n'est relié : rien n'est fixé. Une
fixation fausse demande une coïncidence : un homonyme éloigné relié par hasard, le bon sens non relié. C'est le mode
d'échec de la règle « hierarchie » (S4 : 18 fausses sur 25, § 1.4), dont F1 et F3 visent les deux causes connues (un mot
quelconque d'un ancêtre suffisait ; un sommet de l'ontologie servait de pivot). La mesure du § 4 dit si cela suffit.

## 2. Le mécanisme

### 2.1 Le contexte

Soit p un point nominal (D1 de l'étape 2) du libellé de la notation N dans la version v, de langue L. Son contexte
Ctx(p) est l'ensemble des points nominaux (catégorie lue, C-cat) qu'on trouve à trois endroits :
- **ascendants** : les libellés en v de tous les ancêtres stricts de N ;
- **en-tête classifieur** : la tête X quand le libellé de N a la forme « X : Y » et que p est dans Y. Il comprend
  l'en-tête recopié selon la forme stricte de P_pref (le postulat de Q-A), où il ne forme qu'un seul point ;
- **sœurs** : les libellés en v des autres enfants du parent de N.

En sont exclus p lui-même et les points identifiés à p (`meme_point`). **Aucune autre version** n'entre dans le
contexte : pas d'appariement, pas de traduction, rien de C-trad. Le domaine d'un point c du contexte est son inventaire
V_K(c), sans ⊥, puisque ⊥ ne porte aucune relation. Cette restriction fait partie de l'hypothèse (§ 2.3).

### 2.2 La relation et le critère

Le **support** de s ∈ V_K(p) est sup(s) = {(c, t) : c ∈ Ctx(p), t ∈ V_K(c), t ∈ N(s)}. Dans une lecture r des libellés
concernés (étape 1), on note A_r(p) = {s ∈ V_K(p) : sup_r(s) ≠ ∅}. Le sens de p est **fixé par l'arbre** à s\* si :
- **F1 (unicité)** : A_r(p) = {s\*} dans **chaque** lecture admissible r (§ 4.8 de l'étape 2) ;
- **F2 (non-séparation des voisins)** : pour tout s′ ∈ V_K(p) \ {s\*}, s′ ∉ N(s\*) ;
- **F3 (témoin spécifique)** : dans chaque lecture, s\* a un support (c, t) avec t ∉ H. H réunit `noun.Tops` et les
  racines (§ 4.9.2). Une catégorie de l'ontologie ne fixe donc jamais un sens à elle seule ; elle peut seulement
  empêcher une fixation par F1 ;
- **F4 (catégorie)** : les sens considérés sont ceux de la catégorie de l'atome.

Le critère est formel : l'existence de relations de WordNet de la base (empreinte `wordnet-H`), sans score, seuil ni
liste. Le seul descendant commun (N1) est écarté : il ignore les sœurs de WordNet, principal indice d'un libellé nu. Les
domaines de WordNet aussi : clairsemés, non qualifiés. Le critère n'est **pas monotone** (un contexte de plus peut faire
passer A de ∅ à un sens, ou d'un à deux) : Ctx, N, H et k = 1 sont fixés dans la version avant toute mesure. L'existentiel
sur t et l'union sur le contexte rendent F1 robuste : une seule lecture d'un mot du contexte qui soutient un autre sens
empêche la fixation.

### 2.3 Le statut du sens fixé

**F5.** Le sens fixé est une **hypothèse de branche** : H_b(p) ≡ i(p) ∈ {s\*, ⊥} (aucun autre sens inventorié ;
l'inventaire n'est pas dit clos). Citée `hyp(connaissance_non_attestee, connaissance(sens_par_arbre(p, s*, Temoins, b,
Version), Prov, Cond))`, de fondement `hypothese`, car c'est une convention sémantique d'Iconclass (Q-A). b est la
division de deux caractères qui contient N : la validité se juge par branche (D-2). `Temoins` donne les supports de s\*,
leur sorte (`ascendant(M)`, `entete`, `soeur(M)`) et l'instance de N ; la prémisse cite les inventaires de p et du
contexte, et WOLF en français. Le vérificateur refait F1 à F4 sur la base ; l'absence de relation se recalcule, elle
n'est pas citée (§ 4.9.3). H_b ne dépend d'aucune description (D7).

### 2.4 Ce que devient le code : deux passes

Comme le rang de la règle 5 (`docs/USAGES_SORTIE.md`, § 3 bis), la strate s'établit par construction, en deux passes.
La **passe 1** est la requête actuelle, inchangée. La **passe 2** remplace `type(X, w(p))` par `type(X, s*)` pour chaque
point qui a une hypothèse H_b. Le noyau accepte déjà un concept (étape 2, § 1.1). Chaque code reçoit une **strate** :

| strate | condition |
|---|---|
| `sans_objet` | aucun point de sa requête n'a d'hypothèse H_b |
| `compatible_direct` | une preuve acceptée en passe 2 dont le lien vers s\* est une `couverture` : chaque sens du mot du texte atteint s\* |
| `compatible_par_lecture` | des preuves acceptées en passe 2, toutes avec une hypothèse `sens_suppose` sur le texte |
| `contraire` | une preuve acceptée en passe 1, aucune en passe 2 |

Plusieurs points : la passe 2 les substitue tous, `contraire` cite leur conjonction. **Le statut ne change pas** (celui
de la passe 1) ; les preuves de passe 2 s'y joignent, avec H_b et `choix(p, {s*})`, puisque ⊥ reste possible. Un code
compatible reste **`conditionnel`** sous H_b. Il ne deviendrait `etabli` qu'avec trois conditions étrangères à cette
note : H_b établie pour sa branche (D-2), l'inventaire du libellé clos dans un périmètre explicite et évalué
indépendamment (CLO-26), le côté du texte certain. Aucune clôture n'est déclarée au 26/12 ; sans clôture française, rien
n'est `etabli` pour une description française (T4). Il gagne seulement une preuve où le sens du libellé est
explicite et cité ; `compatible_direct`, il ne dépend plus du sens du texte.

### 2.5 La confrontation au texte

En passe 2, le mot du texte w_T atteint s\* par une couverture (tous ses sens) ou par `sens_suppose(O, w_T, s*)`. Le
texte ne fait que **préférer** : B2 ou Lesk choisit la preuve affichée et pose un drapeau descriptif,
`lecture_du_texte_preferee`, qui n'est pas une strate (le classement par le texte n'a pas été retenu, REJEU § 4).
- **Seul chemin par un sens du texte qui n'atteint pas s\*** : aucune preuve en passe 2, le code est `contraire`. Il
  reste émis, même statut ; ses preuves citent une lecture du libellé contraire à H_b, nommée. Rien n'est retiré
  (principes 1.1, Q-A, Q-B).
- **Même lemme dans le texte et le libellé** (deux des cinq exemples de la PR #137, « mistress » et « nursery » ; les
  trois autres, « avocat », « opération » et « pièce », sont des `chemin` depuis un autre mot du texte, § 6) : si le mot
  du texte a aussi le sens s\*, le code devient `compatible_par_lecture`. La couverture silencieuse cède la place à une lecture du texte visible et
  citée, condition pour qu'une préférence du texte joue (aucune couverture n'était rétrogradable, REJEU § 2). L'arbre
  fixe le libellé, à titre d'hypothèse ; le texte reste ouvert.

## 3. Ce qui est gagné, ce qui est perdu

**Gardé** (propriétés à tester d'après la spécification) : **P1** les codes et statuts de passe 1 sont identiques avec ou
sans H_b ; **P2** aucun sens écarté sous H_b n'est voisin de s\* (F2) ; **P3** ⊥ reste possible ; **P4** H_b ne dépend
que de K, de l'arbre et de la version ; **P5** un code `contraire` n'a de preuves que sous `choix(p, W)` avec s\* ∉ W ;
**P6** changer la préférence du texte ne change aucune strate (théorème C). La supervaluation tient : la passe 1 couvre
tous les cas, la passe 2 les cas permis par H_b, jamais la conjonction des lectures. Aucune préférence n'exclut ; aucune
liste n'est écrite à la main.

**La sortie.** Sous D-1 (A), **pas moins de codes** : un attribut `branche` (la strate, avec H_b cité), les preuves de
passe 2 jointes, et un **ordre partiel construit**, non un score : `compatible_direct` > `compatible_par_lecture` >
`contraire`.

**Perdu ou risqué.** Peu de points fixés, puisque F2 refuse toute polysémie régulière. Une H_b fausse relègue un juste :
un rang sous (A), une perte d'usage sous (B), un retrait sous (C). Un second calcul pour les codes concernés. La classe
`mot_egal_type` (`USAGES_SORTIE`, § 2) se lit sur la passe 1 ; la lire sur la passe 2 change la classe de tous les codes
concernés : c'est l'option (B), pas un effet de bord.

## 4. La mesure, avec le critère fixé avant

**Exclusions.** Les notations des 160 cas de l'étape 0 ; des 200 classes M001-M200 et de la liste d'exclusion de la
mesure d'arrêt (`etape2_mesure_2412/`) ; des sondes et du BCE-Δ ; et celles vues pendant cette conception : 22A, 25F,
41A7634, 33A71 (fr) ; 41A7633, 49C17, 31A2211, 45B4, 45C1, 49D124, 41D268, 31B62350, 41A32, 46C24111 (en).

**Côté libellé (décisif).** Population : les points où H_b vaut, dans les couples de
`cloture_2612/famille_2612/F1_SENS_A_FIXER.tsv` (1 295) ; unité, la classe de décision du § 8 (langue, lemme, s\*, sorte
du témoin déterminant). Tirage déterministe, graine écrite avant le calcul des hypothèses, 100 classes par langue (une
strate trop petite est complétée par l'autre). Deux annotateurs (des modèles) à l'aveugle, un arbitre sur les
désaccords ; chacun voit le libellé, ses ancêtres, ses sœurs, l'occurrence marquée et tout l'inventaire glosé dans un
ordre aléatoire, jamais s\* ni les témoins, et rend J (« aucun » admis). **Erreur stricte : J ⊄ {s\*, ⊥}**, un sens
admissible exclu (Q-E). L'erreur indulgente (s\* ∉ J) est publiée en complément.

**Côté codage.** Population : les codes jugés de l'étape 0, hors des 160, dont la requête a un point H_b. Faux évités :
les faux `contraire` ; justes perdus : les justes `contraire` ; par langue et par type de preuve (`couverture`,
`chemin`). La perte d'`appui_lexical_direct` qu'entraînerait (B) est publiée à part, descriptive. **Il n'en reste
probablement pas assez.** Un comptage qui ne lit que notation, langue et réponse donne, dans F1, 37 justes en anglais et
22 en français avant tout calcul de H_b (120 et 75 sur toutes les familles) ; ces justes ont déjà servi à concevoir le
classement, la mesure ne serait pas aveugle. Si, H_b calculée et avant de lire les strates, les justes concernés sont
moins de 60 (langues réunies), le côté codage reste **descriptif** ; un critère conclusif demande un tirage neuf de
codes jugés à l'aveugle.

**Seuils proposés** (à confirmer par l'orchestrateur avant toute mesure) :

| | seuil |
|---|---|
| L1, libellé, décisif | au plus 4 erreurs strictes sur 200 (borne inférieure unilatérale de Clopper-Pearson à 95 % ≥ 0,95 : niveau A, inchangé, Q-G) ; moins de 200 classes : recensement au même niveau ; moins de 59 : pas de qualification ; échec : arrêt, correction par principe, tirage neuf |
| L2, libellé, descriptif | par langue, par sorte de témoin, par division de premier niveau ; part des couples de F1 qui reçoivent une H_b, pondérée par leurs codes |
| C1, codage (au moins 60 justes) | justes `contraire` ≤ 5 % et borne supérieure unilatérale à 95 % ≤ 10 % (au plus 2 sur 60) ; écart faux − justes `contraire` ≥ 20 points, borne inférieure bootstrap par document > 10 points (méthode de la préinscription du 26/12) |

## 5. Les décisions de la propriétaire

**D-1. L'effet de la strate `contraire`.**
- **(A) Un rang seulement** : tous les codes émis, usages inchangés. La plus conservatrice.
- **(B) Une perte d'usage, comme la règle 5** : un code `contraire` n'est ni `certifie` ni `appui_lexical_direct`, et
  l'usage d'un code concerné se lit sur la passe 2. Rien n'est retiré. Les fausses couvertures perdent
  `appui_lexical_direct`, les justes de même lemme aussi.
- **(C) Un retrait après qualification par branche** : une convention d'Iconclass exclurait. C'est contraire aux principes
  1.1 (seules la grammaire et la logique excluent), sauf si la propriétaire en restreint la portée, et l'induction des
  sœurs, une préférence pour l'étape 2 (§ 3), exclurait aussi.

**D-2. Ce qui établit la validité de H_b pour une branche** (Q-A : « tant que leur validité n'est pas établie »).
**(A)** Rien en V1 : H_b reste une hypothèse. **(B)** Une mesure qualifiée au niveau A, par jugements de modèle, sur un
tirage aveugle de la branche. **(C)** Une contre-annotation humaine (`docs/QUALIFICATION_HUMAINE.md`). Sous (B) ou (C),
H_b devient certaine dans sa branche, sans donner aucun code `etabli` tant que l'inventaire du libellé n'est pas clos
dans un périmètre explicite et évalué indépendamment (CLO-26, qui tranche Q-C′) ; aucune clôture n'est déclarée au
26/12.

Ne relèvent pas de la propriétaire : les seuils du § 4 (orchestrateur) et le dénombrement préalable du côté codage.

## 6. Ce que chaque côté peut corriger

**Source.** Les 55 erreurs de sens (S1 46, S2 9) des 160 faux de l'étape 0 : les causes adjugées
(`/mnt/project-files/causes_2512/causes_adjugees.json`) et le type de preuve de chaque fiche
(`/mnt/project-files/classement_propositions_2512/comptes.txt`, « S2 et S1 : détail »). La pondération est celle de
`docs/mesures/CAUSES_FAUX_ETAPE0_2512.md` (le nombre de faux jugés de la case, divisé par 20 ; puis les deux langues
dans les proportions de la colonne « ensemble ») : les poids, retrouvés à partir du tableau publié, redonnent ses 45 %
pour la famille « sens ». Les parts pondérées sont indicatives, pour les raisons que ce document donne (poids
d'inclusion de E11 non appliqués, 37 faux français hors des quatre cases).

**Les chiffres rectifiés (revue de la PR #137, B1 et B2).**
- Les **couvertures** seules sont 9 erreurs de sens sur 55 (16 %), 15 sur 55 (27 %) avec les mixtes ; pondéré, 4 % des
  erreurs de sens (7 % avec les mixtes). La PR #137 en disait « la moitié ».
- Les **9 S2 sont toutes à `chemin`**.
- « avocat », « opération » et « pièce » (de monnaie) **ne sont pas des couvertures** : leurs preuves sont des `chemin`
  depuis un autre mot du texte (« bouche », « socle », « théâtre »). Trois de ces fiches (« avocat » et les deux
  « opération ») sont même rétrogradées par la règle « alt », alors que la PR #137 disait qu'aucun choix de sens côté
  texte ne pouvait les écarter. Des
  cinq exemples, seuls « mistress » et « nursery » sont des couvertures.
- La part anglaise des erreurs de sens pondérées est d'environ 53 % (48 % pour S1 seul), non 57 % : 57,3 % est la part
  du sens **dans les erreurs anglaises**. Pour l'ensemble des erreurs, le français en porte environ 58 %.

**Le partage.** Le côté **libellé** fixe le sens du mot du libellé (§ 2) : il peut corriger une erreur S2, et une S1
dont la preuve est une couverture, puisque alors tout sens du texte atteint le libellé et que le sens fixé tranche. Le
côté **texte** est nécessaire pour une S1 à `chemin` : la preuve passe par un sens précis d'un mot du texte, souvent
d'un autre mot que le lemme du libellé, et fixer le libellé ne l'atteint pas si ce sens mène au bon sens du libellé.

| erreurs de sens (55) | fiches | brut | pondéré (part des erreurs de sens) |
|---|---|---|---|
| **côté libellé seul** : S2 (toutes à `chemin`) et S1 en couverture | 9 + 9 = 18 | 33 % | 24 % (S2 20 %, couvertures 4 %) |
| S1 mixtes (couverture et `chemin` dans la même preuve) | 6 | 11 % | 3 % |
| **côté texte** : S1 à `chemin` | 31 | 56 % | 73 % |
| dont : un classeur avait coté S2, la règle d'adjudication a retenu le texte (toutes en français) | 7 | 13 % | 18 % |

**Les bornes.** Les 7 S1 à `chemin` cotées S2 par un classeur (la règle « S2 contre S1 : la cause la plus en amont,
celle du texte ») et les 6 mixtes peuvent relever des deux côtés. En les donnant toutes au libellé, le côté libellé
monte au plus à 31 sur 55 (56 %), **45 %** pondéré ; le côté texte descend au moins à 24 sur 55 (44 %), **55 %**
pondéré. En les donnant toutes au texte, il monte à 37 sur 55 (67 %), 76 % pondéré. **Pondéré, le côté texte pèse
plus que le côté libellé quelle que soit l'attribution des cas mixtes ou disputés** ; en brut, il pèse plus sous
l'adjudication publiée (31 contre 18). Ce sont des bornes supérieures de ce que chaque côté *pourrait* corriger : le
côté libellé ne fixe un sens que sous F1 à F3, et peu de points le seront (§ 3) ; aucun des deux côtés ne retire un code
sous D-1 (A), il ne fait que le classer.

**Conséquence pour l'ordre des travaux.** Le côté texte pèse plus pour la justesse. Il doit donc être **mené en
parallèle** du côté libellé, et non après lui. Les deux sont indépendants (H_b ne dépend d'aucune description, D7),
et la passe 2 (§ 2.4) accueille un sens du texte comme un sens du libellé.

**En quoi le côté texte diffère de Lesk, qui a échoué** (PR #137 : critère non atteint, classement non retenu).
- *Lesk choisit, le côté texte confronte.* B2-Lesk ordonne les sens de chaque mot du texte par un recouvrement de gloses
  et en préfère un ; il ne répond qu'à « quel sens est le plus probable ». Le côté texte pose une question formelle,
  pour le seul mot du texte qui porte un `chemin` vers le code : le contexte de la description relie-t-il, par le
  voisinage N, un seul sens de ce mot, dans chaque lecture (les conditions F1 à F3 du § 2.2, lues sur la description) ?
  Sinon, rien n'est fixé. Il n'y a ni score, ni seuil, ni premier sens par défaut.
- *Les voisins ne sont pas séparés.* Le classement par Lesk rétrogradait trop de justes (mesure 2 de la PR #137) ; la
  cause de ces rétrogradations n'est pas mesurée, et, en anglais, elles viennent de B2 (le rang de traduction), non de
  Lesk (revue de la PR #137, constats mineurs). F2 refuse toute fixation entre deux sens voisins, ce qui écarte la
  polysémie régulière, où un choix serait le plus souvent arbitraire.
- *Le résultat est une hypothèse citée, et ⊥ reste possible.* Un sens du texte fixé ainsi serait une hypothèse
  `sens_suppose`, de fondement `hypothese`, citée dans la preuve, comme H_b (§ 2.3) ; il ne retire aucun sens du domaine
  et ne change aucun statut. Lesk, une préférence, changeait la preuve affichée, la qualification de 720 codes français
  et le comportement sous budget (revue de la PR #137, I2), sans rien qui se lise dans le statut ; le côté texte
  donnerait une strate (§ 2.4), lisible et testable.
- *Ce qui reste à prouver.* Rien ne garantit que ce critère fasse mieux que Lesk : il se mesure, avec un critère fixé
  avant, sur un tirage neuf. Les 195 justes de la mesure de la PR #137 ont déjà servi au diagnostic et ne sont pas
  aveugles (revue de la PR #137, I3). Sa spécification est à écrire sur le modèle des § 2 et § 4 de cette note.
