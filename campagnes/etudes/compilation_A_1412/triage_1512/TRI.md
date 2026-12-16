# Tri des 13 arbitrages de HIERARCHIE.md (chantier A, phase constructive)

Rôle : architecte formel (formal-architect). Date : 15/12. Lecture seule du dépôt et de `/home/user/donnees`. Aucune
décision de la propriétaire n'est prise ici : les questions de catégorie (i) sont formulées pour elle.

Sources citées :
- [FS] `docs/FONDEMENTS_SEMANTIQUES.md`, worktree `oedipamaas-f5b-wt` (301165e) : § 2.7 (sortes de connaissances), § 2.8
  INV-NEC (décision du 15/12, F-5 (b)).
- [IN] `docs/INTEGRATION_NOYAU.md` (même worktree), § 8 : « `satisfaction.statut` ne dépend que de Q_s » ; voies 1 à 5.
- [F] `docs/FONDEMENTS.md` v2 : § 3.3 (fonction des parenthèses), § 3.4 (héritage typé), § 4.2 (désignation).
- [CC] `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md` (même worktree) : § 1 (principe), § 6 « Hors de ce lot »
  (arbitrages déjà ouverts : (d3), A3, A6, A7, « (in general) », A4), § 6.3 (§ 6.2 : arbitrage du bilan).
- [QN] `docs/QUALIFICATION_NOYAU.md`, D18 (cycle 1, 26/11) : « la personne héritée d'un récit, ajoutée comme une
  variable sans lien, dit une présence, pas une participation ; la requête n'est plus connexe et doit être partielle ».
- [PR] `/home/user/donnees/etudes/compilation_A_1412/recuperation/PLAN_RECUPERATION.md` (§ 1 lemmes L1-L7, § 5.1
  contrôles, § 6 décisions) ; [TY] `fondements/TYPOLOGIE.md` § 1.4 (sortes (a), (b), (c)), § 5.
- [P15] décisions de la propriétaire du 15/12 (citées par l'orchestrateur) : « produire progressivement des compilations
  fidèles et suffisamment riches » ; « Je préfère une couverture temporairement réduite mais sémantiquement maîtrisée à
  une couverture artificiellement élevée reposant sur des définitions affaiblies » ; « poursuivre en autonomie et
  regrouper les arbitrages scientifiques restants dans le bilan » ; F-5 option (b) puis (a).

Catégories : **(i)** arbitrage scientifique nouveau de la propriétaire ; **(ii)** décidable par l'orchestrateur (la
décision découle d'un texte cité) ; **(iii)** sans objet, ou à fusionner avec une question déjà ouverte.

## 1. Tableau de tri

| # | arbitrage | cat. | décision par défaut (ii) ou question fermée (i) |
|---|---|---|---|
| 1 | D-R0 : une règle qui ajoute une conclusion donne-t-elle une `compilee` ? | **scindé** : D-R0-éq (ii) ; D-R0-renf (i) | **D-R0-éq (ii)** : une règle qui lève une raison dont le critère écrit montre qu'elle n'était pas fondée, avec Q_s ≡ Φ (Q_s et Q_n inchangées, ou Q_s nouvelle prouvée équivalente), peut rendre la ligne `compilee`. Conditions : celles de l'option (a) de [PR] § 6 (preuve écrite et revue ; tests écrits avant, par un autre agent ; contrôles [PR] § 5.1 ; mesure sur la partition de développement du banc de compilation, figée avant l'implémentation ; note `recuperee(Regle)` ; gel A8 maintenu, donc au plus `etablissable`). Fondement : [P15] « compilations fidèles… poursuivre en autonomie » ; [FS] § 2.7 (Q_s est une condition suffisante). **D-R0-renf (i)** : voir § 2, Q1. |
| 2 | A7 : Q_n non dérivée d'un renforcement | (iii) | Absorbé par INV-NEC ([FS] § 2.8 (c) : la non-satisfaction de Q_n ne réfute rien « quand Q_s est renforcée… une compilation `partielle` devenue `compilee` ») et par F-5 (a) (compilation séparée de Q_n, décidée). Défaut : aucune règle de récupération n'écrit dans Q_n ; Q_n se calcule sur la lecture de base (SPEC_F5A § 2). Plus une question de sûreté. |
| 3 | P3 : glose ou restriction | (ii) pour le principe ; la règle de rattachement est un lot ultérieur | [F] § 3.3 a déjà fixé le traitement par fonction : désambiguïsation « garde le type », définition « fait partie de la définition », modificateur « exigé », renvoi « hors définition », alternative = disjonction. L'option (c) (tout est glose) est exclue par [P15] (affaiblissement). L'option (a) de HIERARCHIE (« domaine = sélection de sens », parenthèse abandonnée) **contredit** [F] § 3.3 et affaiblit Q_s tant que les atomes sont des lemmes (le sens est résolu par K au moment de la preuve). Défaut : une parenthèse non renvoi reste `parenthese_non_lue` (partielle) jusqu'à une règle écrite de classement **et** de rattachement ; seule la classe « renvoi biblique » est prise maintenant (lot 1, F1). À fusionner avec A-9 de l'étude des modalités. |
| 4 | A3 : présence ou participation (« D18 ») | (i) | Déjà tranché dans le sens prudent par [QN] D18 : non liée = présence, la ligne est partielle. Rendre `compilee` une personne héritée non liée ajoute une conclusion non garantie quand le libellé a un argument implicite que remplit la personne (contre-exemple ci-dessous). Q2 au § 2. Défaut : statu quo. |
| 5 | L1 : énumération, paire, rencontre ; seuil de « groupe » | (iii) | Fusion avec les arbitrages déjà ouverts A3, (d3), A6 ([CC] § 6, « Hors de ce lot ») ; la rencontre est une Q_s renforcée (L3 de [PR]) : dépend de Q1. Le seuil de « groupe » relève de la table A1 (F8) : le seuil sûr par supervaluation est le plus grand seuil admissible, ce qui est un renforcement (Q1). Défaut : partielle. |
| 6 | A2 « ~ » : voie d'expressivité | (iii) puis (i) | Déjà formulé ([PR] § 6 : A5 et R-ctx). (b) R-ctx ajoute des conclusions (sorte (c)) ; (c) étend le langage ; (a) A5 (b) tire une conclusion du parent depuis l'enfant : les trois sont de la propriétaire. Défaut : (d) statu quo. |
| 7 | E2a `sujet(X)` | (i) | Extension du langage, du noyau, du vérificateur, de l'oracle. Déjà formulé ([PR] § 6, E2a). Défaut : partielle (C3). |
| 8 | E2b défauts (INC-7), « exclusion », `non/1` pour L5 | (i) | Change la sémantique (nature `defaut`, ou négation). Déjà formulé ([PR] § 6, E2b ; « (in general) »). Défaut : partielle (C6, `metalangage(other)`). |
| 9 | `non/1`, modificateurs non intersectifs (L4, privatifs, adverbes) | (iii) avec 8 pour `non/1` ; (ii) pour l'exclusion par liste | L'extension est de la propriétaire (même question que 8 : une seule question `non/1` à deux usages). Défaut (ii), conservateur : les privatifs (liste fermée : non-, anti-, un-, in-, sans-) et les adverbes restent non couverts, donc partielle ; aucune règle W1h/W1a ne les prend. |
| 10 | Ancrage/succession dans les requêtes (L7) | (iii) | Déjà ouvert (bilan 0.4 : antériorité `non_prise_en_charge`, « en attendant `ancrage/2` » ; R-ANT). Défaut : statu quo. |
| 11 | M : métalangage (« may be attached », « specific aspects ») | (iii) | Pas une construction propre. « other representations to which the NAME… may be attached » = classe résiduelle (8, E2b) ; « representations to which the NAME… may be attached » sans « other » = désignation par le nom (12, A4) ; « specific aspects ~ X » = contexte (6). Attribution douteuse aussi : 11DD3 « Christ as adult - DD - Christ beardless » reçoit M sans métalangage visible. |
| 12 | A4 (désignation par le nom) et instanciation hors index | (iii) pour A4 ; (i) pour l'instanciation | A4 est déjà ouvert ([CC] § 6 ; [PR] § 6). L'instanciation d'un gabarit par un nom absent de l'index (S2, 10 158 occurrences d'usage) crée des notations que l'index ne contient pas : sous-question à joindre à A4 (Q3). |
| 13 | Clôture comme cinquième critère | (ii) | La propriétaire a fixé quatre critères ([P15]). La clôture ne mesure pas l'objet, mais la praticabilité de la règle : elle sort du score et reste une colonne à part, qui sert seulement à ordonner le travail à rang voisin (compétence de l'orchestrateur, « poursuivre en autonomie »). |

## 2. Questions fermées pour la propriétaire (catégorie (i))

**Q1 (D-R0-renf).** Une ligne dont la suffisante exige plus que le libellé (sorte (a) de [TY] § 1.4 : Q_s ⊑ Φ pour
toute lecture admissible, Φ ⋢ Q_s), avec la preuve écrite, peut-elle être `compilee`, la sorte étant déclarée par une
note, sans nouveau statut ?
- (a) Oui, note `renforcee(Regle)`, statut `compilee`, au plus `etablissable` (A8). Conséquences : aucun affaiblissement ;
  perte de rappel mesurée (témoins G_full non établis) ; une négation qui porte sur un conjoint ajouté écarte des
  substitutions de Q_s (`suffisante_ecartee`, portée `substitution`) : ce n'est pas une réfutation de N (D31), mais la
  sortie montre un appui négatif sur un contenu que le libellé ne porte pas ; INV-NEC n'est pas touché ([FS] § 2.8 (c)).
- (b) Non : partielle ; la récupération se limite aux équivalences (D-R0-éq). Conséquence : A1 (aspects « groupe »),
  la rencontre (L1, (d3)), les lectures avec fusion de variables restent partielles.
- (c) Un statut nouveau `compilee_renforcee` : touche le format de l'index, le codage, la sortie et le validateur.
- Recommandation : (a). La sorte (a) est conforme au nom même de Q_s ([FS] § 2.7 : condition suffisante) et ne
  produit aucune conclusion que le libellé ne garantit pas ; (c) coûte sans gain de sûreté.
- Cohérence avec INV-NEC : vérifiée. La condition « Q_n exclue (A7) » de HIERARCHIE § 7.1 n'est plus une condition de
  sûreté depuis INV-NEC ; elle reste une règle de construction de F-5 (a) (les conjoints ajoutés n'entrent pas dans Q_n).
- Cohérence avec compilee/partielle : `partielle` reste « jamais exploitable » ; une `compilee` renforcée est
  exploitable comme toute `compilee`, sous le gel A8.

**Q2 (A3).** Une personne héritée d'un récit ou d'un gabarit de personne, que la lecture ne relie à rien, peut-elle
rendre la ligne `compilee` ?
- (a) Non (statu quo [QN] D18).
- (b) Oui, par une règle déclarée « présence héritée = participation » (sorte (c), qualifiée par banc).
- (c) Oui, seulement quand le libellé est autonome (tous ses arguments sont écrits : aucun possessif, aucun passif
  sans agent, aucun nom relationnel sans complément) ; c'est alors un renforcement (sorte (a)), qui dépend de Q1.
- Recommandation : (a) maintenant ; (c) après Q1, avec un critère écrit d'autonomie.
- Contre-exemple minimal à (b) (et à la fiche 2 de HIERARCHIE qui dit « renforcée » sans condition) : 11H(KILIAN)682 en
  « their corpses are buried », Q_s = `type(corpse) ∧ propriete(corpse, bury) ∧ nom(personne, [KILIAN])`. G_min =
  Kilian debout, vivant, près de corps ensevelis d'autres personnes : Q_s est établie, Φ (les corps de Kilian et de ses
  compagnons) ne l'est pas. C'est un affaiblissement, non un renforcement.

**Q3 (A4, sous-question).** Faut-il instancier un gabarit à nom par un nom absent de l'index (« 25G41(ROSE) » hors des
notations publiées) ? (a) non ; (b) oui, sous A4 (a), avec la clé de nom exacte ; (c) oui avec variantes. Défaut : (a).

## 3. Points douteux ou erronés de HIERARCHIE.md

Les attributions viennent d'un lecteur automatique non adjugé ; je n'ai contrôlé que des échantillons ciblés
(scripts et listes dans `travail/`).

1. **A3 « renforcée » (fiche 2, § 7.4).** Contredit D18 ([QN]) : une personne héritée non liée est un affaiblissement
   dès que le libellé a un argument implicite (Q2, 11H(KILIAN)682). Le § 7.4 inverse aussi le sens : « présence
   seulement (plus forte, moins de couverture) » ; une requête de présence non liée est **plus faible** (plus de graphes
   la satisfont). Les listes de clés héritées contiennent des jetons qui ne sont pas des noms de personne : 94A1
   `['ARGONAUTS','FLEECE']`, 92D1921743 `[…,'IV',…]`, 71L2445 `['ACHAZ','EZECHIAS','JUDA']`, 11H(EDWARD)51 `[…,'ENGLAND']` ;
   `nom/2` étant disjonctif (NOYAU, D24), chacune affaiblit la condition héritée. Le classement E = 0, R = 1 de A3 est
   optimiste.
2. **S8 : 230 des 674 lignes « isolées » sont des subdivisions** (texte après la parenthèse du nom :
   12U(ANTHROPOSOPHY)1, 12U(FREEMASONRY)17, 95A(PHOENIX)68). Leur différence n'est pas lue (C4 latent, jamais évalué
   parce que la ligne est déjà partielle : L6 de [PR]) ; les `collision_de_soeurs` qu'elles portent en sont le symptôme.
   De plus, S8 ne se lève pas par un changement de statut : la Q_s actuelle est `type(x, NOM)` seul ; il faut une Q_s
   nouvelle (`type(x, NOM) ∧ type(x, GENRE)`), et son rappel est nul par définition (K ne relie pas le nom au genre).
   Le gain d'usage de S8 (3 862) est donc un gain de lignes `compilee`, pas de codes établis.
3. **L11 « garde trop large… non un chantier ».** Sur les 176 lignes isolées, beaucoup sont des pertes réelles que la
   garde attrape : 92G6 en « Ate » (la déesse) → `evenement(eat)` ; 49D433 « parallelepiped » → `evenement(parallelepip)` ;
   47A211 fr « établi » (l'établi) → `evenement(établir)` ; 41D4261 « mangle » (le nom) ; « partially buried »,
   « leaning backward », « before and after playing » (mots non couverts, jamais vérifiés par C2 puisque la ligne est
   partielle). Un critère strict n'en garde que 87, puis 73 sans collision, puis 63 sans raison de voisinage.
4. **P3, option (a)** contredit [F] § 3.3 (voir le tableau, ligne 3).
5. **Hypothèse S1 (« les raisons de voisinage disparaissent quand les causes sont levées »)** : fausse par construction
   pour une paire dont un seul côté est récupéré. Depuis [CC] § 6.2, C9 compare toute ligne qui a une suffisante, quel
   que soit son statut ; si la jumelle reste partielle avec une suffisante divergente, la divergence demeure. Exemple :
   71E315 en/fr (renvoi biblique levé des deux côtés, divergence maintenue). Les gains « en paquet » qui comptent des
   lignes à raison de voisinage sont des bornes trop hautes.
6. **V (3 126 lignes) dans les ordres gloutons** (T6, étape 2) : ces lignes dépendent de l'arbitrage, ouvert, sur le
   maintien, la restriction ou l'adjudication du § 6.2 ([CC] § 6.3, dernier point). Elles ne sont pas un gain
   disponible sans lui.
7. **D-R0 (§ 7.1)** amalgame équivalence et renforcement, et garde « Q_n exclue (A7) » comme condition de sûreté,
   rendue caduque par INV-NEC (Q1).
8. **Fiche 1 (A1), Φ visé.** La Q_s actuelle garde le « personnage générique » du gabarit avec ses contraintes de classe
   (98B(CIPUS)68 : `type(person)`, `type(history)`, `propriete(classical)`, non liés à `nom(p)`). Fusionner la variable
   générique avec `p` (L2) garderait ces contraintes : renforcement qui annule le rappel (« from classical history »
   n'est jamais dit d'une œuvre). Les retirer est une désignation ([F] § 4.2 ; A4). La table A1 n'est donc pas
   indépendante de A4 et de Q1 : elle n'est pas un lot sans arbitrage.
9. **Incohérence interne** : § 0.7 annonce 12 arbitrages, le § 7 en compte 13.
10. **M attribué sans métalangage** : 11DD3 en/fr (voir ligne 11 du tableau).

## 4. Fichiers

- Tri : ce fichier. Spécification du lot 1 : `SPEC_LOT1.md`. Extension F-5 (a) : `TRI_F5A.md`, `SPEC_F5A.md`.
- Mesures de contrôle (mes scripts, index c6745e4 lu en texte) : `travail/apres.tsv` (extraction de l'index),
  `travail/raisons.py`, `seules.py`, `f1.py`, `l11crit.py` ; listes `LOT1_candidats_F1.tsv`, `LOT1_candidats_L11.tsv`.
