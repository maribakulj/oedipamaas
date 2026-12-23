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
- **Dépôt** : l'outil de classement Prolog sous `outils/sel/`, ses tests sous `tests/plunit/`, l'évaluateur Python
  sous `outils/sel/` (justification ci-dessous), ses tests ; la synthèse dans ce document, § 8, une fois mesurée.

## 7. Langages

- **Classement : Prolog**, par l'interface publique de `preference.pl`. On n'écrit pas une seconde implémentation du
  rang : on appelle celle du moteur, pour diagnostiquer B2 tel qu'il est.
- **Évaluateur : Python.** Justification écrite avant implémentation : l'évaluateur doit rester indépendant du moteur
  qu'il évalue (`ETUDE_SELECTION_CONTEXTUELLE.md`, § 2.8 et tableau des langages, « Harnais d'évaluation : Python,
  indépendance de l'évaluateur vis-à-vis du moteur »). Il ne lit que des TSV et ne charge aucun code du moteur.

## 8. Résultats

(À remplir après mesure. Les mesures défavorables sont gardées telles quelles.)
