# Campagne B, lot 1 : implémentation de D2 et D1b (rôle : prolog-engineer, brouillon `/home/user/brouillons/prolog-engineer_lot1_b/`)

Spécification suivie : `SPEC_LOT1.md` (même dossier). Dépôt de travail : `/home/user/wt-lot1` (détaché sur `ec1dec2b`, **non commité**).
Sorties détaillées : `lot1/sorties/` ; scripts de contrôle : `lot1/controles/` ; bases : `lot1/base_lot1/` (D2 + D1b, celle demandée) et
`lot1/base_lot1_d2seul/` (D2 seul, ajoutée pour séparer les effets) ; empreintes : `BASE_LOT1_EMPREINTES_pl_json.sha256`, `BASE_LOT1_EMPREINTES_qlf.sha256` ;
journaux de construction : `construction_base_lot1.log`, `construction_base_lot1_d2seul.log`.

## 0. Points à décider (escalade, § 4 de la spécification)

1. **D1b littéral : des noms à particule en minuscule et des têtes en minuscule sont cassés.** UDPipe étiquette PROPN en minuscule les particules
   (`da`, `de`, `van`, `von`, `di`, `der`…) et certaines têtes (`president`). La règle 7 appliquée à la lettre les exclut du nom, et la grappe, qui
   exige que tout mot entre un membre et sa tête soit mot du nom, titre ou DET/ADP, se rompt : « Leonardo da Vinci » donne `Leonardo` + `Vinci`,
   « Vincent van Gogh » `Vincent` + `Gogh`, « Gérard de Nerval » `Gérard` + `Nerval`, « Taller de Gráfica » `Taller` + `Gráfica`, et « president Manuel
   Ávila Camacho » (tête `president`, en minuscule, de trois mots à capitale reliés en `flat`) devient trois noms. La règle 8 (« les mots de liaison
   gardent leur rôle ») ne les protège pas : elle ne vise que ce que la grappe admet déjà (DET/ADP par l'étiquette). I-D1b-1 tient (0 violation) ; mais
   ce sont des régressions de lecture (voir § 3). Deux sorties : (a) étendre la règle 8 à des particules en minuscule étiquetées PROPN : un diff
   prêt à l'emploi est dans `ALTERNATIVE_D1b_particules.diff` (ensemble : of, the, de, du, des, d', d’, von, van, da, di ; il ne règle ni `der`/`del`/
   `della`, ni « la » de « Rue de la Vieille Lanterne », ni la tête en minuscule) ; (b) ne pas traiter la tête en minuscule : cela demande une règle
   d'interprétation nouvelle (grappe dont la tête est en minuscule), interdite dans ce lot (règle 10). **Choix de l'ensemble de particules et sort de la tête : décision de l'orchestrateur.**
   Je n'ai pas appliqué (a) : le dépôt contient la lecture littérale ; la base `base_lot1/` est construite avec elle (si (a) est retenu, il faut reconstruire
   `definitions_index` puis `requetes_index`, 30 min).
2. **Tests existants cassés par D2 (non modifiés)** : `tests/plunit/test_compilation_fidelite.pl`, avec la base `base_lot1/` (UDPipe 1, sans registre) :
   5 échecs de plus que sur le dépôt de départ avec la base de départ (44 échecs avant, 49 après ; les 44 d'avant sont préexistants, base UDPipe 1) :
   `ce33`, `ce34` (`11H(FOURTEEN HOLY HELPERS)` en/fr : statut attendu `partielle`, obtenu `compilee`, voulu par R-K), `ce35`, `ce36` (`98B(SEVEN SAGES)` en/fr : la
   suffisante perd `GREECE`, que le test appelle lui-même « le nom faux de la liste »), `c10_98B_NERO_52_en_tierce_entite_et_apposition` (la suffisante perd
   `NERON` : voir point 3). Ces tests figent l'index d'avant la correction (golden). À réviser par la personne qui écrit les tests, pas par moi.
3. **R-C retire des formes du nom de la personne elle-même.** L'exception de la règle 2 (clé de la notation ou mot de 4 lettres commun, par égalité de mot)
   ne couvre pas les formes françaises ou fléchies : `98B(NERO)` fr « (histoire de Néron, empereur romain » perd `NERON` (« histoire de » + Néron : complément d'un nom
   commun) ; de même `HOMERE` (HOMER), `AUGUSTE` (AUGUSTUS), `ALCIBIADE`, `FULVIE`, `CLAUDE`, `ARCHIMEDE`… Un décompte grossier (clé retirée et clé de la notation de même préfixe de
   4 lettres) donne 277 clés sur 1 040, dont une part de coïncidences ; la liste est dans `sorties/retraits_listes_recit.tsv` (récits) et se refait avec
   `controles/retraits_recit.pl`. Conséquence mesurée : une partie des 11 lignes passées de `compilee` à `partielle` (`collision_de_soeurs`
   sur `98B(AUGUSTUS)4`…). C'est ce que la spécification demande et que le diagnostic a mesuré (V4/V6) ; je le signale comme risque de rappel, sans l'avoir changé.
4. **R-K, « dans une langue » : lu langue par langue.** Pour chaque langue des mots clés (en, fr), si les noms de tête de ses mots clés `Nom (St)` désignent deux personnes
   distinctes, aucun mot clé de cette langue n'est ajouté ; ceux de l'autre langue le restent. La variante V6 du diagnostic ne testait que les mots clés anglais. Seul écart
   (`sorties/ecart_avec_v6_diagnostic.diff`) : `11H(JOSEPH OF ARIMATHAEA)` en/fr perd `GRAAL` (mot clé fr « Graal (Saint) » à côté de « Joseph d'Arimathie (St) »), d'où 1 040
   clés retirées et 944 listes changées au lieu de 1 038 et 942. Aucun statut de requête n'en dépend (les 13 lignes sont celles du diagnostic).
5. **`fidelite:cles_propres/3` (hors périmètre, non modifié)** reproduit la lecture de `conditions/7` sans `autre_langue/3` : il ne connaît pas R-C ni R-K. Effet : son ensemble de clés propres
   est un sur-ensemble, la détection des clés importées (C14/S1) est un peu moins sensible. Sans effet sur les bases construites ici (`--sans-registre`). Noté dans
   `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`. Une correction propre : lui faire appeler `definitions:sans_complements_de_relation/4` et `mots_cles_de_la_personne/3`.
6. **I-D2-4 et « ce qui hérite ».** Les 178 listes de type `recit` changent aussi (la clause `recit` appelle `conditions(individu, …)`), et 397 définitions d'autres types (1 attribut, 16 classe, 380 scène)
   changent par héritage de la liste de la personne (`heritage/4`) et par elle seule : vérifié, voir § 2.

## 1. Ce qui est changé

Fichiers : `oedipamaas/socle/definitions.pl`, `oedipamaas/socle/interpretation.pl`, `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md` (une note, § « Clé importée »). Ni noyau, ni K, ni `normaliser_nom/2`, ni test, ni oracle.

`definitions.pl` (D2) :
- `:421-425` commentaire et clause `conditions(individu, …)` : la liste de noms de la langue passe par `sans_complements_de_relation/4` (R-C, après `noms_de_la_personne/3`), les mots clés par `mots_cles_de_la_personne/3` (R-K), l'autre langue par `autre_langue/3`.
- `:496-520` R-C : `sans_complements_de_relation(Kn, Ws, Ks0, Ks)` (suppression pure ; rien si `Kn == []`, règle 4), `complements_de_relation/3` (clés des noms propres, avec leur suite, dont le mot précédent est un lien de l'ensemble {of, de, du, des, d', d’, von, van, da, di} et dont le mot d'avant n'est pas un nom propre ; hors clé de la notation et hors `meme_personne/2`), `complement_de_relation/1`.
- `:522-539` R-K : `mots_cles_de_la_personne/3` (par langue de mot clé), `noms_des_mots_cles/4` (le filtre d'avant, inchangé), `nomme_plusieurs_personnes/2` (deux clés qui ne partagent aucun mot de 4 lettres, par `meme_personne/2` dans les deux sens), `paire/1` (nom « A & B » : exception, règle 6).
- `:590` `autre_langue/3` : même signature, rend désormais les noms de l'autre langue déjà filtrés (`noms_de_la_personne/3` puis R-C) ; plus d'appel de filtre dans `conditions/7`. Pas de `b_setval` ni de variable d'environnement.

`interpretation.pl` (D1b) : `:168-182` `mot_du_nom/2` : un jeton PROPN est un mot du nom seulement si `capitale/1` (déjà définie) ; `capitale_liee_a_un_titre/2` inchangée. Le commentaire parle de « mots de liaison … gardent leur rôle » : c'est vrai des DET/ADP, pas des particules PROPN (point 0.1).
Aucune règle d'interprétation ajoutée (règle 10) : un jeton PROPN en minuscule exclu devient, de fait, une entité-type (« angel » : `entite(e_1_2, angel, …)`), comme un nom commun à cette place, sans lien avec le nom voisin.

Remarque de procédure : l'empreinte de code d'une base couvre ces fichiers, commentaires compris ; toute modification de `definitions.pl` ou `interpretation.pl` rend `base_lot1/` périmée (`reconstruire_chaine.pl --controle`).

## 2. Contrôles D2 (comparaison avec la base `main`, 22 278 listes ; `sorties/controles_d2_invariants.txt`)

Méthode : `d2_variantes.pl` (diagnostic) lancé sur `base_main_1912` avec `OEDIPAMAAS_DEPOT=/home/user/wt-lot1` (appelle `definitions:conditions/7`), comparé à `d2_variante_0.tsv` (= `main`) par `controles/invariants_d2.pl`.

| contrôle | résultat |
|---|---|
| I-D2-1 liste après ⊆ liste avant | 0 liste avec ajout sur 22 278 |
| I-D2-2 clé de la notation conservée | 0 perdue |
| I-D2-3 liste non vide devenue vide | 0 |
| I-D2-4 (index recompilé D2 seul, `controles/i_d2_4.pl`) | 944 listes de type individu (766) ou récit (178) ; les 397 définitions d'autres types qui changent (attribut 1, classe 16, scène 380) ne changent que par des listes `nom([…])` réduites (héritage) : 0 autre différence |
| clés retirées / listes changées / notations | 1 040 (en 562, fr 478) / 944 / 515 ; 446 listes passent de plusieurs clés à une ; listes à 5 clés ou plus : 36 → 30 |
| écart avec V6 du diagnostic (1 038 / 942 / 514) | `GRAAL` de `11H(JOSEPH OF ARIMATHAEA)` (point 0.4) ; sinon identique octet pour octet (`d2_variante_6.tsv`) |

Exemples de la spécification : tous conformes. `11H(JOSEPH)` en/fr `JOSEPH | JOSEPH DE NAZARETH` ; `11H(JOACHIM)` `JOACHIM` ; `11H(DENIS)` en `DENIS | DIONYSIUS`, fr `DENIS` ;
`11H(FOURTEEN HOLY HELPERS)` en/fr `FOURTEEN HOLY HELPERS` seul ; `11H(COSMAS & DAMIAN)` en/fr inchangée (5 clés). Détail dans le fichier de contrôle.

## 3. Contrôles D1b

- Exemples (`lire_noms.pl`, base `main`) : « The angel Raphael and Tobias. » : `angel Raphael` → `Raphael` (clé RAPHAEL), `Tobias` ; « Saint Jean-Baptiste dans le désert. » : `Jean-Baptiste` inchangé ; « Joseph of Arimathea takes down the body of Christ. » : `Joseph`, `Arimathea`, `Christ` inchangés. Conformes.
- I-D1b-1 (`controles/invariant_d1b.pl`) sur 160 textes du corpus (80 en, 80 fr, tirés avec la graine 1912, tronqués à 700 caractères ; `sorties/textes_corpus_160.tsv`) : 751 noms avant, 753 après, **0 nom dont les jetons ne soient inclus dans un nom d'avant**. Mais 17 noms d'avant disparaissent et 19 apparaissent (`sorties/controles_d1b_corpus160_litteral.txt`) : les régressions du point 0.1 (`Leonardo da Vinci`, `Gérard de Nerval`, `Taller de Gráfica`, `Prince de`, `president Manuel Ávila Camacho` en trois noms) à côté de gains attendus (`god Apollo`, `river Jordan`, `angel Raphael`, `Roman god` → `Roman`…). Avec la variante particules (hors dépôt) : 751 → 748 noms, les noms à particule sont conservés, restent la tête en minuscule et « la » (`sorties/controles_d1b_corpus160_alternative_particules.txt`).
- Ce n'est pas la mesure § 3 de la spécification (tâche distincte) : 160 textes ne mesurent pas les effets, ils vérifient l'invariant et révèlent le défaut du point 0.1.

## 4. Base reconstruite et lignes de requêtes

Commande (comme `construire_base_main_1912.sh`, à partir de la copie de `base_main_1912` ; `libelles_lus.pl` n'a pas à être refait : même empreinte `76153c67…`, le contrôle ne le déclare pas périmé) :
`swipl outils/base/reconstruire_chaine.pl BASE --depuis=definitions_index --udpipe --sans-registre` (UDPipe 1, sans registre C14, comme la base `main` du diagnostic). Durées : definitions_index ≈ 13 min, requetes_index ≈ 9 min (machine chargée). « chaîne reconstruite et acceptée par le contrôle ».
Empreintes `definitions_index.pl` `6b9427639bb2…`, `requetes_index.pl` `16b45e63572d…` (avant : `e991e440…`, `66f378d5…`). Les fichiers de `base_main_1912` ont été revérifiés intacts.

| état | lignes (81 394) dont le statut change | transitions |
|---|---|---|
| D2 seul (`base_lot1_d2seul/`) | **13** | compilee → partielle 11 ; partielle → compilee 2 (`11H(FOURTEEN HOLY HELPERS)` en/fr) : exactement les lignes du diagnostic (V6) |
| D2 + D1b (`base_lot1/`) | **19** | compilee → partielle 17 ; partielle → compilee 2 |

Les 6 lignes en plus viennent de D1b (lecture des libellés par le lecteur de scènes) : `11H(VINCENT DE PAUL)11` en/fr, `11Q7521` fr (libellé « Holy Water font » mal étiqueté par UDPipe : `fo` PROPN en minuscule n'est plus dans le nom), `73A2221` en/fr, `94A542` fr ; elles passent à `partielle` par `divergence_des_langues` (la lecture anglaise et la française ne se rejoignent plus). Liste : `sorties/lignes_changees_d2_d1b.tsv`, `sorties/lignes_changees_d2seul.tsv`.
Ni le seuil de 100 lignes (§ 4) ni un cas du tableau ne sont dépassés. Définitions : 1 592 lignes `definition/3` changent avec D2 + D1b : 944 individu/récit, 17 attribut/classe (héritage D2), 631 scène (dont 380 par héritage D2 ; 254 en plus pour D1b, 3 en commun).

## 5. Tests existants

Le dépôt de départ (copie du worktree avant modification) et le dépôt modifié ont été passés dans les mêmes conditions.
- `OEDIPAMAAS_K_SAUTER=1 python -m pytest -q` (commande du job `tests` de la CI ; SWI-Prolog 11.0.3, pas 11.0.0 de la CI) : **avant 9 échecs, 809 réussis, 98 sautés, 61 erreurs ; après les mêmes** (même liste, `sorties/pytest_echecs_*.txt`) : échecs préexistants dans cet environnement (`test_commande_noyau.py` sans base ni UDPipe ; `test_lot3_detecteurs_spec`, `test_protocole`, `test_usages`, `test_usages_spec`). Un échec supplémentaire (`test_noyau_04_mutualisations`, signal -15) vient d'un `pkill` de ma part pendant la course ; relancé seul : 8 réussis.
- plunit avec UDPipe 1 et la base (`OEDIPAMAAS_BASE`, copies jetables) sur 11 fichiers (`test_analyse_corrigee`, `test_anteriorite[_spec]`, `test_surete_lecteur`, `test_paires`, `test_conllu`, `test_bout_en_bout`, `test_compilation_fidelite`, `test_d0_titre`, `test_usages`, `test_protocole`) : tous inchangés sauf `test_compilation_fidelite` (5 échecs de plus : point 0.2 ; `sorties/plunit_fidelite_echecs_*.txt`). (`test_usages` et `test_protocole` échouent avec la base de départ, périmée pour le code actuel de `oedipamaas.pl`/`protocole.pl`, et passent avec la base reconstruite.)
- Les autres fichiers plunit qui lisent la base n'ont pas été passés : non exécutés = non couverts.

## 6. Non couvert

- La mesure § 3 (4 000 textes, banc v3) : tâche distincte.
- Cas d'une clé qui est à la fois complément et nom ailleurs dans le segment : R-C la retire (comme le prototype) ; non mesuré.
- R-K sans nom de notation (`Kn == []`) : appliqué (la règle 5 ne l'excepte pas) ; aucune liste n'est devenue vide, mesuré.
- Particules PROPN en minuscule et têtes en minuscule : point 0.1.

---

# v2 : mise en conformité avec l'amendement (§ 5 de `SPEC_LOT1.md` : A1 à A5, D-a, D-b)

Rôle : prolog-engineer, brouillon `/home/user/brouillons/prolog-engineer_lot1_b/`. Dépôt `/home/user/wt-lot1` (toujours détaché sur `ec1dec2b`, non commité). Ce qui précède (v1) est gardé tel quel ; les sorties v1 écrasées sont archivées dans `lot1/v1_archives/` (empreintes, journaux de construction, lignes changées, contrôles D2 et D1b, listes d'après, retraits des récits). Aucun test, aucun oracle modifié.

## v2.1 Ce qui est changé (par rapport à la v1)

`oedipamaas/socle/definitions.pl`
- **A1** : `sans_complements_de_relation/5` (le /4 l'appelle avec `Pro = []`) : R-C ne retire que les clés apportées par le premier segment ; dans `autre_langue/3`, les clés des variantes de l'autre langue sont protégées (en v1, le retrait s'appliquait aussi à elles). Pour la langue elle-même, la soustraction ne portait déjà que sur le premier segment (variantes, nom de la notation et mots clés sont ajoutés après).
- **A2** : `nomme_plusieurs_personnes/2` exige `Kn = [_]` : sans nom de notation, R-K ne s'applique pas (une liste ne peut pas devenir vide).
- **A3** : inchangé dans le code, qui compte les mots clés de la forme « Nom (rôle) » admis (`noms_des_mots_cles/4`). Mesure (`controles/a3_mesure.pl`, `sorties/a3_mesure.tsv`, 13 072 notations d'individu à nom) : lecture « admis », lecture « rôle St seul » : mêmes décisions sur toute la base (50 lignes notation-langue où R-K joue, aucune où elles diffèrent) ; la lecture « tout mot clé Nom (rôle) » (y compris « Franciscans (order) ») déciderait à tort pour 42 lignes de plus.
- **A4** : `complement_de_relation/1` accepte un article (the, le, la, les, l', l’) entre le lien et le nom propre ; le mot qui précède le lien décide toujours.
- **A5** : inchangé (R-K langue par langue, `mots_cles_de_la_personne/3`).
- **D-a** : `forme_du_nom/2` (nouvelle exception de la règle 2) : le premier mot de K et celui de Kn ont un préfixe commun d'au moins 4 lettres qui couvre au moins la longueur du plus court moins 2. Ne fait que garder.

`oedipamaas/socle/interpretation.pl` (D-b, et commentaire de `mot_du_nom/2` corrigé : il ne dit plus que les particules « gardent leur rôle » par la règle 8 pour les PROPN en minuscule) : un jeton PROPN en minuscule de l'ensemble {of, de, du, des, d', d’, von, van, da, di, del, della, der} est un mot du nom s'il est entre deux mots du nom (`particule_interne/2`, `voisin_de_nom/4` : de proche en proche par-dessus d'autres particules, le premier jeton non particule doit être un mot du nom à capitale, un titre n'en est pas un). Les élisions (d', d’) restent exclues comme avant par `elision/1` : elles n'étaient pas dans le nom avant le lot, les y mettre violerait I-D1b-1 ; l'ensemble les cite donc sans effet. « the » est sorti de l'ensemble de la variante v1 (la spécification v2 ne le cite pas).

`oedipamaas/socle/fidelite.pl` : `cles_propres/3` appelle maintenant `definitions:sans_complements_de_relation/4` (R-C) et `noms_des_mots_cles/4` + `nomme_plusieurs_personnes/2` (R-K) : un simple appel aux nouveaux prédicats, fait. Il ne couvre toujours pas `autre_langue/3` (voulu : propres à la langue). `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md` : la note « écart connu » de la v1 est remplacée par une note d'alignement. Le point 5 du § 0 (v1) est donc résolu.

## v2.2 Contrôles D2 (`sorties/controles_d2_invariants.txt`, `sorties/d2_listes_apres.tsv`)

22 278 listes : **I-D2-1 0 ajout ; I-D2-2 0 clé de la notation perdue ; I-D2-3 0 liste vidée** (et par construction, A2) ; I-D2-4 : listes changées de type individu (767) et récit (30) seulement ; `controles/i_d2_4.pl` sur l'index recompilé D2 seul : 394 définitions d'autres types changent (attribut, classe, scène), toutes par des listes `nom([…])` réduites, 0 autre différence.
Comptes : 867 clés retirées (en 476, fr 391), 797 listes changées, 441 notations ; v1 : 1 040 / 944 / 515. Entre v1 et v2 : 173 retraits en moins (D-a : 44 clés distinctes, NERON, SPARTA/SPARTE, ORION et PANDAREUS de « X'S DAUGHTERS », DION, HASDRUBAL, SESTOS, THEMISTOCLE, AUGUSTIN, AMBROISE… ; `GRAAL` de `11H(JOSEPH OF ARIMATHAEA)` reste retiré, écart A5 accepté) et 76 en plus (A4 : JESUIT ORDER, MERCEDARIANS, PRAEMONSTRATENSIANS, PROVENCAL, HORACES : « the founder of the Jesuit Order »). Récits : 178 listes changées en v1, 30 en v2 (`sorties/retraits_listes_recit.tsv` : CECROPS pour CANACE, ORION pour NIOBE, PANDAREUS pour OCYROE, PROTEE pour PHYLLIS et PROETUS' DAUGHTERS : les retraits « voulus »).
Exemples du tableau : conformes. `11H(JOSEPH)` en/fr `JOSEPH | JOSEPH DE NAZARETH` ; `11H(JOACHIM)` `JOACHIM` ; `11H(DENIS)` en `DENIS | DIONYSIUS`, fr `DENIS` ; `11H(FOURTEEN HOLY HELPERS)` en/fr `FOURTEEN HOLY HELPERS` seul ; `11H(COSMAS & DAMIAN)` en/fr inchangée ; `98B(NERO)` fr garde `NERON`.

## v2.3 Contrôles D1b

- Textes : « The angel Raphael and Tobias. » → `Raphael`, `Tobias` (avant : `angel Raphael`) ; « Leonardo da Vinci painted the portrait. » : `Leonardo da Vinci` (inchangé) ; « Vincent van Gogh », « Rembrandt van Rijn », « Ludwig van Beethoven », « John of the Cross » : inchangés ; « Gérard de Nerval » : `Gérard` et `Nerval` **avant déjà** (UDPipe 1 étiquette « de » en ADP dans ce contexte : sans lien avec D-b, inchangé) ; « Heinrich der Löwe » : `Löwe` seul avant et après (idem, même cause) ; D1b change aussi `god Apollo` → `Apollo`, `river Jordan` → `Jordan` (`sorties/d1b_textes_particuliers_*.tsv`).
- I-D1b-1 sur les 160 textes du corpus (graine 1912) : 751 noms avant, 748 après, **0 violation**. 14 noms d'avant disparaissent, 11 apparaissent (`sorties/controles_d1b_corpus160_v2.txt`) : v1 en avait 17 et 19 ; les noms à particule ne sont plus cassés. Restent : `president Manuel Ávila Camacho` (tête en minuscule, hors lot) → `Manuel`, `Ávila`, `Camacho` ; `Rue de la Vieille Lanterne` → `Rue`, `Vieille`, `Lanterne` (« la » n'est pas dans l'ensemble) ; `Prince de` → `Prince` (la particule finale ne reste pas, voulu) ; `Greek amphora`, `Christian soldier`, `Roman god` → `Greek`, `Christian`, `Roman` (gains attendus de D1b).

## v2.4 Base reconstruite, lignes de requêtes

`swipl outils/base/reconstruire_chaine.pl BASE --depuis=definitions_index --udpipe --sans-registre` (même commande que la v1 ; chaîne « acceptée par le contrôle », `--controle` : à jour). `base_lot1/` (D2 + D1b) : `definitions_index.pl` `9f069a5f1459…`, `requetes_index.pl` `3c8b791d5638…` ; `base_lot1_d2seul/` : `09a358a030ae…`, `e8f918259cac…` ; empreintes `BASE_LOT1_EMPREINTES_{pl_json,qlf}.sha256`, journaux `construction_base_lot1*.log`.

| état | lignes (81 394) dont le statut change | détail |
|---|---|---|
| D2 seul | **5** (v1 : 13) | compilee → partielle 3 (`11H(ALOYSIUS GONZAGA)21` en/fr, `96C(AENEAS)2` en) ; partielle → compilee 2 (`11H(FOURTEEN HOLY HELPERS)` en/fr) |
| D2 + D1b | **9** (v1 : 19) | les 5 précédentes + `11Q7521` fr, `73A2221` en/fr, `94A542` fr (D1b : `divergence_des_langues`) ; les `11H(VINCENT DE PAUL)11` de la v1 ne changent plus |

Liste : `sorties/lignes_changees_d2seul.tsv`, `sorties/lignes_changees_d2_d1b.tsv`. Les 8 lignes `compilee → partielle` du diagnostic (V6) qui passaient par NERON, AUGUSTE etc. sont rétablies par D-a. Seuil de 100 lignes : loin. Tous les cas du tableau tiennent.

## v2.5 Tests

- **pytest** (`OEDIPAMAAS_K_SAUTER=1 python -m pytest -q`) : 9 échecs, 809 réussis, 98 sautés, 61 erreurs : **identique** à l'état de départ (même liste ; `sorties/pytest_v2.log`, `sorties/pytest_echecs_apres_v2.txt`).
- **plunit** (UDPipe 1, base `base_lot1` ; 11 fichiers) : tous inchangés par rapport au dépôt de départ (relancé dans la même séance) sauf `test_compilation_fidelite` : 44 échecs au départ (préexistants, base UDPipe 1), **48** après, soit **4 de plus : `ce33`, `ce34`, `ce35`, `ce36`** (`apres_revue` ; R-K pour 33 et 34, SEVEN SAGES / GREECE pour 35 et 36). **`c10_98B_NERO_52_en_tierce_entite_et_apposition` repasse** (D-a), non modifié. `test_usages` et `test_protocole` passent avec la base reconstruite (échec du départ lié à sa base périmée). Fichiers : `sorties/plunit_fidelite_echecs_{avant_v2run,apres_v2}.txt`, `sorties/plunit_udpipe_wt_test_compilation_fidelite_v2.log`.

## v2.6 Non couvert, doutes

- Une clé complément dans le premier segment mais aussi nom ailleurs dans ce même segment : retirée (A1 ne cite pas cette source) ; non mesuré.
- D-b : tête en minuscule (« president … ») et « la/le » dans un nom (« Rue de la Vieille Lanterne ») non traités ; les particules `d'`/`d’` de l'ensemble sont sans effet (élision exclue).
- Mesure § 3 (4 000 textes, banc v3) : tâche distincte, pas faite. Les deux bases du lot sont `--sans-registre` (comme la base `main` du diagnostic).

---

# v3 : mise en conformité avec l'amendement (§ 6 de `SPEC_LOT1.md` : D-c, D-d, A3 précisé, D-b précisé et corrigé)

Rôle : prolog-engineer (modèle Sonnet 5.5), brouillon `/home/user/brouillons/prolog-engineer_lot1_b/v3/`. Dépôt `/home/user/wt-lot1` (détaché sur `ec1dec2b`, non commité). v1 et v2 gardées plus haut ; sorties v2 écrasées archivées dans `lot1/v2_archives/` (empreintes, journaux de construction, listes d'après, lignes changées, contrôles D1b et fidélité, retraits des récits, pytest). Aucun test, aucun oracle modifié. Prérequis : `LANG=C.utf8 LC_ALL=C.utf8`.

## v3.1 Ce qui est changé

`oedipamaas/socle/definitions.pl`
- **D-c** : `sans_complements_de_relation/7` (N, L, Kn, Ws, Pro, Ks0, Ks) lit le premier segment de l'autre langue (`segment_du_libelle/3`, `autre_de/2`) ; `complements_de_relation/4` compare les nombres de compléments de règle 1 (`complements_de_rang/2`, dans l'ordre des rangs). Même nombre : le complément de rang i est protégé s'il l'est lui-même (règle 2 : Kn, mot commun de 4 lettres, D-a : `protege/2`) ou si celui de rang i de l'autre langue l'est (`protege_par/4`). Nombres différents : `protege_seul/3` (comme la v2). Appelé pour la langue elle-même (`conditions/7`) et pour l'autre langue (`autre_langue/3`, avec la langue du segment lu). Les /4 et /5 de la v2 sont gardés (sans D-c). Une clé qui apparaît à deux rangs, protégée à l'un, est gardée (direction prudente ; la spécification ne le dit pas).
- **D-d et A3 précisé** : `mots_cles_de_la_langue/4` (une langue) appelle `noms_des_mots_cles/3` (sur la liste des mots clés, testable sans base) : `mot_cle_nom/5` marque chaque mot clé « Nom (rôle) » `saint` (rôle « (St) », « (St.) », « (Ste) », « (Sts) », « (Stes) », « (Saint) »… : `titre_de_saint/1`) et `adm` (admis comme nom de la personne par `nom_de_la_personne/3`, inchangé). Seuls les mots clés `saint`, hors formes de Kn (`forme_du_nom/2`, D-a), comptent pour `nomme_plusieurs_personnes/2` ; si R-K joue, sont retirés les mots clés `saint` qui ne sont pas une forme de Kn ; les autres rôles (« Ivo Luke (order) », « X (King) ») sont ajoutés comme avant le lot. La v2 comptait tous les mots clés admis.
- Le prédicat `noms_des_mots_cles/4` de la v2 disparaît (remplacé).

`oedipamaas/socle/interpretation.pl` (D-b précisé et corrigé) : `particule_interne/2` lit la grappe : composante de la particule (`composante/4`, `lien_de_membres/4`) pour les liens `flat` et `compound` entre membres possibles (mots du nom à capitale, titres, particules nues), d'un seul tenant (mots de liaison DET/ADP `det`/`case` admis entre eux) ; la particule est gardée si la composante contient un mot du nom à capitale avant et un après. Un voisin linéaire d'une autre grappe ne compte plus. `d'` et `d’` sortent de `particule_de_nom/1` (ensemble : of, de, du, des, von, van, da, di, del, della, der). Résolution de C2 (revue).

`oedipamaas/socle/fidelite.pl` : `cles_propres/3` appelle `sans_complements_de_relation/7` et `mots_cles_de_la_langue/4` (même lecture que `conditions/7`). Doc : note mise à jour.

## v3.2 Contrôles D2 (`sorties/controles_d2_invariants.txt`, `sorties/d2_listes_apres.tsv`)

22 278 listes ; **I-D2-1 : 0 ajout ; I-D2-2 : 0 clé de la notation perdue ; I-D2-3 : 0 liste vidée** (par construction aussi, A2) ; **I-D2-4** (`controles_i_d2_4.txt`, index recompilé D2 seul) : types changés individu (731) et récit (30) ; 326 définitions d'autres types changent, toutes par des listes `nom([…])` réduites, 0 autre différence.
Comptes : 825 clés retirées (en 455, fr 370), 761 listes changées, 423 notations ; v2 : 867 / 797 / 441 ; v1 : 1 040 / 944 / 515. Listes à 5 clés ou plus : 36 → 32. Aucune clé retirée en plus par rapport à la v2 ; 42 clés rendues sur 36 listes (`sorties/d2_listes_apres.tsv` contre l'archive v2) : formes du nom par D-c (BENOIT, MARC, NICOLAS, MOISE, ENEE, CLAIRE, JULES CESAR, ROMBAUT, LYDWINE, FRIJA, HORACES, MARIE MADELEINE, JEAN CHRYSOSTOME…) et D-d (SOPHIE, plus les cas du § v3.5).
Exemples du tableau : conformes (`11H(JOSEPH)` en/fr `JOSEPH | JOSEPH DE NAZARETH` ; `11H(JOACHIM)` `JOACHIM` ; `11H(DENIS)` en `DENIS | DIONYSIUS`, fr `DENIS` ; `11H(FOURTEEN HOLY HELPERS)` `FOURTEEN HOLY HELPERS` seul ; `11H(COSMAS & DAMIAN)` inchangée ; `98B(NERO)` garde `NERON`).
- **SOPHIE** : `11HH(SOPHIA)` fr garde `SOPHIE` (liste : FAITH, FOY, SOPHIA, SOPHIA OF ROME, SOPHIE, SOPHIE DE ROME) ; en : de même.
- **IVO / IVO LUKE** : aucun mot clé « Ivo Luke (order) » dans la base `main` (0 occurrence dans `iconclass.pl` ; aucune liste ne contient `IVO LUKE`). `11H(IVO)` inchangée par rapport à la v2 (`IVO | YVES | YVES DE BRETAGNE`). Le comportement est vérifié sur des mots clés synthétiques (`noms_des_mots_cles/3`, script du brouillon `syn_rk.pl`) : `['Ivo (St.)','Ivo Luke (order)',book]` → `IVO`, `IVO LUKE` (l'ordre ne compte pas) ; `['Amy (King)','Bob (King)']` ne déclenche rien ; `['Sophie (Ste)','Foy (Ste)','Charité (Ste)']` → `SOPHIE` seul.

## v3.3 Les 65 couples de la revue (R1)

Reproduits : couples (notation de base, langue, clé) retirés par la v2 alors que la clé est l'unique nom du segment de sa langue : **65** (même compte que la revue). **15 gardés par D-c, 50 restent retirés** (`sorties/couples_R1_65_v3.tsv`, avec le nombre de compléments de chaque langue).
- Gardés (15) : BENOIT (BENEDICT), JEAN CHRYSOSTOME, MARC, NICOLAS, ROMBAUT (RUMBOLD), CLAIRE, LYDWINE, MARIE MADELEINE, EVIL-MERODAK, MOISE, FRIJA, ENEE, ARRACHION, JULES CESAR, HORACES, chacun dans une langue au moins (la forme de l'autre langue est protégée : Kn ou D-a).
- Restent retirés (50), par raison :
  1. vrais compléments de relation, retrait voulu (≈ 33) : PARIS, ENGLAND, GENEVA, CREMONA, TOLEDO, MARY (JOACHIM), CHRIST (JOSEPH), MARTHA, KILDARE, AUGUSTINE (MONICA), GREECE, GUI, CUMES, SAMOS, JESUIT ORDER, PRAEMONSTRATENSIANS, MERCEDARIANS, PROVENCAL, CECROPS, ORION, PANDAREUS, PROTEE…
  2. formes du nom, mais les nombres de compléments diffèrent (règle D-c : pas de protection) : `SABA` (SHEBA ; en « Sheba », 0 complément), `ELIE` (ELIJAH ; en « Elijah's fountain », génitif), `NOE` (NOAH'S SONS ; idem), `LOUIS DE GONZAGUE` (ALOYSIUS GONZAGA ; en « early life of St. » : 0 nom). C'est la limite voulue par la spécification (« si les nombres diffèrent, R-C s'applique sans cette protection ») ; elle laisse le statut de `11H(ALOYSIUS GONZAGA)21` changé (§ v3.4).
  3. **≈ 17 couples de notations « NOM, initiales »** (`98B(BRUTUS, D.J.)4`, `L.J.`, `CORVUS, M.V.`, `GRACCHUS, TIB. S.`, `MARIUS, C.`, `MUCIUS, P.`, `TORQUATUS, T.M.`, `TUBERTUS, A.P.`) : la clé retirée (`DECIMUS JUNIUS BRUTUS`…) est le nom complet de la personne elle-même, présent à même rang dans les deux langues, mais Kn (`BRUTUS, D.J.`, avec la virgule collée au mot) ne la protège pas (ni mot commun, ni D-a). Perte de rappel réelle, que ni D-c ni D-a ne couvrent ; **à arbitrer** (une règle sur ces notations, par exemple comparer sans la ponctuation, est une règle nouvelle ; je n'en ai pas ajouté).

## v3.4 Base reconstruite, lignes de requêtes

`swipl outils/base/reconstruire_chaine.pl BASE --depuis=definitions_index --udpipe --sans-registre` (même commande ; « chaîne reconstruite et acceptée par le contrôle », `--controle` : à jour pour les deux). `base_lot1/` (D2 + D1b) : `definitions_index.pl` `86b8b5021465…`, `requetes_index.pl` `281f67500eed…` ; `base_lot1_d2seul/` (D2 seul, depuis une copie du dépôt dont `interpretation.pl` est celui de `HEAD`) : `3f235ec8f2d7…`, `9957a7459fe4…`. Empreintes complètes `BASE_LOT1_EMPREINTES_{pl_json,qlf}.sha256` (base_lot1) ; journaux `construction_base_lot1*.log`. (Un premier lancement a été interrompu et relancé, `definitions.pl` ayant été retouché pendant la construction : les bases ci-dessus viennent du code final.)

| état | lignes (81 394) dont le statut change | détail |
|---|---|---|
| D2 seul | **4** (v2 : 5 ; v1 : 13) | compilee → partielle 2 (`11H(ALOYSIUS GONZAGA)21` en/fr) ; partielle → compilee 2 (`11H(FOURTEEN HOLY HELPERS)` en/fr) |
| D2 + D1b | **8** (v2 : 9 ; v1 : 19) | les 4 précédentes + `11Q7521` fr, `73A2221` en/fr, `94A542` fr (D1b : `divergence_des_langues`) |

`96C(AENEAS)2` ne change plus (ENEE rendu par D-c). `11H(ALOYSIUS GONZAGA)21` change encore : voir § v3.3 point 2. Lignes dont la requête change : 987 (D2 seul), 1 385 (D2 + D1b). Seuil de 100 lignes : loin. Fichiers : `sorties/lignes_changees_*.tsv`, `sorties/controles_lignes_requetes*.txt`.

## v3.5 Contrôles D1b

- Exemples (`sorties/d1b_textes_particuliers_apres_v3.tsv`) : « The angel Raphael and Tobias. » → `Raphael`, `Tobias` ; « Leonardo da Vinci painted the portrait. » → `Leonardo da Vinci` ; « Vincent van Gogh », « Rembrandt van Rijn », « Ludwig van Beethoven » : un nom chacun ; « Leonardo da da Vinci » : un nom ; « Raphael da and Tobias » : `da` exclue ; « Jeanne d'Arc » : `Jeanne`, `Arc` (élision exclue, comme avant) ; « Joseph of Arimathea… » et « Saint Jean-Baptiste dans le désert. » inchangés. « The president Manuel Ávila Camacho. » donne un nom `Manuel Ávila Camacho` dans cette phrase (la lecture dépend du contexte, voir le corpus). « Gérard de Nerval » : `Gérard`, `Nerval` avant et après (« de » est ADP pour UDPipe, sans lien avec D-b).
- Cas synthétiques de grappe (jetons construits à la main, `syn_db.pl`) : une particule entre deux voisins linéaires d'une autre grappe (conj) est exclue ; une particule dont la grappe n'a un mot du nom que d'un côté est exclue ; en tête, en queue, seule : exclue ; deux particules consécutives : gardées ; lien `nmod` : exclue.
- **I-D1b-1** sur les 160 textes du corpus : 751 noms avant, 748 après, **0 violation** (`sorties/controles_d1b_corpus160_v3.txt`) ; 14 noms disparaissent, 11 apparaissent : identique à la v2 (même liste), la grappe ne change pas ces textes. Restent connus : « president Manuel Ávila Camacho » (tête en minuscule, hors lot), « Rue de la Vieille Lanterne », « Prince de ».

## v3.6 Tests

- **pytest** (`OEDIPAMAAS_K_SAUTER=1 python -m pytest -q`) : 9 échecs, 809 réussis, 98 sautés, 61 erreurs, liste **identique** à l'état de départ (`sorties/pytest_echecs_apres_v3.txt`, `sorties/pytest_v3.log`).
- **plunit** (UDPipe 1, copie jetable de `base_lot1`, 11 fichiers) : `test_analyse_corrigee`, `test_anteriorite`, `test_anteriorite_spec`, `test_surete_lecteur`, `test_paires`, `test_conllu`, `test_bout_en_bout`, `test_usages`, `test_protocole` passent ; `test_d0_titre` : aucun test à exécuter (tests sautés faute de `OEDIPAMAAS_CI_BASE`) ; `test_compilation_fidelite` : 48 échecs, **liste identique à celle de la v2** (44 préexistants + `ce33` à `ce36`, que la spécification v3 accepte de modifier : tâche du test-engineer) ; `c10_98B_NERO_52…` passe. Fichiers `sorties/plunit_fidelite_echecs_apres_v3.txt`, `sorties/plunit_udpipe_wt_test_compilation_fidelite_v3.log`.

## v3.7 Points à décider, non couverts

1. **Lecture de D-d (écart mesuré).** J'ai suivi la lettre : une clé forme de Kn (y compris Kn lui-même) ne compte pas pour décider qu'il y a plusieurs personnes. Conséquence : `11HH(SOPHIA)` (mots clés Sophia, Faith) ne déclenche plus R-K, et FAITH, FOY restent ; de même GRAAL (`11H(JOSEPH OF ARIMATHAEA)`) et JEAN BAPTISTE / JOHN THE BAPTIST (`11HH(ELISABETH)`) reviennent : 3 notations, 6 lignes, sans effet sur les statuts (les 8 lignes ci-dessus). L'autre lecture (la forme de Kn compte comme avant pour décider, mais n'est jamais retirée) retire ces clés et garde SOPHIE : écart mesuré dans `sorties/ecart_D_d_lecture_B.diff` ; un changement d'une ligne (`Comptes0` dans `noms_des_mots_cles/3`). **Choix : orchestrateur.**
2. `98B(NOM, initiales)` : § v3.3 point 3.
3. Limite de D-c quand les nombres diffèrent : SABA, ELIE, NOE, LOUIS DE GONZAGUE ; `11H(ALOYSIUS GONZAGA)21` reste `compilee → partielle`.
4. « Ivo Luke (order) » : absent de la base ; vérifié sur cas synthétique seulement.
5. Clé à deux rangs de complément (un protégé, un non) : gardée.
6. Mesure § 3 (4 000 textes, banc v3) : tâche distincte, non faite. Les deux bases sont `--sans-registre`.

---

# v4 : mise en conformité avec l'amendement (§ 7 de `SPEC_LOT1.md` : D-b contiguïté, mots de Kn séparés sur la ponctuation, lectures retenues D-d, D-c, A3, limite déclarée)

Rôle : prolog-engineer (modèle Sonnet 5.5), brouillon `/home/user/brouillons/prolog-engineer_lot1_b/v4/`. Dépôt `/home/user/wt-lot1` (détaché sur `ec1dec2b`, non commité). Sorties v3 écrasées archivées dans `lot1/v3_archives/` (empreintes, journaux de construction, tout `sorties/`). Aucun test, aucun oracle modifié. Prérequis : `LANG=C.utf8 LC_ALL=C.utf8`.

## v4.1 Ce qui est changé

`oedipamaas/socle/interpretation.pl` (D-b, contiguïté) : `particule_interne/2` ne lit plus une composante calculée une fois pour toutes. Les particules gardées d'une phrase forment le **plus grand ensemble K** de particules en minuscule tel que chacune est interne quand les particules de K sont des membres possibles de la grappe (`particules_gardees/3`, `stabiliser/4` : on part de toutes les particules et on retire celles qui échouent, jusqu'à stabilité ; retirer une particule ne peut que défaire des liens). Une particule I est interne (`garde/4`) si sa composante (liens `flat` et `compound` entre membres possibles, écarts remplis par des membres possibles ou des mots de liaison DET/ADP) contient un mot du nom à capitale de chaque côté **et** qu'en marchant d'un cran à la fois de I vers chaque côté (`marche/6`) on ne rencontre que des membres de la même composante ou des mots de liaison avant d'atteindre ce mot à capitale (aucun écart occupé par un autre mot, par exemple une autre particule restée hors du nom). Une particule exclue défait les liens dont elle remplissait l'écart (`lien_de_membres/5` : l'écart doit être fait de membres possibles de K) : elle ne peut donc plus faire un nom d'un seul tenant ni créer un nom « des » isolé. `mot_du_nom/2` est inchangé hors de cet appel ; `dans_grappe/2`, `d_un_seul_tenant/4` ne sont pas touchés.

`oedipamaas/socle/definitions.pl` (mots de Kn) : `mots_de_kn/2` sépare un nom de notation sur les espaces, la virgule, le point et les parenthèses (`BRUTUS, D.J.` : BRUTUS, D, J). `protege/2` (règle 2 : R-C, D-a, D-c) l'utilise par `mot_commun_avec_kn/2` (mot commun d'au moins 4 lettres) et `forme_du_nom/2` (D-a, D-d : premier mot de Kn) en dépend aussi. **`meme_personne/2` et `nom_de_la_personne/3` ne sont pas changés** : ce sont des filtres d'avant le lot (`noms_de_la_personne/3`, mots clés admis) ; les lire autrement ferait entrer des clés qui n'étaient pas dans la liste (I-D2-1). La comparaison de mots avec Kn ne change donc que là où le lot 1 décide de garder une clé.

Lectures retenues du § 7 : D-d à la lettre, D-c symétrique (le complément de rang i de L2 protégé protège celui de L, et inversement), A3 : `titre_de_saint/1` (v3) couvre déjà « (Saint) », « San », « Santa », « Santo », « Sankt », « Sv. », « (Sts) », « (Stes) » : inchangé.

## v4.2 Contrôles D2 (`sorties/controles_d2_invariants.txt`, `sorties/d2_listes_apres.tsv`, `sorties/controles_i_d2_4.txt`)

22 278 listes ; **I-D2-1 : 0 ajout ; I-D2-2 : 0 clé de la notation perdue ; I-D2-3 : 0 liste vidée** ; types changés : individu 715, récit 30 ; **I-D2-4** (index recompilé D2 seul) : 302 définitions d'autres types changent (attribut 1, classe 12, scène 289), toutes par des listes `nom([…])` réduites, 0 autre différence.
Comptes : 803 clés retirées (en 444, fr 359), 745 listes changées, 415 notations ; v3 : 825 / 761 / 423. Listes à 5 clés ou plus : 36 → 32. Par rapport à la v3 : **22 clés rendues sur 16 listes (8 notations, toutes des `98B(NOM, initiales)4`), 0 retirée en plus** (`sorties/v4_vs_v3_gardes.tsv`).
Exemples du tableau : conformes (`11H(JOSEPH)`, `11H(JOACHIM)`, `11H(DENIS)` en/fr, `11H(FOURTEEN HOLY HELPERS)` `FOURTEEN HOLY HELPERS` seul, `11H(COSMAS & DAMIAN)` inchangée).
Les cas de la demande : `98B(BRUTUS, D.J.)4` garde `DECIMUS JUNIUS BRUTUS` en et fr.

## v4.3 Les 65 couples de la revue (`sorties/couples_R1_65_v4.tsv`)

**31 gardés** (v3 : 15 ; v2 : 0), **34 retirés** (v3 : 50). Les 16 couples de plus sont les `98B(NOM, initiales)4` (BRUTUS D.J. et L.J., CORVUS, GRACCHUS, MARIUS, MUCIUS, TORQUATUS, TUBERTUS), chacun en et fr : le mot commun avec Kn est trouvé après la séparation sur la ponctuation. Restent retirés : les compléments de relation voulus (PARIS, ENGLAND, GENEVA, CREMONA, TOLEDO, MARY, CHRIST, MARTHA, GREECE, CECROPS, ORION…, 30) et la limite déclarée par le § 7 (SABA pour SHEBA, ELIE, NOE, LOUIS DE GONZAGUE, 4 couples ; nombres de compléments différents). Aucun couple dont Kn contient une virgule n'est plus retiré.
Cas à noter : `98B(TUBERTUS, A.P.)4` fr garde la clé `A` : le libellé français donne le nom `A` (« A. Postumius Tubertus » coupé sur le point par l'analyse des libellés), l'anglais `A POSTUMIUS TUBERTUS` est protégé (mot commun TUBERTUS) et, au même rang, protège sa traduction (D-c). La clé `A` figurait dans la liste de `main` ; I-D2-1 tient.

## v4.4 Bases reconstruites, lignes de requêtes

Même commande qu'en v3 (`swipl outils/base/reconstruire_chaine.pl BASE --depuis=definitions_index --udpipe --sans-registre`) : « chaîne reconstruite et acceptée par le contrôle » pour les deux ; `--controle` : « chaîne à jour » pour les deux. `base_lot1/` : `definitions_index.pl` `4a07d47498b1…`, `requetes_index.pl` `97ef2b36d3df…` ; `base_lot1_d2seul/` (copie du dépôt dont `interpretation.pl` est celui de `HEAD`, `definitions.pl` et `fidelite.pl` identiques) : `d80bdf7c47bc…`, `8b217c620579…`. Empreintes complètes `BASE_LOT1_EMPREINTES_{pl_json,qlf}.sha256` (base_lot1, régénérées) ; journaux `construction_base_lot1*.log`.

| état | lignes (81 394) dont le statut change | lignes dont la requête change | détail |
|---|---|---|---|
| D2 seul | **4** (v3 : 4) | 950 (v3 : 987) | compilee → partielle 2 (`11H(ALOYSIUS GONZAGA)21` en/fr : la limite déclarée du § 7) ; partielle → compilee 2 (`11H(FOURTEEN HOLY HELPERS)` en/fr) |
| D2 + D1b | **8** (v3 : 8) | 1 348 (v3 : 1 385) | les 4 précédentes + `11Q7521` fr, `73A2221` en/fr, `94A542` fr (D1b) |

Les lignes dont le statut change sont **identiques** à celles de la v3 (`diff` des quatre premières colonnes). Seuil de 100 lignes : loin. Fichiers : `sorties/lignes_changees_*.tsv`, `sorties/controles_lignes_requetes*.txt`.

## v4.5 Contrôles D1b

- **I-D1b-1** sur les 160 textes du corpus : 751 noms avant, 748 après, **0 violation** ; 14 noms disparaissent, 11 apparaissent ; la lecture est **identique octet pour octet** à celle de la v3 (`sorties/controles_d1b_corpus160_v4.txt`, `sorties/d1b_lecture_corpus160_v4.tsv`). Restent connus : « president Manuel Ávila Camacho » (tête en minuscule, hors lot), « Rue de la Vieille Lanterne », « Prince de ».
- Les 18 textes particuliers de la v3 (`sorties/d1b_textes_particuliers_apres_v4.tsv`) : identiques à la v3 (« Leonardo da Vinci », « Vincent van Gogh », « Ludwig van Beethoven », « Jeanne d'Arc » exclue, etc.). Trois textes ajoutés : « Paris des Rome des Nice. » donne `Paris`, `Rome`, `Nice` ; « Peter der de Catherine. » donne un seul nom `Peter der de Catherine` (l'analyseur y met une chaîne `flat` d'un seul tenant : contigu, voulu) ; « Peter and der Catherine de Catherine. » donne `Peter`, `Catherine`, `Catherine`.
- **Les deux cas mal analysés de la demande**, avec les jetons construits à la main (`sorties/syn_db_v4.txt`, script `syn_db.pl` du brouillon) : Paris(root) des(conj) Rome(compound) des(flat) Nice(compound) : mots du nom `Paris`, `Rome`, `Nice` (aucun nom « des ») ; Peter(root) der(conj) de(flat de Catherine) Catherine(flat de Peter) : `Peter`, `Catherine` (pas de nom « de Catherine »). Les cas de la v3 (particule d'une autre grappe, en tête, en queue, seule, deux particules consécutives, lien `nmod`, élision) donnent les mêmes résultats.

## v4.6 Tests

- **pytest** (`OEDIPAMAAS_K_SAUTER=1 python -m pytest -q`) : 9 échecs, 809 réussis, 98 sautés, 61 erreurs, liste **identique** à l'état de départ et à la v3 (`sorties/pytest_echecs_apres_v4.txt`, `sorties/pytest_v4.log`).
- **plunit** (UDPipe 1, copie jetable de `base_lot1` régénérée, 11 fichiers) : `test_analyse_corrigee`, `test_anteriorite`, `test_anteriorite_spec`, `test_surete_lecteur`, `test_paires`, `test_conllu`, `test_bout_en_bout`, `test_usages`, `test_protocole` passent ; `test_d0_titre` : aucun test à exécuter (faute de `OEDIPAMAAS_CI_BASE`) ; `test_compilation_fidelite` : 48 échecs (266 réussis), liste **identique à celle de la v3** : les préexistants plus `ce33` à `ce36` (que la spécification accepte de modifier : tâche du test-engineer) ; `c10_98B_NERO_52…` passe. Fichiers `sorties/plunit_fidelite_echecs_apres_v4.txt`, `sorties/plunit_udpipe_wt_test_compilation_fidelite_v4.log`, `sorties/v4_plunit_udpipe_wt_*.log`, `sorties/plunit_udpipe_wt_v4.rc`.

## v4.7 Doutes, non couvert

1. Le plus grand ensemble stable (`particules_gardees/3`) est une lecture de « particule entre deux mots d'un même nom d'un seul tenant » : la spécification ne fixe pas l'algorithme ; il donne les deux cas demandés et ne change aucun des 160 textes ni des 18 textes particuliers.
2. Seuls des jetons construits à la main reproduisent les deux cas mal analysés : l'analyseur réel (UDPipe 1) ne les produit pas sur les phrases essayées.
3. `meme_personne/2` (filtre d'avant le lot) garde la séparation sur les espaces seuls : voir v4.1. Un nom de notation « NOM, initiales » dont le libellé ne cite pas la personne sous son nom complet n'est pas touché.
4. La limite déclarée du § 7 est gardée : SABA, ELIE, NOE, LOUIS DE GONZAGUE retirés ; `11H(ALOYSIUS GONZAGA)21` : `compilee → partielle`.
5. Mesure § 3 (4 000 textes, banc v3) : tâche distincte, non faite. `a3_mesure.tsv` non rejoué. Les deux bases sont `--sans-registre`.

---

# Intégration D2 sur `main` (777ed064) : D2 seul, D1b différé

Rôle : prolog-engineer (modèle Sonnet 5.5), brouillon `/home/user/brouillons/prolog-engineer_lot1_b/d2_main/`. Décision de l'orchestrateur après `REVUE_CIBLEE.md` et `mesure/MESURE.md` : **D2 seul est intégré ; D1b est différé** (diff gardé dans `d1b_differe/interpretation_v4.diff`). Le dépôt `/home/user/oedipamaas` (`claude/project-thread-hiyi2g`, partie de `origin/main` 777ed064) porte D2 non commité (`definitions.pl`, `fidelite.pl`, une note de doc ; `d2.diff`). Aucun fichier de ce dépôt n'a été modifié par moi. Sorties détaillées : `lot1/sorties_d2_main/` ; empreintes : `lot1/EMPREINTES_D2_MAIN.sha256` ; journaux : `lot1/construction_base_{main_777,d2_main}[_c14].log`. Prérequis : `LANG=C.utf8 LC_ALL=C.utf8`, UDPipe 1.

## I.1 Bases construites (chaîne `construire_base_main_1912.sh`)

Chaque base part d'une copie de `/home/user/donnees/base_main_1912` (ressources et index amont inchangés : le code Python de compilation n'a pas changé entre `ec1dec2b` et 777ed064 ; `libelles_lus.pl` à jour pour le code de 777ed064, le contrôle ne le déclare pas périmé), puis `swipl outils/base/reconstruire_chaine.pl BASE --depuis=definitions_index --udpipe [--sans-registre]` exécuté depuis une racine de code : worktree détaché 777ed064 (`wt_main777`) ou copie de `/home/user/oedipamaas` (archive de `HEAD` + `git diff HEAD`, `wt_d2main` ; contenu de `oedipamaas/` et `outils/` identique, vérifié ; `--controle` du dépôt réel dit « chaîne à jour » pour `base_d2_main`).

| base | code | registre C14 | `definitions_index.pl` | `requetes_index.pl` | durée requêtes |
|---|---|---|---|---|---|
| `lot1/base_main_777/` | main pur | **sans** (`--sans-registre`, comme avant) | `e991e440…` | `c27f6aea…` | 1 120 s |
| `lot1/base_d2_main/` | main + D2 | **sans** | `d80bdf7c…` | `87a0925d…` | 1 112 s |
| `lot1/base_main_777_c14/` | main pur | **avec** (registre 1.0.1, 117 défauts, sha `93b97584…` ; `defauts_ressource.pl` régénéré par `outils/requetes/defauts_ressource.pl` = fichier du projet octet pour octet) | `e991e440…` | `e7cb8f17…` | ≈ 18 min |
| `lot1/base_d2_main_c14/` | main + D2 | **avec** | `d80bdf7c…` | `1ea7941c…` | ≈ 18 min |

Les deux bases C14 reprennent le `definitions_index` des bases sans registre (il ne dépend pas du registre) et ne refont que `requetes_index` (`--depuis=requetes_index`). Constat K4 de la revue : mesuré ici (§ I.3). `definitions_index` de main pur est identique octet pour octet à celui de `base_main_1912` (ec1dec2b) ; celui de D2 est identique à celui de `base_lot1_d2seul` (v4).

## I.2 Contrôles D2, base sans registre (`controles_d2_invariants.txt`, `controles_i_d2_4.txt`, `controles_lignes_requetes.txt`, `lignes_changees_d2_main.tsv`)

Listes recalculées par `diagnostic_noms/scripts/d2_variantes.pl` (22 278 listes ; `definitions:conditions/7` du code de chaque racine sur la base correspondante) : `d2_listes_avant.tsv` (octet pour octet celle du diagnostic `d2_variante_0.tsv` : la liste de main n'a pas changé entre ec1dec2b et 777ed064) et `d2_listes_apres.tsv` (**octet pour octet** celle de la v4, `sorties/d2_listes_apres.tsv`).

- **I-D2-1** : 0 liste avec ajout sur 22 278. **I-D2-2** : 0 clé de la notation perdue. **I-D2-3** : 0 liste vidée. **I-D2-4** (`definitions_index` comparés, 79 843 définitions) : types changés individu 715 et récit 30 ; 302 définitions d'autres types changent (attribut 1, classe 12, scène 289), toutes par des listes `nom([…])` réduites, 0 autre différence.
- Comptes : 803 clés retirées (en 444, fr 359), 745 listes changées, 415 notations ; 252 listes passent de plusieurs clés à une ; listes à 5 clés ou plus : 36 → 32. **Identiques à la v4.**
- Exemples de la spécification : conformes (`11H(JOSEPH)` en/fr `JOSEPH | JOSEPH DE NAZARETH` ; `11H(JOACHIM)` `JOACHIM` ; `11H(DENIS)` en `DENIS | DIONYSIUS`, fr `DENIS` ; `11H(FOURTEEN HOLY HELPERS)` en/fr `FOURTEEN HOLY HELPERS` seul ; `11H(COSMAS & DAMIAN)` inchangée).
- **Lignes de requêtes** (81 394 de part et d'autre) : **4 changent de statut**, 950 voient leur requête changer, aucune autre différence de champ : `11H(ALOYSIUS GONZAGA)21` en et fr `compilee → partielle` (limite déclarée du § 7 de la spécification) ; `11H(FOURTEEN HOLY HELPERS)` en et fr `partielle → compilee`. Liste identique à `sorties/lignes_changees_d2seul.tsv` de la v4.
- **Écart avec les chiffres de la v4** : la v4 annonce 803 clés et **8** statuts, mais 8 était l'état D2 + D1b. Les 4 lignes en plus (`11Q7521` fr, `73A2221` en/fr, `94A542` fr) viennent de D1b (`divergence_des_langues`) : D1b n'est pas intégré, elles ne changent plus. Le chiffre D2 seul de la v4 était 4 : **aucun écart**.
- Écart main 777 contre main ec1dec2b (hors D2) : 32 lignes `compilee → partielle` par `parenthese_non_lue` (C24, `controles_lignes_main1912_main777.txt`), les mêmes 32 avant/après D2 (`controles_lignes_v4d2seul_d2main.txt`) ; D2 n'y est pour rien.

## I.3 Avec registre C14 (K4) : `controles_lignes_requetes_c14.txt`, `lignes_changees_d2_main_c14.tsv`

8 lignes changent de statut (950 requêtes changées) : les 4 précédentes, plus **4 lignes `partielle → compilee`** : `95B(CANACE)`, `95B(NIOBE)`, `95B(OCYROE)`, `95B(PHYLLIS)`, **en anglais**, qui portaient `defaut_de_ressource_importe('RES-0022' / '0045' / '0046' / '0053')`. Mécanisme : le défaut est dans le libellé français (`defaut_ressource(…, fr, …)`) ; la liste anglaise importait de l'autre langue la clé CECROPS, ORION, PANDAREUS, PROTEE (« retraits voulus » des récits désalignés) ; D2 retire cette clé, donc l'import du défaut n'a plus lieu ; les lignes françaises restent `partielle`. La conséquence est cohérente avec D2 (la clé qui portait le défaut n'est plus dans la requête) mais c'est **une hausse de statut en base de production** que la base sans registre ne montre pas : **à faire examiner par l'orchestrateur** (sens non « prudent »). Les 4 lignes de la base sans registre sont inchangées.

## I.4 Tests (même base pour les deux racines : copie jetable de la base sans registre ; UDPipe 1 ; fichiers : `plunit_*`, `pytest_*` de `sorties_d2_main/`)

- **plunit**, 37 fichiers (les 11 d'avant et tous les fichiers de `tests/plunit/` qui lisent la base, dont les 7 nouveaux de main : `test_c24_parenthese_gabarit_spec`, `test_d0b_dr_impl`, `test_d0b_genres`, `test_d_r_recit`, `test_e2_passe_narratif`, `test_mesure_etapes`, `test_sujets_acceptation`) ; un processus par fichier, `OEDIPAMAAS_BASE` seul (pas de `OEDIPAMAAS_CI_BASE` ni de variables d'index d'avant : les groupes qui les demandent sont sautés comme avant). Main pur (`wt_main777`, `base_main_777`) contre `/home/user/oedipamaas` tel quel (`base_d2_main`, avec les modifications en cours du test-engineer, notamment `test_compilation_fidelite.pl` modifié) : **listes d'échecs identiques test par test (219 lignes)**. Échecs préexistants dans cet environnement (identiques des deux côtés) : `test_analyse_corrigee_spec` 3, `test_c24_parenthese_gabarit_spec` 14, `test_compilation_fidelite` 44 (base UDPipe 1), `test_d0b_genres` 1, `test_d_r_recit` 1, `test_index_fraicheur` 2 (sans registre), `test_inv_nec_base` 2, `test_lot1_recuperation_impl` 21, `test_lot1_recuperation_spec` 25, `test_lot2_detecteurs_impl` 10, `test_lot2_detecteurs_spec` 23, `test_lot3_detecteurs_impl` 1, `test_lot3_detecteurs_spec` 27, `test_necessaire_separee` 6, `test_usages` 1, `test_usages_spec` 1. Aucun échec nouveau.
- **Anciens tests (HEAD) avec D2** (`wt_d2main`, `test_compilation_fidelite.pl` non modifié) : 48 échecs = les 44 préexistants + `ce33`, `ce34`, `ce35`, `ce36` (attendu : tâche du test-engineer, déjà modifiés dans `/home/user/oedipamaas` où il y en a 44). `c10_98B_NERO_52…` passe.
- **Avec registre C14** (`plunit_*_c14`, `test_compilation_fidelite`, `test_defauts_ressource[_dev]`, `test_index_fraicheur`, `test_usages`, `test_protocole`) : main pur et main + D2 (anciens tests) identiques entre eux, aux 4 échecs ce33 à ce36 près ; `test_index_fraicheur` passe avec registre.
- **pytest** (`OEDIPAMAAS_K_SAUTER=1 python -m pytest -q`, commande de la CI ; SWI-Prolog 11.0.3 et non 11.0.0 de la CI) : main pur **10 échecs, 1 182 réussis, 123 sautés, 61 erreurs** (`test_commande_noyau.py` : sans base ni UDPipe, 5 échecs + 61 erreurs ; `test_plunit[test_c24_parenthese_gabarit_spec, test_lot3_detecteurs_spec, test_protocole, test_usages, test_usages_spec]`). `/home/user/oedipamaas` tel quel : **11 échecs, 1 183 réussis**, mêmes 10 échecs plus `test_plunit[test_sujets_impl]` : le test `x0_la_commande_de_figure_est_intacte_dans_ce_depot` exécute `git diff --quiet HEAD -- oedipamaas/socle` et échoue tant que D2 (modification de `socle/`) n'est pas commité ; sur une copie commitée de main + D2 (`wt_d2main`, qui n'est pas le dépôt du projet : `git init` local), il passe (`test_sujets_impl` et les 221 tests de `outils/comparaisons/tests` : 221 réussis, 22 sautés). Ce n'est pas une régression de D2 ; il faut le re-contrôler après le commit.
- Un premier pytest sur la copie sans `.git` donnait 265 erreurs (`git rev-parse` dans `outils/comparaisons`) : artefact de la copie, corrigé et rejoué.

## I.5 Non couvert, remarques

- Mesure sur textes (§ 3 de la spécification) : non faite ici. La mesure de `mesure/MESURE.md` porte sur D2 + D1b d'avant.
- Les plunit qui exigent `OEDIPAMAAS_CI_BASE` (base d'extraits de la CI) et les variables d'index d'avant sont sautés : non couverts.
- Les nouveaux tests du test-engineer (`test_lot1_noms_spec.pl`, `test_lot1_noms_chaine_ci.pl`, non suivis) ne sont pas dans la liste (en cours d'écriture) ; les `pytest` du dépôt les ont collectés tels qu'ils étaient à ce moment, sans échec nouveau hormis `test_sujets_impl` ci-dessus.
- Bases : les copies jetables de test sont sous le brouillon ; les quatre bases du lot sont intactes (`cmp`).
