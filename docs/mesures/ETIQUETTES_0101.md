# Les étiquettes `oeuvre` et `mention` sur des notices neuves : échec dans les deux langues (1/1/2027)

**Résultat.** Aucune étiquette n'est qualifiée, ni en français ni en anglais. L'option reste désactivée et cette version ne sera pas remesurée. Mesure préinscrite : `docs/mesures/PREINSCRIPTION_ETIQUETTES_0101.md` ; ni le critère ni
la règle n'ont changé depuis.

| Étiquette | textes | justes | borne basse (G1 : ≥ 80 %) | « montré » | borne haute (G2 : ≤ 10 %) | verdict |
|---|---|---|---|---|---|---|
| anglais, `oeuvre` | 200 | 129 (64,5 %) | 56,5 % | 19 | 15,2 % | G1 et G2 échouent |
| anglais, `mention` | 118 | 95 (80,5 %) | 71,0 % | 4 | 9,3 % | G1 échoue, G2 tenu |
| français, `oeuvre` | 200 | 119 (59,5 %) | 51,4 % | 20 | 15,8 % | G1 et G2 échouent |
| français, `mention` | 200 | 169 (84,5 %) | 77,9 % | 19 | 15,2 % | G1 et G2 échouent |

Code 8eb12d46. Jugements faits par des modèles, à l'aveugle ; ce ne sont pas des jugements humains. Chaque lecteur pris seul donne les mêmes verdicts. La contre-annotation (40 mots par case) confirme 36, 40, 37 et 39 réponses ;
corrigés par elle, les comptes laissent les quatre étiquettes en échec, avec deux bornes qui passent : G2 pour `oeuvre` en anglais (5,5 %) et G1 pour `mention` en français (80,7 %).
Pondérée par la taille des strates, la justesse est de 63,7 %, 80,4 %, 60,8 % et 83,9 %.

## Un défaut de la mesure

Sur les 718 mots, 89 sont jugés « mal lus » (22, 18, 39 et 10). Ce sont presque tous des adjectifs ou des participes : le lecteur tire une propriété d'un nom étiqueté (« the Italian painter », « encre brune »), et cette propriété
porte l'étiquette du nom. La préinscription tirait toutes les assertions étiquetées et promettait aux juges un nom. J'aurais dû n'y mettre que les noms. Le verdict ne change pas pour autant, et le critère non plus. **Après coup**, et sans valeur de
qualification, voici les comptes sans ces mots :

| Étiquette | textes | justes | borne basse | « montré » | borne haute |
|---|---|---|---|---|---|
| anglais, `oeuvre` | 178 | 129 (72 %) | 64,3 % | 19 | 17,0 % |
| anglais, `mention` | 100 | 95 (95 %) | 87,7 % | 4 | 10,9 % |
| français, `oeuvre` | 161 | 119 (74 %) | 65,3 % | 20 | 19,4 % |
| français, `mention` | 190 | 169 (89 %) | 82,8 % | 19 | 16,0 % |

`oeuvre` échoue donc dans les deux langues pour une raison de fond, et `mention` en français par les praticiens que l'image montre. Seule `mention` en anglais reste près du seuil : on ne peut ni la dire juste, ni la dire fausse.

## Pourquoi

- **L'article défini ne suffit pas à désigner l'œuvre** (D3-d : 30 justes sur 59 en anglais, 25 sur 50 en français). « Les critiques ont vu la force de la sculpture », « tout son travail », « l'art britannique » parlent d'autre chose. Le
  démonstratif seul (D3-a) fait mieux, avec 70 sur 88 et 9 sur 10, mais ces groupes ne se jugent pas après coup.
- **Une ligne sans verbe n'est pas toujours une fiche technique** (D4, 80 sur 132 en français). « Statue d'un lévrier couché », « Lac dans les sapins » disent le sujet d'un dessin ; « trace de folios manquants » parle de l'album.
- **Le peintre figuré sans aucun signe** : « Le peintre et son modèle », « Le dessinateur », « L'atelier, l'artiste et quatre modèles ». Le mot y est le titre, ou le sujet d'une légende. Les six signes de E-sujet ne le voient pas.
- **Décor, fond, forme** (« design », « background », « form ») : X2 et D3 les tiennent pour l'œuvre, le texte pour ce qu'elle montre.

## Ce qui reste acquis

- Une étiquette porte bien une information : « montré » pèse 3 % et 10 % sous `mention`, 10 % et 10 % sous `oeuvre`, contre 32 % et 38 % des noms sans étiquette (19 et 23 des 60 leurres). Elle ne suffit pas pour affirmer.
- `indetermine` a doublement servi : parmi 60 leurres, 6 et 12 sont montrés, soit plus que sous les étiquettes affirmées.
- Un texte analysé porte `oeuvre` dans 45 % des cas en anglais et 17 % en français, et `mention` dans 15 % et 1,4 %.

Les notices de réglage annonçaient 3 et 6 codes montrés sur 204 et 113 en anglais. Comme pour `discours`, le réglage était trop favorable, et l'unité (le code) cachait les noms mal désignés.

## Écarts et limites

- `mention` en anglais : 118 textes au lieu de 200. Les 794 notices permises n'en donnent que 80 en NOM et 38 en AUTRE.
- Accord des deux lecteurs : 97,8 % (kappa 0,97), 21 désaccords adjugés. Les deux sont le même modèle ; leur accord ne prouve pas leur justesse. La contre-annotation vient d'un autre modèle.
- La consigne laissait ouverts : la reliure ou les folios d'un album (comptés « cité »), le propos général sur une technique, et l'auteur montré mais nommé dans une phrase de contexte (compté « montré »).
- `tiroir` appartient à la classe `praticien` en français, par une erreur de la ressource (« drawer », dessinateur et tiroir).
- Notices consommées : 2 572, inscrites au registre, et deux intervalles de 15 000 rangs parcourus par filtre. Tout est désormais du développement.

Données, jugements, clé et scripts : `/mnt/project-files/mes_etiquettes_0101/`.
- Relecture après la reprise de `main` du 1/1 (protocole 1.10, mots de genre, degré) : les 834 textes des 958 mots jugés, relus par le
  lecteur fusionné, donnent les mêmes étiquettes, les mêmes règles et les mêmes passages. Le résultat vaut donc pour le code fusionné.

## Suites écartées avant tout code

Estimées sur des données déjà jugées (`/mnt/project-files/revues_0101/etiquettes/marque_positive/ESTIMATION.md`), sans valeur de qualification :
- **Marque inverse, « le texte dit que l'image le montre »** : une notice montre le plus souvent sans le dire. L'objet d'un verbe de figuration ne couvre que 18 des 1 300 codes de la sonde, et 3 des 42 noms montrés parmi les leurres. Plus large, le témoin
  tombe à 67 % au plus en anglais.
- **« Un nom nu sous préposition n'introduit pas d'individu »** : la part de codes justes est la même avec et sans (17,5 % et 16,3 % en anglais, 28,8 % et 26,8 % en français).
