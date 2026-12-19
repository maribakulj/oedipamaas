# Protocole X0-titre : la mesure du lot D0, partie titre (F-37)

Ce protocole est écrit et figé avant toute exécution du code D0. Il reprend X0-titre de
`R4_architectures/PROPOSITIONS_V2.md` (§ 6), restreint à la partie de la décision prise (F-37 = Q-R1 (a)). On ne mesure
que les 64 lignes de développement. La partie scellée n'est ni exécutée ni lue.

## Code comparé

- **Avant :** 16e54e6, c'est-à-dire les sorties de R3 déjà archivées (`R3_mesures/complet`, `R3_mesures/contraint`).
  Ces passages sont relancés à l'identique quand une variante leur manque.
- **Après :** la tête de `claude/r-d0-titre` après la revue. On utilise la même base, `/home/user/donnees/base_mesure_r3`,
  le même outil (`executer.py`, version r3-1, avec `--sha-attendu` pointé sur le commit mesuré) et le même mode M0.

## Variantes d'entrée

Les configurations sont celles de R3 (C1, C2, C3, C5). Les entrées dérivées sont produites avant exécution, avec la
graine 20261218 :

- **C2-perm :** `entree_titres_permutes.jsonl`, sha256 2bb149ab…7b01. Chaque ligne reçoit le titre d'une autre ligne.
  Le dérangement est sans point fixe et sans titre du même groupe.
- **C2-langue :** `entree_titre_autre_langue.jsonl`, sha256 3fa17529…95e. Chaque ligne reçoit le titre de sa ligne
  jumelle dans l'autre langue (64/64 ont une jumelle).

## Passages

1. **Complet :** les réglages par défaut de la commande.
2. **Budget seul :** budget 50 000, sans délai. Ce passage est déterministe et l'égalité y est exigée.
3. **Contraint :** délai 5 000 ms et budget 50 000, comme en R3. L'égalité n'y est pas exigée. On publie les écarts et
   leur cause : interruption ou non.

## Critères (fixés d'avance)

On appelle **sortie de figure** d'un document l'ensemble suivant : les codes et leurs statuts, les preuves, l'empreinte
du graphe (`lire_graphe.pl`), `complet`, la cause et la phase. Le champ de déclaration du titre en est exclu.

- **K1 :** sous D0, la sortie de figure de C2, C2-perm et C2-langue est égale à celle de C1, ligne par ligne, dans les
  passages 1 et 2. On attend **0 différence**. Les écarts connus sous 16e54e6 doivent disparaître :
  - `r_1_10` (fils-prodigue-taverne-F6.en) ;
  - 34F et 41A1 (mort-harold-F7.fr).
  Tout autre écart, ou le maintien de l'un d'eux, **rejette** D0.
- **K2 :** sous D0, C3 et C5 donnent 0 code sur 64 lignes. Chaque document est `complet` et porte un motif écrit (pas
  de description). Pour mémoire, 16e54e6 donnait en C3 1 017 codes sur 51 documents ; c'étaient les 82 transferts.
- **K3 :** sous D0, C1 est octet pour octet égal à C1 sous 16e54e6 dans le passage 1, et dans le passage 2 s'il a été
  exécuté sous 16e54e6 ; sinon, le passage 2 de 16e54e6 est relancé. Les champs de durée sont exclus et nommés.
- **K4 :** dans le passage 3, aucune preuve n'est appuyée sur un mot du titre, et aucune assertion n'a la modalité
  `titre`. Les écarts d'égalité avec C1 sont comptés et attribués (interruption ou non).
- **K5 :** les transferts de l'étalon (`comparer_etalon.py`) en C3 passent de 82 à 0. Ceux de C1 restent 21 : ils ne
  dépendent pas du titre, et la valeur est publiée telle quelle.
- **K6 :** C4 (`notice`, Q-R2) n'est pas concerné. Il est relancé pour montrer qu'il n'a pas changé ; tout écart est un
  constat, pas un échec.

L'étalon, la référence et ces critères ne se modifient pas d'après les sorties.

## Amendement A1 (18/12, avant toute exécution du code D0)

Le passage 1 (« complet ») garde les réglages par défaut de la commande, qui comprennent un délai de 30 000 ms (relevé dans
`versions.reglages` de R3). Un document interrompu par ce délai, dans l'une ou l'autre des exécutions comparées, n'est pas
déterministe. Pour K1 et K3, ces documents sont donc comptés et publiés à part, avec la phase d'interruption. L'égalité
déterministe est exigée sur les autres documents du passage 1 et sur **tous** ceux du passage 2 (budget seul). Un écart sur
un document non interrompu reste un rejet.

Base de l'après : la base de 16e54e6 est refusée comme périmée par le nouveau code, parce que l'empreinte du code entre dans
la chaîne de fraîcheur. On construit donc `/home/user/donnees/base_mesure_d0` avec la même commande que `base_mesure_r3`
(`PROVENANCE.md`) et le commit revu. On compare ensuite les sha256 des fichiers produits à ceux de `base_mesure_r3` ;
l'égalité est attendue pour tous les fichiers, sauf les `*.code.empreinte`. Un autre écart est publié avant toute mesure.

## Amendement A2 (18/12, avant toute exécution du code D0)

La revue a conduit à monter le protocole de sortie en 1.4 (convention semver du dépôt : un champ ajouté). K3 se lit donc
« égal hors le champ `protocole` », en plus des champs de durée. Une description lue sous un genre `titre` l'est désormais avec
le genre par défaut ; aucune ligne du banc n'est dans ce cas (C2 : genre `description`), K1 n'en dépend pas.

## Amendement A3 (19/12, avant toute exécution du code D0 sur le banc)

Les sondes de l'implémenteur ont fait apparaître un second champ qui identifie le code sans décrire la sortie :
`versions.regles`, l'empreinte des fichiers de règles. Il change à chaque commit qui touche le moteur. Pour la même
raison, `versions.base` change avec la base : `base_mesure_d0` au lieu de `base_mesure_r3`.

Ces deux champs s'ajoutent à `protocole` et aux durées dans la liste des champs exclus de K3. Ils sont nommés dans le
compte rendu, avec leurs valeurs avant et après. Aucun autre champ n'est exclu. Un écart sur un autre champ de `versions`
est publié et rejette K3.

Ligne commune à toutes les configurations : le commit mesuré est e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54, tête de
`claude/r-d0-titre` après les deux revues et les amendements de spécification A1 et A2.

## Amendement A4 (19/12, avant toute exécution du passage 2 sous D0)

Le comparateur, en lisant `avant/budget/manifeste.json`, a relevé que le passage 2 de 16e54e6 a tourné avec le délai par
défaut de la commande (`delai_ms` 30 000). Le protocole voulait pourtant un « budget seul, sans délai ». Certains documents
y ont été interrompus par délai, dont `mort-harold-F7.fr`. Ce passage n'est donc pas déterministe, et l'égalité « sur
tous ses documents » exigée par A1 n'y a pas de sens.

Correction, conforme au texte du protocole :

- **Passage 2 effectif.** On ajoute un passage 2 au délai neutralisé : budget 50 000 et `--delai-ms 3600000`, un délai
  qui n'est jamais atteint avant le budget. Il est exécuté à la fois pour 16e54e6 (`avant/budget_sans_delai`,
  `avant/perm_budget_sans_delai`, `avant/langue_budget_sans_delai` ; worktree 16e54e6, `base_mesure_r3`) et pour D0
  (`apres/…_sans_delai`, `base_mesure_d0`), avec les mêmes configurations que le passage 2. L'égalité y est exigée sur
  tous les documents.
- **Si un document y est encore interrompu,** l'interruption vient alors du budget, qui est déterministe : l'égalité
  reste exigée. Si un document y est interrompu par délai malgré tout, le fait est publié et le document est traité
  comme en A1.
- **Passages 2 existants.** Ceux qui ont tourné avec le délai de 30 000 ms (`avant/budget`, `apres/budget`, etc.) sont
  conservés et publiés, avec le traitement A1 de leurs documents interrompus. Ils ne servent plus de verdict.

Les sorties « avant » du passage 2 au délai de 30 000 ms ont été lues par le comparateur avant cet amendement. Aucune
sortie D0 du passage 2 n'avait encore été produite.

Précisions de lecture, sans changement de critère :

- K3 compare les lignes JSON relues, ordre des clés conservé. Une comparaison octet pour octet n'a pas de sens une fois
  les champs exclus.
- K4 :
  - « assertion de modalité `titre` » se lit comme un fait `modalite(_, titre)` du graphe ;
  - « preuve appuyée sur un mot du titre » se lit comme une preuve qui cite un nœud de modalité `titre` ;
  - l'indicateur lexical (mots communs avec le titre) est publié sans servir de verdict.

## Amendement A5 (19/12, après un essai à vide du comparateur sur `apres/complet`)

**Constat.** L'outil `lire_graphe.pl` (r3-1, celui d'`executer.py`) a pour contrat, écrit en tête de son fichier, de
« répéter exactement les appels du chemin du noyau ». Son empreinte doit égaler celle que portent les preuves de la
commande (`graphe(H)`). Or il code en dur le chemin de 16e54e6 : `texte_et_titre/3` puis `dit_par_le_titre/3`. Sous D0, le
noyau n'appelle plus ces prédicats : il lit `texte_de_figure/2` avec `genre_de_lecture/3`. L'outil reconstruit donc,
pour C2, un graphe que le moteur D0 ne calcule pas. L'essai à vide du comparateur l'a montré :
- les codes, statuts, preuves et empreintes citées par les preuves de C2 sont égaux à C1 ;
- les fichiers `graphes/` de l'outil r3-1 portent encore le titre.

**Correction.** On ajoute une variante, `lire_graphe_d0.pl` (dans /home/user/scratch/orchestrateur_d0/outil/). Elle
répète le chemin du noyau D0 :
- `texte_de_figure/2`, avec `genre_de_lecture/3` et le genre par défaut `inconnu` ;
- une fin de titre 0 ;
- pas d'appel à `dit_par_le_titre/3` ;
- un document sans texte de figure est écrit `sans_description`, sans graphe ;
- aucun repli : sur un code antérieur à D0, elle échoue.
Le reste du fichier est identique à r3-1.

**Sorties.** Ses sorties vont dans `apres/<passage>/graphes_d0/`. Pour les passages « avant » (16e54e6), l'outil r3-1
reste le bon.

**Contrôle de fidélité, indépendant des critères.** Pour chaque document D0 qui a au moins une preuve, l'empreinte de
`graphes_d0` doit égaler le `graphe(H)` des preuves de la commande. C'est le contrôle de `mesurer.py`, que la
reconstruction ne peut pas satisfaire par construction. Un écart rend K1 et K4 `non évaluables` pour le document
concerné, et il est publié.

**Ce qui fait verdict.** Pour K1 et K4 sous D0, l'empreinte et le graphe pris en compte sont ceux de `graphes_d0`. Les
sorties de l'outil r3-1 sur le code D0 sont publiées à titre de constat, sans verdict : elles montrent ce que l'ancien
chemin, gelé pour le raisonneur historique, produirait.

Aucun critère n'est changé. Le comparateur a vu `apres/complet` lors de l'essai à vide qui a révélé le défaut ; cet
amendement le dit.
