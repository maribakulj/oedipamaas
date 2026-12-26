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

## Mesure préinscrite de F2 + F3 + F4 (écrite le 25/12 à 22 h 45 UTC, avant toute exécution)

**Estimation de volume.** Sur les 288 textes, 95 % des retraits de F2 à F4 tombent dans les cases d'inclusion, dont la
précision de référence est de 2,5 %. Là, 20 codes jugés contiennent en moyenne 0,5 juste par hasard : C1 y serait
atteint sans aucun discernement, et la mesure n'apprendrait rien. Le seul test informatif est la meilleure case
(compilée × mot égal, précision de référence 97 à 100 %). F2 à F4 n'y retirent que 8 codes sur 288 textes, tous
français. Pour atteindre 20 retraits jugés, il faut environ 720 textes neufs. On en prend davantage pour la marge.

**Textes.** Le corpus de la campagne B du 19/12 (notices réelles : Joconde en français, AIC et Cleveland en anglais ;
archive privée `campagne_b_1912`). Il est disjoint de T-c5, et ses identifiants sont exclus de toute qualification
(`exclusion_qualification.txt`). On retire les 241 textes de la mesure du 25/12 (PR #132). Tirage aléatoire simple,
graine 20261226 : 1 000 textes français et 200 textes anglais. Le tirage ne regarde aucune sortie du moteur.

**Exécutions.** Le même code (9e66c4d), la même base, le même K et les mêmes réglages que ci-dessus. Une passe de
référence, puis une passe avec `--figuration f2,f3,f4`. Les textes en erreur ou incomplets sont comptés et listés, puis
exclus des deux bras.

**Jugements.** Ils couvrent la meilleure case seulement. On recense tous les codes retirés de cette case, plus un
échantillon témoin tiré au hasard parmi les codes de la case que les deux bras gardent (60 en français, 40 en anglais,
même graine). Les codes ajoutés par l'option dans cette case sont tous jugés s'il y en a. Les éléments sont mêlés dans
un ordre aléatoire, sous un identifiant opaque. Deux annotateurs jugent chacun à l'aveugle, avec la feuille et la
consigne de la mesure de précision E11 (même question, mêmes réponses). Ils ignorent quel bras a rendu quel code et
pourquoi un élément est là. Un troisième agent adjuge leurs désaccords. Ce sont des **jugements par modèle**.

**Pondération.** Un retrait ou un ajout recensé a le poids 1. Un témoin a le poids N/n de sa langue, avec N le nombre de
codes gardés de la case et n la taille de l'échantillon. La précision de référence et les justes de la case (C2) se
lisent donc en poids. Le compte brut de C2 n'a pas de sens sous échantillonnage : seul le verdict en poids fait foi. Ce
choix est fixé ici, avant la mesure.

**Critère** (celui du § 5 de la spécification, restreint à la meilleure case pour la raison donnée plus haut) :

- C3 : au moins 20 codes retirés jugés `juste` ou `fausse` dans la case, toutes langues réunies. Sinon la mesure est non
  concluante.
- C1 : T ≤ 0,5 E sur ces retraits, où T est le nombre de justes retirés et E le nombre attendu sous la précision de
  référence de la case.
- C2 : dans chaque langue, les justes retirés de la case ne dépassent pas 5 % des justes de la case, en poids.
- C4 : aucune erreur ni texte incomplet de plus que dans la référence.
- C5 : au plus 10 codes ajoutés non jugés, toutes cases réunies. Au-delà, la mesure ne qualifie pas.
- **Qualifié** si C1 à C5 tiennent. Les règles restent alors désactivées : activer l'option est une PR à part, après
  revue. **Échec** si C1 ou C2 échoue. Les autres cases sont publiées à titre descriptif, sans verdict.

**Limites connues avant la mesure.** Le recouvrement de ce corpus avec le jeu scellé du 27/11 et avec P-réel n'a pas été
vérifié, car ni l'un ni l'autre ne s'ouvre ici. Rien n'y est ajusté : les règles et le critère sont fixés. Si ce
recouvrement se révèle, la mesure reste valable comme mesure de développement, mais ces textes ne pourront plus servir à
une qualification. Les textes Joconde restent en conservation privée.

## Archives

`/mnt/project-files/figuration_2512/` (privé) : `figuration_mesure_2512.tar.xz` (sorties des sept exécutions,
résultats, justes perdus avec leurs textes, listes de documents, journaux ; restauration testée), le paquet git du code
mesuré `figuration_9e66c4d.bundle`, l'outil de mesure et ses tests, `SHA256SUMS`. Inscrits au registre de conservation.
