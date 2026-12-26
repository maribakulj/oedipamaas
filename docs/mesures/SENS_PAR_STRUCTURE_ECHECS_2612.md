# Fixer un sens par la structure de WordNet : trois échecs et leur leçon (26/12/2026)

Statut : **documentaire**. Rien n'est branché. Les jugements sont faits **par modèle**, en double et à l'aveugle.

| règle | idée | mesure | erreurs strictes (limite 4 sur 200) |
|---|---|---|---|
| C-trad (étape 2, § 4.8) | le mot et sa traduction appariée ont le même synset | 200 atomes neufs, 24/12 | 32 sur 200 |
| « hierarchie » (règle S4) | le bon sens est celui qui rejoint l'en-tête | 25 cas | 18 sur 25 |
| sens par l'arbre (`docs/SENS_LIBELLE_PAR_L_ARBRE.md`, conditions F1 à F4) | le bon sens est le seul relié par voisinage aux ascendants, à l'en-tête et aux sœurs | 200 fiches neuves, 26/12 | **112 sur 200** (les deux annotateurs d'accord) |

**Mesure L1 du 26/12.**
- 200 fiches (177 en, 23 fr), tirées après un amendement daté et écrit avant toute annotation : le premier tirage,
  non informatif, a été abandonné sans annotation.
- Le sens fixé est hors des sens admissibles dans 86 cas.
- Les 6 désaccords entre annotateurs ne changent pas le verdict.
- En français, 89 % des points ont au moins un sens que le voisinage ne peut relier (entrées DBnary sans concept,
  nœuds AAT), et la règle refuse alors de fixer : 144 points fixés seulement, sur toutes les notations.

**Leçon commune.** Un lien de WordNet entre deux sens dit qu'ils sont voisins dans une hiérarchie. Il ne dit pas
lequel le texte ou le libellé vise. Ajouter des conditions sur ces mêmes liens ne change pas leur nature. Aucune
quatrième règle fondée sur ces relations n'est proposée. La suite demande une source d'une autre sorte : le texte
lui-même, une identité attestée, ou une décision de principe sur un modèle statistique hors ligne. Une page est en
préparation pour la propriétaire.

**Conséquences**
- Le côté texte de la note (§ 7), qui reposait sur la même machine, n'est pas implémenté.
- L'option `sens_restreints` du noyau n'est pas faite.
- La décision D-1 n'a plus d'objet pour l'instant.
- Le code de la ressource reste sur la branche `claude/sens-libelle-arbre`, non fusionné.

**Données** : `/mnt/project-files/sens_arbre_2612/`, qui contient la ressource, l'amendement (sha256 c8ab396b…), les
fiches, la clé, les annotations et `RESULTAT_L1.md`, inscrits au registre.
