# Le lexique de la négation et de la modalité dans les ressources (spécification 1.0, 26/12)

## 1. Objet

Le lecteur (`oedipamaas/socle/interpretation.pl`) décide la négation et la modalité d'une assertion à partir de mots.
Ces mots sont aujourd'hui écrits dans le moteur, sous forme de listes : `negation_det/1`, `negation_case/1`,
`negation_cc/1`, `negation_adv/1`, `negation_adj/1`, `presence/1`, `modal_adv/2`, `modal_verbe/2` et `alternative_cc/1`.
Or la règle du projet veut que ce qui est lexical aille dans les ressources, et que le moteur ne garde que la grammaire.
Cette spécification déplace ces listes en deux étapes. La première ne change aucune sortie. La seconde change des mots
et se mesure.

## 2. Deux sortes de classes

- **Les classes fermées de la grammaire** : déterminants, prépositions et conjonctions négatives, adverbes de négation,
  conjonctions d'alternative. Leur liste est finie et propre à chaque langue. On la déclare close, langue par langue,
  avec sa justification : une référence de grammaire, ou l'inventaire UD de la langue. Une classe close est un
  périmètre déclaré au sens de l'arbitrage du 25/12 : explicite, justifié et révisable.
- **Les classes ouvertes du lexique** : adjectifs d'absence, verbes et adjectifs de présence, adverbes et verbes de
  modalité. Ce sont des mots pleins. Leur appartenance à la classe est un fait de ressource, qui porte sa provenance.
  Toutes ces classes servent à **retirer** un appui (nier, modaliser). Une seule ressource leur suffit donc
  (`docs/FIGURATION_ET_MENTION.md`, § 1), comme pour les classes de la figuration.

## 3. Étape A : le déplacement, à sortie identique

- **Un module de ressource** `oedipamaas/k/lecture_lexique.pl` porte toutes les entrées des listes du § 1, sans en
  ajouter ni en retirer aucune.
  - Pour une classe fermée : `classe_close(Langue, Classe, Justification)` et `mot_grammatical(Langue, Classe, Forme)`.
  - Pour une classe ouverte : `entree_lexicale(Langue, Classe, Lemme, Valeur, Provenance)`. `Valeur` vaut `possible`,
    `probable`, `traditionnel` ou `ancien` pour la modalité, et `oui` ailleurs. `Provenance` vaut
    `declaration(lecteur_historique)` tant qu'aucune ressource ne l'atteste.
- **La langue est explicite.** Les listes actuelles mêlent le français et l'anglais. Chaque entrée reçoit sa langue.
  Le lecteur consulte la langue du texte quand il la connaît, sinon toutes les langues, ce qui est la conduite
  actuelle. Ce choix est fait ici pour que la sortie ne change pas. Restreindre la recherche à la langue du texte est
  une décision de l'étape B, et elle se mesure.
- **Les entrées sous option** (`disparu`, `manquant`… sous `OEDIPAMAAS_SURETE=negations`) restent sous la même option.
  Chacune est marquée par `condition(option_surete(negations))` dans sa provenance.
- **`interpretation.pl`** garde les prédicats `negation_det/1` et les autres comme simples accès au module de
  ressource. Il ne contient plus aucun mot de ces classes.
- **Critère d'acceptation.** Sur les bancs de la CI et sur les 288 textes de T-c5 du 25/12, les sorties sont identiques
  hors `couts_ms` et `versions`, avec et sans `OEDIPAMAAS_SURETE`. Un test vérifie que chaque mot des anciennes listes
  est présent dans la ressource, et qu'aucun mot ne s'y ajoute. Un autre vérifie qu'`interpretation.pl` ne contient
  plus ces mots.

## 4. Étape B : des classes ouvertes tirées des ressources (après l'étape A, mesurée)

- Les adjectifs d'absence, les verbes de présence et les modaux sont définis par des synsets racines de WordNet 3.0,
  déclarés un à un avec leur glose, comme dans `k/figuration_lexique.pl`. Le français passe par les liens de sens de K.
  Les entrées de `declaration(lecteur_historique)` qu'aucune racine ne couvre sont listées, et chacune est gardée ou
  retirée par une décision écrite.
- On mesure ce que change le passage des déclarations aux classes : les assertions dont la polarité ou la modalité
  change, et leurs codes. Le critère est fixé avant la mesure. Une classe tirée d'un seul sens d'un mot polysémique
  n'agit que si tous les sens du mot sont dans la classe (règle « tous les sens » de la figuration).

## 5. Hors de ce document

La portée de la négation et de la modalité (quantifieurs négatifs, conditionnel, verbes d'attitude, formules de
notice, négation avec copule) fait l'objet d'une spécification à part.
