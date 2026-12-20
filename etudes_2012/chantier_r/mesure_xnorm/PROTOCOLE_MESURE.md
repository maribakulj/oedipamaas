# Protocole de mesure X-norm du canal A⁻ des sujets déclarés

Écrit et figé AVANT tout calcul (empreinte dans `EMPREINTES.tsv`). Spécification : `docs/CANAL_SUJETS.md` § 8
(X-norm), § 7 bis (hiérarchie, corpus), §§ 4 et 5 (statuts). Corpus : `../xnorm_v2/` (protocole de corpus :
`../xnorm_v2/PROTOCOLE.md`). Rôle : ingénieur Python (mesure) ; le canal, les tables, le corpus, la clé et les
témoins ne sont pas modifiés.

Langage : Python, justifié comme **outil de mesure hors moteur** (lecture de JSONL, comptes, intervalles ; aucune
construction ni manipulation de connaissances ; `docs/ARCHITECTURE_LANGAGES.md` § 5). Le canal lui-même reste
du Prolog et n'est lancé que par sa commande.

## 1. Entrées

- Corpus : `../xnorm_v2/entree_sujets.jsonl` (180 titres, `{id, langue, titre}`) ; clé de référence de développement
  `../xnorm_v2/cle_SCELLEE_xnorm.jsonl` (P921 et P180 séparés, `*_dans_les_divisions`) et marqueurs de circularité
  `circulaire_L2`, `circulaire_table` de `../xnorm_v2/corpus.jsonl` (lus par le script de mesure seulement ; la
  clé et les marqueurs ne sont jamais donnés au canal et ne sont pas recopiés dans un dépôt).
- Témoins métaphoriques : `tests/plunit/donnees_sujets/temoins_metaphoriques.jsonl` (28 lignes), sha256
  attendu `7b10055473409026ddd235bea876cb5687f405cf44c13a8e775c361a9cc66f6b` (vérifié par le script ; arrêt sinon).
- Tables : mesure principale `/home/user/donnees/sujets/table_2012_v2/` (sans titres d'œuvres) ; comparaison
  `/home/user/donnees/sujets/table_2012/` (v1, gardée : les mesures anciennes se gardent).
- Un lancement du canal par table, sur un lot unique (180 titres du corpus puis 28 témoins, `id` disjoints),
  les déclarations étant le champ `titre` (§ 2 du canal). Les sorties brutes sont gardées.

## 2. Unité et statut retenu

L'unité est le titre. Le statut retenu est celui de la désignation de déclaration `titre` du document (une
seule attendue). Zéro désignation, plusieurs désignations `titre`, un document absent de la sortie, un statut
non reconnu, ou un refus du lot par le canal (code ≠ 0) ne sont jamais repliés sur un autre statut : ils sont
comptés à part sous `anomalies` et listés ; un refus de lot arrête la mesure et est rapporté tel quel.

## 3. Définitions

- **Désigné** : statut sérialisé commençant par `declare(` ou `designe_sous_hypothese(` (toutes variantes).
  `ambigu(...)` et `non_resolu` ne sont pas des désignations.
- **Variantes de statut** (ventilation) : `declare` ; `complet` (`designe_sous_hypothese(usage_conventionnel)`
  sans règle partielle) ; `prefixe_de_titre` ; `nom_seul`.
- **Référence d'un titre** : l'ensemble des notations de la clé : P921 seule (`p921_dans_les_divisions`), P180
  seule (`p180_dans_les_divisions`), ou l'union. La ventilation « P921 seule » porte sur les titres dont l'ensemble
  P921 est non vide (référence = P921) ; « P180 seule » sur les titres dont l'ensemble P180 est non vide
  (référence = P180) ; « union » sur les 180 (tous ont une référence non vide). Les sous-populations P921 et P180
  se recoupent (31 titres ont les deux).
- **Notation désignée** : la liste `notations` de la désignation. Un statut désigné à une seule notation
  est attendu (`ambigu` est le cas pluriel) ; si un statut désigné porte ≠ 1 notation, le titre est listé sous
  `anomalies` et est jugé juste ssi **toutes** ses notations sont justes (lecture prudente).
- **Hiérarchie (§ 7 bis)** : X est ancêtre de Y si Y commence par X et Y ≠ X, sauf si X finit par une lettre et que
  Y continue par la même lettre (lettre doublée : `11H` et `11HH` sont frères) ; une clé entre parenthèses
  (`11H(JEROME)`) ne préfixe pas une autre clé (`11H(JEROME OF PRAGUE)`). Implémentation littérale : préfixe de
  chaîne ; refus si la lettre finale de X se répète en tête du reste ; refus si X se termine par `)` et que le reste
  de Y commence par `(` ou par un caractère de clé (lecture de la seconde clause : `X` clé fermée ne préfixe
  que par la chaîne, ce qui exclut déjà `11H(JEROME)` / `11H(JEROME OF PRAGUE)`). Tout couple (désigné, référence)
  où la règle change le résultat par rapport au préfixe brut est **listé** dans les résultats, et tout cas où
  la règle paraît ambiguë sur une notation réelle est signalé sans être tranché.
- **Juste strict** : la notation désignée est égale à une notation de la référence.
- **Juste large** : égale, ou ancêtre, ou descendante d'une notation de la référence (D ancêtre de R ou R ancêtre de D).
- **Précision** = désignés justes / désignés. **Rappel** = titres avec une désignation juste / tous les titres de
  la population (dénominateur : toute la population, désignés ou non). Strict et large. Intervalle de Wilson à 95 %
  (z = 1,96) pour chaque proportion ; une précision à 0 désigné est indéfinie (`null`).
- **`ambigu`** : compté à part. On donne combien de titres `ambigu` gardent au moins une notation de référence
  parmi leurs candidates (strict, et large). Ils n'entrent ni dans les désignés ni dans les justes ; ils restent
  au dénominateur du rappel.
- **`non_resolu`** : compté.

## 4. Lignes et ventilations (toutes publiées)

Ligne **principale** : table v2, 180 titres moins les titres `circulaire_L2` ou `circulaire_table` (16 ; la clé
indique que `circulaire_table` ⊆ `circulaire_L2`, vérifié par le script), référence = union, statuts toutes
variantes. Ventilations de la ligne principale : langue (fr, en) ; référence P921 seule, P180 seule, union ;
variante de statut (précision par variante, nombre de titres justes par variante). Lignes de comparaison, sans
rien omettre : tous les 180 titres ; hors `circulaire_table` seulement ; hors `circulaire_L2` ; et les titres
circulaires seuls. Même jeu pour la table v1, avec les mêmes marqueurs de circularité (calculés sur l'extrait L2
v2 : pour v1, ils ne couvrent pas la circularité propre à l'extrait v1, dit dans les résultats).

## 5. Témoins métaphoriques

Critère **S2** (§ 8) : 0 `declare` et 0 désignation sans l'hypothèse `usage_conventionnel` (statut `declare(...)`,
ou `designe_sous_hypothese(...)` dont les arguments ne contiennent pas `usage_conventionnel`) sur les 28 témoins.
Publié aussi : le nombre de témoins désignés sous hypothèse (`designe_sous_hypothese(usage_conventionnel...)`),
attendu non nul ; ce n'est pas un échec (l'hypothèse est déclarée). Comptes `ambigu` / `non_resolu` des témoins.
À titre d'information seulement (aucun critère) : statut obtenu en regard du champ `attendu` des témoins.

## 6. Exemples

10 erreurs strictes (désigné non juste strict) de la ligne principale v2, les 10 premières dans l'ordre des `id` ;
5 `ambigu` de la même population (les 5 premiers dans l'ordre des `id`). Avec le titre, le statut, les
notations désignées ou candidates, la référence P921 et P180. Aucun jugement au-delà des chiffres.

## 7. Aucun seuil

Aucun seuil n'est fixé ; aucun verdict de rétention n'est donné (§ 8 : le seuil de Q-R4 (c) n'est pas fixé). Les
mesures défavorables sont gardées. Limites déclarées : n = 180 (cible 200 non atteinte) ; référence bruitée
(P921, P180) ; source commune Wikidata avec la table (circularité) ; P180 « dépeint » est plus large que le sujet
d'un titre.
