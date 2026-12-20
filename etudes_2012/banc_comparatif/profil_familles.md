# Profil des familles Iconclass : codes conclus en E7 (c5, 19/12)

Script : `profil_familles.py` (lancé avec `python3 -I`). Sortie détaillée : `profil_familles.json`.

Lecture seule des fichiers de `/home/user/brouillons/c5x/c5_ablations/`. Aucune référence scellée ni jeu de qualification ouvert.

## Définitions

- N1 : premier chiffre ; N2 : deux premiers caractères ; N3 : trois premiers caractères si le troisième est une lettre, sinon N2.
- Marqueurs (colonne « avec marqueur ») : « + » (clé), « ( » (texte entre parenthèses), lettre doublée (ex. 11HH, 25FF).
- Population E7 : couples dont le dernier caractère de `signature` vaut 1.
- Précision : somme des poids des justes / somme des poids des justes+fausses (Horvitz-Thompson, poids de `cle.json`). Intervalle de Wilson à 95 % sur les comptes bruts non pondérés, à lire comme tel.
- « insuffisant » quand il y a moins de 5 jugés dans la famille (ou dans la vue (c)) ; pas d'extrapolation.

## Contrôles de cohérence

- Population : 76110 lignes ; signature sur 8 caractères.
- Couples signature finale 1 : 75945 ; couples E7 (`couples.jsonl`) : 75945 ; concordance : True.
- Ensembles (langue, fiche, notation) identiques : True ; écarts population→E7 : 0 ; E7→population : 0 ; doublons : 0 / 0.
- Éléments de `cle.json` : 333 ; références : 333.
- Jugés en E7 : 283 (fr 185, en 98) ; hors E7 : 50 (fr 50, en 0) ; total 333 = 283 + 50 : True.
- Incohérences a_c entre `cle.json` et population : 0.

- fr : 70532 couples E7 ; sommes par niveau {'N1': 70532, 'N2': 70532, 'N3': 70532} ; contrôle total familles : True.
- Marqueurs fr (couples) : {'texte_parentheses': 2575, 'lettre_doublee': 504}.

- en : 5413 couples E7 ; sommes par niveau {'N1': 5413, 'N2': 5413, 'N3': 5413} ; contrôle total familles : True.
- Marqueurs en (couples) : {'texte_parentheses': 111, 'lettre_doublee': 24}.

## Jugés et précision par famille N1 (E7)

### fr

| Famille | Libellé | Jugés | Justes | Fausses | Indécidables | Trop générale | Précision (toutes) | Précision (vue c) |
|---|---|---|---|---|---|---|---|---|
| 1 | Religion et Magie | 18 | 2 | 16 | 0 | 0 | 0.015 (Wilson brut 0.031–0.328, n=18) | 0.3529 (Wilson brut 0.0514–0.477, n=11) |
| 2 | Nature | 20 | 4 | 16 | 0 | 0 | 0.007 (Wilson brut 0.0807–0.416, n=20) | 0.3721 (Wilson brut 0.2505–0.8418, n=7) |
| 3 | L'Etre Humain, l'Homme en général | 35 | 8 | 24 | 3 | 1 | 0.0318 (Wilson brut 0.1325–0.4211, n=32) | 0.6294 (Wilson brut 0.2075–0.5912, n=21) |
| 4 | Société, Civilisation, Culture | 87 | 10 | 76 | 1 | 0 | 0.0109 (Wilson brut 0.0644–0.201, n=86) | 0.5046 (Wilson brut 0.2153–0.5577, n=27) |
| 7 | Bible | 14 | 1 | 13 | 0 | 0 | 0.0166 (Wilson brut 0.0127–0.3147, n=14) | 0.2353 (Wilson brut 0.0162–0.3774, n=11) |
| 8 | Littérature | 1 | 0 | 1 | 0 | 0 | insuffisant | insuffisant |
| 9 | Mythologie et Histoire de l'Antiquité Classique | 10 | 3 | 7 | 0 | 3 | 0.0906 (Wilson brut 0.1078–0.6032, n=10) | 0.1485 (Wilson brut 0.1206–0.6458, n=9) |

### en

| Famille | Libellé | Jugés | Justes | Fausses | Indécidables | Trop générale | Précision (toutes) | Précision (vue c) |
|---|---|---|---|---|---|---|---|---|
| 1 | Religion and Magic | 19 | 3 | 16 | 0 | 1 | 0.0163 (Wilson brut 0.0552–0.3757, n=19) | 0.0901 (Wilson brut 0.0757–0.4759, n=14) |
| 2 | Nature | 8 | 2 | 6 | 0 | 1 | 0.2096 (Wilson brut 0.0715–0.5907, n=8) | insuffisant |
| 3 | Human Being, Man in General | 17 | 7 | 9 | 1 | 3 | 0.2006 (Wilson brut 0.231–0.6682, n=16) | 0.7143 (Wilson brut 0.3589–0.9178, n=7) |
| 4 | Society, Civilization, Culture | 33 | 5 | 27 | 1 | 0 | 0.0276 (Wilson brut 0.0686–0.3175, n=32) | 0.3882 (Wilson brut 0.1518–0.5829, n=15) |
| 7 | Bible | 16 | 2 | 14 | 0 | 1 | 0.0115 (Wilson brut 0.035–0.3602, n=16) | 0.0851 (Wilson brut 0.0401–0.3994, n=14) |
| 9 | Classical Mythology and Ancient History | 5 | 2 | 3 | 0 | 1 | 0.4 (Wilson brut 0.1176–0.7693, n=5) | 0.4 (Wilson brut 0.1176–0.7693, n=5) |

## Familles N1 : couples E7

### fr

| Famille | Couples | Textes | Part vue (c) | Part a_pref_rang vrai | Avec marqueur |
|---|---|---|---|---|---|
| 1 | 5276 | 100 | 0.0694 | 0.2926 | 100 |
| 2 | 8646 | 100 | 0.031 | 0.2865 | 303 |
| 3 | 10991 | 100 | 0.0485 | 0.2393 | 10 |
| 4 | 40224 | 100 | 0.0216 | 0.2291 | 1267 |
| 6 | 1027 | 100 | 0.0136 | 0.2386 | 0 |
| 7 | 2448 | 100 | 0.0474 | 0.2659 | 858 |
| 8 | 286 | 98 | 0.014 | 0.4196 | 3 |
| 9 | 1634 | 97 | 0.0563 | 0.2834 | 34 |

### en

| Famille | Couples | Textes | Part vue (c) | Part a_pref_rang vrai | Avec marqueur |
|---|---|---|---|---|---|
| 1 | 565 | 100 | 0.1363 | 0.3646 | 18 |
| 2 | 529 | 85 | 0.087 | 0.3233 | 17 |
| 3 | 1170 | 96 | 0.0855 | 0.2923 | 0 |
| 4 | 2728 | 100 | 0.0891 | 0.2507 | 58 |
| 6 | 10 | 10 | 0.0 | 0.0 | 0 |
| 7 | 301 | 97 | 0.2392 | 0.2924 | 13 |
| 8 | 2 | 1 | 0.5 | 0.0 | 1 |
| 9 | 108 | 69 | 0.1944 | 0.1296 | 4 |

## Familles N3 : couples, textes, précision (tous les codes jugés)

### fr

| Famille | Libellé | Couples | Textes | Part vue (c) | Part a_pref_rang vrai | Avec marqueur | Jugés | Justes | Fausses | Précision (toutes) | Précision (vue c) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 31A | figure d'homme (nu); 'Corpo humano' (Ripa) | 7032 | 100 | 0.0597 | 0.2506 | 0 | 21 | 6 | 12 | 0.0372 (Wilson brut 0.1628–0.5625, n=18) | 0.6134 (Wilson brut 0.2801–0.7873, n=11) |
| 48C | les arts; les artistes | 3625 | 100 | 0.0154 | 0.2094 | 18 | 11 | 2 | 9 | 0.0111 (Wilson brut 0.0514–0.477, n=11) | 0.4823 (Wilson brut 0.0822–0.6411, n=7) |
| 41A | logement | 3458 | 100 | 0.0402 | 0.3175 | 0 | 7 | 2 | 4 | 0.0273 (Wilson brut 0.0968–0.7, n=6) | insuffisant |
| 46C | trafic et transport | 2592 | 99 | 0.0208 | 0.2407 | 0 | 5 | 1 | 4 | 0.3109 (Wilson brut 0.0362–0.6245, n=5) | insuffisant |
| 43C | sports, jeux et performances physiques | 2016 | 98 | 0.0179 | 0.2391 | 18 | 4 | 0 | 4 | insuffisant | insuffisant |
| 46B | commerce, affaires et finance | 1848 | 99 | 0.0162 | 0.1564 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 41D | mode, habillement | 1832 | 98 | 0.0213 | 0.3488 | 93 | 2 | 0 | 2 | insuffisant | insuffisant |
| 25F | animaux | 1754 | 99 | 0.016 | 0.3113 | 149 | 3 | 0 | 3 | insuffisant | insuffisant |
| 41C | nutrition, alimentation, aliments | 1567 | 97 | 0.0262 | 0.2119 | 47 | 4 | 2 | 2 | insuffisant | insuffisant |
| 49D | mathématiques | 1375 | 98 | 0.0116 | 0.2553 | 28 | 2 | 0 | 2 | insuffisant | insuffisant |
| 46A | la vie communautaire | 1338 | 97 | 0.0105 | 0.2078 | 0 | 2 | 1 | 1 | insuffisant | insuffisant |
| 23K | les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' | 1286 | 56 | 0.0 | 0.2061 | 0 | 2 | 0 | 2 | insuffisant | insuffisant |
| 73D | la Passion de Jésus-Christ | 1268 | 100 | 0.0252 | 0.2366 | 858 | 6 | 1 | 5 | 0.1341 (Wilson brut 0.0301–0.5635, n=6) | 0.6028 (Wilson brut 0.0362–0.6245, n=5) |
| 11P | l'Église (en tant qu'institution) | 1142 | 100 | 0.0552 | 0.3441 | 0 | 5 | 1 | 4 | 0.0531 (Wilson brut 0.0362–0.6245, n=5) | insuffisant |
| 45C | équipement et approvisionnement (de l'armée) | 1125 | 96 | 0.0044 | 0.1547 | 273 | 0 | 0 | 0 | non jugé | non jugé |
| 25H | paysage | 1111 | 100 | 0.0477 | 0.2709 | 0 | 3 | 1 | 2 | insuffisant | insuffisant |
| 44G | loi et jurisprudence | 1104 | 97 | 0.0154 | 0.1621 | 33 | 2 | 0 | 2 | insuffisant | insuffisant |
| 44B | le gouvernement, l'État; 'Politica', 'Auttorità o Potestà' (Ripa) | 1016 | 98 | 0.0394 | 0.2185 | 0 | 2 | 0 | 2 | insuffisant | insuffisant |
| 48A | l'art et le public; styles et décorations | 1000 | 93 | 0.006 | 0.179 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 49E | science et technologie | 922 | 97 | 0.0033 | 0.1584 | 110 | 0 | 0 | 0 | non jugé | non jugé |
| 47G | la construction | 856 | 97 | 0.0 | 0.2325 | 2 | 3 | 0 | 3 | insuffisant | insuffisant |
| 25I | vue de ville et paysage avec constructions façonnées par l'homme | 736 | 100 | 0.0489 | 0.2785 | 0 | 3 | 2 | 1 | insuffisant | insuffisant |
| 44A | symboles d'un état (en général) | 693 | 94 | 0.0202 | 0.2655 | 0 | 2 | 0 | 2 | insuffisant | insuffisant |
| 42B | parents avec leurs enfants | 675 | 96 | 0.1348 | 0.237 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 47D | machines, parties de machines; instruments et appareils | 672 | 98 | 0.0327 | 0.25 | 396 | 2 | 0 | 2 | insuffisant | insuffisant |
| 22A | la matière | 663 | 97 | 0.0015 | 0.2232 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 46E | poste, télégraphe et téléphone; services de la communication | 653 | 93 | 0.0061 | 0.1761 | 23 | 1 | 0 | 1 | insuffisant | insuffisant |
| 49L | écriture et lettres | 637 | 95 | 0.0251 | 0.237 | 161 | 3 | 0 | 3 | insuffisant | insuffisant |
| 45B | le soldat; la vie soldatesque | 628 | 96 | 0.0287 | 0.2102 | 0 | 2 | 0 | 2 | insuffisant | insuffisant |
| 48B | l'artiste (en général) | 628 | 95 | 0.0175 | 0.2755 | 0 | 4 | 0 | 4 | insuffisant | insuffisant |
| 25G | plantes; végétation | 619 | 82 | 0.0339 | 0.3683 | 90 | 1 | 0 | 1 | insuffisant | insuffisant |
| 43B | récréation | 614 | 96 | 0.0065 | 0.1303 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 13A | phénomènes généraux ~ magie et croyances supra-naturelles (esprits, revenants, etc.) | 602 | 97 | 0.0 | 0.2757 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 31B | esprit | 597 | 100 | 0.0117 | 0.1725 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 41B | chauffage, éclairage, ventilation | 589 | 92 | 0.034 | 0.3056 | 26 | 1 | 0 | 1 | insuffisant | insuffisant |
| 45E | communication et transport (militaire) | 586 | 95 | 0.0051 | 0.1689 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 42G | famille, liens de parenté, descendance | 558 | 96 | 0.0287 | 0.2993 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 33C | relations entre les sexes | 551 | 95 | 0.0181 | 0.1978 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 49B | enseignement scolaire, éducation | 551 | 96 | 0.0018 | 0.3212 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 43A | festivités, fêtes | 548 | 97 | 0.0219 | 0.2573 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 47I | agriculture, élevage (de bétail), horticulture, jardinier fleuriste, etc. | 537 | 93 | 0.0279 | 0.2775 | 39 | 3 | 0 | 3 | insuffisant | insuffisant |
| 47H | industrie du textile et de l'habillement | 516 | 95 | 0.0039 | 0.2791 | 0 | 4 | 0 | 4 | insuffisant | insuffisant |
| 11Q | le culte de Dieu | 503 | 91 | 0.0835 | 0.3579 | 7 | 0 | 0 | 0 | non jugé | non jugé |
| 49G | médecine, science médicale | 499 | 95 | 0.022 | 0.1643 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 33A | relations non-agressives | 494 | 94 | 0.0243 | 0.2895 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 31D | la vie humaine et ses différents âges (jeune, adulte, vieux, etc.) | 492 | 96 | 0.0386 | 0.248 | 0 | 2 | 1 | 1 | insuffisant | insuffisant |
| 97H | métamorphoses d'hommes en eau, air ou un autre élément | 468 | 94 | 0.0085 | 0.2607 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 47B | métiers et industries | 464 | 49 | 0.0 | 0.1681 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25D | types de roches; minerais et métaux; types de terre | 444 | 86 | 0.018 | 0.3041 | 34 | 1 | 0 | 1 | insuffisant | insuffisant |
| 42A | procréation, naissance et petite enfance | 397 | 96 | 0.0151 | 0.1914 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11I | prophètes, sibylles, évangélistes, Docteurs de l'Église; personnages de la Bible (hors du contexte biblique) | 382 | 100 | 0.2199 | 0.3377 | 15 | 3 | 0 | 3 | insuffisant | insuffisant |
| 42F | gestion du ménage; ménagère au travail, femme au foyer | 375 | 93 | 0.0053 | 0.2053 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 45D | insignes; division des forces armées; rangs | 368 | 79 | 0.0435 | 0.163 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 47F | avant et après la production | 340 | 81 | 0.0088 | 0.1441 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 12A | religion et culture juive | 302 | 80 | 0.0298 | 0.2086 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 44D | corps administratifs | 299 | 94 | 0.0 | 0.2241 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 47A | établissements industriels | 298 | 85 | 0.0302 | 0.3893 | 0 | 2 | 0 | 2 | insuffisant | insuffisant |
| 47E | organisation des métiers et industries | 295 | 87 | 0.0 | 0.2203 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 31F | symboles et personnifications de la Mort | 294 | 96 | 0.0068 | 0.2789 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49C | aspects (en général) de la science | 290 | 87 | 0.0034 | 0.1 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 31G | l'âme | 287 | 96 | 0.0035 | 0.2648 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 82B | noms d'animaux, plantes, objets, etc. fictifs | 283 | 98 | 0.0035 | 0.424 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 47C | procédés de fabrication, traitement des matières | 281 | 82 | 0.0925 | 0.1708 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 42E | rites d'enterrement | 276 | 81 | 0.0688 | 0.3333 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 34F | l'homme et l'animal (sauvage) | 271 | 96 | 0.1292 | 0.2915 | 0 | 7 | 0 | 7 | 0.0 (Wilson brut 0.0–0.3543, n=7) | 0.0 (Wilson brut 0.0–0.3543, n=7) |
| 61A | événements et situations historiques | 263 | 97 | 0.0 | 0.1445 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71A | Genèse : de la création à l'expulsion du paradis, et les dernières années de la vie d'Adam et d'Eve | 258 | 64 | 0.0039 | 0.3837 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 61F | noms de bâtiments historiques, d'endroits, de rues, etc. | 254 | 95 | 0.0236 | 0.2598 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 34B | animaux domestiques gardés à l'intérieur et à l'extérieur de la maison | 240 | 64 | 0.0208 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 61D | noms géographiques de pays, régions, montagnes, rivières, etc. | 240 | 95 | 0.0125 | 0.2833 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11C | Dieu le Père | 239 | 83 | 0.0084 | 0.4351 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11B | la Sainte Trinité, 'Trinitas coelestis'; le Père, le Fils et le Saint-Esprit ~ religion chrétienne | 231 | 16 | 0.013 | 0.1385 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 42D | fiançailles et mariage | 228 | 76 | 0.0044 | 0.1272 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 32A | types humains | 217 | 78 | 0.0046 | 0.1014 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11D | le Christ | 206 | 60 | 0.3107 | 0.5728 | 9 | 2 | 0 | 2 | insuffisant | insuffisant |
| 97O | métamorphoses d'objets, de plantes et de fleurs | 192 | 51 | 0.0208 | 0.401 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 32B | les peuples; groupes ethniques; nationalités | 191 | 51 | 0.0209 | 0.2042 | 10 | 0 | 0 | 0 | non jugé | non jugé |
| 22C | lumière | 185 | 54 | 0.0486 | 0.2486 | 30 | 1 | 0 | 1 | insuffisant | insuffisant |
| 21A | l'air (un des quatre éléments) | 183 | 76 | 0.0109 | 0.2186 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25K | paysages en zone non tempérée, paysages exotiques | 170 | 44 | 0.1176 | 0.1882 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 46D | la presse, le journalisme | 167 | 47 | 0.006 | 0.1317 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24C | les planètes (sauf la terre) | 156 | 41 | 0.1538 | 0.609 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 71W | le livre de Job | 151 | 66 | 0.0199 | 0.1854 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73F | vies et actes des apôtres de Jésus-Christ; les épîtres | 150 | 32 | 0.1467 | 0.4333 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 11K | diable(s) et démons | 147 | 68 | 0.0204 | 0.381 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 92L | dieux de la terre et de la fertilité ~ des montagnes et des forêts | 146 | 68 | 0.0205 | 0.363 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 31E | mort de l'être humain | 142 | 66 | 0.0704 | 0.1408 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73C | la vie publique de Jésus-Christ : de son baptême à sa Passion | 142 | 37 | 0.0493 | 0.2042 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 13C | signes et objets magiques (nombres, mots, etc.) | 141 | 76 | 0.0 | 0.1064 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 14C | signes et symboles astrologiques | 141 | 76 | 0.0 | 0.1064 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 61C | noms propres de plantes et d'animaux | 141 | 68 | 0.0 | 0.3759 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 21B | la terre (un des quatre éléments) | 135 | 61 | 0.0148 | 0.3185 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11S | le ciel, le Paradis, l'Autre monde | 129 | 61 | 0.0465 | 0.1705 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92D | divinités secondaires du Ciel ~ au service ou de l'entourage des grands dieux du Ciel | 129 | 52 | 0.0078 | 0.186 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11G | anges | 123 | 49 | 0.0894 | 0.3171 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12B | religions non-chrétiennes et leurs cultes (en général) | 120 | 40 | 0.0417 | 0.2583 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23B | période de plus d'une année | 114 | 54 | 0.0 | 0.2368 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26F | beau et mauvais temps | 110 | 60 | 0.0 | 0.3 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49M | fabrication d'imprimés, fabrication de livre | 109 | 44 | 0.0826 | 0.2294 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25A | cartes, atlas | 105 | 50 | 0.019 | 0.2667 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71O | les prophètes (avant et après la captivité à Babylone) | 105 | 62 | 0.0762 | 0.1524 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 23M | les douze mois exprimés par des natures mortes de fleurs et/ou de fruits | 104 | 6 | 0.0 | 0.6154 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25E | ères géologiques, géologie historique, période | 102 | 54 | 0.0 | 0.1471 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 34D | maîtrise et éradication d'animaux nuisibles | 101 | 58 | 0.0297 | 0.1386 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92B | les principaux dieux du Ciel, et leur suite | 101 | 55 | 0.0 | 0.1188 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92C | les principales déesses du Ciel, et leur suite | 101 | 55 | 0.0 | 0.1188 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45K | siège, guerre de siège | 97 | 29 | 0.0825 | 0.2062 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 96A | Divinités romaines, et divinités étrangères insérées dans le panthéon classique | 97 | 58 | 0.0206 | 0.2165 | 2 | 0 | 0 | 0 | non jugé | non jugé |
| 61H | noms d'organisations, de compagnies, de syndicats, etc. | 94 | 55 | 0.0 | 0.1383 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49K | disciplines de l'histoire; la philologie | 88 | 45 | 0.0114 | 0.2273 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11L | doctrine chrétienne | 87 | 46 | 0.0 | 0.1609 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 44C | le citoyen et ses droits | 87 | 39 | 0.0115 | 0.1149 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71P | histoire du prophète Daniel; ses visions et ses prophéties | 82 | 40 | 0.0366 | 0.3049 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12E | religion grecque (cultures minoenne et mycénienne incluses) | 77 | 9 | 0.0 | 0.1429 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12F | religion de la Rome antique (religion étrusque incluse) | 77 | 9 | 0.0 | 0.1429 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 91A | genèse de l'univers ~ mythologie de l'antiquité classique | 77 | 49 | 0.026 | 0.4805 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23R | jour et nuit | 74 | 17 | 0.2027 | 0.3919 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 91B | progéniture d'Uranus et de Gaia (les Titans, Cyclopes, Hécatonchires) | 73 | 46 | 0.4932 | 0.6575 | 0 | 2 | 0 | 2 | insuffisant | insuffisant |
| 13B | sorcellerie | 69 | 36 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 42Z | familles exotiques et non monogames | 67 | 38 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11H | saints | 66 | 17 | 0.8788 | 0.303 | 42 | 3 | 1 | 2 | insuffisant | insuffisant |
| 44E | services publics | 66 | 40 | 0.0303 | 0.0909 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12U | autres religions, cultes et doctrine | 61 | 28 | 0.0 | 0.6885 | 27 | 0 | 0 | 0 | non jugé | non jugé |
| 45H | bataille, combat en général | 57 | 29 | 0.0 | 0.0877 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71E | Exode, Lévitique, Nombres, Deutéronome, Josué : de l'oppression du peuple d'Israël en Égypte à son établissement au pays de Canaan | 53 | 23 | 0.1321 | 0.2075 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 21D | l'eau (un des quatre éléments) | 52 | 30 | 0.1346 | 0.3077 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73A | (épisodes de la vie de) Jean le Baptiste (Jean Baptiste), et la Vierge (Marie) | 49 | 25 | 0.102 | 0.5918 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 21C | le feu (un des quatre éléments) | 48 | 31 | 0.125 | 0.4375 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73B | naissance et jeunesse de Jésus-Christ | 48 | 19 | 0.3125 | 0.2083 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 73E | événements allant de la Résurrection à la Pentecôte (Matthieu 28; Marc 16; Luc 4; Jean 20-21; Actes 1:3-11); et la mort de Marie et de Joseph | 48 | 15 | 0.0833 | 0.125 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23U | chronologie | 46 | 25 | 0.2609 | 0.4565 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 44F | révolution, révolte, rébellion | 46 | 33 | 0.0 | 0.0652 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45G | mesures défensives (militaires) | 46 | 23 | 0.0 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11E | le Saint-Esprit | 45 | 10 | 0.0 | 0.3111 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23A | allégorie du Temps et de l'Éternité | 45 | 21 | 0.0 | 0.2667 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24B | la lune en tant que corps céleste | 44 | 11 | 0.0 | 0.3182 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49A | éducation | 44 | 21 | 0.0 | 0.2045 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11T | Enfer et Purgatoire | 42 | 23 | 0.0714 | 0.2381 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12N | religions traditionnelles chinoises | 42 | 12 | 0.0 | 0.0714 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12R | religions des Indiens précolombiens d'Amérique | 41 | 12 | 0.0 | 0.1707 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11U | le Jugement Dernier | 40 | 10 | 0.0 | 0.1 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 33B | relations agressives, hostilité, animosité | 40 | 22 | 0.1 | 0.2 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 23O | le zodiaque; les douze signes zodiacaux réunis | 39 | 20 | 0.0769 | 0.1538 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26C | vents | 39 | 22 | 0.0 | 0.6923 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25B | continents représentés allégoriquement | 38 | 9 | 0.0 | 0.1053 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45L | occupation ~ guerre | 38 | 25 | 0.0 | 0.2105 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71S | les prophètes après la captivité à Babylone | 38 | 20 | 0.0 | 0.3421 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 34C | protection des animaux | 34 | 13 | 0.0 | 0.0882 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 22D | son | 33 | 21 | 0.0 | 0.0909 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45A | guerre et paix | 30 | 17 | 0.0 | 0.1333 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12H | Hindouisme, Bouddhisme, Jaïnisme | 28 | 16 | 0.0 | 0.1071 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 97B | métamorphoses d'hommes en plantes ou fleurs | 28 | 11 | 0.0714 | 0.2857 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24A | le soleil en tant que corps céleste | 25 | 13 | 0.0 | 0.48 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73G | Apocalypse de Jean, Révélation de Jean | 25 | 18 | 0.0 | 0.48 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 94G | la dixième année de la guerre de Troie (2e part.) : Achille reprend part au combat; ses derniers faits d'armes et sa mort | 25 | 17 | 0.12 | 0.28 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 95A | les légendes héroïques de la Grèce (II) : les héros | 25 | 9 | 0.16 | 0.2 | 17 | 2 | 2 | 0 | insuffisant | insuffisant |
| 22E | température | 24 | 10 | 0.0417 | 0.3333 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 45I | après la bataille | 24 | 14 | 0.0417 | 0.2083 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 95B | les légendes héroïques grecques (II) : les héroïnes | 24 | 9 | 0.0 | 0.25 | 15 | 0 | 0 | 0 | non jugé | non jugé |
| 11F | la Vierge Marie | 23 | 17 | 0.2174 | 0.4348 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 11O | combat des Vertus et des Vices, Psychomachie | 23 | 16 | 0.0 | 0.1304 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12C | religion égyptienne | 22 | 12 | 0.0 | 0.0909 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12L | religion germanique et scandinave | 22 | 12 | 0.0 | 0.0909 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12G | Mithriacisme et autres religions hellénistiques ou de la fin de l'empire romain (religions perses incluses) | 21 | 11 | 0.0 | 0.1429 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 25C | phénomènes géologiques | 21 | 17 | 0.0 | 0.2857 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45M | non-combattants ~ guerre | 21 | 12 | 0.381 | 0.619 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 13D | enchantement (le mauvais oeil, transformation, guérisons, etc.) | 20 | 12 | 0.4 | 0.45 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 48 | art | 20 | 10 | 0.0 | 0.15 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12D | religions babylonienne et assyrienne et autres religions du Proche-Orient et de l'Afrique du Nord | 19 | 9 | 0.0 | 0.1053 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12O | Shintoïsme | 19 | 9 | 0.0 | 0.1053 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24 | le ciel, le firmament (les corps célestes) | 19 | 9 | 0.0 | 0.1579 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 61B | personnages historiques (portraits et scènes de leur vie) | 19 | 9 | 0.0 | 0.1053 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26B | pluie | 18 | 9 | 0.1111 | 0.7222 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 97K | métamorphoses ~ sexe | 18 | 9 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92N | dieux des Enfers | 17 | 9 | 0.0 | 0.8824 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 22B | électricité et magnétisme | 16 | 10 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71X | les livres lyriques : les Psaumes et le Cantique des Cantiques | 16 | 10 | 0.0 | 0.375 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 97N | métamorphoses d'animaux (fabuleux) | 16 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23D | saisons de l'année (en particulier comme personnifications); 'Stagione', 'Le quattro stagioni dell'anno' (Ripa) | 14 | 5 | 0.0 | 0.1429 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92H | les dieux des eaux : Neptune et son entourage | 14 | 8 | 0.0 | 0.3571 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92K | les dieux des eaux : l'ancienne dynastie (seconde série) : les enfants d'Océan, les divinités des rivières, des nappes et bassins d'eau | 14 | 8 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 91E | origine de l'homme | 13 | 8 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 94I | aventures des Grecs après la chute de Troie; le retour d'Ulysse (Homère, Odyssée) | 13 | 6 | 0.5385 | 0.1538 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26A | nuages | 12 | 10 | 0.0833 | 0.75 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 43D | autres activités de loisir | 12 | 9 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47L | industrie de la construction navale | 11 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49N | lecture | 11 | 8 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12I | Islam, Islamisme, Mahométisme | 10 | 9 | 0.0 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24D | les étoiles | 10 | 4 | 0.6 | 0.8 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26E | orage | 10 | 5 | 0.3 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92G | divinités secondaires du Ciel ~ destin, sort, adversité | 10 | 9 | 0.2 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 97G | métamorphoses d'hommes en astres et constellations | 10 | 3 | 0.0 | 0.4 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26D | gel, temps glacial | 9 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45F | préparatifs pour le combat | 9 | 7 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 61G | noms d'objets et d'objets fabriqués par l'homme | 9 | 7 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 94M | (histoire de) Thésée | 9 | 1 | 1.0 | 0.0 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 23S | les empires, les puissances du monde | 8 | 7 | 0.0 | 0.125 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 94L | (histoire d') Hercule (Héraclès) | 8 | 1 | 1.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 24F | firmament, ciel, la voûte céleste | 7 | 6 | 0.7143 | 0.7143 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 34E | animaux confinés | 7 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11M | Sapience et les sept Vertus, c.à d. les trois Vertus théologales et les quatre Vertus cardinales | 6 | 5 | 0.0 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71L | le royaume divisé : histoire du royaume du sud (Juda) | 6 | 4 | 0.0 | 0.1667 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23P | semaines | 5 | 3 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47K | commerce de la pêche | 5 | 5 | 0.0 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 61E | noms de villes et de villages | 5 | 3 | 1.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23H | saisons de l'année exprimées par des concepts autres que des personnifications, des activités humaines, des paysages ou des natures mortes de fleurs et/ou de fruits | 4 | 3 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 29A | animaux agissant comme des êtres humains | 4 | 2 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12S | religions australiennes et malayo-polynésiennes | 3 | 3 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 13E | divination, prédiction ~ magie | 3 | 1 | 0.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71D | Genèse : histoire de Joseph | 3 | 1 | 1.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 82A | noms de personnages figurant dans une oeuvre littéraire | 3 | 1 | 1.0 | 0.0 | 3 | 0 | 0 | 0 | non jugé | non jugé |
| 92I | les dieux des eaux : l'ancienne dynastie (première série) : les descendants de Pontus et les monstres marins | 3 | 2 | 1.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11A | Dieu (en général) ~ religion chrétienne | 2 | 1 | 0.0 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23F | saisons de l'année exprimées par des paysages | 2 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 61I | noms d'événements et de situations historiques | 2 | 2 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71G | histoire de Saül | 2 | 1 | 1.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71H | histoire de David | 2 | 1 | 1.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 94F | la dixième année de la guerre de Troie (1re part.); la colère d'Achille : de la querelle à propos de Briséis à la mort de Patrocle | 2 | 1 | 1.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23C | année, année solaire | 1 | 1 | 1.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23N | les douze mois de l'année exprimés par des concepts autres que des personnifications, des activités humaines ou des natures mortes de fleurs et/ou de fruits | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24G | sphères ~ firmament | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 36B | destruction, détérioration environnemental | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71B | Genèse : de la descendance de Caïn et de Seth à Abraham | 1 | 1 | 1.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71F | la période des Juges | 1 | 1 | 1.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 93A | réunions des dieux | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |

### en

| Famille | Libellé | Couples | Textes | Part vue (c) | Part a_pref_rang vrai | Avec marqueur | Jugés | Justes | Fausses | Précision (toutes) | Précision (vue c) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 31A | the (nude) human figure; 'Corpo humano' (Ripa) | 478 | 87 | 0.1569 | 0.249 | 0 | 7 | 4 | 2 | 0.2768 (Wilson brut 0.3–0.9032, n=6) | 0.8 (Wilson brut 0.3755–0.9638, n=5) |
| 41A | housing | 300 | 89 | 0.1733 | 0.3933 | 0 | 7 | 2 | 5 | 0.0942 (Wilson brut 0.0822–0.6411, n=7) | 0.4498 (Wilson brut 0.0968–0.7, n=6) |
| 32B | peoples; ethnic groups; nationalities | 268 | 78 | 0.0112 | 0.3246 | 0 | 4 | 0 | 4 | insuffisant | insuffisant |
| 48C | the arts; artists | 205 | 66 | 0.0683 | 0.2829 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 46A | communal life | 197 | 84 | 0.0203 | 0.2081 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 46C | traffic and transport | 175 | 76 | 0.0629 | 0.2457 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 11Q | the worship of God | 173 | 100 | 0.1098 | 0.3988 | 0 | 4 | 0 | 4 | insuffisant | insuffisant |
| 11P | the Church (as institution) | 147 | 35 | 0.0272 | 0.4422 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 31D | human life and its ages (young, adult, old, etc.) | 130 | 76 | 0.0308 | 0.4385 | 0 | 3 | 2 | 1 | insuffisant | insuffisant |
| 45E | communication and transport | 120 | 59 | 0.0 | 0.1 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 43C | sports, games and physical performances | 104 | 52 | 0.1731 | 0.3462 | 1 | 1 | 0 | 1 | insuffisant | insuffisant |
| 45C | (military) equipment and supply | 103 | 52 | 0.0583 | 0.165 | 9 | 0 | 0 | 0 | non jugé | non jugé |
| 22A | matter | 102 | 48 | 0.0 | 0.098 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 41D | fashion, clothing | 91 | 42 | 0.1648 | 0.3626 | 6 | 1 | 1 | 0 | insuffisant | insuffisant |
| 49B | scholastic education, tuition | 91 | 61 | 0.0 | 0.3187 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 25F | animals | 87 | 25 | 0.0345 | 0.2989 | 4 | 2 | 1 | 1 | insuffisant | insuffisant |
| 31G | the soul | 82 | 76 | 0.0 | 0.3415 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 44A | symbols of the state (in general) | 77 | 62 | 0.0 | 0.1429 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49G | medicine, medical science | 77 | 49 | 0.0909 | 0.1948 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 71E | Exodus, Leviticus, Numbers, Deuteronomy, Joshua: from the bondage of the Israelites in Egypt to their settlement in Canaan | 76 | 76 | 0.0 | 0.3684 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 11D | Christ | 75 | 43 | 0.16 | 0.5333 | 0 | 4 | 0 | 4 | insuffisant | insuffisant |
| 49E | science and technology | 74 | 57 | 0.0 | 0.0811 | 12 | 1 | 0 | 1 | insuffisant | insuffisant |
| 73D | Passion of Christ | 74 | 66 | 0.0405 | 0.1892 | 13 | 0 | 0 | 0 | non jugé | non jugé |
| 41C | nutrition, nourishment | 73 | 31 | 0.1233 | 0.1644 | 3 | 1 | 0 | 1 | insuffisant | insuffisant |
| 49D | mathematics | 73 | 49 | 0.0274 | 0.1918 | 2 | 0 | 0 | 0 | non jugé | non jugé |
| 42B | parents with their children | 70 | 45 | 0.3857 | 0.5 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 48A | art and the public; styles and ornaments | 66 | 32 | 0.0 | 0.1515 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 25G | plants; vegetation | 63 | 15 | 0.1111 | 0.6825 | 8 | 0 | 0 | 0 | non jugé | non jugé |
| 49M | production of printed matter, book-production | 63 | 55 | 0.0476 | 0.254 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24C | planets (except the earth) | 62 | 10 | 0.3226 | 0.4516 | 0 | 3 | 0 | 3 | insuffisant | insuffisant |
| 33C | relations between the sexes | 62 | 16 | 0.0 | 0.129 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 98A | events and situations from classical history | 61 | 61 | 0.0 | 0.1311 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73F | lives and acts of the apostles of Christ; epistles | 56 | 5 | 0.2857 | 0.3571 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 44B | government, the State; 'Politica', 'Auttorità o Potestà' (Ripa) | 52 | 35 | 0.2692 | 0.4808 | 0 | 2 | 1 | 1 | insuffisant | insuffisant |
| 25H | landscapes | 48 | 26 | 0.1667 | 0.375 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49L | writing and letters | 48 | 28 | 0.0417 | 0.0833 | 8 | 1 | 0 | 1 | insuffisant | insuffisant |
| 13A | general phenomena ~ magic and supernaturalism (spirits, ghosts, etc.) | 46 | 27 | 0.0217 | 0.1087 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 44G | law and jurisprudence | 46 | 35 | 0.0435 | 0.2174 | 3 | 0 | 0 | 0 | non jugé | non jugé |
| 42A | procreation, birth and (early) youth | 41 | 33 | 0.0488 | 0.0976 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 25I | city-view, and landscape with man-made constructions | 40 | 27 | 0.025 | 0.425 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 43B | recreation | 40 | 35 | 0.0 | 0.175 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47I | agriculture, cattle-breeding, horticulture, flowerculture, etc. | 38 | 30 | 0.1316 | 0.2368 | 1 | 2 | 0 | 1 | insuffisant | insuffisant |
| 46B | trade, commerce and finance | 37 | 24 | 0.1351 | 0.1892 | 0 | 2 | 1 | 1 | insuffisant | insuffisant |
| 42E | burial rites | 35 | 28 | 0.1143 | 0.2 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 25D | rock types; minerals and metals; soil types | 34 | 26 | 0.0294 | 0.2647 | 1 | 1 | 0 | 1 | insuffisant | insuffisant |
| 34F | man and (wild) animal | 33 | 33 | 0.303 | 0.5152 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 31B | mind, spirit | 32 | 21 | 0.0312 | 0.2812 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 42F | household management; housewife at work | 31 | 30 | 0.0 | 0.129 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 46E | post, telegraph and telephone; means of communication | 31 | 21 | 0.0323 | 0.3548 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 31F | symbols and personifications of Death | 29 | 25 | 0.0345 | 0.069 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 42G | family, relationship, descent | 29 | 18 | 0.3103 | 0.3793 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 47G | building activities | 29 | 28 | 0.0 | 0.2069 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47D | machines; parts of machines; tools and appliances | 28 | 17 | 0.1071 | 0.25 | 10 | 0 | 0 | 0 | non jugé | non jugé |
| 45D | insignia; division of armed forces; ranks | 26 | 16 | 0.2692 | 0.5385 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47C | industrial processes, handling of materials | 25 | 20 | 0.04 | 0.08 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73A | (scenes from the life of) John the Baptist and Mary | 25 | 20 | 0.4 | 0.52 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 44D | administrative bodies | 21 | 20 | 0.0 | 0.2857 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11F | the Virgin Mary | 20 | 15 | 0.25 | 0.0 | 0 | 2 | 0 | 2 | insuffisant | insuffisant |
| 43A | festivities | 20 | 19 | 0.1 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47F | before and after production | 20 | 17 | 0.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 44F | revolution, revolt | 19 | 18 | 0.0 | 0.2632 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 71K | division of the Kingdom, and story of Israel, the Northern Kingdom | 19 | 1 | 1.0 | 0.0 | 0 | 9 | 2 | 7 | 0.2222 (Wilson brut 0.0632–0.5474, n=9) | 0.2222 (Wilson brut 0.0632–0.5474, n=9) |
| 22C | light | 18 | 12 | 0.0556 | 0.0556 | 4 | 0 | 0 | 0 | non jugé | non jugé |
| 45B | the soldier; the soldier's life | 17 | 15 | 0.1176 | 0.2941 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11H | saints | 16 | 12 | 1.0 | 0.25 | 12 | 4 | 3 | 1 | insuffisant | insuffisant |
| 12A | Jewish religion and culture | 16 | 8 | 0.0 | 0.25 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 34D | control and eradication of injurious animals | 16 | 8 | 0.0 | 0.25 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11I | prophets, sibyls, evangelists, Doctors of the Church; persons ~ the Bible (not in biblical context) | 15 | 9 | 0.8667 | 0.5333 | 5 | 2 | 0 | 2 | insuffisant | insuffisant |
| 47H | textile industry and clothing industry | 15 | 13 | 0.0667 | 0.4 | 1 | 0 | 0 | 0 | non jugé | non jugé |
| 49C | aspects of science in general | 15 | 14 | 0.2 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 48B | artist (in general) | 14 | 9 | 0.2143 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49N | reading | 14 | 14 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 14C | astrological signs and symbols | 13 | 13 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 32A | human types | 13 | 13 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45G | defensive measures (military) | 12 | 11 | 0.0 | 0.3333 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92C | the great goddesses of Heaven, and their train | 12 | 2 | 1.0 | 0.0 | 0 | 2 | 1 | 1 | insuffisant | insuffisant |
| 23K | the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months' | 11 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 34B | domestic animals, kept in and outside the house | 10 | 8 | 0.3 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49K | historical disciplines; philology | 10 | 8 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 61A | historical events and situations | 10 | 10 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71W | the book of Job | 10 | 10 | 0.2 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23B | period of more than one year | 9 | 9 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25A | maps, atlases | 9 | 8 | 0.2222 | 0.2222 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 46D | press, journalism | 9 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 21B | earth (one of the four elements) | 8 | 8 | 0.0 | 0.625 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47B | handicrafts and industries | 8 | 4 | 0.25 | 0.25 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71A | Genesis from the creation to the expulsion from paradise, and later years of Adam and Eve | 8 | 7 | 0.5 | 0.375 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71O | prophets (before and during the Babylonian Captivity) | 8 | 8 | 0.25 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92I | gods of the waters: the older dynasty (first series): offspring of Pontus and the monsters of the sea | 8 | 8 | 0.0 | 0.25 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11G | angels | 7 | 7 | 0.1429 | 0.1429 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12E | Greek religion (including Minoan and Mycenaean culture) | 7 | 7 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12F | Roman religion (including Etruscan religion) | 7 | 7 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 21D | water (one of the four elements) | 7 | 7 | 0.0 | 0.5714 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 73E | events from Resurrection to Pentecost (Matthew 28; Mark 16; Luke 24; John 20-21; Acts 1:3-11); Mary's and Joseph's death | 6 | 6 | 0.1667 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92D | lesser divinities of Heaven ~ serving and attendant environment | 6 | 6 | 0.0 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 21A | air (one of the four elements) | 5 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26C | winds | 5 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 33A | non-aggressive relationships | 5 | 5 | 0.2 | 0.6 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 34C | protection of animals | 5 | 5 | 0.0 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 41B | heating, lighting, ventilating | 5 | 5 | 0.6 | 0.8 | 2 | 0 | 0 | 0 | non jugé | non jugé |
| 42Z | exotic and non-monogamous family forms | 5 | 5 | 0.2 | 0.2 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 92H | gods of the waters: Neptune and his environment | 5 | 5 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11C | God the Father | 4 | 4 | 0.25 | 0.25 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25C | geological phenomena | 4 | 4 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 25K | landscapes in the non-temperate zone, exotic landscapes | 4 | 3 | 0.5 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 33B | aggressive relationships, enmity, animosity | 4 | 4 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45K | siege, position war | 4 | 4 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47E | organization of craft and industry | 4 | 4 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49A | education | 4 | 4 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 49F | biology | 4 | 4 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71T | the book of Tobit | 4 | 1 | 1.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 73B | birth and youth of Christ | 4 | 2 | 1.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 11L | Christian doctrine | 3 | 3 | 0.0 | 0.3333 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12I | Islam, Mohammedanism | 3 | 3 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 13D | enchantment (evil eye, transformation, healings, etc.) | 3 | 3 | 0.3333 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 22D | sound | 3 | 3 | 0.0 | 0.6667 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 24 | the heavens (celestial bodies) | 3 | 3 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 31E | death of human being | 3 | 3 | 0.6667 | 0.6667 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 44C | the citizen and his rights | 3 | 3 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45H | battle, fighting in general | 3 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71S | prophets (after the Babylonian Captivity) | 3 | 3 | 0.6667 | 0.6667 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11K | devil(s) and demons | 2 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 11M | 'Sapientia' and the Seven Virtues, i.e. the Three Theological and the Four Cardinal Virtues | 2 | 2 | 1.0 | 1.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 11S | heaven, celestial paradise, New Earth | 2 | 2 | 0.5 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 13B | witchcraft, sorcery | 2 | 2 | 0.5 | 0.0 | 1 | 1 | 0 | 1 | insuffisant | insuffisant |
| 26A | clouds | 2 | 2 | 0.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 42D | betrothal and marriage | 2 | 2 | 0.5 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 45M | non-combatants ~ war | 2 | 2 | 0.5 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 47A | industrial structures | 2 | 2 | 0.5 | 0.5 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71G | story of Saul | 2 | 1 | 1.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 71P | the story of the prophet Daniel; his visions and prophecies | 2 | 2 | 0.0 | 0.5 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 92A | the Olympian gods together: Jupiter, Juno, Neptune, Ceres, Apollo, Diana, Mars, Venus, Mercury, Minerva, Vulcan, Vesta (or Bacchus) | 2 | 2 | 1.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 92B | the great gods of Heaven, and their train | 2 | 1 | 1.0 | 0.0 | 0 | 1 | 1 | 0 | insuffisant | insuffisant |
| 94F | the tenth year of the Trojan war (part I); the wrath of Achilles: from the quarrel about Briseis to the death of Patroclus | 2 | 2 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 94G | the tenth year of the Trojan war (part II): Achilles back to war; his last deeds and his death | 2 | 2 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 96D | heroines, female characters from the legendary origins of Rome | 2 | 1 | 1.0 | 0.0 | 2 | 1 | 0 | 1 | insuffisant | insuffisant |
| 97H | metamorphoses of male persons into water, air, or other elements | 2 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 98B | male persons from classical history | 2 | 2 | 1.0 | 0.0 | 2 | 0 | 0 | 0 | non jugé | non jugé |
| 11N | Vice, and the Seven Deadly Sins | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 12B | non-Christian religions and cults (in general) | 1 | 1 | 0.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23E | seasons of the year represented by scenes showing human activities, usually in a landscape | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23H | seasons of the year represented by concepts other than personifications, human activities, landscapes, or still lifes of flowers and/or fruits (e.g. biblical scenes) | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 23U | chronology | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26B | rain | 1 | 1 | 0.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 26D | frost, freezing weather | 1 | 1 | 1.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 44E | government services, public services | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71D | Genesis: the story of Joseph | 1 | 1 | 1.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 71H | story of David | 1 | 1 | 1.0 | 0.0 | 0 | 1 | 0 | 1 | insuffisant | insuffisant |
| 73C | public life of Christ: from his baptism until the Passion | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 73G | the Revelation of John, the Apocalypse | 1 | 1 | 1.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 82A | names of literary characters | 1 | 1 | 1.0 | 0.0 | 1 | 0 | 0 | 0 | non jugé | non jugé |
| 82B | names of fictional animals, plants, objects, etc. | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 94I | adventures of the Greeks after the fall of Troy: the wanderings of Ulysses (Homer, Odyssey) | 1 | 1 | 1.0 | 1.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |
| 96A | Roman deities, and foreign deities included in the classical Pantheon | 1 | 1 | 0.0 | 0.0 | 0 | 0 | 0 | 0 | non jugé | non jugé |

## Quarante familles N3 les plus volumineuses

### fr

| Rang | Famille N3 | Couples | Libellé français | Libellé anglais |
|---|---|---|---|---|
| 1 | 31A | 7032 | figure d'homme (nu); 'Corpo humano' (Ripa) | the (nude) human figure; 'Corpo humano' (Ripa) |
| 2 | 48C | 3625 | les arts; les artistes | the arts; artists |
| 3 | 41A | 3458 | logement | housing |
| 4 | 46C | 2592 | trafic et transport | traffic and transport |
| 5 | 43C | 2016 | sports, jeux et performances physiques | sports, games and physical performances |
| 6 | 46B | 1848 | commerce, affaires et finance | trade, commerce and finance |
| 7 | 41D | 1832 | mode, habillement | fashion, clothing |
| 8 | 25F | 1754 | animaux | animals |
| 9 | 41C | 1567 | nutrition, alimentation, aliments | nutrition, nourishment |
| 10 | 49D | 1375 | mathématiques | mathematics |
| 11 | 46A | 1338 | la vie communautaire | communal life |
| 12 | 23K | 1286 | les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' | the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months' |
| 13 | 73D | 1268 | la Passion de Jésus-Christ | Passion of Christ |
| 14 | 11P | 1142 | l'Église (en tant qu'institution) | the Church (as institution) |
| 15 | 45C | 1125 | équipement et approvisionnement (de l'armée) | (military) equipment and supply |
| 16 | 25H | 1111 | paysage | landscapes |
| 17 | 44G | 1104 | loi et jurisprudence | law and jurisprudence |
| 18 | 44B | 1016 | le gouvernement, l'État; 'Politica', 'Auttorità o Potestà' (Ripa) | government, the State; 'Politica', 'Auttorità o Potestà' (Ripa) |
| 19 | 48A | 1000 | l'art et le public; styles et décorations | art and the public; styles and ornaments |
| 20 | 49E | 922 | science et technologie | science and technology |
| 21 | 47G | 856 | la construction | building activities |
| 22 | 25I | 736 | vue de ville et paysage avec constructions façonnées par l'homme | city-view, and landscape with man-made constructions |
| 23 | 44A | 693 | symboles d'un état (en général) | symbols of the state (in general) |
| 24 | 42B | 675 | parents avec leurs enfants | parents with their children |
| 25 | 47D | 672 | machines, parties de machines; instruments et appareils | machines; parts of machines; tools and appliances |
| 26 | 22A | 663 | la matière | matter |
| 27 | 46E | 653 | poste, télégraphe et téléphone; services de la communication | post, telegraph and telephone; means of communication |
| 28 | 49L | 637 | écriture et lettres | writing and letters |
| 29 | 45B | 628 | le soldat; la vie soldatesque | the soldier; the soldier's life |
| 30 | 48B | 628 | l'artiste (en général) | artist (in general) |
| 31 | 25G | 619 | plantes; végétation | plants; vegetation |
| 32 | 43B | 614 | récréation | recreation |
| 33 | 13A | 602 | phénomènes généraux ~ magie et croyances supra-naturelles (esprits, revenants, etc.) | general phenomena ~ magic and supernaturalism (spirits, ghosts, etc.) |
| 34 | 31B | 597 | esprit | mind, spirit |
| 35 | 41B | 589 | chauffage, éclairage, ventilation | heating, lighting, ventilating |
| 36 | 45E | 586 | communication et transport (militaire) | communication and transport |
| 37 | 42G | 558 | famille, liens de parenté, descendance | family, relationship, descent |
| 38 | 33C | 551 | relations entre les sexes | relations between the sexes |
| 39 | 49B | 551 | enseignement scolaire, éducation | scholastic education, tuition |
| 40 | 43A | 548 | festivités, fêtes | festivities |

### en

| Rang | Famille N3 | Couples | Libellé français | Libellé anglais |
|---|---|---|---|---|
| 1 | 31A | 478 | figure d'homme (nu); 'Corpo humano' (Ripa) | the (nude) human figure; 'Corpo humano' (Ripa) |
| 2 | 41A | 300 | logement | housing |
| 3 | 32B | 268 | les peuples; groupes ethniques; nationalités | peoples; ethnic groups; nationalities |
| 4 | 48C | 205 | les arts; les artistes | the arts; artists |
| 5 | 46A | 197 | la vie communautaire | communal life |
| 6 | 46C | 175 | trafic et transport | traffic and transport |
| 7 | 11Q | 173 | le culte de Dieu | the worship of God |
| 8 | 11P | 147 | l'Église (en tant qu'institution) | the Church (as institution) |
| 9 | 31D | 130 | la vie humaine et ses différents âges (jeune, adulte, vieux, etc.) | human life and its ages (young, adult, old, etc.) |
| 10 | 45E | 120 | communication et transport (militaire) | communication and transport |
| 11 | 43C | 104 | sports, jeux et performances physiques | sports, games and physical performances |
| 12 | 45C | 103 | équipement et approvisionnement (de l'armée) | (military) equipment and supply |
| 13 | 22A | 102 | la matière | matter |
| 14 | 41D | 91 | mode, habillement | fashion, clothing |
| 15 | 49B | 91 | enseignement scolaire, éducation | scholastic education, tuition |
| 16 | 25F | 87 | animaux | animals |
| 17 | 31G | 82 | l'âme | the soul |
| 18 | 44A | 77 | symboles d'un état (en général) | symbols of the state (in general) |
| 19 | 49G | 77 | médecine, science médicale | medicine, medical science |
| 20 | 71E | 76 | Exode, Lévitique, Nombres, Deutéronome, Josué : de l'oppression du peuple d'Israël en Égypte à son établissement au pays de Canaan | Exodus, Leviticus, Numbers, Deuteronomy, Joshua: from the bondage of the Israelites in Egypt to their settlement in Canaan |
| 21 | 11D | 75 | le Christ | Christ |
| 22 | 49E | 74 | science et technologie | science and technology |
| 23 | 73D | 74 | la Passion de Jésus-Christ | Passion of Christ |
| 24 | 41C | 73 | nutrition, alimentation, aliments | nutrition, nourishment |
| 25 | 49D | 73 | mathématiques | mathematics |
| 26 | 42B | 70 | parents avec leurs enfants | parents with their children |
| 27 | 48A | 66 | l'art et le public; styles et décorations | art and the public; styles and ornaments |
| 28 | 25G | 63 | plantes; végétation | plants; vegetation |
| 29 | 49M | 63 | fabrication d'imprimés, fabrication de livre | production of printed matter, book-production |
| 30 | 24C | 62 | les planètes (sauf la terre) | planets (except the earth) |
| 31 | 33C | 62 | relations entre les sexes | relations between the sexes |
| 32 | 98A | 61 | événements et scènes de l'histoire de l'antiquité classique | events and situations from classical history |
| 33 | 73F | 56 | vies et actes des apôtres de Jésus-Christ; les épîtres | lives and acts of the apostles of Christ; epistles |
| 34 | 44B | 52 | le gouvernement, l'État; 'Politica', 'Auttorità o Potestà' (Ripa) | government, the State; 'Politica', 'Auttorità o Potestà' (Ripa) |
| 35 | 25H | 48 | paysage | landscapes |
| 36 | 49L | 48 | écriture et lettres | writing and letters |
| 37 | 13A | 46 | phénomènes généraux ~ magie et croyances supra-naturelles (esprits, revenants, etc.) | general phenomena ~ magic and supernaturalism (spirits, ghosts, etc.) |
| 38 | 44G | 46 | loi et jurisprudence | law and jurisprudence |
| 39 | 42A | 41 | procréation, naissance et petite enfance | procreation, birth and (early) youth |
| 40 | 25I | 40 | vue de ville et paysage avec constructions façonnées par l'homme | city-view, and landscape with man-made constructions |

## Marqueurs par notation (N3 non concerné, détail en JSON)

Voir `marqueurs_couples` dans le JSON.

