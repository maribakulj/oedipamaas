# Le lexique de la négation et de la modalité dans les ressources (spécification 1.5, 27/12)

## 1. Objet

Le lecteur (`oedipamaas/socle/interpretation.pl`) décide la négation et la modalité d'une assertion à partir de mots.
Ces mots sont aujourd'hui écrits dans le moteur, sous forme de listes : `negation_det/1`, `negation_case/1`,
`negation_cc/1`, `negation_adv/1`, `negation_adj/1`, `presence/1`, `modal_adv/2`, `modal_verbe/2`, `alternative_cc/1`, et la liste `[not, pas]` de `nie_jeton/4` (négation d'un
groupe nominal, sous l'option `negations`).
Or la règle du projet veut que ce qui est lexical aille dans les ressources, et que le moteur ne garde que la grammaire.
Cette spécification déplace ces listes en deux étapes. La première ne change aucune sortie. La seconde change des mots
et se mesure.

## 2. Deux sortes de classes

- **Les classes grammaticales** : déterminants, prépositions et conjonctions négatives, adverbes de négation,
  conjonctions d'alternative. Leur liste est finie et propre à chaque langue, mais les listes actuelles ne sont pas
  complètes (« non », « guère » manquent). Elles ne sont donc **pas déclarées closes** : une clôture serait un périmètre
  au sens de l'arbitrage du 25/12, et demande une justification vérifiée, une méthode et des limites. Comme ces classes
  ne servent qu'à retirer un appui, aucune clôture n'est nécessaire à leur usage. La clôture, si on la veut, est une
  étape ultérieure, vérifiée contre une référence de grammaire ou l'inventaire UD de la langue.
- **Les classes ouvertes du lexique** : adjectifs d'absence, verbes et adjectifs de présence, adverbes et verbes de
  modalité. Ce sont des mots pleins. Leur appartenance à la classe est un fait de ressource, qui porte sa provenance.
  Toutes ces classes servent à **retirer** un appui (nier, modaliser). Une seule ressource leur suffit donc
  (`docs/FIGURATION_ET_MENTION.md`, § 1), comme pour les classes de la figuration.

## 3. Étape A : le déplacement, à sortie identique

- **Un module de ressource** `oedipamaas/k/lecture_lexique.pl` porte toutes les entrées des listes du § 1, sans en
  ajouter ni en retirer aucune.
  - Pour une classe grammaticale : `classe_grammaticale(Langue, Classe, Cloture)`, avec `Cloture = non_etablie`, et
    `mot_grammatical(Langue, Classe, Forme)`. La liste de `nie_jeton/4` devient la classe `negation_nominale`.
  - Pour une classe ouverte : `entree_lexicale(Langue, Classe, Lemme, Valeur, Provenance)`. `Valeur` vaut `possible`,
    `probable`, `traditionnel` ou `ancien` pour la modalité, et `oui` ailleurs. `Provenance` vaut
    `declaration(lecteur_historique)` tant qu'aucune ressource ne l'atteste.
- **La langue est explicite.** Les listes actuelles mêlent le français et l'anglais. Chaque entrée reçoit sa langue ;
  une graphie commune aux deux langues reçoit deux entrées, et un accès ne rend qu'une solution par mot. À l'étape A,
  le lecteur consulte **toutes les langues**, comme aujourd'hui, pour que la sortie ne change pas. Restreindre la
  recherche à la langue du texte est une décision de l'étape B, et elle se mesure.
- **Les entrées sous option** (`disparu`, `manquant`… sous `OEDIPAMAAS_SURETE=negations`) restent sous la même option.
  Leur provenance est `[declaration(lecteur_historique), condition(option_surete(negations))]`. Un accès à variable
  libre énumère toutes les entrées (le `memberchk` actuel n'en rendait qu'une : aucun appelant ne s'en servait).
- **`interpretation.pl`** garde les prédicats `negation_det/1` et les autres comme simples accès au module de
  ressource. Il ne contient plus aucun mot de ces classes.
- **Les verbes d'existence** (1.2, revue du 26/12) : `memberchk(LV, [exister, exist])`, à côté de `presence/1` dans
  `interpretation.pl`, est déplacé aussi, dans une classe ouverte `existence` (`exister` fr, `exist` en), avec la même
  provenance. Il n'est pas versé dans `presence` : les autres appelants de `presence/1` ne changent pas.
- **Traçabilité** (1.2, revue du 26/12) : `k/lecture_lexique.pl` entre dans l'empreinte `versions.regles` sur **les
  deux chemins**, celui du noyau (`regles_noyau/2`) et le chemin historique (`versions/2`). Avant le déplacement, ces mots
  étaient dans `interpretation.pl`, haché sur les deux chemins. Un test vérifie que modifier le lexique change
  l'empreinte de chaque chemin.
- **Critère d'acceptation.** Sur les bancs de la CI et sur les 288 textes de T-c5 du 25/12, les sorties sont identiques
  hors `couts_ms` et `versions`, avec et sans `OEDIPAMAAS_SURETE`. Un test vérifie que chaque mot des anciennes listes
  est présent dans la ressource, et qu'aucun mot ne s'y ajoute. Un autre vérifie qu'`interpretation.pl` ne contient
  plus ces mots.

**Critère exécuté (26/12, sur la tête 2245c2cc contre main e210223f).** Les 288 textes de T-c5 du 25/12 sont passés
quatre fois : main et la branche, sans `OEDIPAMAAS_SURETE` et avec ses sept options (`certain`, `citations`, `doute`,
`modalites`, `negations`, `nombres`, `portees`). Les deux bras emploient la même base, une copie de
`base_ref_2612b` acceptée périmée (`OEDIPAMAAS_INDEX_PERIME=accepter`), dont la revue de la PR #139 a montré que la
reconstruction donne des index identiques à l'octet. 280 sorties sur 288 sont identiques, hors `couts_ms` et `versions`.
Les 8 autres sont des documents interrompus par le délai d'un côté au moins. Relancés seuls avec un délai de 300 s, ils
s'achèvent tous, et leurs sorties sont identiques dans les deux réglages. Les bancs de la CI passent. Les sorties sont
archivées dans `/mnt/project-files/figuration_2512/lexique_288_2612.tar.xz`, à usage interne.

**Classes ajoutées pour la portée (1.3 à 1.5), à implémenter (pas encore sur main).** Ces classes grammaticales servent aux options `identites` et
`oeuvre_sujet` de `docs/PORTEE_NEGATION_MODALITE.md` (0.5). Aucune n'est close. Comme les autres classes grammaticales,
elles n'ont pas de provenance par entrée : un commentaire du module renvoie à la portée.
- `copule` : être (fr), be (en), comparée au **lemme**. C'est la seule classe du module qui sert à un **ajout** (la
  coréférence de I-a), et cet ajout est borné à la construction définie par la portée.
- `focalisation` : seulement, uniquement (fr) ; only, just, merely (en).
- `correction` : mais (fr) ; but (en).
- `negation_composee` : longer (en), dans « no longer ».
- `adverbe_de_lieu` : derrière, devant, près, loin (fr) ; behind, beside, near, far (en). Elle n'écarte qu'une lecture
  d'identité.
- `partitif` : de, d' (fr). Il introduit l'objet nié (« ne représente pas de lion ») sous l'option `oeuvre_sujet`.
- `auxiliaire_du_temps` : avoir (fr), have (en). Un `aux` de cette classe ne rend pas la construction modale (1.5).
- `auxiliaire_etre` (fr) : les verbes qui se conjuguent avec être (aller, venir, naître, rester…), comparés au lemme ; hors d'eux et des pronominaux, être + participe passé est un passif présent. Lue sous l'option `recit_passe` seulement (`docs/DISCOURS_SUR_L_OEUVRE.md`, D1). Elle n'est pas close.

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

## Historique

- 1.5 (27/12) : classes `partitif` et `auxiliaire_du_temps`, sorties du code du moteur.
- 1.4 (26/12) : classes `negation_composee` et `adverbe_de_lieu` ; description des classes dans le corps.
- 1.3 (26/12) : classes grammaticales `copule`, `focalisation` et `correction`, pour les options `identites` et `oeuvre_sujet` de `docs/PORTEE_NEGATION_MODALITE.md` 0.4 ; le test d'inventaire exact sera étendu à ces seuls mots.
- 1.2 (26/12, revue de la PR #139) : verbes d'existence déplacés ; lexique dans l'empreinte du chemin historique.
- 1.1 (26/12, après l'implémentation et les tests de l'étape A, avant toute mesure) : classes grammaticales non
  déclarées closes ; `negation_nominale` ajoutée ; toutes les langues consultées à l'étape A ; forme de la provenance
  sous option.
- 1.0 (26/12).
