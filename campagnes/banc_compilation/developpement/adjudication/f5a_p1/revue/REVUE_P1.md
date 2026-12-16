# Revue ciblée F-5 (a), palier P1 : compilation séparée de la condition nécessaire

Rôle : auditeur sémantique. Objet : le worktree `/home/user/oedipamaas-f5a-wt`, branche `claude/a-f5a-necessaire`, non commitée
(`oedipamaas/socle/necessaire_separee.pl`, `requetes_iconclass.pl` (`compiler/3`), `analyse_corrigee.pl` (`note/1`),
`outils/requetes/mesurer_necessaire.pl`, `tests/plunit/test_necessaire_separee_dev.pl`). Référence : `SPEC_F5A.md`, la décision
de la propriétaire (portée syntaxique et sémantique ; signaler la limite quand la portée est incertaine ; CE22 par une règle
générale). J'ai intégré l'adjudication aveugle des 60 lignes (`f5a_adj/jugement_60.tsv`), transmise par l'orchestrateur.

Aucun fichier du dépôt n'a été modifié. Les contrôles et contre-exemples de ce dossier sont exécutables :
`verif_index.pl` (avant/après, ligne à ligne), `prov.pl` (provenance), `idem.pl` (idempotence sur l'index « après »),
`contre.pl`, `contre2.pl` (contre-exemples synthétiques), `vides.pl`, `adp.pl`, `liste.pl` (comptes sur la base),
`paliers.out` (drapeau). Les sorties sont dans les fichiers `.out` du même nom.

## Verdict

**Accepter avec corrections.** Le noyau de sûreté tient : seule Q_n change, elle n'est jamais renforcée, la règle est
idempotente et déterministe. Je ne l'ai pas seulement constaté, je l'ai prouvé sur l'index entier (§ 1). Restent quatre points
avant la fusion :
- un test existant est rouge (ce39) et contredit le § 7 de la spec ;
- le drapeau de palier se perd en silence ;
- deux mesures du § 6 manquent ou sont mal lues ;
- une voie INV-NEC (la complétude du document) n'est pas couverte par TM7.

Les défauts de portée relevés plus bas sont des défauts de la **spec** : le code en suit la lettre. Ils affaiblissent trop ou se
taisent à tort, mais ne renforcent jamais Q_n.

## 1. Invariants

| # | invariant | verdict | preuve |
|---|---|---|---|
| 1 | seule Q_n change | **conforme** | `verif_index.out` : sur les 81 394 lignes, aucun écart de clé, type, Q_s, statut, famille ou raisons propres (notes ôtées) ; aucune note sans Q_n modifiée ; aucune modification hors des types visés. Les seules lignes modifiées (1 601) ont toutes une cause (aucune « causes » vide dans `lignes_modifiees.tsv`). `fidelite:corriger_voisinage` ne lit que la suffisante (fidelite.pl:514) : C8 et C9 ne voient pas Q_n. |
| 2 | N₀ ⇒ N | **conforme, prouvé** | N₀ et N ne contiennent que `et`/`ou` d'atomes (`necessaire/2`, requetes_iconclass.pl:405 : type, nom, genre, evenement ; aucune négation). Sous la clôture existentielle des variables, une implication propositionnelle (atomes pris comme lettres) suffit. Je l'ai vérifiée : chaque clause de la DNF de N₀ rend N vraie (N monotone). 1 601 sur 1 601, 0 échec. Cela tranche les 332 et 570 `indetermine` d'`inclusion.pl`, qui manquent de K, pas de preuve. Contre-exemples cherchés sans succès : atomes renommés, variables partagées (C13), `ou` simplifié (C10), négation (C5, C16), variables externes (test dev). Les seules opérations sont des substitutions par ⊤ et des `et(A,B,…)` → `et(ou(A,B),…)`, toutes monotones. |
| 3 | les notes disent vrai, et aucune absence de note ne cache une portée incertaine | **non conforme** (défaut de spec) | Les notes présentes disent vrai : `necessaire_vide` ⇔ `Nec = aucune`, vérifié sur l'index. En revanche, des portées incertaines passent **sans note** : voir D3 à D5 (C1, C2, C17, C18). La lettre de la spec y dit « sans limite ». S'y ajoutent les parties 2 et suivantes, non lues et non signalées ; la spec l'accepte (§ 0). |
| 4 | idempotence, déterminisme | **conforme** | `idem.out` : la règle, réappliquée à chaque ligne visée de l'index « après », ne change plus rien (0 sur toutes les lignes). Le code est déterministe : `findall`, puis `sort`, pas de point de choix. Le déterminisme dépend toutefois d'une variable d'environnement non tracée (D2). |
| 5 | INV-NEC | **conforme pour le statut, à décider pour l'exploitabilité** | Le statut d'un code ne lit que Q_s (codage.pl, `statut/10`). En revanche, Q_n entre dans la complétude, voir D6. |

## 2. Défauts

### Bloquant

**D1. Un test existant est rouge, et la spec se contredit.** `test_compilation_fidelite:apres_revue:ce39_c13_contexte_together_92A_en`
échoue (`f5a_p1/tous2/test_compilation_fidelite.log`). Il exige que la nécessaire de 92A en reste la même ; elle devient `aucune`.
- Le fait d'attente étroit annoncé n'est pas dans le diff (`git status` : seul le test dev est nouveau).
- La règle (§ 3.3 A-par et § 3.4.2) impose ce changement, alors que le § 7 interdit de modifier un test existant.
- On ne fusionne pas avec un test rouge, et on ne retouche pas le golden sans une décision écrite (voir (e)).

### À corriger avant la fusion

**D2. Le palier se perd en silence et n'est pas tracé.** necessaire_separee.pl:53-59 et :65.
- `OEDIPAMAAS_NECESSAIRE_PALIERS=P1`, `p2`, `p1;p2` ou `xyz` désactivent la règle sans erreur. Contre-exemple exécuté : `paliers.out`.
- Le palier n'entre pas dans `requetes_index.code.empreinte`. Les empreintes de fichiers source de `base_avant2` (règle
  coupée) et de `base_apres2` sont identiques ; seules diffèrent les empreintes de la sortie. La commande accepterait donc
  comme « frais » un index compilé sans la règle.
- Correction : refuser toute valeur hors de {p1, vide} (puis p2), et écrire les paliers actifs dans les paramètres de
  l'empreinte (`compiler_tout.pl:43`, `Params = []`).

**D3. Mesures du § 6 manquantes ou mal lues.**
- (i) § 6.4 « notations retirées du diagnostic `sans_suffisante` ». `effets_indirects.txt` répond 0, mais ce 0 compte les
  lignes sans suffisante, ce qui n'est pas la question. Le bon compte statique : toute ligne `compilee` ou `partielle` dont
  Q_n devient `aucune` ne figurera plus jamais dans ce diagnostic (codage.pl:302, :309). Il y en a **738** (en 1 + 368, fr 4 + 365).
- (ii) § 6.4 « codes rendus incomplets par Q_n (voie 4) » : non mesuré. Voir D6.
- (iii) § 6.3 : les nécessaires vidées sortent des bornes de l'étude, 382 en et 376 fr contre 3–40 et 5–43. L'écart n'est pas
  expliqué ligne par ligne. Ma ventilation (`vides.out`) des 601 lignes vidées par la seule cause A-libre `groupe` : 106
  ADJ ou ADJ, 88 VERB ou VERB, 79 NOUN ou NOUN hors du cas « conjoints d'un mot », 9 ADP, 11 ADV, et 6 lignes « not meant or
  mentioned above ». Voir D7.

**D4. Le garde d'affaiblissement manque dans le code** (§ 3.5 et § 8 de la spec). La spec veut qu'une ligne non établie garde
N₀. Le code ne fait aucune vérification à la compilation ; seul l'outil de mesure en fait une. La spec n'est pas applicable à
la lettre, puisque `inclusion.pl` répond `indetermine` 332 fois sur 843.
- Proposition : à faire acter par l'orchestrateur, sous forme d'avenant à la spec.
- Elle remplace `inclusion.pl` par le contrôle propositionnel du § 1. Ce contrôle est exact sur ce fragment.
- Elle l'appelle comme garde dans `affiner_compilation/2`. En cas d'échec : N₀ gardée, et l'erreur signalée.
- Accessoirement, à la ligne :67, une N₀ mal formée est sautée sans signal, alors que l'en-tête (l. 38) promet un message.

### À corriger, ou à décider (défauts de la spec ; le code en suit la lettre)

**D5. « or other(s) » et « A, B or C » : la portée de liste est ignorée, et rien n'est signalé.**
- **92B181 en** (S07). Le libellé : « …by Ganymede, Hebe or others » (C1).
  - N₀ : `other ∧ GANYMEDE ∧ HEBE ∧ …` ; N : `other ∧ GANYMEDE ∧ …`, **sans note** (`lignes_modifiees.tsv`, colonne des limites : `[]`).
  - La spec dit : « l'atome du conjoint a devient ⊤, sans limite ».
- **94P31 en et fr** (S47). « Minerva, Mercury and/or other gods » (C18) : MINERVA reste exigée, sans note.
- **71A82 en** (C17). « with a stone, a club or a jaw-bone » : N = `stone ∧ ou(club, jaw-bone) ∧ …`, sans note.
  - L'exclusion des listes (« le mot avant a n'est pas « , » ») ne voit pas une liste dont les éléments ont un déterminant.
  - `liste.out` : 5 lignes de ce type, plus 94P31.
- **Remarque à l'orchestrateur** : la note n'est **pas** présente sur 92B181 en ni sur 94P31.
- **Proposition P1, qui ne renforce rien** (elle n'ajoute que des ⊤) :
  - si a est le dernier élément d'une liste, c'est-à-dire précédé de « , » directement ou à travers un DET, ou si « and/or » suit une liste :
    région = π, avec `alternative_de_portee_incertaine` (le traitement des listes « A, B or C » dans la spec) ;
  - si « other(s) » ou « autre(s) » n'a pas de nom après lui, son propre atome passe aussi à ⊤.
- 46C1695 (« motor-cycles or other two-wheeled motor-vehicles ») : garder l'hyperonyme b est juste, et ne change pas.

**D6. INV-NEC : la complétude est couplée, et TM7 ne la couvre pas.** Q_n entre dans `Complet` de chaque code (codage.pl:308).
`Complet` du document est le ∧ sur **tous** les codes, ceux `sans_suffisante` compris (sortie_noyau.pl:98).
`exploitabilite` de **chaque** code lit `DocComplet` (sortie_noyau.pl:157, :525).

Contre-exemple tiré de la lecture du code (non exécuté : il faudrait K et un budget épuisé) :
- un document a un code X établi, et une candidate Y `sans_suffisante` dont le calcul de N₀ s'interrompt (`Cn = incomplet`) ;
- avant : document incomplet, donc X n'est « pas exploitable : document incomplet » ;
- après : Q_n(Y) = `aucune`, d'où `Cn = complet`, et Y est retiré (l. 309) ; le document est complet, donc X devient exploitable.

L'inverse est possible aussi : les 253 clés ajoutées par les `ou` amènent de nouvelles candidates.

La voie existait avant ce chantier. Mais TM7 affirme que l'exploitabilité ne change pas. Il faut donc trancher : ou bien on
accepte le couplage et on le mesure (§ 6.4 (ii)), ou bien on découple. Je ne tranche pas.

**D7. Une alternative libre dont les deux conjoints sont un seul mot non nominal vide toute la nécessaire.**
- Exemples : « St. Luke painting or drawing the Madonna » (11H(LUKE)511) ; « Christ standing on or near the tomb » (73E131) ;
  « non-aggressive, friendly or neutral activities … of Venus » (92C45) ; « not meant or mentioned above ».
- La portée y est syntaxiquement sûre : deux mots de même catégorie. Le traitement en π efface pourtant LUKE, MADONNA,
  CHRIST, tomb, VENUS.
- C'est conforme à la lettre (§ 3.3 « sinon »), sûr, et noté. Mais c'est la suppression mécanique que la décision de la
  propriétaire écarte. Environ 215 des 601 vidées relèvent de ce cas.
- Correction P1 : étendre « conjoints d'un mot » à deux mots de même UPOS. La région se réduit alors à {a, b}. N₀ ⇒ N reste vraie.

## 3. Remarques

- R1 (point (b), et `adp.out`). Quand b est suivi d'un ADP, le groupe prépositionnel peut porter sur b seul (« a flask of oil »)
  ou sur les deux conjoints (« head or bust of Christ »). C'est une portée incertaine, présentée comme sûre : 36 lignes. Voir (b).
- R2 (C3). « a jug of wine or water » : la lecture étroite est choisie sans note. Elle est plausible, mais le rattachement
  n'est pas sûr. On pourrait le noter.
- R3. Pour un composé soudé (`type(woodcarver)` ← « carver »), la provenance ne couvre qu'un mot (`prov.out`, 192
  différences de forme, toutes morphologiques). Aucune n'est mal attribuée : aucun atome ne pointe vers un mot absent ni
  vers une autre partie.
- R4. Les alternatives parenthésées dont b n'a pas d'atome (S05, S06, S37) donnent une perte sûre. Je suis d'accord avec
  l'orchestrateur : c'est une amélioration constructive future (compiler C), pas un défaut P1.
- R5. Le test `test_necessaire_separee_dev.pl` est écrit par l'implémenteur : il ne remplace pas TM1 à TM8.
- R6. Le tableau du § 5 est conforme sur l'index « après », positions comprises (11F42122 en et fr, 73D631, 94N322, 42B54,
  11F4232, 73A14, 73D722, 73A52, 11D334).

## 4. Avis sur (a) à (f)

- **(a) « la, ou les, croix », « un ou des chanteurs » : conforme à la lettre, non conforme au fond.**
  - À la lettre : a est un DET, donc pas de « conjoints d'un mot », donc le « sinon » s'applique, d'où π avec une limite. La
    spec n'est pas muette.
  - Au fond : la portée est sûre (deux déterminants, aucun atome). C'est l'alternance de nombre que A-par exclut déjà.
    N₀ était juste, et 3 lignes `compilee` en fr (48C7542, 73D67141, 73D714) perdent toute leur nécessaire.
  - Correction P1 : étendre l'exception « alternance de nombre » à A-libre quand les deux conjoints ne sont faits que de
    DET, de NUM ou de quantifieurs, virgules comprises. Cela vaut pour 21 lignes.
- **(b) « a twig or a flask of oil » : un défaut ancien, mal étiqueté.**
  - Ancien : N₀ exigeait déjà oil, et N est strictement plus faible que N₀.
  - Nouveau : la règle déclare cette portée sûre (aucune note), à cause de la clause « le mot après b est … un ADP ».
  - Options, à décider : (1) une limite `alternative_de_portee_incertaine` quand b est suivi d'un ADP ;
    (2) lire le rattachement (la tête du complément est-elle b ?), et donner `ou([a, et([b, oil])])` si elle l'est.
    Ce dernier est impliqué par la N actuelle, donc encore plus faible.
- **(c) « soit … soit » et provenances incertaines touchées par une paire.**
  - « soit … soit » : la lecture est raisonnable, et un « soit » seul est sans effet (C11).
  - Provenance incertaine passée à ⊤, avec `provenance_incertaine` : c'est sûr et c'est noté.
  - Ces deux points sont à porter dans un avenant à la spec.
- **(d) Idempotence : correcte.** L'exception ne joue que si les atomes de a et de b sont déjà séparés par un `ou` dans N₀.
  Elle ne peut donc qu'éviter un affaiblissement déjà acquis. Le contrôle est fait sur tout l'index (`idem.out`).
- **(e) 92A : `aucune` est bien ce que la spec impose.**
  - A-par : l'antécédent « Vesta » est précédé de « , », donc sa région est {Vesta}.
  - Selon le § 3.4.2, un `ou` qui contient ⊤ devient ⊤, ce qui donne `aucune` et `necessaire_vide`.
  - C'est sûr. Pour 92A, ce n'est pas nécessaire : « together » exige déjà Jupiter, ce qui implique N₀. Mais on ne peut pas,
    à partir de N₀ seule, distinguer ce `ou` de liste d'un vrai « A or B (or C) ».
  - Défendable comme règle générale. Le conflit avec ce39 se règle par D1.
- **(f) Oui, les clés de Q_n servent à la recherche des candidates** (codage.pl:97-101, mode non exhaustif).
  - Les clés de Q_s ne changent pas. Toute Q_s établie est atteinte par une clé de Q_s (le contrat de `cles_du_graphe`). Le
    rappel des codes établis, candidats ou écartés est donc intact.
  - Ce qui peut changer : les entrées `sans_suffisante`, et, par D6, la complétude du document.
  - Mesure avant la fusion, sur le corpus de développement seulement : comparer avant et après, en mode non exhaustif puis
    exhaustif, (1) l'égalité des codes de statut ≠ `sans_suffisante`, (2) la différence de `sans_suffisante`, (3) les
    changements de `complet`, du document et du code, et d'`exploitabilite`.

## 5. Ce qui relève d'une décision

**De l'orchestrateur** (dans le cadre de la décision de la propriétaire, qui demande d'identifier la portée) :
- D1 / (e) : écrire pour ce39 un fait d'attente tiré de la spec et non de la sortie, avec trace ; ou bien affiner A-par.
- D4 : un avenant à la spec qui remplace le contrôle par `inclusion.pl` par le contrôle propositionnel, assorti d'un garde.
- D5, D7, (a), (b) : des avenants de portée, avec leurs options ci-dessus. Tous sont des affaiblissements ou des identités,
  et préservent N₀ ⇒ N.

**De la propriétaire** :
- D6, au choix :
  - (1) on accepte que Q_n change la complétude du document, donc l'exploitabilité, et on la mesure ;
  - (2) on découple : `complet` du document ne lirait que les calculs de la suffisante, et la nécessaire interrompue ne
    serait dite que dans `satisfaction.necessaire` ;
  - (3) on garde N₀ pour le calcul de la complétude.
- Sortie `necessaire: null` : elle confond `aucune` et un calcul interrompu (spec § 8 ; D32). Elle touche désormais 738
  lignes de plus.
