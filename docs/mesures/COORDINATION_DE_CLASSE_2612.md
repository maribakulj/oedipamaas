# Coordination « et » des libellés de classe : mesures (26/12)

Cause D1 des 160 codes faux de l'étape 0 (29 fiches sur 160, environ 10 % des erreurs pondérées, `CAUSES_FAUX_ETAPE0_2512.md`) :
un « and/et » d'un libellé de classe était compilé en disjonction (`un_de`), selon la convention « une classe est l'union de
ses têtes », qui n'est qu'une hypothèse depuis la décision Q-A (option C) du 25/12. Spécification et amendements :
`/mnt/project-files/coord_classes_2512/` (SPEC v0.2, AMENDEMENTS A1 à A15) ; preuve `docs/preuves/COORDINATION_DE_CLASSE.md` ;
revues `docs/revues/COORDINATION_DE_CLASSE.md`.

## Règle
- « X and Y », « X, Y et Z » (chaîne UD `conj`, coordinateur `and`, `et`, `&`) : tous les termes sont exigés ; la suffisante
  porte `renforcee(coordination_de_classe)`, plafond `etablissable` au codage (F-28).
- « or », « ou », « and/or » : inchangés (disjonction).
- Abstention (`partielle`, raison nommée, retrait seulement) : portée mêlée, coordination sous exception, expression figée
  de la ressource, coordination incomplète (juxtaposition ou terme hors de la chaîne), « et » sans analyse, « et parfois ».
- Hors domaine, inchangés : juxtaposition par virgule seule (apposition), genres à gabarit, régions de fréquence.

## Effet sur les définitions (base de référence de main 7148226b, 81 394 lignes)

| | en | fr |
|---|---|---|
| Lignes changées | 836 | 819 |
| `compilee` restées `compilee`, désormais renforcées | 32 | 28 |
| `compilee` devenues `partielle` | 1 (`11P31521`) | 1 (`11P31521`) |
| `partielle` restées `partielle` (suffisante renforcée ou raison ajoutée) | 803 | 790 |
| Lignes gagnant `compilee` | 0 | 0 |

Par règle (une ligne peut relever de plusieurs) : R1 793 en, 787 fr ; coordination incomplète 104 en, 96 fr ; « et » non
analysé 9 en, 8 fr ; « et parfois » 2 en, 5 fr ; portée mêlée 1 et 1 ; sous exception 1 en, 5 fr ; figée 7 en.

Invariants vérifiés : toute suffisante changée implique l'ancienne (`inclusion.pl`, K `d30` en français : 1 578 « oui »,
0 « non », 2 « indetermine » sur `12I213` et `12I6` en, dont les suffisantes étaient déjà insatisfaisables) ; nécessaire
inchangée ; typage K identique à l'octet ; aucune raison retirée. 182 suffisantes renforcées (5 `compilee`) contiennent un
type absent des ressources : sûres, mais pratiquement insatisfaisables.

## Effet sur les codes
À venir : mesure par le banc comparatif sur des notices réelles de la campagne B hors textes consommés (PR 140, § 7.7),
codes faux évités et codes justes perdus par langue et par case de preuve, critère du § 5 de la spécification fixé avant.
Repère des tests : « Le Sacrifice d'Isaac » perd trois codes conditionnels (11I6111, 71C25, 71C25212), jugés faux en revue.

## Limites
- La juxtaposition sans coordinateur (1 800 lignes en, 1 684 fr ; 116 et 91 `compilee`) reste lue en union : la
  conjonction n'implique pas la lecture en identité d'une apposition. C'est encore la convention d'Iconclass, une hypothèse.
- Une expression figée absente des ressources (« flint and steel ») est lue en conjonction ; la garde C1 en couvre une part.
- `11L61` fr : défaut de lecture antérieur (suffisante contradictoire), test gardé rouge.
- La règle ne fait que renforcer ou retirer : elle n'ajoute aucun code certifié ; son gain attendu est en précision.
