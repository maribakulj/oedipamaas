# Diagnostic X7.1 de la sélection des sens, sur les pilotes SEL : spécification (23/12)

> **Statut.** Spécification écrite avant tout calcul et toute annotation. Les occurrences annotées des deux pilotes SEL
> (`sel_jeu/pilote/annotations_E11_50`, `annotations_E11_51_80`) servent ici de **données de développement** : les
> chiffres qui en sortiront orientent les politiques à essayer, ils ne mesurent **aucun gain**. Le recoupement de ces
> textes avec la qualification n'est pas vérifié (SEL.Q4). Aucun texte de P-réel n'y figure. Les jugements sont des
> jugements de modèle, sans validation humaine. Cette spécification suit `docs/ETUDE_SELECTION_CONTEXTUELLE.md`
> (§ 3.1, § 4.6, § 5.3, X7.1).

## 1. Objet

On veut savoir **ce qui ne va pas dans le sens mis en tête aujourd'hui**, avant d'écrire une politique. X7.1 répond à
une question : parmi les occurrences où le sens de tête est inacceptable (N@1), quelle part tient à l'inventaire ou à
l'alignement de K (E1), quelle part à un sens réel hors contexte (E2), quelle part à un sens réel hors du champ
iconographique (E3) ? Seuls E2 et E3 sont à la portée d'une politique de classement. E1 relève de la correction de K.

**Règle de décision de l'étude** (X7.1), appliquée ici à titre indicatif seulement, faute de jeu indépendant : si
E2 + E3 < 30 % des N@1 de B2, la priorité va à l'inventaire et à l'alignement de K, et les expériences contextuelles
X7.3 à X7.8 attendent. Sur des données de développement, ce résultat **oriente** l'ordre des travaux. Il ne tranche pas.

Rien ici ne retire un sens, ne touche au noyau ni n'entre dans le K de production.

## 2. Les classements comparés

On classe les sens candidats de chaque occurrence annotée. Le classement est **projeté sur l'occurrence** : on ignore
les interactions entre atomes d'une même preuve (§ 7.6 de `POLITIQUE_PREFERENCE.md`). C'est une limite déclarée.

- **L n'entre pas dans la projection** (rectifié le 23/12, avant tout calcul). La spécification initiale approchait la
  clé primaire L du noyau par le fondement du sens (0 si attesté, 1 sinon). L'implémenteur a montré, en lisant
  `hypotheses_d_appui/5` et sur un K jouet, que cette approximation est fausse : L compte aussi chaque pas d'inclusion
  non certain du chemin de S0 au type demandé (les 25 584 faits `inclus` du K d'E11 sont tous des hypothèses), et en R1
  il est égal pour tous les sens. L dépend donc du type demandé par la requête, que l'occurrence seule n'a pas. On ne le
  simule pas. X7.1 diagnostique **la clé de la politique**, à L égal ; l'effet sur les preuves réelles, L compris, est
  l'objet de X7.10. La variante « fondement » est rapportée à part, sous le nom B2-f, comme indication, jamais comme
  l'ordre du noyau.
- **B3, l'ordre historique** projeté : l'ordre standard du nœud K (le départage du noyau à hypothèses égales).
- **B2, le rang de traduction cumulé** : (clé, ordre standard du nœud K), où la clé est celle que rend
  `preference:cle_candidat(rang_traduction_cumule, ctx(LT, LT), candidat(Atome, appui(_, _, _, chemin(W, [S0])), [], 0), Cle)`,
  après `preference:preparer_politique(rang_traduction_cumule, Base, _)`. Atome est un atome de la catégorie du sens
  (`type` pour n, `propriete` pour a, `evenement` pour v, `relation` pour r), W le lemme de la feuille, S0 le nœud K.
  L'index : celui de l'état E11 (`rejeu_e11/pref/base/rangs_sens.pl`) est refusé par le code de `main`, parce que
  `empreinte_code.pl` a changé (P6). On l'a reconstruit avec le code de `main` dans
  `sel_jeu/x7_1/base_rangs_main/` : son `rangs_sens.pl` est identique octet pour octet à celui d'E11 (sha256 `15944d9e…`).
  On emploie ce dernier, sans dérogation.
- **B2-f** : (fondement, clé, nœud), avec fondement 0 si attesté, 1 sinon. Indicatif (voir ci-dessus).
- **B1, le premier sens** : en anglais, la clé de B2 est déjà le numéro de sens WordNet du mot lui-même (§ 7.3 de
  `POLITIQUE_PREFERENCE.md`) : B1 et B2 coïncident par définition, on ne calcule pas B1. En français, l'étude ne le
  définit que par le rang du synset dans K ; on ne le calcule pas non plus.
- **B0, l'aléatoire** : l'espérance exacte sur tous les ordres.

Les ex æquo résiduels de B2 (même clé) sont départagés par l'ordre standard du nœud, comme dans le noyau. On
rapporte **en plus** la valeur moyenne sur le groupe de tête (espérance sur les ordres des ex æquo), pour montrer ce
que ce départage arbitraire décide (M3 de `POLITIQUE_PREFERENCE.md`).

## 3. La référence de développement

- **Étiquette finale** d'un couple (occurrence, sens) : l'étiquette commune des deux annotateurs s'ils s'accordent ;
  sinon, celle de `phase2_decision.tsv` de l'arbitrage. L'évaluateur **vérifie** que chaque désaccord a une décision de
  phase 2, et que chaque décision porte sur un désaccord. Toute autre situation est une erreur, pas un repli.
- **Occurrences exclues** : celles qu'un annotateur ou l'arbitre a marquées X (lemme ou catégorie mal analysés). Elles
  sont comptées et rapportées, pas évaluées. Une occurrence marquée M (aucun sens ne convient) reste évaluée : aucune
  politique ne peut y avoir A@1.
- **Lignes sans étiquette** : comptées et listées. Si l'une n'est pas une ligne d'occurrence X, l'évaluateur s'arrête.

## 4. Les mesures (par langue, puis par catégorie et par classe d'ambiguïté)

- **A@1** strict (sens de tête A) et indulgent (A ou P) ; **N@1** (sens de tête N) ; **I@1**.
- **Abstention** : part des occurrences où le groupe de tête de B2 contient tous les sens (aucune information).
- **Oracle** : part des occurrences où au moins un sens est A (borne de toute politique de classement), et part M.
- **Intervalles** : bootstrap par texte (les occurrences d'un même texte ne sont pas indépendantes), 10 000
  rééchantillonnages, graine fixée et écrite, percentiles 2,5 et 97,5. Ce sont des intervalles **descriptifs** sur un
  échantillon de développement ; ils ne fondent aucune garantie.

## 5. Le typage des erreurs (annotation)

- **Ce qu'on type** : chaque couple (occurrence, sens) dont le sens est en tête sous B2 **ou** sous B3 et dont
  l'étiquette finale est N. On type aussi, pour contrôle, un **tirage de 20 % des autres couples N** des mêmes
  occurrences (graine `20261223:x7_1`), mêlés aux premiers dans un ordre aléatoire : l'annotateur ne sait pas quels
  couples sont en tête d'une politique.
- **Ce qu'il voit** : le texte avec l'occurrence marquée, le lemme, la catégorie, la glose WordNet ou la définition
  DBnary, les libellés du sens (lemmes anglais et français, comme dans les feuilles du pilote : sans eux, un concept AAT
  sans glose n'est pas identifiable), et l'étiquette finale N. Ni rang, ni politique, ni nœud, ni notation, ni sortie du moteur.
- **Étiquettes** : E1 (ce n'est pas un sens de ce mot dans la langue : défaut d'inventaire ou d'alignement), E2 (sens
  réel du mot, que ce texte exclut), E3 (sens réel du mot, étranger au vocabulaire des descriptions d'œuvres, quel que
  soit le texte), avec une justification d'une ligne. E1 l'emporte : un sens qui n'est pas un sens du mot est E1 même
  s'il est aussi hors du champ. Entre E2 et E3, on demande : « ce sens serait-il acceptable dans une autre notice
  d'œuvre ? » Oui : E2. Non : E3.
- **Dispositif** : deux agents `semantic-annotator` à l'aveugle, dans des dossiers distincts ; les désaccords sont
  tranchés par un arbitre (`semantic-auditor`) en deux phases, comme au pilote. On publie l'accord brut et le κ de Cohen
  par langue. Ce sont des jugements de modèle.

## 6. Les sorties

- **Données** (hors dépôt) : `campagnes_1912/sel_jeu/x7_1/` : `classements/` (une ligne par couple : occurrence,
  sens, clé B2, fondement, rangs B2, B2-f et B3), `typage/` (feuilles, annotations, arbitrage, scellés), `mesure/`
  (`resultats.json`, `RESULTATS_X7_1.md`), `MANIFESTE.json` (commit, empreintes de l'index, des feuilles et des
  annotations), `SHA256SUMS`.
- **Dépôt** : l'évaluateur Python sous `outils/sel/` (justification ci-dessous), ses tests ; la synthèse dans ce
  document, § 8, une fois mesurée.
- **Hors dépôt** (rectifié après la revue) : l'outil de classement Prolog et ses tests, sous `sel_jeu/x7_1/outils/`. Il
  appelle `preference:cle_candidat/4`, et l'invariant « un seul point d'appel » (`POLITIQUE_PREFERENCE.md` § 4.2) est
  vérifié par des tests statiques sur tout `oedipamaas/` et `outils/` (`test_preference_spec.pl`). On ne touche ni à ces
  tests ni à cet invariant : l'outil de diagnostic devient un script de campagne, qui charge le moteur d'un dépôt donné
  (`--depot`) et inscrit au manifeste son commit et son état. Une politique destinée au moteur, elle, s'enregistre dans
  `preference.pl` et passe par le point d'appel du noyau.

## 7. Langages

- **Classement : Prolog**, par l'interface publique de `preference.pl`. On n'écrit pas une seconde implémentation du
  rang : on appelle celle du moteur, pour diagnostiquer B2 tel qu'il est.
- **Évaluateur : Python.** Justification écrite avant implémentation : l'évaluateur doit rester indépendant du moteur
  qu'il évalue (`ETUDE_SELECTION_CONTEXTUELLE.md`, § 2.8 et tableau des langages, « Harnais d'évaluation : Python,
  indépendance de l'évaluateur vis-à-vis du moteur »). Il ne lit que des TSV et ne charge aucun code du moteur.

## 8. Résultats (23/12, données de développement)

Tout ce qui suit est **exploratoire** : 150 occurrences évaluées (fr 73 sur 43 textes, en 77 sur 46 textes ; 4 occurrences X
exclues, 2 occurrences M), jugements de modèle, intervalles descriptifs (bootstrap par texte). Aucun gain n'est mesuré.
Détail : `sel_jeu/x7_1/mesure/RESULTATS_X7_1.md` et `resultats.json` (hors dépôt).

**Les outils.** Le classement (`sel_jeu/x7_1/outils/classer_pilote.pl`, hors dépôt, § 6) appelle l'interface publique de `preference.pl` sur l'index
reconstruit avec le code de `main` (identique octet pour octet à celui d'E11). Deux exécutions donnent le même TSV.
L'évaluateur (`outils/sel/evaluer_x7_1.py`) est indépendant du moteur. Tests écrits d'après cette spécification par un
autre agent : 34 plunit et 1 test de chaîne pour le classeur (hors dépôt, à lancer avec `OEDIPAMAAS_DEPOT` ; la CI ne
les exécute pas), 69 pytest pour l'évaluateur (`tests/sel/test_evaluer_x7_1.py`), tous verts. Selon l'agent de tests,
12 défauts introduits dans des copies des outils ont été détectés ; ce compte n'est pas revérifié. Une première version
plaçait le classeur dans le dépôt : elle faisait échouer deux tests statiques de `test_preference_spec.pl`, d'où son
déplacement.

**Le sens de tête** (A@1 strict, N@1, en %) :

| | fr A@1 | fr N@1 | en A@1 | en N@1 |
|---|---|---|---|---|
| B0 (aléatoire) | 29,2 | 57,2 | 26,6 | 57,7 |
| B2 (rang de traduction) | 46,6 [33,3 ; 60,6] | 38,4 [23,9 ; 51,7] | 61,0 [49,3 ; 72,2] | 23,4 [14,3 ; 32,9] |
| B2-f (indicatif) | 47,9 | 28,8 | 61,0 | 23,4 |
| B3 (ordre historique) | 35,6 | 58,9 | 29,9 | 57,1 |
| oracle (au moins un sens A) | 94,5 | | 97,4 | |

- B2 abstient (groupe de tête = tous les sens) sur 9,6 % des occurrences fr et 1,3 % en. En fr, 44 % des couples n'ont pas
  de rang (clé `r(1,0)`) ; en en, 3,4 %.
- En verbe fr, B3 met un sens N en tête 14 fois sur 15 ; B2, 7 fois.
- B2-f (fondement attesté d'abord) baisse N@1 fr de 38 % à 29 %, mais fait monter I@1 fr de 1,4 % à 13,7 % et baisser
  l'A@1 indulgent de 60,3 % à 57,5 %. Il n'est pas l'ordre du noyau : à ne pas lire comme un gain disponible (§ 2).
- L'espérance sur les ex æquo de B2 change peu les valeurs (fr A@1 45,4 %, N@1 39,6 %) : le départage arbitraire par le
  nœud ne décide presque rien en moyenne.

**Le typage des erreurs.** 289 couples typés (fr 156, en 133) : les N en tête de B2 ou de B3, plus 20 % des autres N en
contrôle, mêlés. Accord des deux annotateurs : fr 152/156 (κ 0,95), en 133/133 ; 4 désaccords arbitrés en deux phases,
aucun changement entre les phases. Le κ anglais vaut 1 (accord total).

| N@1 | effectif | E1 (inventaire) | E2 (contexte) | E3 (hors champ) |
|---|---|---|---|---|
| B2, fr | 28 | 5 (18 %) | 23 (82 %) | 0 |
| B2, en | 18 | 1 (6 %) | 17 (94 %) | 0 |
| B3, fr | 43 | 21 (49 %) | 21 (49 %) | 1 |
| B3, en | 44 | 0 | 39 (89 %) | 5 (11 %) |
| contrôle (autres N), fr | 97 | 34 (35 %) | 58 (60 %) | 5 (5 %) |
| contrôle (autres N), en | 73 | 0 | 62 (85 %) | 11 (15 %) |

**Lecture.**
- La règle indicative de l'étude (E2 + E3 < 30 % des N@1 de B2) n'est **pas** atteinte : E2 + E3 vaut 87 % [75 ; 96]. Les
  erreurs de tête de B2 sont presque toutes des **sens réels hors contexte**. Le contexte peut donc les corriger, et les
  expériences contextuelles ne sont pas suspendues.
- **E3 est nul en tête de B2.** Un a priori de domaine iconographique seul (la partie « domaine » de X7.2) n'a presque
  rien à corriger en tête ; il pourrait servir plus bas dans l'ordre (contrôle : 5 % fr, 15 % en).
- **E1 pèse en français** : 18 % des N@1 de B2 et 35 % des autres N. L'ordre historique met un défaut d'alignement en tête de
  21 occurrences fr (49 % de ses 43 N@1) ; le rang de traduction n'en laisse que 5, soit 16 de moins sur 21. Les autres relèvent de la correction de K
  (alignements WOLF et DBnary), pas d'une politique.
- Prochaine étape : une politique **contextuelle** composée avec B2 (X7.3 domaines à profil de texte, X7.4 Lesk étendu),
  évaluée d'abord sur ces mêmes données de développement, puis seulement sur le jeu principal.

**Limites.** Petit échantillon (46 N@1 de B2) ; textes du pilote dont le recoupement avec la qualification n'est pas
vérifié ; jugements de modèle ; projection sur l'occurrence, sans L. Les annotateurs ont signalé que la consigne ne
tranche pas le doute E1/E2 (locutions, pronominaux, abréviations) ; l'arbitre a proposé une règle, gardée pour une
version suivante de la consigne et non appliquée rétroactivement (`sel_jeu/x7_1/typage/arbitrage/`). La question des
spécimens d'histoire naturelle comme « notices d'œuvre » (E2 ou E3) reste ouverte ; elle touche un couple.
