# Campagne B, lot 1 : revue ciblée (rôle : semantic-auditor, brouillon `/home/user/brouillons/semantic-auditor_lot1_b/`)

Objet : `git -C /home/user/wt-lot1 diff` (v4 : `definitions.pl`, `interpretation.pl`, `fidelite.pl`, une note de doc) contre
`SPEC_LOT1.md` (§ 1 à § 7). Axes jugés : fidélité de la compilation (D2) et fidélité de la représentation du texte (D1b, D-b).
Rien n'a été modifié dans le dépôt, les tests ou les bases : le code et les bases ont été copiés dans le brouillon (`wt/`,
`avant/` = `git archive HEAD`, `base_copie/` = `base_lot1`, `base_avant_copie/` = `base_main_1912`). `LANG=C.utf8`.
Aucun fichier de qualification ouvert.

## 0. Verdict : accepter avec corrections

D2 est une suppression pure, sans exception trouvée. Les changements d'attendu de `ce33` à `ce36` découlent de la
spécification. La limite D-c est acceptable telle qu'elle est déclarée, à condition d'en corriger la liste. Il reste
trois points à traiter avant l'intégration (§ 6) :
- K1 : un défaut de performance de D-b, mesuré et superlinéaire ;
- K2 : D1b peut rendre un code **plus facile** à établir (deux contre-exemples exécutables de faux déclenchement
  nouveau). La spécification ne le dit pas, et l'orchestrateur doit l'acter (§ 4.3, options) ;
- K3 : la liste de la limite déclarée est inexacte.

## 1. Tests rejoués (qui ne sont pas ceux de l'implémenteur)

| contrôle | résultat | fichier |
|---|---|---|
| `test_lot1_noms_spec.pl` (écrit à 18:08, d'après la v3 ; code v4 postérieur), graine 20261220 | **211/211 réussis** (les 3 échecs de la v3, la contiguïté, sont résolus par la v4 ; le test n'a pas été modifié après) | `spec_v4.log` |
| copie modifiée de `test_compilation_fidelite.pl`, code v4, copie de `base_lot1`, UDPipe 1 | 44 échecs, **exactement** les 44 préexistants de `plunit_fidelite_echecs_apres_v4.txt` moins `ce33` à `ce36`, qui passent (statut, raisons, requêtes, T-fin, T-statut) | `fidelite_modifie_v4.log`, `fid_v4_echecs.txt` |
| I-D2-1/2/3 recalculés (`d2_variante_0.tsv` contre `d2_listes_apres.tsv`, 22 278 listes) | 0 ajout, 803 retraits, 0 liste vidée | (commande dans ce rapport, § 2) |
| mutations vivantes `V_A1_oubliee_autre_langue`, `V3_Dc_sans_rang` | équivalence plausible et vérifiée pour A1 : `noms_de_la_personne(['JOACHIM'], ['MARY','MARY'], R)` donne `[]`, une clé apportée deux fois n'est plus un « nom unique » | |

## 2. Point 1 : D2 reste une suppression pure ; les 8 lignes

**Lecture du code.**
- `conditions(individu, …)` : `Ks0 = Ks01 − Ex` (`subtract/3`). `Kc` vient de `mot_cle_nom/5` avec `A = adm`, ce qui
  implique `nom_de_la_personne/3`, le filtre d'avant ; `Kc` est donc inclus dans le `findall` d'avant.
- `autre_langue/3` : on retrouve le filtre d'avant (`noms_de_la_personne/3` sur la même entrée), puis on soustrait.
- D-a, D-c et D-d ne font que réduire `Ex` (protection) ou garder une clé. Aucun chemin n'ajoute de clé.
- `mots_de_kn/2` (v4) ne sert qu'à protéger. `meme_personne/2` et `nom_de_la_personne/3` sont inchangés.

Recalcul indépendant sur les 22 278 listes : 0 ajout, 0 liste vidée. **Conforme.**

**Sûreté.** Retirer des clés renforce Q_s. Cela renforce aussi Q_n, mais INV-NEC (`FONDEMENTS_SEMANTIQUES.md` § 2.8) dit
qu'une nécessaire compilée ne réfute jamais : ce n'est donc pas un risque. `fidelite:cles_propres/3` rétrécit, ce qui
change la détection C14 (clé importée). Le sens est prudent, mais l'effet n'est **pas mesuré** : les deux bases du lot sont
`--sans-registre` (correction K4).

**Les 8 lignes dont le statut change** (`lignes_changees_d2_d1b.tsv` ; requêtes comparées dans les deux bases) :

| ligne | sens | jugement |
|---|---|---|
| `11H(FOURTEEN HOLY HELPERS)` en, fr | partielle → compilee | **fidèle**. Q_s = `nom(['FOURTEEN HOLY HELPERS'])` implique la définition, et T-statut tient. Exécuté : « The Fourteen Holy Helpers. » reste `conditionnel` (statut `compilee`) ; « Saint Barbara. » ne déclenche plus la notation (`commande_avant_apres.txt`). C'est la seule hausse de statut du lot ; elle est justifiée par le critère de C11 lui-même (`t8b` : un individu à une seule clé n'est pas une union). |
| `11H(ALOYSIUS GONZAGA)21` en, fr | compilee → partielle | **non fidèle, mais sûr et signalé**. La personne héritée vient de `11H(ALOYSIUS GONZAGA)2`, dont les deux listes perdent `LOUIS DE GONZAGUE`. Le libellé en, « early life of St. Aloysius Gonzaga », est coupé par UDPipe après « St. » : le premier segment n'a plus de nom, d'où 0 complément contre 1 en fr, et pas de protection D-c. La Q_s fr exige maintenant `nom(v(personne),['ALOYSIUS GONZAGA'])`, qu'un texte français ne donne pas. C'est la limite déclarée (§ 5). |
| `11Q7521` fr | compilee → partielle | sûr. La requête fr (`bénitier`) est inchangée ; la requête en, déjà fausse avant (`WATER FO`), l'est encore (`type(fo)`, `WATER`), et la divergence est maintenant signalée. Rétrogradation prudente et inutile, sans perte. |
| `73A2221` en, fr | compilee → partielle | **perte de représentation, signalée**. « Anna selbdritt » : `selbdritt`, PROPN en minuscule, sort du nom. Il devient `type(selbdritt)`, non lié à ANNA (`non_lie`). La règle 10 interdit de le relier. |
| `94A542` fr | compilee → partielle | sûr. La requête en `GOD TRITON` devient `type(god)` + `nom(TRITON)`, non liés ; la requête fr est inchangée, et la divergence est signalée. |

## 3. Point 2 : les clés retirées (échantillon seedé et revue exhaustive)

Classement des 803 clés retirées (`scripts/classer_retraits.pl`, `retraits_classes.tsv`). La règle qui retire chaque clé
est recalculée sur le premier segment des deux langues :

| règle | en | fr |
|---|---|---|
| R-C | 375 | 290 |
| A4 | 37 | 37 |
| R-K | 32 | 32 |

**Échantillon** : graine 20261220, stratifié par règle et par langue, 64 clés (`scripts/echantillon.py`,
`echantillon_juge.tsv`). Taille des strates : R-C 18 + 18, A4 10 + 10, R-K 4 + 4. Résultat :
- 62 clés sont de vrais compléments ou d'autres personnes ;
- **1 erreur** : `GUI` pour `11H(VITUS)7` fr (« glorification de St Gui » : Gui est Vitus) ;
- **1 cas limite** : `CUMES` pour `11I2(CUMAEAN)`, traduction du nom de la notation.

Proportion d'erreurs, IC 95 % de Clopper-Pearson :
- au sens strict : 1/64 = 1,6 % [0,04 % ; 8,4 %] ;
- en comptant le cas limite : 2/64 = 3,1 % [0,4 % ; 10,8 %].

Les strates A4 (0/20, IC jusqu'à 16,8 %) et R-K (0/8, jusqu'à 36,9 %) n'ont montré aucune erreur. **Une absence
d'erreur observée ne prouve pas l'absence d'erreur.** L'intervalle est d'ailleurs optimiste : les tirages ne sont pas
indépendants, car les 803 retraits ne sont que 41 contextes distincts.

**Revue exhaustive des 41 contextes** (`grappes_rc.tsv` ; R-K : `11H(FOURTEEN HOLY HELPERS)`, `11H(JEROME)122`,
`11HH(HELENA)41`, tous corrects) :

| catégorie | clés retirées | contextes |
|---|---|---|
| erreurs strictes (le nom de la personne elle-même) | **24/803 (3,0 %)** | `SABA` pour SHEBA (16), `LOUIS DE GONZAGUE` (4), `ELIE` pour `11I62(ELIJAH)12` (2), `GUI` pour `11H(VITUS)7` (2) |
| cas limites (traduction d'un Kn toponymique) | 6 | `CUMES`, `ERITHREE`, `SAMOS` (sibylles) |
| erreurs dans les strates A4 et R-K | 0/74 et 0/64 | toutes les erreurs viennent de R-C (24/665 = 3,6 %), à parts égales entre en et fr (12 et 12) |

Corrects (retrait voulu) : AUGUSTINE, CHRIST, MARY, MARTHA, PARIS, ENGLAND, GENEVA, FLORENCE, VERONA, TOLEDO, KILDARE,
CREMONA, CONSTANTINOPLE, FRISIA, GREECE, SELEUCIE, HEAVEN, PROVENCAL, les ordres (A4), et les récits désalignés (CECROPS,
ORION, PANDAREUS, PROTEE). **NOE** (`11I62(NOAH'S SONS)`) est un retrait **correct** : Noé n'est pas ses fils. Le
classement de l'implémentation (« forme du nom ») est inexact. NOAH reste toutefois dans la liste par le génitif anglais,
hors R-C, d'où une asymétrie entre les langues, hors lot.

Contre-exemples exécutables (commande du moteur, avant contre après) :
- « La reine de Saba. » (fr) ne déclenche plus `11I63(SHEBA)` ;
- « La fontaine d'Élie. » ne déclenche plus `11I62(ELIJAH)12` ;
- « La sibylle de Cumes. » ne déclenche plus `11I2(CUMAEAN)`.

Ce sont des pertes de rappel, dans le sens sûr.

## 4. Points 3 et 4

### 4.1 Point 3 : `ce33` à `ce36` : justifiés, ce n'est pas un ajustement à la sortie

- **`ce33` et `ce34`.** La requête de référence `nom(['FOURTEEN HOLY HELPERS'])` vient du tableau du § 1. Le statut
  `compilee, aucun` découle du § 5 et, indépendamment, du critère de C11 (contrôle `t8b`). Les deux attendus d'avant sont
  gardés en commentaire. Le graphe minimal de la revue (Barbara) n'établit plus Q_s : la propriété est préservée.
- **`ce35` et `ce36`.** Seule la requête de référence change (GREECE retiré) ; le statut attendu (`partielle, groupe`)
  est inchangé. J'ai refait la dérivation à la main :
  - « seven wise men **of Greece** » : le mot avant le lien, « men », n'est pas un nom propre ;
  - GREECE n'est ni Kn, ni un mot commun de 4 lettres avec Kn, ni une forme de Kn au sens de D-a ;
  - « les Sept Sages de Grèce » est une suite de noms propres, sans complément ;
  - les nombres de compléments diffèrent (1 contre 0), donc pas de protection D-c.

  Le test d'avant appelait déjà GREECE « le nom faux de la liste ».
- Réserve sur la procédure : la phrase du § 5 sur `ce33` et `ce34` (« partielle → compilee ») a été écrite après
  l'observation du diagnostic. Elle reste dérivable sans la sortie, par C11.

### 4.2 Point 4 : D1b et D-b, perte de nom et fusion

**Fusion : aucune.** I-D1b-1 l'exclut par construction : D-b ne garde que des jetons qui étaient déjà dans le nom. Les
tests (211) et mes 25 textes (`textes_d1b.tsv`, `d1b_avant.tsv`, `d1b_wt.tsv`) le confirment. « Piero della Francesca »,
« Andrea del Sarto », « Pieter de Hooch », « Anthony van Dyck », « Lorenzo di Credi », « Giovanni di Paolo »,
« Jan van Eyck » sont inchangés. « Ercole de' Roberti » et « Lucas Cranach der Ältere » sont améliorés.

**Pertes et fragmentations** (conformes à la lettre de la spécification) :
- « a painting attributed to da Vinci » : `da Vinci` → `Vinci` ;
- « View of the Pont de la Concorde in Paris » : `Pont de la Concorde` → `Pont`, `Concorde` (« la » est hors de
  l'ensemble, comme « Rue de la Vieille Lanterne ») ;
- « president Manuel Ávila Camacho » → trois noms (déjà déclaré).

Les textes tout en minuscules (« saint george and the dragon ») ne donnaient aucun nom avant non plus : UDPipe les
étiquette NOUN, donc pas d'effet.

### 4.3 D1b rend des codes plus faciles à établir (contre-exemples exécutables, `commande_d1b.txt`, `commande_avant_apres.txt`)

I-D1b-1 se présente comme une garantie de sûreté (« aucun nom n'absorbe un jeton de plus »), mais **un nom plus court est
une clé plus générale**. Trois cas observés :
1. « View of the Pont de la Concorde in Paris. » (en) déclenche **`96A5(CONCORDIA)`** (`compilee`, conditionnel, par
   CONCORDE). Faux positif **nouveau**.
2. « Statue of a Roman god. » déclenche **`11H(EUSTACE)`** par ROMAN. Faux positif nouveau : `god` sort du nom, et ROMAN
   est une clé parasite résiduelle de la liste d'EUSTACE (mécanisme M4, hors lot).
3. « People worshipping the devil. » déclenche `11K5` (déclenchement juste). La requête du libellé passe de
   `nom(['DEVIL'])` à `type(devil)`.

Le cas 3 relève d'une classe plus large. D1b change aussi la compilation des libellés lus par l'interpréteur : 400 Q_s
changent (`diff_requetes_d1b.tsv`), dont 11 restent `compilee` :
- `nom` devient `type` pour DEVIL, YOUTH, ANGEL, OBJECTS, GARDEN, CAPTAIN et GOVERNOR ;
- des `distincts` disparaissent : `11F266`, `11H(BERNARD)511`, `71F243`, `71Z25`. C'est un affaiblissement formel. Il
  est fidèle pour `71F243`, où Jephté **est** le capitaine, et sans portée pratique ailleurs.

La spécification § 2 ne parle que du texte ; cet effet sur la compilation n'y est pas écrit. **À décider** (§ 6, K2).

## 5. Point 5 : la limite D-c (nombres de compléments différents)

**Acceptable comme limite déclarée ; non bloquante.** Les raisons :
- Le sens est sûr : Q_s est plus forte, et la seule ligne dont le statut change devient `partielle`.
- L'étendue est faible : 24 clés retirées à tort, plus 6 cas limites, sur 7 notations de base.
- Les nombres diffèrent dans **presque tous** les retraits (`comptes_rc.tsv` : 707 des 739 retraits R-C et A4). Le cas type est « the father
  of Mary » face à « Joachim ». Protéger quand les nombres diffèrent annulerait R-C. Protéger seulement quand l'autre
  langue n'a aucun complément rendrait SABA, ELIE, GUI, GONZAGUE et les sibylles, mais remettrait CECROPS, ORION,
  PANDAREUS, PROTEE, NOE, HEAVEN et PROVENCAL : le bilan n'est pas meilleur.

**Mais la déclaration du § 7 est inexacte** :
- NOE est un retrait correct (voir § 3) ;
- elle omet `GUI` (`11H(VITUS)7`) et les trois sibylles ;
- elle ne dit pas que deux des cas (GONZAGUE, GUI) viennent de la lecture de « St. » dans les libellés anglais : le
  segment est coupé, ou « St . » donne un jeton séparé.

Option pour un lot ultérieur, sans règle ad hoc : protéger une clé de complément qui figure dans la liste (déjà filtrée)
de la notation de base de la même personne. `11H(VITUS)` garde GUI, `11I62(ELIJAH)` garde ELIE, `11H(ALOYSIUS GONZAGA)`
garde LOUIS DE GONZAGUE. Cela rendrait 3 contextes sur 7 et rétablirait la ligne 21 ; SABA et les sibylles resteraient.

## 6. Corrections demandées et décisions à prendre

| id | nature | objet | bloquant pour l'intégration |
|---|---|---|---|
| K1 | correction de code (sans changement de sens) | `particule_interne/2` recalcule `particules_gardees/3` (stabilisation sur toute la phrase) à chaque appel de `mot_du_nom/2`. Le coût est superlinéaire. Mesure (`lire_noms.pl`, base chargée en environ 8 s), même texte répété, une phrase : 100 car. 8,2 → 9,5 s ; 515 car. 8,2 → **21,1 s** ; 1 015 car. 9,5 → **118 s** (noms identiques). Risque d'interruption par le délai. Mémoriser l'ensemble par phrase (calculé une fois). | oui |
| K2 | décision de l'orchestrateur | D1b peut rendre un code plus facile à établir (§ 4.3). Options : (a) accepter, et faire compter par la mesure § 3 les codes gagnés par un fragment de nom d'avant ; (b) D1b ne fait que **rogner les bords** d'un nom, sans jamais le scinder (un nom d'avant donne au plus un nom d'un seul tenant) : « angel Raphael » est corrigé, « Pont de la Concorde » est gardé ; (c) admettre l'article après une particule (« de la », « de l' ») dans D-b. Dans tous les cas, écrire dans la spécification l'effet de D1b sur la compilation des libellés (400 requêtes, `distincts` retirés). | oui pour l'écrit ; le choix entre (a), (b) et (c) peut suivre la mesure § 3 |
| K3 | documentation | Corriger la liste de la limite du § 7 (GUI, sibylles, NOE) et sa cause (« St. »). | non |
| K4 | mesure | Effet de `cles_propres/3` sur C14 avec registre : les bases sont `--sans-registre`. Le mesurer sur une base avec registre, ou écrire que la base de production n'est pas couverte. | non (sens prudent) |
| K5 | test | Ajouter un test de non-régression : « Pont de la Concorde » (fragmentation) et un temps de lecture borné sur un texte long à particules. | non |

La mesure § 3 (4 000 textes, banc v3) reste à faire : sans elle, le gain et la perte de D1b sur des textes réels ne sont
pas établis.

## 7. Fichiers (brouillon `/home/user/brouillons/semantic-auditor_lot1_b/`)

- Scripts : `scripts/classer_retraits.pl`, `scripts/echantillon.py`, `scripts/sonde_dc.pl`, `scripts/comptes.pl`,
  `scripts/diff_d1b.pl`, `scripts/cmd.sh`.
- Classement et échantillon : `retraits_classes.tsv`, `grappes_rc.tsv`, `comptes_rc.tsv`, `echantillon.tsv`,
  `echantillon_juge.tsv`.
- Effets de D1b : `diff_requetes_d1b.tsv`, `d1b_avant.tsv`, `d1b_wt.tsv`.
- Exécutions de la commande et tests : `commande_avant_apres.txt`, `commande_d1b.txt`, `spec_v4.log`,
  `fidelite_modifie_v4.log`.

La base d'avant a été lue avec `OEDIPAMAAS_INDEX_PERIME=accepter` : elle est périmée seulement pour `oedipamaas.pl` et
`protocole.pl`, pas pour `definitions.pl` ni `interpretation.pl`.
