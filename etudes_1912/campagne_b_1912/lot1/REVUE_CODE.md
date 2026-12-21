# Campagne B, lot 1 : revue de code indépendante (rôle : code-reviewer, brouillon `/home/user/brouillons/code-reviewer_lot1_b/`)

Objet : `git -C /home/user/wt-lot1 diff` (non commité, base `ec1dec2b`) contre `SPEC_LOT1.md` (§ 1 à § 4, § 5 prévalant).
Méthode : lecture du diff avant `IMPLEMENTATION.md`, puis exécution : (1) extraction de la liste de noms de chacune des 23 378 lignes
individu/récit par `definitions:definition/3` sur `base_main_1912` (copie), code d'avant (`git archive HEAD`) contre code d'après ;
(2) harnais synthétique des cas limites de R-C ; (3) lecture de textes par UDPipe avant/après (D1b et D-b) ; (4) comparaison des
index `definitions_index.pl` des trois bases ; (5) plunit ciblé. Les scripts sont dans le brouillon (`d2_dump.pl`, `cmp.py`, `inv.py`,
`syn.pl`, `syn2.pl`, `d1b.pl`, `d1b_noms.pl`, `inc.py`, `a1.pl`, `a3.pl`, `uniq.pl`, `hered.py`). Aucun fichier du dépôt, des tests ni
des bases n'a été modifié (les bases ont été copiées). Prérequis pratique : `LANG=C.utf8 LC_ALL=C.utf8` (sinon swipl lit mal les sources UTF-8 et
`definition/3` échoue partout, silencieusement).

## 0. Verdict

Aucun constat bloquant dans le code. L'implémentation est conforme à la spécification v2 sur toutes les règles, tous les invariants et tous
les exemples des tableaux. Deux points sont à traiter avant la fusion (§ 1) ; cinq remarques (§ 2) dont une à faire arbitrer par l'orchestrateur
(alias dans l'autre langue retirés par R-C).

## 1. À corriger (hors défaut du code)

### C1. Les tests `ce33` à `ce36` ne sont pas mis à jour, et rien ne couvre le code nouveau
- `tests/plunit/test_compilation_fidelite.pl:818-821` (`apres(ce33..ce36, partielle, groupe)`) : la spécification (§ 5, « Tests existants touchés ») demande que leur attendu change avec un commentaire qui cite la règle et garde l'ancien attendu. Le diff ne touche aucun test.
- Reproduction (plunit, base `base_lot1` copiée, `OEDIPAMAAS_BASE`, depuis `tests/plunit/`) : 44 échecs avant, **48 après** ; les 4 de plus sont exactement `apres_revue:ce33_c11_groupe_14_saints_en`, `ce34_…_fr`, `ce35_…_en`, `ce36_…_fr` (« statut compilee, attendu partielle » pour FOURTEEN HOLY HELPERS ; « la suffisante change » pour SEVEN SAGES). `c10_98B_NERO_52_en_tierce_entite_et_apposition` repasse (D-a), non modifié : conforme. Les `t_fin`/`t_statut` de ces quatre cas passent.
- Aucun test de R-C, R-K, D1b, D-b, A1 à A5, D-a n'est dans le diff : je n'ai donc pas pu juger la couverture ni l'indépendance des valeurs attendues. À vérifier sur le lot de tests, quand il existe, contre les tableaux du § 1 et du § 2 et les cas limites du § 3 ci-dessous.
- Gravité : à corriger avant fusion (la CI échouerait). Ce n'est pas un défaut de code ; l'attendu ne doit changer que d'après la règle R-K / R-C, jamais d'après la sortie.

### C2. D-b cite `d'` et `d’` mais le code les rend sans effet : contradiction entre D-b et I-D1b-1
- `oedipamaas/socle/interpretation.pl:187` : l'ensemble de `particule_de_nom/1` contient `'d\''` et `'d’'` ; `mot_du_nom/2` (:181-185) exclut d'abord les élisions (`\+ elision(T)`, :182), donc ces deux entrées ne servent jamais. L'implémenteur l'explique (IMPLEMENTATION v2.1) : les inclure ajouterait un jeton à un nom d'avant, contre I-D1b-1.
- Reproduction (UDPipe) : « Portrait de Léonard de Vinci et de Pierre d’Alcantara. » donne `Léonard`, `Vinci`, `Pierre`, `Alcantara` avant et après, identiques ; « Pierre d'Alcantara » idem.
- La lecture retenue est la seule cohérente avec l'invariant, mais la spécification v2 est contradictoire sur ce point (D-b dit « reste dans le nom » pour `d'`, I-D1b-1 interdit d'ajouter un jeton). À trancher par l'orchestrateur : soit retirer `d'`/`d’` de l'ensemble de D-b, soit déclarer l'exception à I-D1b-1. Je ne le modifie pas.

## 2. Remarques

### R1 (arbitrage de l'orchestrateur). R-C retire le nom de la personne elle-même quand l'autre langue l'écrit autrement
Conforme à la lettre de R-C (règle 1 à 3) et de D-a, mais l'exception « nom de la notation / mot de 4 lettres / préfixe de 4 lettres » ne couvre pas les formes d'une autre langue qui diffèrent de plus de 2 lettres. Dans un segment « relation de X » où X est le seul nom, le filtre existant retenait X comme nom de la personne ; R-C le retire.
Mesure (`uniq.pl`, puis comparaison avec l'index d'après) : **65 couples (notation de base, langue, clé)** sont retirés alors que la clé est l'unique nom du segment ; beaucoup sont une forme du nom de la personne :
`SABA` (`11I63(SHEBA)` fr, « la reine de Saba »), `BENOIT` (BENEDICT, « jeunesse de St Benoît »), `LOUIS DE GONZAGUE` (ALOYSIUS GONZAGA), `MARC` (MARK), `NICOLAS` (NICHOLAS), `JEAN CHRYSOSTOME`, `ELIE`/ELIJAH, `MOISE`/MOSES, `ENEE`/AENEAS, `CLAIRE`/CLARE, `LYDWINE`, `ROMBAUT`, `FRIJA`/FRIGG, `JULES CESAR`, `NOE`, `MARIE MADELEINE`. D'autres sont de vrais compléments (MARY pour JOACHIM, PARIS pour DENIS, GREECE pour SEVEN SAGES, 30+ lieux ou ordres). Plusieurs de ces alias restent dans la liste finale par une autre source (mot clé « Moïse (St) », variante) ; le dommage est réel seulement quand aucune autre source ne les apporte (le statut change alors : `11H(ALOYSIUS GONZAGA)21`, `96C(AENEAS)2`, en accord avec les 3 lignes `compilee → partielle` de IMPLEMENTATION v2.4).
Ce n'est pas un écart à la spécification (les retraits « voulus » du § 5 ne citent que les récits), mais la spécification ne mentionne pas cette classe pour les individus. Pas de correction proposée dans ce lot (la clé v2 est un autre lot) ; à consigner. Liste complète : `/home/user/brouillons/code-reviewer_lot1_b/uniq.out`.

### R2. Mots clés comptés par R-K : plus large que la lettre de A3
`definitions.pl:555-560` (`noms_des_mots_cles/4`) compte tout mot clé « Nom (rôle) » admis par `nom_de_la_personne/3`, c'est-à-dire « (St) » et équivalents, ou une clé qui contient le nom entier de la notation ; A3 dit « Nom (St) » seulement. Contrôle (`a3.pl`, base entière, 13 000 notations, les deux langues) : la décision de `nomme_plusieurs_personnes/2` est identique pour les deux lectures, 0 différence. Sans effet mesuré ; gravité : remarque.

### R3. Cas du lien au bord du segment et lien précédé d'une ponctuation
- Lien en début de segment (« of Mary », `Av2 == []`) : `complement_de_relation/1` (`definitions.pl:523-529`) échoue sur `last([], Q)` : pas de complément, clé gardée (direction prudente). La spécification ne dit rien de ce cas.
- Lien précédé d'une virgule (« Joseph, of Nazareth ») : le mot qui précède le lien est la virgule, qui n'est pas un nom propre : complément. Conforme à la lettre de la règle 1. Sans effet sur la base si le filtre `noms_de_la_personne/3` a déjà écarté le nom, mais possible pour un nom unique.
- Lien en fin de segment (« father of »), segment vide, nom propre égal à Kn : aucun retrait, aucune erreur (harnais `syn.pl`).

### R4. D1b : régressions de lecture résiduelles, connues
Sur les 160 textes du corpus (graine 1912, mêmes textes que l'implémenteur, mon propre script) : 751 noms avant, 748 après, **0 violation de I-D1b-1** (inclusion par positions de jetons, `inc.py`) ; 14 noms disparaissent, 11 apparaissent. Restent : `Rue de la Vieille Lanterne` (« la » hors ensemble, voulu par la spécification), `Prince de` → `Prince`, `president Manuel Ávila Camacho` → trois noms (tête en minuscule, hors lot) ; un nom `1558-Paris` disparaît parce que `capitale/1` exige une lettre en première position (jeton PROPN commençant par un chiffre : conforme à la règle 7, `propre/1` de `definitions.pl` fait de même). Gains : `Greek amphora` → `Greek`, `Roman god` → `Roman`, `god Apollo` → `Apollo`, `river Jordan` → `Jordan`, `angel Raphael` → `Raphael`.

### R5. Hors lot, observé
`nom_de_la_notation/2` (`definitions.pl:604-611`) coupe (`!`) avant le test `Nom \== '...'` : pour une notation `(...)` le prédicat échoue, `conditions(individu, …)` échoue, et la branche `a_remplir` (:433-436) n'est jamais atteinte. 1 100 lignes `(...)` échouent à l'identique avant et après (`ECHEC` dans les deux sorties). Non lié au lot ; je le signale sans le qualifier.

## 3. Conformité règle par règle

| règle | verdict | preuve |
|---|---|---|
| R-C 1 (lien, mot précédent non propre, suite de noms propres) | conforme | `complements_de_relation/3` (:516), `complement_de_relation/1` (:523) ; `syn.pl` : « the bishop of Paris » PARIS retiré ; « Mary of Egypt » / « Joseph of Arimathea » (nom propre avant le lien) gardés ; ensemble du lien exactement {of, de, du, des, d', d’, von, van, da, di}, casse neutralisée (`downcase_atom`), `Of`/`DE` en majuscule initiale restent des noms propres (comportement existant) ; `del`, `l’` seul, `a` non liens |
| R-C 2 (exceptions Kn, `meme_personne/2`) | conforme + D-a | :519 ; MARY MAGDALEN / « follower of Mary » : MARY gardé ; PETER OF ALCANTARA gardé |
| R-C 3 (suppression pure, après le filtre) | conforme | :428 `noms_de_la_personne(…, Ks01), sans_complements_de_relation(…, Ks0)` ; `subtract/3` seul ; 0 ajout sur 23 378 listes |
| R-C 4 (Kn non vide) | conforme | `sans_complements_de_relation/5`, :512-514 ; `[] \| the father of Mary` : MARY gardé ; 0 liste changée sans nom de notation |
| R-K 5 (deux personnes distinctes, aucune clé ajoutée) | conforme | `nomme_plusieurs_personnes/2` (:561), lecture par langue (A5) :550-553 ; FOURTEEN HOLY HELPERS en/fr : `FOURTEEN HOLY HELPERS` seul |
| R-K 6 (paire « A & B ») | conforme | `paire/1` :564 ; `11H(COSMAS & DAMIAN)` et ses 19 sous-notations : liste identique avant/après |
| D1b 7 (initiale capitale) | conforme | `interpretation.pl:181-185` ; « The angel Raphael and Tobias. » → `Raphael`, `Tobias` |
| D1b 8 (liaisons) | conforme | les `DET`/`ADP` gardent leur rôle (`d_un_seul_tenant/4` inchangé) ; « Joseph of Arimathea… » inchangé (`Joseph`, `Arimathea`, `Christ`) |
| D1b 9 | conforme | `capitale_liee_a_un_titre/2` non modifié ; « Saint Jean-Baptiste dans le désert. » inchangé |
| D1b 10 | conforme | aucune règle d'interprétation ajoutée : le jeton exclu devient une entité-type par la 2e clause d'`entite_de/2` |
| A1 (retrait par source) | conforme | `Pro` = variantes de l'autre langue dans `autre_langue/3` (:615-626) ; pour la langue elle-même la soustraction ne porte que sur `Ks0` ; clé à la fois complément et nom ailleurs dans le segment : 0 cas sur la base (`a1.pl`) |
| A2 (R-K exige Kn) | conforme par construction | `nomme_plusieurs_personnes/2` exige `Kn = [_]` ; `conditions/7` met Kn en tête de liste |
| A3 | voir R2 | |
| A4 (article après le lien) | conforme | :523-531 ; « the king of the Franks » FRANKS retiré ; `a`, `le le`, `l’ Paris` sans lien : gardés |
| A5 (R-K par langue) | conforme | :550-553 ; écart GRAAL accepté (non revérifié) |
| D-a | conforme | `forme_du_nom/2` :535-539 ; NERO/NERON, AUGUSTUS/AUGUSTE gardés ; `MARTIN`/`MARTHA` gardé aussi (préfixe MART, 4 ≥ 6-2) : exact à la lettre, ne fait que garder |
| D-b | conforme sauf d'/d’ (C2) | « Leonardo da Vinci », « Vincent van Gogh », « Ludwig van Beethoven », « Rembrandt van Rijn », « Leonardo da da Vinci » (deux particules consécutives) conservés ; « Raphael da and Tobias » (particule seule/finale) : `da` exclue ; « da Vinci painted » (début) : exclue ; « angel », « president », « river », « god » exclus |

Invariants vérifiés par moi (code d'avant et d'après sur la même base, `d2_dump.pl`, `cmp.py`, `inv.py`) :
- I-D2-1 : 0 liste avec ajout ; 797 listes changées, 867 clés retirées (mêmes comptes que IMPLEMENTATION v2.2). Lecture du code : `Ks0 = Ks01 − Ex` (`subtract/3`) ; `Kc` ⊆ le `findall` d'avant (`noms_des_mots_cles/4` est le filtre d'avant, puis `member/2` sous `\+ nomme_plusieurs_personnes/2`) ; `Ka = Ka1 − Ex`, `Ka1` étant le filtre qu'appliquait `conditions/7` ; `findall`/`->` partout, aucune alternative qui réintroduirait une clé au retour arrière ; aucun prédicat nouveau n'ajoute à une liste.
- I-D2-2 : 0 clé de la notation perdue. I-D2-3 : 0 liste vidée (et par construction : Kn est en tête de `append`, R-C/R-K inactifs sans Kn).
- I-D2-4 : types changés : individu 767, récit 30. Index `definitions_index.pl` : `base_main_1912` contre `base_lot1_d2seul` : 79 839 lignes de définition, 0 différence hors des listes `nom([…])` pour les types classe (12), attribut (1), scène (381) ; `base_lot1_d2seul` contre `base_lot1` : seulement 244 scènes (D1b). Les récits sont touchés parce que `conditions(recit)` appelle `conditions(individu)` : prévu par la spécification (§ 5, récits).
- I-D1b-1 : 0 violation (corpus de 160 textes), voir R4.
- Exemples du § 1 (11H(JOSEPH), JOACHIM, DENIS en/fr, FOURTEEN HOLY HELPERS, COSMAS & DAMIAN) : tous conformes sur ma propre extraction ; exemples du § 2 : conformes (UDPipe).

## 4. Régressions et performances
- plunit (avec UDPipe) sur le code d'après : `test_surete_lecteur`, `test_paires`, `test_conllu` réussis. `test_compilation_fidelite` : voir C1 (44 → 48, uniquement ce33 à ce36). Je n'ai pas relancé pytest ni les autres fichiers plunit (l'implémenteur annonce 9 échecs identiques avant/après sur pytest et aucun écart sur 10 fichiers plunit) : non vérifié par moi.
- La base `base_lot1` est à jour avec le code (`reconstruire_chaine.pl --controle` sur une copie : « chaîne à jour »).
- Temps : extraction des définitions individu/récit (23 378 lignes), exécutions successives sur la même machine : 232 s avant, 225 s après. Pas d'explosion (R-C est linéaire dans le segment, deux fois par ligne). D1b : le contrôle supplémentaire n'a lieu que pour les jetons PROPN en minuscule (rares) ; les 160 textes s'exécutent dans le même temps avant et après.

## 5. Style et CLAUDE.md
- Prolog, langage du composant (aucun nouveau langage). Commentaires en français, cohérents avec le code. Pas de variable d'environnement, pas d'état global ajouté (`b_setval` de `cles_propres/3` : existant), aucun `assert`/`retract`, aucun identifiant de modèle dans les lignes ajoutées (grep sur le diff).
- `semantique_reference/` : non touché ; ses seules occurrences de `oedipamaas/` et `tests/oracle/` sont des commentaires de non-dépendance ; aucun import.
- `fidelite:cles_propres/3` appelle les mêmes prédicats de `definitions.pl` : lecture alignée sur `conditions/7` (même en-tête pour les clés propres de la langue seule). Les prédicats appelés ne sont pas exportés ; l'appel qualifié `definitions:…` est la pratique existante du fichier.
- `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md` : la note ajoutée est exacte (noms de prédicats vérifiés).
- Chargement des quatre modules : aucun avertissement.

## 6. Non vérifié
Les mesures du § 3 de la spécification (4 000 textes, banc v3), pytest complet, les 7 autres fichiers plunit de l'implémenteur, l'écart GRAAL de A5, la compilation des requêtes (`requetes_index`) : hors de mon périmètre ou non refaits.
