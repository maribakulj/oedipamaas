# Mesure de la figuration et de la mention (25/12)

**Objet.** Mesurer les règles F1 à F5 de `docs/FIGURATION_ET_MENTION.md` (spécification 1.4) selon le critère de son
§ 5, fixé avant la mesure. **Résultat : aucune règle n'est qualifiée pour activation.** L'option `--figuration` reste
désactivée par défaut ; elle entre comme infrastructure non branchée, avec ses tests. Les textes et les listes de
codes sont privés (archive ci-dessous) : aucun texte de notice n'est recopié ici.

## Conditions

- Code : branche de la figuration au commit `9e66c4d` (sur `main` 7148226b) ; base de référence du 24/12 (b)
  reconstruite depuis `definitions_index` pour ce code et acceptée par le contrôle de la chaîne ; K reconstruit par la
  configuration de l'étape 0 (`iconclass_04_aat202612`), rc 0, 772 s.
- Textes : les 400 textes de T-c5 moins les 112 documents qui ont fourni les 160 fiches de l'analyse des causes, soit
  **288 textes** (239 français, 49 anglais), jamais vus au diagnostic. Aucun texte de qualification ni du jeu scellé.
- Jugements : ceux d'E11 joints par l'étape 0, avec leurs poids ; cases calculées par
  `outils/mesure/attribution_preuve.py` (vérifiées sur les 160 fiches : 160 identiques).
- Sept exécutions de la commande parallèle (3 fils, délai 30 s) : référence sans l'option, les cinq règles ensemble,
  puis chaque règle seule. 288 documents, 0 erreur, 0 incomplet dans chacune ; 9 à 11 min par exécution.
- Outil : `outils/mesure/mesure_figuration.py` (25 tests, archivés avec lui). Un code retiré est un code de la référence qui avait une preuve
  acceptée et qui n'est plus rendu ou n'a plus de preuve acceptée.

## Résultats

`R` : codes retirés ; justes et faux : parmi les codes jugés ; `T` et `E` : justes pondérés observés et attendus.

| règles | R | jugés retirés | justes | faux | T | E | ajoutés (non jugés) | verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| F1 à F5 | 2 403 | 51 | 4 | 47 | 73,95 | 72,66 | 217 | **échoue** (C1, C2, C5) |
| F1 seule | 109 | 5 | 0 | 5 | 0 | 2,09 | 217 | non concluante (C3), et C5 |
| F2 seule | 1 069 | 18 | 0 | 18 | 0 | 24,25 | 0 | non concluante (C3) |
| F3 seule | 271 | 1 | 0 | 1 | 0 | 1,83 | 0 | non concluante (C3) |
| F4 seule | 168 | 6 | 0 | 6 | 0 | 4,41 | 0 | non concluante (C3) |
| F5 seule | 838 | 15 | 3 | 12 | 69,50 | 39,09 | 0 | **échoue** (C1, C2) |

La référence rend 55 182 codes sur ces textes (précision pondérée 3,6 %). C2 compte 22 justes jugés en anglais et 23 en
français dans la meilleure case ; F5 en retire 2 en français.

## Ce que montre la mesure

- **F5 (le complément de nom supposé) est nuisible.** Ses trois justes perdus pèsent plus que ses douze faux retirés.
  Deux viennent de compléments d'un nom d'événement ou de partie que la ressource ne reconnaît pas comme tels en
  français (un complément de temps d'une nominalisation, les reliques d'un saint nommé). L'attestation positive dépend
  de WOLF, qui ne donne pas ces sens : c'est une cause lexicale, non une erreur du principe, mais la règle ne peut pas
  être activée tant que la ressource ne les donne pas.
- **F1 crée des appuis d'œuvre.** En faisant passer à l'œuvre le sujet d'une représentation, elle rend 217 codes
  nouveaux, tous non jugés, dont des codes de libellés partiels qui portent sur le genre de l'œuvre. C'est l'effet prévu
  par le § 1 (C5), et il suffit à refuser la règle tant que ces codes ne sont pas jugés.
- **F2, F3 et F4 ne retirent aucun juste**, mais chacune trop peu de codes jugés pour conclure (18, 1 et 6, contre 20
  exigés). Ensemble, elles en retirent 25, tous faux ; ce regroupement est choisi après avoir vu les résultats : il ne
  vaut pas qualification. Il fonde seulement l'hypothèse à mesurer ensuite, sur des textes neufs.
- **Les règles lexicales sont peu actives.** Avec le quantificateur de la 1.4 (retirer seulement si la classe vaut pour
  tous les sens), « note », « label », « manual », « hide » ont toujours un sens hors de la classe : F3 et F4 agissent
  peu. Sans sélection des sens dans le texte, une classe lexicale ne retire qu'au prix de retraits faux (versions 1.1 à
  1.3, sur les essais de l'implémenteur). Le principe est juste ; sa mise en œuvre attend la sélection contextuelle.
- **Coût.** Le temps de lecture n'augmente pas de façon mesurable sur ces textes (un texte de 1 560 jetons passe de
  1,5 s à 2,0 s).

## Suite proposée

Une mesure préinscrite de F2 + F3 + F4 sur des textes de développement neufs, disjoints de ceux-ci, avec le même
critère, et F1 seulement après jugement de ses codes ajoutés. F5 attend une ressource qui atteste les noms d'événement
et de partie en français.

## Archives

`/mnt/project-files/figuration_2512/` (privé) : `figuration_mesure_2512.tar.xz` (sorties des sept exécutions,
résultats, justes perdus avec leurs textes, listes de documents, journaux ; restauration testée), le paquet git du code
mesuré `figuration_9e66c4d.bundle`, l'outil de mesure et ses tests, `SHA256SUMS`. Inscrits au registre de conservation.
