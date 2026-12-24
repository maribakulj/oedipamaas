# Mesure de l'attestation par accord (accord_0_1), 24/12/2026

Mesure d'arrêt de l'étape 3 de l'audit : **au plus 4 liens faux sur 200 liens attestés neufs**. Règle :
`docs/ATTESTATION_ACCORD.md`. **Les jugements sont des jugements de modèle**, faits à l'aveugle et étiquetés comme tels.
Aucun n'est une validation humaine. Le jeu de qualification n'a pas été ouvert.

## Protocole

- **Population.** On part des 937 assertions françaises nominales `validee_independamment` qui portent une relation du K du
  19/12. Aucune n'était attestée auparavant : ce sont toutes des liens neufs.
- **Tirage.** 200 liens tirés uniformément sans remise, avec la graine 20261224 ; chaque lien a la même probabilité
  d'inclusion (200/937). Pour que l'annotateur ne puisse pas deviner le statut d'un lien, on y mêle 200 liens témoins :
  100 assertions à témoins dépendants (WOLF et le Wiktionnaire seulement, tirées parmi 5 379) et 100 assertions de WOLF
  seul (tirées parmi 30 988). Les 400 liens sont mélangés, puis découpés en 4 lots de 100.
- **Annotation.** Chaque lot est confié à un annotateur modèle, dans un contexte séparé. Il voit seulement le mot français
  et le concept de WordNet (lemmes anglais, définition, domaine). Il ne voit ni la strate, ni les témoins, ni la règle.
  Les cotes sont celles du 28/11 (`MESURE_RESSOURCES_LEXICALES.md`, § 6.1) : **O**, le mot français peut désigner le concept ;
  **~**, douteux ou marginal (granularité, forme voisine) ; **X**, faux. Le couple est jugé hors contexte.
- **Désaveuglement** après les quatre lots, par la clé gardée à part.

## Résultats

| Strate | n | O | ~ | X | X, borne supérieure à 95 % (Clopper-Pearson unilatéral) | X + ~ | X + ~, borne supérieure |
|---|---|---|---|---|---|---|---|
| **Validées indépendamment** (accord_0_1) | 200 | 187 | 12 | **1** | 2,3 % | 13 | 10,1 % |
| Témoins dépendants (WOLF + Wiktionnaire) | 100 | 78 | 15 | 7 | 12,7 % | 22 | 29,9 % |
| WOLF seul | 100 | 44 | 24 | 32 | 40,5 % | 56 | — |

- **La mesure d'arrêt est franchie au sens de l'audit** : 1 faux sur 200, pour un maximum de 4. Avec 1 faux, la borne
  inférieure de confiance de la justesse vaut 97,7 %.
- **Si l'on compte les douteux comme faux, elle ne l'est pas** : 13 sur 200, soit une justesse estimée de 93,5 % et une
  borne inférieure de 89,9 %. Le niveau B (≤ 9/200) n'est pas atteint non plus. La lecture des douteux est au § suivant.
- **L'indépendance compte.** Les accords dépendants ont 7 fois plus de faux (7 % contre 0,5 %) et 2,5 fois plus de
  douteux. La règle exclut les 5 379 accords de WOLF et du Wiktionnaire : c'était un choix de principe, la mesure le
  confirme.
- **Contrôle de l'annotateur.** WOLF seul donne 32 % de faux, et la mesure du 28/11 en trouvait 34,6 % sur un autre
  corpus avec un autre annotateur. L'annotateur n'est donc pas complaisant.

## Les 13 liens validés non cotés O (après désaveuglement)

| Cote | Mot | Concept (WordNet) | Paire de témoins | Raison de l'annotateur |
|---|---|---|---|---|
| X | virginité | *maidenhood, maidhood* : l'enfance d'une fille | iconclass + wolf | virginité ≠ enfance d'une fille |
| ~ | vigne | *vine* | iconclass + wiktionnaire | plus étroit |
| ~ | mèche | *drill bit* | aat + wiktionnaire | mèche de perceuse |
| ~ | uriner | *urination* | iconclass + wolf | verbe pour un nom |
| ~ | montre | *wristwatch* | aat + wiktionnaire | montre plus large que montre-bracelet |
| ~ | sortie de secours | *fire escape* | aat + wiktionnaire | sortie ou escalier de secours |
| ~ | vente | *sales event* | aat + wolf | plutôt soldes |
| ~ | arbitraire | *capriciousness* | iconclass + wiktionnaire | arbitraire ≠ caractère capricieux |
| ~ | batterie de cuisine | *cookware* | aat + wiktionnaire | ensemble d'ustensiles |
| ~ | bailli | *bailiff* | iconclass + wolf | officier historique |
| ~ | citerne | *cistern* (réservoir de chasse) | aat + wiktionnaire | trop large |
| ~ | vielle | *hurdy-gurdy, barrel organ* | aat + iconclass | vielle à roue ≠ orgue de Barbarie |
| ~ | européenne | *European* | aat + wiktionnaire | forme féminine |

Lecture, la mienne, non à l'aveugle : 8 des 12 douteux tiennent à la granularité ou à une forme voisine. Dans ces cas, le
mot peut bien désigner le concept, et le concept est plus étroit ou plus large que son sens usuel. C'est le problème de
l'étape 4 (le sens dans le texte), pas celui de l'attestation. Trois ou quatre sont plus discutables (« arbitraire »,
« vielle », « citerne », « uriner »). Le seul faux vient de l'inventaire de WordNet, auquel manque le sens « virginité » de
*maidenhood* : c'est la prémisse du pivot (`ATTESTATION_ACCORD.md`, § 2.3).

## Limites

- Les jugements viennent d'un modèle, avec un annotateur par lot et sans double annotation. Le coefficient d'accord n'est
  donc pas mesuré.
- Les liens d'un même mot ne sont pas indépendants : un mot peut avoir plusieurs concepts attestés. Les bornes données
  supposent des observations indépendantes, et les vraies bornes sont un peu plus larges.
- La population est celle du K du 19/12 (extrait Iconclass par graines) et des noms seulement.

## Fichiers (hors dépôt)

`/home/user/donnees/k/accord_2412/` : `jugements_accord.pl`, `provenance_lexicale.pl`, `rapport.txt`, `MANIFESTE.pl` ;
`mesure/lots/lot_{1..4}.json` (ce que l'annotateur a vu), `mesure/jugements_lot_{1..4}.tsv`,
`mesure/cle_desaveuglement.json` (la clé : à ne donner à aucun annotateur de ces lots). Archive :
`/mnt/project-files/attestation_2412/`.
