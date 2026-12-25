# L'attestation des connaissances lexicales par l'accord de deux témoins indépendants

Version 0.1 (règle `accord_0_1`, lignées `lignees_0_2`), 24/12/2026. Étape 3 du chemin vers la V1 (audit du 23/12).
Code : `oedipamaas/k/accord.pl` (la règle, sans aucune ressource nommée), `outils/k/attester_accord.pl` (la commande),
`outils/k/temoins_iconclass.pl` (la couche Iconclass), `oedipamaas/k/configs/lignees_0_2.pl` (les lignées déclarées ; `lignees_0_1.pl` est gardé pour rejouer la mesure).
Tests : `tests/plunit/test_accord_spec.pl`. Mesure : `docs/mesures/ATTESTATION_ACCORD_2412.md`.

## 0. En bref

- **WOLF et DBnary ne sont pas deux ressources indépendantes.** WOLF a été étendu par le graphe des traductions du
  Wiktionnaire, que DBnary extrait. Et l'alignement DBnary de K suit le pivot anglais sans choisir de sens : il reprend
  61 % des erreurs de WOLF (mesure du 28/11). Leur accord, que l'audit proposait comme attestation, ne compte que pour
  un témoin.
- **La règle** : une assertion lexicale est attestée quand elle a deux témoins dont les lignées sont disjointes. Un témoin
  ne compte que si le concept y est **déterminé** sans choix. Un mot anglais polysémique seul ne détermine rien. Une source
  qui détermine plusieurs concepts est une **divergence**, rapportée et jamais tranchée.
- **Ce que cela donne sur le K du 19/12** (noms français, lignées `lignees_0_2`) : sur 40 604 assertions témoignées, 510
  sont validées indépendamment. 5 831 n'ont que des témoins dépendants, 34 263 n'ont qu'un témoin, et 654 sources divergent.
  Cela fait 889 jugements `attestee`, écrits **à part**. Rien n'entre dans le K de production.
- **Iconclass est déclaré dépendant de WOLF et du Wiktionnaire, par précaution.** Son traducteur français n'est pas
  documenté ; la règle compte une dépendance seulement possible (§ 2.3). Avec les lignées `lignees_0_1`, qui déclaraient
  Iconclass seul, on avait 962 validées et 1 764 jugements : 452 accords reposaient sur cette indépendance présumée.
- **Mesure d'arrêt** : 200 liens validés sous `lignees_0_1` ont été tirés au hasard et jugés à l'aveugle **par modèle**,
  mêlés à 200 liens témoins. Résultat : **1 faux sur 200** (seuil de l'audit : au plus 4), et 12 douteux. Sous
  `lignees_0_2`, 108 de ces 200 restent validés : **0 faux**, 8 douteux (borne supérieure à 95 % : 2,7 %). Le seul faux
  était un accord Iconclass + WOLF. Les liens à témoins dépendants ont 7 faux et 15 douteux sur 100 ; ceux de WOLF seul,
  32 faux sur 100.
- **L'accord est une condition d'attestation, pas une garantie de vérité** (§ 5).
- **Mesure du 25/12 sur les 510 validées** (`docs/mesures/MESURE_ACCORD_2512.md`) : 0 faux sur 200, mais 25 non-équivalences
  (seuil fixé : 4), dont 13 inclusions que le pivot fait passer pour des équivalences. **Le critère n'est pas atteint : les
  jugements `accord_0_1` ne vont pas en production certifiée.** Cause probable (lecture des cas, non démontrée) : le
  rattachement du mot anglais W à un concept (`mono(W)`) est commun aux deux témoins et repose sur la clôture non
  justifiée de l'inventaire de WordNet (§ 2.3).

## 1. Décisions et consignes appliquées

| Date | Source | Contenu |
|---|---|---|
| 28/11 | propriétaire (`MESURE_RESSOURCES_LEXICALES.md`) | « Le vote entre ressources peut proposer ou hiérarchiser des alignements, mais ne constitue pas une attestation de leur validité. » |
| 17/12 | propriétaire | « Qualifier sans retirer » ; rien d'automatique dans le K de production. |
| 24/12, carte | propriétaire | Sans relecteur humain, un lien lexical est attesté quand deux ressources indépendantes s'accordent ; sinon le moteur s'abstient. |
| 24/12, message, § 5 | propriétaire | Définir précisément l'indépendance : deux ressources qui dérivent directement ou indirectement d'une même source ne sont pas nécessairement deux attestations. Représenter la provenance : assertions originales, dérivées, correspondances automatiques, correspondances validées indépendamment, contradictions. L'accord n'est pas une garantie absolue de vérité sémantique. |

La décision du 24/12 remplace celle du 28/11 pour les liens lexicaux. Le **vote** (nombre de ressources qui proposent un
couple, `vote/6`) reste ce qu'il était : il ordonne et n'atteste pas. Ce qui atteste ici n'est pas un nombre de voix.
C'est l'accord de deux dérivations sans source commune. La consigne du 17/12 est respectée : les jugements sont produits
à part, et aucune relation n'est retirée ni rejetée. Une relation sans accord reste `proposee`.

## 2. La règle (`accord.pl`), comme principe général

### 2.1 Assertion, témoin, nature

Une **assertion lexicale** est un triplet (langue, clé, concept) : « dans cette langue, le mot de cette clé peut désigner ce
concept du pivot ». Elle porte sur le mot hors contexte. Le choix du sens dans un texte est une autre étape (étape 4 de
l'audit).

Un **témoin** est une dérivation de l'assertion par une ressource. Il a l'une de deux **natures** :

- `automatique` : la ressource a choisi le concept par une méthode qui choisit entre plusieurs possibles, et sa dérivation
  n'est pas rejouable (WOLF ; l'alignement DBnary de K par le pivot anglais) ;
- `derivee` : le concept se **déduit sans choix** d'assertions **originales**, c'est-à-dire écrites par des rédacteurs :
  une équivalence de traduction, et l'inventaire des lemmes du pivot.

### 2.2 La détermination

Une assertion originale donne des formes de la langue pivot pour équivalentes à un mot français. Ce peut être les
traductions d'un même sens source, les termes d'un même concept d'un thésaurus ou le libellé d'une même notice. Le concept
est **déterminé** quand l'inventaire du pivot ne laisse aucun choix :

- (a) `mono(W)` : la forme W n'a qu'un concept dans le pivot ;
- (b) `convergence(A, B)` : deux formes distinctes A et B n'ont qu'un concept en commun.

Une forme polysémique seule ne détermine rien. « pierre » → *stone* désigne la roche, l'unité de poids ou des personnes, et
choisir entre eux est exactement l'erreur que WOLF et le pivot partagent (étude du 28/11, § 7.2). C'est la différence
entre une correspondance **automatique** et une correspondance **dérivée**.

### 2.3 L'indépendance

Chaque témoin déclare sa **lignée** : l'ensemble des sources dont ses assertions peuvent dériver, directement ou
indirectement (`lignees_0_2.pl`, avec la justification de chaque déclaration). **Deux témoins sont indépendants quand leurs
lignées sont disjointes.** Une source commune suffit à les rendre dépendants, même partielle ou seulement possible. Leur
accord peut alors venir d'une seule assertion recopiée, ou d'une même méthode appliquée à la même source. On ne présume
jamais l'indépendance : un témoin sans lignée déclarée n'est indépendant de rien.

La lecture de l'inventaire du pivot (les lemmes de WordNet 3.0) est commune à toutes les dérivations. C'est une ressource
éditoriale lue, comme partout dans K (`familles_editoriales`), et non une source de témoignage. Elle porte une prémisse
qu'il faut nommer : **le concept que vise une traduction est dans le pivot.** Quand WordNet n'a pas ce sens, la
détermination (a) conclut à tort. C'est la cause du seul faux de la mesure du 24/12 (§ 6).

**Clôture de l'inventaire (décision du 25/12, Q-C).** La détermination suppose l'inventaire de W clos : W n'a pas d'autre
sens que ceux de WordNet. La propriétaire demande que toute clôture, y compris anglaise, soit justifiée dans un périmètre
explicite. La mesure du 25/12 ne la justifie pas : sur les noms français à deux témoins indépendants, 6,5 % des
déterminations `mono` donnent une inclusion (13 généralisations ou spécialisations sur 200), et 12,5 % ne sont pas des
équivalences sûres (avec 2 compatibilités et 10 équivalences douteuses). En conséquence, un témoin dérivé atteste deux
choses distinctes : (1) l'équivalence de traduction entre le mot et W, que l'accord de deux sources indépendantes atteste ;
(2) le rattachement de W au concept, qui ne repose que sur WordNet et que l'accord n'atteste pas, puisque les deux
témoins le partagent. Une version suivante de la règle traitera (2) comme une assertion à part, avec son propre
témoignage indépendant de WordNet.

### 2.4 Les divergences

Une même assertion originale qui détermine **plusieurs** concepts est une divergence : `divergence(Lignee, Source,
Concepts)`. Elle ne fonde aucun témoin. Elle peut être une vraie contradiction ou un écart de granularité (un sens du
Wiktionnaire plus large que deux synsets). La règle ne tranche pas, elle rapporte.

### 2.5 Les statuts

- `validee_independamment` : deux témoins indépendants ; la première paire dans l'ordre standard est citée ;
- `temoins_dependants` : plusieurs témoins, tous dépendants deux à deux ;
- `temoin_unique` : un seul témoin (deux sens source d'une même lignée ne font qu'un témoin).

### 2.6 Les cinq cas de provenance demandés

| Cas (message du 24/12) | Représentation |
|---|---|
| Assertion originale | les entrées lues que cite la preuve d'un témoin dérivé : traduction du Wiktionnaire (IRI de DBnary, sens source), terme de l'AAT (concept du Getty), libellé d'Iconclass (notation) ; le lemme de WordNet, lu |
| Assertion dérivée | `temoin(…, derivee, preuve(Source, mono(W) \| convergence(A, B)))` |
| Correspondance automatique | `temoin(…, automatique, wolf(Id))` ; l'alignement DBnary par pivot polysémique ne fait aucun témoin et reste une relation `proposee` de K |
| Correspondance validée indépendamment | `assertion(…, validee_independamment, T1-T2, Temoins)` et un `jugement(…, attestee, ressource('T1+T2'), accord_independant_0_1, …)` par relation de K |
| Contradiction au sein d'une source | `divergence(Lignee, Source, Concepts)` : une même assertion originale qui détermine plusieurs concepts |
| Contradiction entre ressources | **non caractérisable sans clôture de l'inventaire français** (ci-dessous) ; les écarts entre versions d'une notation sont rapportés : `ecart_versions/5` |

Tout est dans `provenance_lexicale.pl`, sauf les écarts entre versions d'une notation, écrits dans `ecarts_versions.pl`
(deux sorties de la commande, hors dépôt).

**Les contradictions entre ressources ne sont pas représentées dans la version 0.1, et leur définition reste ouverte.**
Quand l'AAT détermine c1 pour un mot et le Wiktionnaire c2 pour le même mot, la 0.1 écrit deux assertions `temoin_unique`
et ne note rien de plus. Ce n'est pas forcément une contradiction : un mot a plusieurs sens, et deux ressources peuvent en
décrire chacune un. Pour parler de contradiction, il faudrait savoir que les deux ressources visent le même sens du mot
français, ce qu'aucune ne dit. La définition demande donc une décision de méthode, qui n'est pas prise ici.

**Examen du 25/12 (demande de la propriétaire : représenter les contradictions « lorsqu'elles peuvent être
caractérisées »).** Une contradiction entre deux ressources demande qu'elles parlent du même sens. Le seul identifiant de
sens commun aux deux versions d'un texte est la notation d'Iconclass : son libellé français et son libellé anglais visent la
même chose. La commande rapporte donc `ecart_versions(fr, Mot, iconclass(N), C_en, Cs_valides)` quand le libellé anglais de
N détermine un concept C_en qui n'est pas parmi les concepts validés indépendamment pour le mot français du libellé, ce
mot ayant au moins un concept validé (sans concept validé, il n'y a rien à comparer, donc aucun écart). Sur le
K du 19/12, il y en a 6. Après lecture, on trouve une polysémie (« herse » : la herse agricole est validée, la notation
45K1441 vise la herse de château, *portcullis*, et les deux sens sont justes) ; quatre écarts de granularité ou de
quasi-synonymie (« loupe », « quai », « robe de chambre », « soufre ») ; et une vraie divergence de versions
(« palanquin » contre *howdah*, 46C1316141). Aucun ne peut être qualifié de contradiction par la règle, car il faudrait
savoir que le mot français n'a pas d'autre sens que ceux qui sont validés. Or c'est une clôture de l'inventaire français,
que la décision du 25/12 (Q-C, option A) n'admet pas sans justification. Les écarts restent donc rapportés, sans verdict.

## 3. Les témoins de la version 0.1

| Témoin | Lignée déclarée | Nature | Ce qui est lu |
|---|---|---|---|
| `wolf` | wolf, corpus parallèles, wordnets BalkaNet, Wikipédia, EUROVOC, lexiques bilingues, **Wiktionnaire**, Lefff | automatique | les entrées WOLF nominales de K |
| `wiktionnaire` | Wiktionnaire | dérivée | les traductions fr → en de DBnary, groupées par sens source ; une traduction sans sens lié est sa propre source |
| `aat` | AAT du Getty | dérivée | les termes français et anglais d'un même concept de l'AAT |
| `iconclass` | Iconclass ; **WOLF et Wiktionnaire, par précaution** | dérivée | les libellés français et anglais d'une même notation, quand chacun est un seul terme |

**Pourquoi WOLF et le Wiktionnaire sont dépendants.** WOLF a été construit par alignement de corpus parallèles et par
lexiques bilingues. Il a ensuite été étendu par des paires de traduction et par le graphe des traductions du Wiktionnaire
(`ETUDE_RESSOURCES_LEXICALES.md`, § 4.1, vérifié). WOLF ne dit pas, couple par couple, d'où vient chaque lien : sa lignée
est donc toute sa construction. Cette dépendance se voit dans les erreurs. DBnary brut, c'est-à-dire l'alignement de K,
propose 61 % des erreurs de WOLF et 94 % de ses couples corrects : leur rapport vaut 0,64, alors qu'un bon second avis est
proche de 0 (mesure du 28/11, § 7.1). La présente mesure le confirme (§ 6).

**L'AAT.** Ses termes français viennent d'institutions contributrices (KIK-IRPA, FRANTIQ / PACTOLS), avec des sources
exigées pour chaque terme, sous le contrôle du Getty (guide des contributeurs du Getty, vérifié). Aucune dépendance au
Wiktionnaire ni à WOLF n'est connue.

**Iconclass (couche séparée).** Ce qui est propre à Iconclass est dans `outils/k/temoins_iconclass.pl` : les fichiers,
le séparateur de contexte « ~ » et les notations à clé entre parenthèses. Le principe appliqué est général : deux textes
rédigés comme traductions l'un de l'autre, réduits chacun à un seul terme, donnent une équivalence de traduction. Un
libellé n'est un seul terme que s'il n'a ni coordination (« et », « ou », « & », « / »), ni énumération, ni incise, ni
suffixe de rubrique (« X - HH - Y »). **Lignée** : le traducteur français d'Iconclass n'est pas documenté. Une dépendance à
WOLF ou au Wiktionnaire n'est pas établie, mais elle n'est pas exclue. Par la règle (§ 2.3), elle compte : Iconclass ne
s'accorde donc indépendamment qu'avec l'AAT (94 assertions).

## 4. Ce qui entre dans K, et ce qui n'y entre pas

- La commande écrit des jugements au format ordinaire (schéma `jugements`). Leur source est une ressource nommée
  (`ressource('aat+wiktionnaire')`, recevable selon INV-Q1), leur méthode `accord_independant_0_1`, leur périmètre
  `iconographie_fr`. Le statut effectif (`qualifier.pl`) les traite comme tout jugement : une relation jugée devient
  `attestee`. Un jugement `rejetee` ultérieur la rendrait contestée.
- On attribue un jugement par relation de lexicalisation de K qui porte l'assertion : le lien WOLF et l'alignement DBnary
  de même clé et de même concept. Les 1 764 sélecteurs de la première exécution (`lignees_0_1`) se résolvent tous sur une relation du K du 19/12 (contrôle du 24/12) ; les 889 de `lignees_0_2` en sont un sous-ensemble.
  Une assertion validée sans relation dans K (25 cas) n'ajoute rien à K : on ne crée aucune connaissance.
- **À part** : ces jugements sont destinés à une configuration distincte du K de production
  (`config(jugements, '/home/user/donnees/k/accord_2412/jugements_accord.pl')` dans une copie de la configuration du K
  nommé). Ce n'est pas le cas de `configs/iconclass_04.pl`, dont `jugements_complet.pl` reste vide. Les verser au K de
  production demande l'accord de la propriétaire (consigne du 17/12).
- En anglais, rien ne change : les lexicalisations de WordNet sont des lectures d'une ressource éditoriale, déjà
  attestées. La **règle de passage** de l'hyperonymie vers l'inclusion (`regle:hyperonymie_vers_inclusion_0_1`) n'est pas un
  lien lexical. La décision du 24/12 ne la couvre pas, et elle reste `proposee`.

## 5. Ce que l'accord garantit, et ce qu'il ne garantit pas

L'accord de deux témoins indépendants rend improbable qu'une même erreur soit commise deux fois. Il ne la rend pas
impossible, pour quatre raisons :

- la prémisse du pivot (§ 2.3) est commune à tous les témoins dérivés ;
- deux rédactions indépendantes peuvent se tromper de la même façon, par un faux ami par exemple ;
- les lignées déclarées sont des connaissances sur les ressources, et elles peuvent être incomplètes (Iconclass, § 3) ;
- « peut désigner » est un jugement lexicographique dont la granularité se discute (§ 6, les douteux).

Une connaissance attestée par accord se présente donc toujours comme « attestée par accord de deux témoins indépendants
(T1, T2) », avec sa preuve. Elle ne se présente jamais comme « vraie » ou « validée humainement ».

## 6. Limites et suite

- **Périmètre** : français, noms. Les verbes et les adjectifs suivront la même règle, sur les inventaires verbal et
  adjectival du pivot.
- **Seule erreur de la mesure** : « virginité » → *maidenhood* (l'enfance d'une fille). WordNet ne donne à *maidenhood* que
  ce sens, alors qu'Iconclass (31D130) l'emploie pour la virginité. C'est la prémisse du pivot (§ 2.3) prise en défaut.
- **Douteux observés** (12/200) : surtout de la granularité (« montre » → *wristwatch*, « vente » → *sales event*), et
  une catégorie discordante (« uriner », verbe, pour *urination* : le libellé d'Iconclass et WOLF le donnent tous deux).
  La concordance de catégorie entre le terme français et le concept est un principe général candidat pour la 0.2. Comme il
  a été vu sur cet échantillon, il se requalifiera sur un autre.
- **Rappel** : 510 assertions validées, contre 40 604 témoignées. L'attestation est rare, parce que le seul témoin
  indépendant à la fois du Wiktionnaire et de WOLF est l'AAT, qui est petit (Iconclass leur est lié par précaution). Pour l'étendre, il faut d'autres sources
  rédigées dont la lignée est connue, plutôt qu'un assouplissement de la règle.
- **Les jugements sont des jugements de modèle**, à l'aveugle, non validés humainement.

## 7. Reproduction

    swipl --stack-limit=8g outils/k/attester_accord.pl --sortie /home/user/donnees/k/accord_2412_v02 --date 2026-12-24 \
          --k /home/user/donnees/k/iconclass_04_aat202612
    # la mesure du 24/12 (archive accord_2412) : au commit ae113f6, avec --lignees oedipamaas/k/configs/lignees_0_1.pl
    #   --sortie /home/user/donnees/k/accord_2412. Au commit courant, --lignees lignees_0_1 ne la rejoue pas à l'octet :
    #   le filtre des libellés d'Iconclass (coordination, « - HH - ») retient 9 024 libellés bilingues au lieu de 9 831,
    #   et 40 604 assertions témoignées au lieu de 40 605 ; jugements_accord.pl reste identique.

Gardes : une option inconnue est une erreur ; `--sortie` ne peut être ni le K lu, ni un dossier qui contient un `k.pl`, ni
un dossier d'un dépôt git (liens symboliques résolus).

Entrées : le K `k_iconclass_0_4_aat202612` du 19/12 (`k.pl`, SHA-256 `a36ed2f6…7d50b5f`, copie
`/mnt/project-files/donnees_1912/k/iconclass_04_aat202612/`), WordNet 3.0 (`data.noun`), Iconclass (commit `0595358b`).
Toutes les empreintes sont dans `MANIFESTE.pl`. Deux exécutions donnent les mêmes octets (vérifié le 24/12). Durée :
environ 40 s de processeur.
