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

## Mesure préinscrite de F2 + F3 + F4 (écrite le 25/12 à 22 h 39 UTC, avant toute exécution)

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

## Résultats de la mesure préinscrite (26/12)

**Exécution.** Les deux bras ont tourné l'un après l'autre, avec deux fils chacun et non trois. Lancés ensemble, ils
saturaient la mémoire, et le premier essai a été abandonné avant toute lecture des sorties. Quatre fils ont été tués par
manque de mémoire, deux par bras : chaque document a été relancé avec succès, et aucun n'a été abandonné. Sur 1 200
textes, 1 043 sont complets et sans erreur dans les deux bras. Les 157 autres sont exclus des deux bras : la référence
compte 12 erreurs et 137 incomplets, le bras F2 + F3 + F4 compte 11 erreurs et 118 incomplets. Huit textes complets dans
la référence ne le sont plus avec l'option, et 28 font le chemin inverse.

**Jugements.** 146 éléments (46 retraits de la meilleure case, 30 en français et 16 en anglais ; 100 témoins ; aucun
ajout dans cette case). Les deux annotateurs s'accordent sur 140 éléments. Les 6 désaccords sont adjugés. Deux d'entre
eux, un témoin et un retrait, dépendent d'une convention que la consigne ne règle pas : un portrait « en buste »
justifie-t-il le code du buste ? Les deux conventions sont calculées et donnent le même verdict. Ce sont des
**jugements par modèle**.

| critère | valeur (convention « fausse » ; « juste ») | tenu |
|---|---|---|
| précision de référence de la meilleure case | fr 47,5 % ; 49,2 % · en 30,1 % | — |
| C3 : retraits jugés | 46 (0 indécidable) | oui |
| C1 : justes retirés T, attendus E | T = 3 ; 4 · E = 19,1 ; 19,6 | oui (T ≤ 0,5 E) |
| C2 : justes retirés / justes de la case, en poids | fr 3 / 664 ; 4 / 689 · en 0 / 239 | oui (≤ 5 %) |
| C4 : erreurs et incomplets | 129 avec l'option contre 149 sans | oui, au total |
| C5 : codes ajoutés non jugés | 945, toutes hors de la meilleure case | **non** |

Le décompte brut de C2 en français (3 sur 31 justes jugés) n'a pas de sens sous échantillonnage, comme le dit la
préinscription. L'outil rend donc « à arbitrer » sur C2, et c'est la lecture en poids qui fait foi.

**Verdict : non qualifiée (C5).** F2 + F3 + F4 restent désactivées.

**Ce que la mesure apprend.**
- **Le retrait est juste.** Sur ces notices réelles, la meilleure case n'est précise qu'à 47 % en français et 30 % en
  anglais. Sur les 400 textes de T-c5, avec tous les jugements E11, la même case vaut 61 % en français et 68 % en anglais (étape 0). Les 97 à 100 % d'abord obtenus sur les 288 textes retenus sont un artefact : en écartant les documents des 160 erreurs du diagnostic, on vide la case de ses faux. L'écart avec les notices réelles est significatif en anglais (p = 0,0003), mais pas en français (p = 0,33). Les règles en retirent 46 codes, dont 42 ou 43 faux. Elles perdent 3 ou 4 justes,
  soit moins de 1 % des justes de la case.
- **Les règles ne sont pas purement soustractives.** L'option fait apparaître 945 codes absents de la référence, dans 50
  textes. 897 sont dans la case partielle × inclusion. Un texte relancé seul reproduit l'effet : ce n'est ni le temps
  ni la mémoire. 733 des 945 codes, et presque tous les autres, portent la raison de compilation
  `sujet_du_genre_non_representable` : ce sont des définitions de genre (« X représenté comme Y », « sur un carreau est
  représenté… »). Hypothèse, à confirmer sur la trace : un référent que les règles font passer au statut de l'œuvre
  devient une prémisse positive pour ces définitions. Changer `represente` en `oeuvre` n'est pas un retrait. C'est le
  même phénomène que les 217 codes ajoutés par F1 sur T-c5.
- **Suite.** Il faut corriger ce point dans la spécification, et faire en sorte qu'un changement de statut ne crée
  aucune prémisse que la référence n'avait pas. Il faut ensuite refaire cette mesure sur des textes neufs. La correction
  touche le lecteur commun : elle demande l'accord du fil des rôles.

## Vérification de la correction 1.5 (26/12, sur les mêmes 1 200 notices, désormais vues)

- **Conditions.** Le code mesuré (9e66c4d), avec le seul `figuration.pl` de la 1.5. La base est reconstruite pour ce code
  et le K reste le même. On fait une passe avec `--figuration f2,f3,f4`, comparée à la passe de référence de la mesure.
  Les deux sorties diffèrent par l'empreinte des règles. `mesure_figuration.py` refuse à juste titre de les comparer, et
  la comparaison passe donc par un script d'usage interne, archivé avec les sorties. Il reprend les définitions de
  « retiré », « ajouté » et des cases de l'outil, sur les 1 044 textes complets dans les deux passes.
- **Résultat.** **0 code ajouté**, contre 945 avec la 1.4, dans les deux lectures (statut et appui). Les retraits de la
  meilleure case sont les mêmes 46 codes, déjà jugés : 43 faux et 3 justes. Les seules transitions de statut vont de
  `conditionnel` à `non_certifie` (62 codes). Aucune ne part de `contradictoire` : aucune contradiction n'a été levée.
- **Ce que cela ne dit pas.** Ces textes ont servi au diagnostic du défaut : ce n'est pas une qualification. Celle-ci
  demande des notices neuves, avec un critère préinscrit.

## Qualification préinscrite de F2 + F3 + F4 en 1.5 (écrite le 26/12, avant toute exécution)

- **Textes** (amendé le 26/12 à 8 h UTC, avant toute exécution, d'accord avec le fil du banc). On tire parmi les textes
  libres du registre `/mnt/project-files/corpus_dev_campagne_b/TEXTES_CONSOMMES.tsv` : 596 français et 1 163 anglais à
  cet instant. Le tirage prend 348 français et 500 anglais au hasard (graine 20261227, sur la liste triée des
  identifiants libres), et ne regarde aucune sortie. Ces textes sont inscrits au registre avant l'exécution. Les 248
  français et 663 anglais restants sont réservés aux mesures suivantes, à commencer par celle du « et ». Volume attendu,
  d'après la mesure précédente : environ 10 retraits jugeables dans la meilleure case en français et 55 en anglais. C3
  demande 20 retraits, toutes langues réunies.
- **Code.** Celui de main au moment de l'exécution, avec la 1.5 : la PR qui la porte doit être fusionnée. Les deux bras
  tournent sur le même code, la même base et le même K, l'un sans l'option, l'autre avec `--figuration f2,f3,f4`.
  Seuls comptent les codes du premier rang (mode opérationnel, arbitrage du 26/12, point 6).
- **Jugements.** Même plan qu'en préinscription : recensement des retraits de la meilleure case, 60 témoins en
  français et 40 en anglais (même graine), recensement des ajouts de la case. Deux annotateurs à l'aveugle, puis une
  adjudication, avec la même feuille. **Jugements par modèle.** La convention du portrait « en buste » reste ouverte :
  les deux variantes seront calculées.
- **Critère.** C1 à C5, tels qu'en préinscription, avec C2 en poids. On ajoute **C6** : aucune transition qui renforce
  un code (vers `etabli` ou `conditionnel` depuis un autre statut, ou depuis `refute` ou `contradictoire`), ou bien
  chacune est examinée et expliquée avant tout verdict. C6 a été élargi le 26/12, avant toute exécution, après la revue
  de la PR #139 (spécification 1.6) : la première rédaction ne visait que les départs de `contradictoire`.
- **Décision.** Si C1 à C6 tiennent, les trois règles sont qualifiées. Leur activation par défaut fait l'objet d'une PR
  à part, qui demande en plus I-REFUTATION et la disponibilité des référents retirés pour les propositions
  (spécification 1.6). Sinon, elles restent désactivées.

## Résultats de la qualification préinscrite de F2 + F3 + F4 en 1.5 (26/12)

- **Exécution.** Code de main 4149b22, après la fusion de la PR #139. Base `base_ref_2612e` et K de production passe 1
  (k.pl 813f0ca2…), donc le premier rang seul (mode opérationnel). 848 notices tirées (348 fr, 500 en). Deux passes : la
  référence (60 incomplets, 0 erreur) et l'option `--figuration f2,f3,f4` (45 incomplets, 0 erreur). Dans chaque
  passe, un fils tué faute de mémoire a été relancé par la commande, et le document est complet. 787 documents sont
  complets dans les deux passes.
- **Jugements.** 202 éléments (102 retraits de la meilleure case, dont 28 fr et 74 en, et 100 témoins, 60 fr et 40 en ;
  graine 20261227). Aucun ajout à juger. Deux annotateurs à l'aveugle, accord 197/202, cinq désaccords adjugés à
  l'aveugle. **Jugements par modèle.** Les 102 retraits jugés ne sont qu'une petite part des 5 269 codes retirés :
  les 5 167 autres, hors de la meilleure case, ne sont pas jugés (préinscription).
- **Une convention que la préinscription ne fixait pas.** Un code qui désigne le type d'objet de l'œuvre elle-même
  (« tapestry » pour une tapisserie, « drawing » pour un dessin, « sculpture » pour une sculpture) compte-t-il comme
  contenu ? L'adjudication l'a relevée sur deux désaccords. La revue de la PR #154 a montré qu'elle ne s'y limite pas :
  sur beaucoup d'autres éléments, les deux annotateurs ont répondu `fausse` de concert pour cette seule raison (« This
  is the work's own medium », « nomme la technique de l'œuvre »). La première version de cette section ne basculait
  que les deux désaccords. C'était une erreur de ma part, qui faisait croire à un enjeu de 15 contre 14,4.
- **Précision de référence de la meilleure case** (lecture littérale) : 47,1 % en français, 23,3 % en anglais.
- **Retraits jugés** (lecture littérale) : en français, 3 justes, 23 faux, 2 indécidables ; en anglais, 10 justes,
  61 faux, 3 indécidables.

| critère | lecture littérale de la consigne | convention « type d'objet », appliquée partout (estimation) |
|---|---|---|
| C3 : retraits jugés ≥ 20 | 102 : tenu | 102 : tenu |
| C1 : T ≤ 0,5 E | T = 13, E = 28,8 : **tenu** (seuil 14,4) | T ≈ 38, E ≈ 32,0 : **non tenu** (seuil 16,0 ; T/E ≈ 1,2) |
| C2 : justes retirés ≤ 5 % des justes de la case, en poids | fr 1,3 %, en 2,3 % : tenu | fr ≈ 5,4 %, en ≈ 5,2 % : **non tenu** |
| C4 : pas plus d'erreurs ni d'incomplets | 0 et 45, contre 0 et 60 : tenu | tenu |
| C5 : ajouts ≤ 10 | 0 : tenu | 0 : tenu |
| C6 : aucune transition qui renforce un code | conditionnel → absent 5 245, → non_certifie 21 ; non_certifie → absent 24 : tenu | tenu |

  La colonne de droite reprend le recalcul de la revue, fait avec les mêmes poids et la même formule de E. Les éléments
  y sont classés d'après les justifications et les textes, et ce classement n'est pas adjugé. Deux contrôles plus
  grossiers concluent de même : un filtre mécanique sur les justifications (T = 39, E = 35,3) et l'anglais seul
  (T = 26, seuil 14,7). Sous cette convention, les règles retirent plus de justes que le hasard. La variante « en
  buste », préinscrite, ne change rien (un témoin français : T = 13, E = 28,4, C2 fr 1,4 %).
- **Verdict : non qualifiées. C'est un écart à la préinscription, que je nomme.** La règle préinscrite dit « si C1 à
  C6 tiennent, les trois règles sont qualifiées ». Sous la lecture littérale de la feuille E11, qu'elle fixait, elles
  le seraient. L'auteur de l'écart est l'orchestrateur du fil « Distinguer figuré et simplement
  mentionné », qui ne l'applique pas, pour trois raisons. Les deux annotateurs ont divergé sur deux éléments, et
  l'adjudication a signalé que la réponse dépendait de cette convention. Sous l'autre lecture, C1 échoue nettement et C2
  de peu (5,4 % et 5,2 % pour un seuil de 5 %). Choisir la lecture, résultats connus, reviendrait à l'ajuster aux sorties. L'écart va dans le sens
  prudent : les règles restent désactivées. Il est soumis à la propriétaire, avec la question de méthode : un code qui
  désigne le type de l'œuvre décrite, et non ce qu'elle montre, est-il juste ? Quelle que soit la réponse, l'activation
  demande en plus I-REFUTATION, hypothèses de doute comprises, et la disponibilité des référents retirés pour les
  propositions (spécification 1.7).
- **Options soumises à la propriétaire.**
  - (a) Le type de l'œuvre décrite n'est pas un contenu, ce qui est la lecture littérale. Les règles passent alors les
    critères préinscrits, et leur activation reste soumise à la spécification 1.7.
  - (b) Il en est un. Les règles échouent, et elles restent désactivées.
  - (c) La question est laissée ouverte. Les règles restent désactivées, et une prochaine préinscription fixera la
    convention avant toute mesure.

  Recommandation de l'orchestrateur : (c), puis (a) ou (b) par une décision écrite au registre.
- **Ce que la mesure apprend.** Les règles ne font plus que retirer : 0 ajout, et aucun statut renforcé, sur 787
  notices neuves. La justesse des retraits dépend fortement de la convention. En lecture littérale, 84 des
  97 retraits décidés de la meilleure case sont faux (86,6 %). Sous l'autre convention, il n'y en a plus qu'environ
  59 (61 %). Une bonne part de ce que les règles retirent est le type de l'œuvre elle-même.
- **Sorties et jugements.** Archive interne `/mnt/project-files/figuration_2512/qualification15_2612.tar.xz`.

## Archives

`/mnt/project-files/figuration_2512/` (privé) : `figuration_mesure_2512.tar.xz` (sorties des sept exécutions,
résultats, justes perdus avec leurs textes, listes de documents, journaux ; restauration testée), le paquet git du code
mesuré `figuration_9e66c4d.bundle`, l'outil de mesure et ses tests, `SHA256SUMS`. Inscrits au registre de conservation.
