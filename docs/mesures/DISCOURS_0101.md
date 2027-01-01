# L'option `discours` sur 1 200 notices neuves : échec dans les deux langues (1/1/2027)

**Résultat.** La règle n'est qualifiée ni en anglais ni en français. L'option reste désactivée, et cette version ne sera plus mesurée. Mesure préinscrite :
`docs/mesures/PREINSCRIPTION_DISCOURS_0101.md` ; critère : `docs/PERIMETRES_INDEXATION.md` 1.1, § 3. Ni l'un ni l'autre n'a changé.

**Ce qui a tourné.** Code 89203f1f, base figée, K `p1_022`, 600 notices par langue. Jugements faits par des modèles, à l'aveugle : deux lecteurs, une adjudication, une
contre-annotation. Ce ne sont pas des jugements humains, et les deux lecteurs sont le même modèle.

| Critère | Anglais | Français |
|---|---|---|
| F1, ne fait que retirer | tenu : 0 ajout, 0 statut renforcé | tenu |
| F2, sélectivité | **échec** : j = 12, borne 19,4, seuil 11,9 (E = 23,8) | **non évaluable** : E = 4,6, il faut 6 (j = 2) |
| F3, perte dans A | **échec** : 17 perdus, 12,0 admis | **échec** : 4 perdus, 2,95 admis |
| F4, perte en tout | non mesuré | non mesuré |
| F5, non-régression | tenu : 0 paire perdue | tenu |

F4 n'est pas mesuré : la préinscription arrête la mesure après un échec. Parmi les 17 pertes anglaises, 16 sont justes et une est indécidable, comptée contre la règle. Les
variantes `buste` et `titre` donnent les mêmes verdicts.

**F5 prouve peu.** Le moteur ne distingue que 2 des 27 paires de la série visible, avec ou sans l'option. Tests : ceux de la PR 178, sans échec nouveau.

## Ce que fait la règle

| Textes exposés, case A (définition compilée, appui par mot égal) | Anglais | Français |
|---|---|---|
| notices exposées, sur 600 (complètes dans les deux bras) | 474 (466) | 190 (182) |
| codes, puis codes retirés | 2 339, 393 (17 %) | 388, 156 (40 %) |
| codes faux retirés, pour 1 000 notices lues | 376, soit 627 | 152, soit 253 |
| codes justes perdus | 16 sur 272 estimés (6 %) | 4 sur 59 (7 %) |
| précision avant, puis après | 11,7 % → 13,2 % | 15,2 % → 23,7 % |
| retirés justes pour l'œuvre seulement (48C exclu) | 166 (105) | 88 (86) |
| retirés qui ne sont que cités | 187 | 12 |
| secondes de calcul par notice, sans puis avec | 5,1 et 5,4 | 2,9 et 2,8 |

La précision est celle des textes exposés, non celle de toutes les notices. Celle de l'anglais est estimée : 200 des 878 codes des textes non touchés sont jugés.
La règle perd donc en proportion moins de justes que de faux, mais trop au regard du critère. En anglais, le gain de précision est faible. Par comparaison, le réglage
donnait 0 juste perdu sur 46 en anglais et 1 sur 75 en français : ces chiffres de développement étaient trop favorables.

**Codes affaiblis.** En plus des retraits, 141 codes anglais et 10 français restent proposés mais quittent la case A. Parmi les 109 et 10 jugés, 8 et 1 sont justes. Le critère ne les
compte pas comme des pertes.

## Pourquoi elle échoue

Sur les 16 codes justes perdus en anglais, 12 sont des codes de l'art et des artistes (48B, 48C, 48C2). L'œuvre y montre un artiste, ou une sculpture : autoportrait, portrait d'un
confrère, hommage à un sculpteur. D2 suppose qu'un artiste nommé est l'auteur ; quand il est aussi le sujet, elle se trompe. En français, deux des quatre pertes viennent de même du portrait
d'un peintre, et les deux autres d'une œuvre sur l'histoire de la céramique. Les quatre dernières pertes anglaises sont deux fenêtres, une statue et des îles.

Ce constat est fait après coup. Il donne une hypothèse (ne rien retirer quand le texte dit l'artiste figuré), pas un résultat : ces 1 200 notices sont désormais du développement.

**Ce que la règle sait faire.** Elle reconnaît bien ce qui ne relève pas du contenu : 353 des 393 codes retirés en anglais et 100 des 156 en français ne valent que pour l'œuvre ou ne sont que cités.
Une suite possible est de s'en servir pour marquer ces codes au lieu de les supprimer. Aucun code ne serait perdu, mais cela demande sa propre spécification et sa propre mesure.

**Ce qu'elle laisse.** Parmi les codes gardés et jugés, 391 en anglais et 31 en français ne sont que cités, 261 et 37 ne valent que pour l'œuvre, 428 et 102 sont faux pour une autre raison, dont un
sens étranger au texte. Le discours sur l'œuvre n'est donc qu'une des causes des codes faux.

## Écarts et limites

- **Contrôle.** Aucune différence de code sur 299 textes français et 300 anglais non exposés (un texte français incomplet est écarté). Il n'y avait que 126 textes anglais non exposés parmi les 600 ; 174 textes
  déjà consommés complètent le compte. Dans 6 textes, seul diffère le nombre de recherches diagnostiques coupées par le délai ; cette exclusion a été écrite après le premier lot.
- **Incomplets.** 8 textes exposés écartés dans chaque langue.
- **Feuilles.** Les codes d'un même texte étaient jugés à la suite, et non à part comme le 31/12.
- **Rubriques.** Après les lectures, sans la clé, une règle a été fixée pour les seuls désaccords : un membre d'une énumération suffit ; deux termes joints par un seul « et » sont tous deux exigés.
- **48C** (« the arts; artists ») : « juste pour l'œuvre » y est une convention ; la contre-annotation disait non. Le tableau donne les deux comptes ; le verdict n'en dépend pas.
- **Genre.** Aucun code retiré de la case A ne vient du défaut `genre(W)`.
- **Accords.** Deux lecteurs : 1 621 sur 1 661 en anglais, 381 sur 388 en français. Contre-annotation : 249 sur 250 et 59 sur 59.

**« Ce personnage ».** L'option expérimentée à part n'est ni proposée ni mesurée : 17 notices déjà lues sur 3 448 contiennent ces expressions, et la revue a trouvé quatre sortes de faux ancrages.
Ce choix est réversible ; le code est archivé.

Données, tirages, clé, jugements et scripts : `/mnt/project-files/mes_discours_0101/` (les textes sont privés).
