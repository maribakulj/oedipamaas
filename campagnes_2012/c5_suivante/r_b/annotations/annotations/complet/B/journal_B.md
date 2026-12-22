# Journal R-B, phase 1, annotateur B (consigne 0.2), feuille complet/B

Délégation rb-complet-b, rôle semantic-annotator. 120 textes annotés à neuf ; aucune annotation antérieure relue.

## Temps (UTC, 22/12, horloge du système, relevé à la vérification de chaque lot)

| Lot | Textes | Début | Fin | Par texte |
|---|---|---|---|---|
| 1 | rb-001 à rb-020 | 09:47:34 | 09:49:37 | environ 6 s |
| 2 | rb-021 à rb-040 | 09:49:40 | 09:51:39 | environ 6 s |
| 3 | rb-041 à rb-060 | 09:51:39 | 09:52:54 | environ 4 s |
| 4 | rb-061 à rb-080 | 09:52:54 | 09:54:48 | environ 6 s |
| 5 | rb-081 à rb-100 | 09:54:48 | 09:56:09 | environ 4 s |
| 6 | rb-101 à rb-120 | 09:56:09 | 09:57:32 | environ 4 s |

Reprises transversales ensuite (extraits rendus littéraux, un doublon d'ancêtre en rb-103) : fin 09:58:00.

## Résultat du contrôle

`verifier_notations.py --textes` : 0 erreur, 28 avertissements, tous « nom libre ». 454 lignes, 444 notations,
10 textes sans notation (rb-004, 008, 018, 030, 037, 073, 083, 093, 106, 117).

## Conventions appliquées (à connaître pour l'adjudication)

- **Figure humaine sans nom ni rôle** : `31D1x` quand le texte dit un homme, une femme, un enfant. Rien de plus quand un
  nom, un rôle ou une posture féminine (`31AA...`) porte déjà la figure ; l'application n'est pas parfaitement régulière,
  car « femme » est parfois porté par la seule branche de posture (rb-003, rb-087) et parfois doublé d'un `31D15`.
- **Attributs d'un saint ou d'une figure nommée** : annotés quand le texte les mentionne comme éléments visibles
  (lanterne, livre, crâne). Une lecture stricte de la règle 9 les retirerait.
- **Personnes d'une scène nommée** : non ajoutées (Vierge et saint Jean de la Mise au tombeau, rb-038).
- **Ornement d'un objet** : annoté, y compris géométrique ; la structure de l'objet (colonnes, chapiteaux, pieds,
  traverses) ne l'est pas. Cas limites : rb-004, 026, 043, 106, 112.
- **Statues, amulette, masque** : ce qu'ils figurent est annoté, non le type d'objet (masque mortuaire `42E17` écarté,
  rb-076).
- **`alternative_de`** sert à la fois aux alternatives du texte (rb-009) et aux doublons de branches voisines
  (règles 3 et 10).

## Difficultés de consigne

1. **Règle 2 contre contenus distincts d'une même branche.** Une mention séparée se perd quand sa notation est l'ancêtre
   d'une autre : « arms » (à côté d'arc et flèches) et « music » (à côté de lyre) en rb-031, vêtements (à côté des
   bijoux) en rb-047, marché (à côté des étals) en rb-036, trône (enfant de « audience ») en rb-103. J'ai retiré un des
   deux dans chaque cas.
2. **Règle 9 et attributs** : la consigne parle des scènes narratives ; elle ne dit pas si les attributs « possibles »
   d'un libellé de saint sont contenus « par définition ».
3. **Règle 8 et objets figuratifs** (statue, masque, amulette, trophée, retable à statues) : la frontière entre nature
   de l'objet et contenu représenté demande un jugement.
4. **Règle 12** : posture et geste multiplient les lignes (debout, assis) ; « sans exhaustivité » laisse de la marge. Une
   divergence entre annotateurs est probable sur ces lignes.
5. **Clés AA** : dans `31A23`/`31A27`, `AA` désigne la figure féminine ; dans `31A25`, deux bras ou mains. Piège
   possible pour l'adjudication.
6. **Noms libres** : la langue du nom n'est pas fixée (anglais ou latin le plus souvent ; titre français pour la fable,
   rb-064). La comparaison entre annotateurs doit normaliser l'orthographe (Venant/Venantius, Firmin, Napoléon).
7. **Source** : « titre » seulement quand la notation ne repose que sur lui.

## Doutes particuliers

- Rattachements très approchés, à examiner en priorité : rb-055 `46E223` (liasses de papiers), rb-072 `46C256`
  (péniche), rb-090 `92B18(THUNDERBOLT)`, rb-095 `42D231` (jeune fille enlevée), rb-101 `48C8545` (personnification de
  la Tragédie), rb-105 `49N3` (apprendre à lire), rb-103 `25D13` (objets d'or et d'argent), rb-112 `48A985`.
- rb-025 : Saül et Mikal sans épisode, rattachés à `71H`.
- rb-071 : « un tableau » (image ou ardoise) laissé en alternative.
- Graphies des textes lues comme des coquilles : « Severa » (Severn, rb-108), « Bridgenorth » (rb-108), « obles »
  (ongles, rb-089), « brance » (rb-057).
- rb-058 : le titre (médaille) ne correspond pas à la description (chandelier).
