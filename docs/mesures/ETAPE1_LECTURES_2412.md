# Étape 1 de l'audit : lire les libellés en lectures multiples (24/12/2026)

Statut : **infrastructure livrée non branchée, après un résultat négatif.** Aucun module existant ne charge `lectures*`.
Le comportement de main ne change pas.

## 1. Ce qui a été essayé

L'étape 1 du chemin vers la V1 consistait à remplacer, pour les libellés Iconclass, « une analyse, un graphe » par « un
ensemble factorisé de lectures admissibles ». Les lectures que contredit un principe général sont écartées, et l'on
compile ce qui reste. La spécification (v0.5, hors dépôt, dossier de données `etudes/etape1_2412/`) suit
`docs/PRINCIPES_INTERPRETATION.md` § 2 et `docs/INTERPRETATIONS_ADMISSIBLES.md`.

- **Représentation.** Faits contextualisés (Maxwell et Kaplan 1991) : `choix/3`, `fait_en/2`, `exclu/2`, `prefere/2`.
- **Suffisante.** Conjonction des options restantes, à variables partagées (∃x∀r). Elle est plus forte que la
  supervaluation, donc sûre (T1 de la revue formelle).
- **Nécessaire.** À contextes imbriqués (T2). La forme plate « noyau ∧ un `ou` par site » est fausse quand des sites
  dépendent l'un de l'autre (contre-modèle CM1).
- **Statut `compilee`.** Il faut un témoin admissible, et des sous-arbres d'options syntaxiquement identiques, la
  localité des variables étant jugée par leurs occurrences. Que deux formules closes soient équivalentes au sens
  d'`inclusion.pl` ne suffit pas : échanger agent et patient donne deux formules équivalentes une fois closes, dont la
  conjonction est strictement plus forte. Sinon, abstention nommée (`lectures_en_desaccord/1`,
  `aucune_lecture_admissible/1`, `trop_de_lectures/1`).
- **Préférences hors du calcul.** La similitude des sortes (P2) et l'accord entre pronom et antécédent ne font que
  préférer (PRINCIPES 1.1).
- **Premier incrément.** Coordination (portée, distribution, union ou coprésence) et arbre (antécédent d'un possessif
  chez un ancêtre). Les conventions d'écriture d'Iconclass sont déclarées dans un adaptateur séparé : une classe est
  l'union de ses rubriques ; dans une scène, « and » marque la coprésence ; un possessif renvoie à l'ancêtre le plus
  proche.

## 2. Mesure d'arrêt, fixée d'avance, et résultat

- **Critère.** La part `compilee` des scènes et des classes devait au moins doubler dans chaque langue, et l'on
  tolérait au plus 4 fausses sur 200 nouvelles définitions par langue.
- **Base.** Celle du 24/12 (main 0a6b919e, puis df444a62 pour le code). Lignes de type scène ou classe ayant une
  requête.

| Langue | avant | après branchement | seuil |
|---|---|---|---|
| anglais | 16,70 % | 16,65 % | 33,4 % |
| français | 18,08 % | 17,95 % | 36,2 % |

**Échec**, alors même que les conventions d'Iconclass étaient appliquées en exclusion. Autres effets constatés :

- 56 lignes passent de `compilee` à `partielle`, 19 font le chemin inverse ;
- la compilation passe de 250 à 472 s ;
- le noyau ne termine plus sur les lignes à coordinations multiples (forme conjonctive au-delà de 4 096 clauses sur 179
  lignes) ;
- des tests historiques changent.

Le jugement de fidélité n'a pas eu lieu, puisque la mesure d'arrêt était déjà manquée.

## 3. Cause

Les lignes cumulent les défauts. La coordination ne bloque, à elle seule, que peu de lignes. L'audit estimait que
73 % des scènes et classes étaient « touchées » par la coordination ou l'arbre : ce chiffre surestimait le gain.

Sur main, voici le nombre de lignes `partielle` qu'une seule raison bloque (outil : `raison_unique.pl`, archivé avec
les mesures).

| raison | anglais | français |
|---|---|---|
| non_lie | 1 181 | 1 244 |
| divergence_des_langues | 1 103 | 1 702 |
| aspect_non_lie_a_la_personne | 812 | 966 |
| parenthese_non_lue | 784 | 838 |
| non_couvert | 590 | 309 |
| personne_heritee_non_liee | 298 | 334 |
| coordination_non_resolue | 158 | 151 |
| toutes raisons uniques | 5 368 | 6 163 |

Doubler demanderait environ 3 540 lignes de plus en anglais et 3 950 en français : aucune raison n'y suffit seule. Les
trois raisons de rôle (non_lie, aspect non lié, personne héritée) relèvent d'un même mécanisme d'attribution des
rôles. Elles bloquent seules 2 291 lignes en anglais et 2 544 en français, ce qui en fait la suite retenue.

## 4. Ce que la PR apporte

- **Modules** : `oedipamaas/socle/lectures.pl` (général, rien d'Iconclass), `lectures_grammaire.pl`,
  `lectures_compilation.pl`, `lectures_sortie.pl` (forme de sortie vers l'étape 2), l'adaptateur
  `lectures_iconclass.pl`, et l'outil `outils/requetes/sortie_lectures.pl`. `sortie_ligne/3` et l'outil appellent le
  branchement, absent de main : ils ne servent pas tant que rien n'est branché.
- **Tests** : unitaires (`test_lectures*.pl`) et d'acceptation indépendants, écrits d'après la spécification
  (`test_lectures_spec.pl`, 89 tests, dont les contre-modèles de la revue formelle). Tous passent.
- **Revue ciblée.** La suffisante et la nécessaire ont été comparées à un oracle sur 12 300 formes aléatoires : elles
  sont toujours équivalentes, avec le même statut. Le résultat ne dépend pas de l'ordre des faits. Deux défauts relevés
  par la revue ont été corrigés : localité des variables jugée sur le nom (contre-exemple CE2), et coût exponentiel du
  vidage d'un site profond (CE3).

## 5. Limites déclarées

- **Lectures non produites** : énumération, thème, relation, apposition, reformulation. Elles ne sont pas exprimables
  dans le langage des requêtes.
- **Ancêtres de type scène** : ils ne donnent aucune personne pour P5.
- **Champ `Parent` de la sortie** : il vaut toujours `aucun`.
- **Convention K `d30`** : elle n'est pas inscrite dans l'empreinte de sortie.
- **Coût** : il reste exponentiel au pire quand des exclusions croisent des branches de l'arbre.
- **Branchement** : il demande d'abord une borne sur la forme conjonctive. La borne actuelle, 4 096 sur les arités,
  ne protège pas la réfutation.
- **Décision de la propriétaire en attente** : la rencontre de lectures ordonnées par implication serait une
  suffisante renforcée (F-28), plafonnée à `etablissable`.

## 6. Données

Toutes hors du dépôt : `/mnt/project-files/etape1_2412/` (spécification, étude, revue formelle) et `increment1/`
(rapports, mesures, `lignes_changees.tsv`, `lectures_index.pl.xz`, `raison_unique.txt`, revue ciblée), avec
`SHA256SUMS`. Branches d'archive : `claude/project-thread-fg1g4c-etape1` (version branchée) et `-etape1-tests`.
