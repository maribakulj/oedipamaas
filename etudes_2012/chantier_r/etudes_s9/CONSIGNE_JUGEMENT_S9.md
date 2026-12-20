# Consigne de jugement, études du § 9 (20/12)

Deux tâches indépendantes. Ne lisez que les fichiers indiqués. N'utilisez aucune connaissance de l'œuvre réelle.

## Tâche 1 (E1) : accomplissement affirmé

Fichier : `E1/a_juger.jsonl`. Pour chaque item : le texte affirme-t-il que l'événement désigné par le libellé du code
est **accompli** (a eu lieu, ou a lieu dans l'image : la mise à mort a lieu, la personne est morte…) ?
- `oui` : le texte le dit, ou on l'établit sans conjecture à partir du texte ;
- `non` : le texte ne le dit pas, ou dit seulement un nom d'épisode, une intention, une tentative, un objet, un état
  sans l'événement ; motif court dans `note` ;
- `indetermine` : on ne peut pas trancher (une phrase dans `note`).
Le nom d'un épisode (« le sacrifice d'Isaac ») ne suffit pas à affirmer l'accomplissement.
Sortie : une ligne JSON par item : `{"item": ..., "jugement": "oui|non|indetermine", "note": "..."}`.

## Tâche 2 (X-ic) : faits d'iconographie contre le texte source

Fichiers : `E3/FAITS_ICONO.tsv` (colonnes id_fait, episode, notation_source, libelle_origine, assertion, categorie) et
`E3/SOURCES/` (passages : un fichier par épisode et par version ; les épisodes y sont nommés `epNN_<notation>_*`).
Pour chaque fait (sauf la catégorie `non_assertif`), confrontez l'assertion au(x) passage(s) de l'épisode, toutes
versions de la même source comprises :
- `appuye` : le passage dit ce que dit l'assertion (formulation libre, même sens) ;
- `non_appuye` : le passage ne le dit pas (convention de figuration, tradition, autre texte) ;
- `contredit` : le passage dit le contraire ou autre chose d'incompatible ;
- `indetermine` : le passage est ambigu, ou il manque (une phrase dans `note`).
Citez dans `appui` les mots du passage (au plus 20) qui appuient ou contredisent, et la version utilisée.
Sortie : une ligne JSON par fait : `{"id_fait": ..., "jugement": "appuye|non_appuye|contredit|indetermine", "version": "...", "appui": "...", "note": "..."}`.
