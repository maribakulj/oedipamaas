# Détecter systématiquement les divergences sémantiques fr/en d'une même notation : faisabilité

Étude courte, demandée sans en faire un chantier prioritaire (décision du 15/12). Sans LLM à l'exécution. Pas d'outil de production : `scripts/etude_divergences.py` est un script d'essai. Version 1.0.0 du registre ; ressource Iconclass, commit `0595358b` (CC0 1.0).

## 1. La question, et ce qu'on peut y répondre

Deux libellés d'une même notation peuvent s'écarter pour des raisons très différentes, que les détecteurs ne distinguent pas d'emblée :

| Cause | Exemple du registre | Nature |
|---|---|---|
| libellé d'une autre notation (décalage) | 95B(HERO & LEANDER) : fr « Ino » | mécanique |
| omission ou ajout local | 71N1342 : « serviteur » omis | traduction |
| lecture différente, deux scènes valides | 11H(LUKE)52 : « portrait à la Madone » / « of the Madonna » | **divergence sémantique réelle** |
| formulation libre, même référent | « the elders bribe the soldiers with money » / « soudoient les soldats de garde avec une somme d'argent » | variation sans divergence |

On sépare donc deux sous-questions : (A) repérer les **défauts mécaniques** (libellé étranger à la notation) ; (B) repérer les **divergences réelles** de lecture. L'essai montre que (A) est faisable à bas coût, et que (B) ne l'est pas avec les signaux disponibles.

## 2. Signaux disponibles sans modèle

| Détecteur | Signal | Données |
|---|---|---|
| D1 chiffres | ensemble des nombres (références bibliques, dates) égal dans les deux libellés | libellés |
| D2 types | type de sous-division d'une « histoire de… » (jeunesse, amours, exploits, souffrance, attributs, triomphe…) reconnu par motifs, disjoint entre en et fr | libellés ; 14 motifs bilingues |
| D3 noms | noms propres (majuscule hors début de libellé, plié en minuscules sans accents) appariés par trigrammes de caractères (Dice ≥ 0,5), proportion < 0,5 d'un côté ou de l'autre | libellés |
| D4 lexique | couverture des mots de contenu : identité, préfixe commun de 5 lettres ou Dice ≥ 0,62 (cognats), ou lien du lexique DBnary fr>en (`dbnary_trad.tsv`, 241 735 lignes) ; min(couverture en dans fr, fr dans en) < 0,34, au moins 3 mots de contenu de chaque côté | libellés + lexique |
| D5 mots-clés | même couverture sur les mots-clés kw en et fr de la notation, seuil 0,25 | kw fr (ressource), kw en (même commit) |
| combinaisons | ET_D3_D5 (D3 et D5), VOTE2, VOTE3 (au moins 2 ou 3 détecteurs) ; UNION (au moins un) | |

Non testés : alignement par les ressources d'ordre supérieur (WOLF, WoNeF, AAT : `mesure_ressources_lexicales/lexiques/`) ; comparaison avec les autres langues (le fr comme valeur aberrante parmi cz, pt, es, jp, nl…), dont le principe est exposé au § 6 ; tout modèle d'embeddings ou d'inférence (hors du cadre « sans LLM à l'exécution », et d'ailleurs cela ferait entrer un modèle).

## 3. Protocole de l'essai

- **Population d'échantillonnage** : notations ayant un libellé en et un libellé fr, une seule occurrence de clé dans chaque fichier, hors Shakespeare, hors notations du registre, avec fr ≠ en : 39 520.
- **Échantillon** : 600 notations, tirées en triant par SHA-256 de `graine|notation` (graine `registre_ressources_20261215`).
- **Cas connus (positifs)** : les 101 notations du registre dont la catégorie est `erreur_confirmee`, `erreur_de_traduction` ou `divergence_semantique`, vérifiées, hors erreurs de clé : 49 racines 95B, 30 membres de blocs décalés, 17 `12OO13…`, 5 isolées. **Biais** : ces cas viennent surtout de trois mécanismes ; ils portent beaucoup de noms propres ; D2 les a en partie produits (le rappel de D2 est circulaire).
- **Relecture** : 130 notations de l'échantillon (50 signalées par au moins un détecteur, 80 non signalées, tirées par hachage) relues par un **juge unique** (l'agent chercheur), non adjudiqué, à l'aveugle pour les non signalées : E = équivalents, N = nuance (ajout, omission légère, même référent), R = divergence réelle, ? = indécidable. Feuille : `etude/feuille_relecture.tsv` ; jugements : `etude/jugements_relecture.tsv` ; clé de détection : `etude/cle_relecture.tsv`.
- Intervalles de Wilson à 95 %.

## 4. Résultats

Rappel sur les cas connus (n = 101 ; le détecteur ne s'applique pas toujours : « appl. ») et taux de signalement sur l'échantillon (n = 600) :

| Détecteur | Rappel connus | IC 95 % | Appl. connus | Taux échantillon | IC 95 % | Appl. éch. |
|---|---|---|---|---|---|---|
| D1 chiffres | 0/101 | [0 ; 3,7 %] | 0 | 0,3 % | [0,1 ; 1,2 %] | 18 |
| D2 types | 27/101 (circulaire) | [19 ; 36 %] | 37 | 0 % (par construction) | [0 ; 0,6 %] | 137 |
| D3 noms | 77/101 | [67 ; 84 %] | 100 | 18,2 % | [15,3 ; 21,5 %] | 400 |
| D4 lexique | 22/101 | [15 ; 31 %] | 47 | 4,2 % | [2,8 ; 6,1 %] | 507 |
| D5 mots-clés | 74/101 | [64 ; 81 %] | 77 | 7,0 % | [5,2 ; 9,3 %] | 500 |
| UNION | 99/101 | [93 ; 99 %] | 101 | 27,0 % | [23,6 ; 30,7 %] | 593 |
| ET_D3_D5 | 56/101 | [46 ; 65 %] | 101 | 0,3 % | [0,1 ; 1,2 %] | 593 |
| VOTE2 | 78/101 | [68 ; 84 %] | 101 | 2,7 % | [1,6 ; 4,3 %] | 593 |
| VOTE3 | 23/101 | [16 ; 32 %] | 101 | 0 % | [0 ; 0,6 %] | 593 |

Par famille, la réunion des détecteurs signale 49/49 racines 95B, 30/30 membres de blocs, 17/17 `12OO13…` et 3/5 cas isolés. D2 donne 0 sur l'échantillon **par construction** : toutes les notations signalées par D2 étaient déjà au registre (donc hors population) ; ce n'est pas une mesure de précision.

Relecture (juge unique) :

| | E | N | R | ? | Total |
|---|---|---|---|---|---|
| signalées | 43 | 7 | 0 | 0 | 50 |
| non signalées | 72 | 8 | 0 | 0 | 80 |

- **Aucune divergence réelle (R) n'a été trouvée dans les 130 relues** : borne supérieure à 95 % de la fréquence de R dans l'échantillon, 2,3 % (règle de trois). Les 16 notations signalées par VOTE2 dans l'échantillon (relues à part) n'en contiennent pas non plus (2 nuances, « of Aeneas » omis et « nephews / petits-fils »).
- Les nuances (N) représentent 15 sur 130 (11,5 %) et sont aussi fréquentes parmi les signalées (14 %) que les non signalées (10 %) : **les détecteurs ne distinguent pas la nuance de la formulation libre** ; un seuil plus sévère ne le ferait pas.
- Valeur prédictive estimée (Bayes : rappel·p / (rappel·p + taux·(1−p)), `etude/bilan_relecture.txt`). On prend p = 0,3 % (126 défauts mécaniques de même type dans 40 000 notations, soit une borne basse puisque le registre n'est pas exhaustif) : D3 1,2 % ; D4 1,5 % ; D5 3,1 % ; UNION 1,1 % ; **VOTE2 7,9 % ; ET_D3_D5 36 %** ; avec p = 1 % : 22 % et 65 %. Les valeurs « 100 % » de D2 et VOTE3 sont sans objet (0 signalement dans l'échantillon : la valeur prédictive n'est pas estimable, seulement bornée par les effectifs).

## 5. Détecteurs structurels exhaustifs, qui ont alimenté le registre

Ils ne cherchent pas une divergence de sens ; ils cherchent des **signatures mécaniques** sur l'ensemble des 40 716 notations ; chaque signalement a été relu :

| Détecteur | Signalés | Relus et confirmés |
|---|---|---|
| fr identique à en, ≥ 2 mots grammaticaux anglais, hors fables latines | 12 sur 720 libellés identiques | 12 / 12 (+ 1 fragment anglais trouvé à part) |
| bloc d'enfants décalés (rang constant) | 4 blocs | 4 / 4 |
| doubles lettres : fr identique pour des en différents | 17 sur 3 341 paires | 17 / 17 |
| clés dupliquées ou orphelines (en, fr) | 7 | 7 / 7 |
| racines 95B : libellé fr = nom des enfants d'une autre racine | 49 | 49 / 49 |

Précision observée proche de 100 % (relecture exhaustive de chaque signalement) : mais ces effectifs sont faibles, et les cas ont servi à définir les motifs ; ce ne sont pas des estimations indépendantes de la précision.

## 6. Ce qui reste faisable, et ce qui ne l'est pas

1. **Faisable, bon marché, à rejouer à chaque version de la ressource** : les détecteurs structurels du § 5, plus le recoupement libellé / mots-clés (kw suit le libellé fr fautif : il n'apporte pas d'information indépendante sur le fr lui-même, mais il rend la divergence en/fr visible dans l'index) ; et le filtre ET_D3_D5 comme **classeur** pour une relecture humaine (environ 0,3 % des notations, soit une centaine, un tiers environ de défauts mécaniques sous l'hypothèse p = 0,3 %).
2. **Faisable en principe, non testé** : le fr comme valeur aberrante parmi les autres langues (si cz, pt, es, jp s'accordent entre elles et avec en sur les noms propres et les chiffres, et si le fr s'en écarte, c'est un signal fort). Limite connue : les défauts de décalage sont partagés par d'autres langues (de, fi, it pour 95B(HERO & LEANDER)), ce qui réduit l'indépendance ; il faudrait choisir les langues non touchées.
3. **Non faisable avec ces signaux** : les divergences réelles à la 11H(LUKE)52. L'écart y est une préposition qui change le rôle d'un participant ; ni les chiffres, ni les noms propres, ni la couverture lexicale ne le voient. Seule une lecture (humaine, ou un modèle de langue hors exécution, ce qui est une décision à prendre) le détecte. L'essai ne montre aucune divergence réelle sur 130 relues : si elles existent, elles sont rares (< 2,3 % à 95 %), et le registre n'en compte qu'une.
4. **À ne pas faire** : un détecteur à seuil unique sur la couverture lexicale ou les noms propres : 18 % de signalements pour D3 (noms variant d'une langue à l'autre : Zenobius / Zénobe, Pashur / Pashehur, Hero / Héro), taux sans valeur prédictive utile.

## 7. Limites

- Juge unique, non adjudiqué, de même nature que l'auteur des détecteurs ; pas de mesure d'accord. Les jugements E / N / R reposent sur une lecture par un agent, non sur un expert d'iconographie.
- Les cas connus ne sont pas un échantillon représentatif des défauts : rappel biaisé vers les mécanismes déjà connus ; D2 circulaire.
- Le taux de signalement de l'échantillon est une borne haute de la fausse alarme (des défauts non encore enregistrés y subsistent) ; les valeurs prédictives dépendent de la prévalence p supposée, inconnue.
- Le lexique DBnary est parcimonieux pour les expressions d'iconographie : D4 ne s'applique qu'à 85 % des cas et couvre peu les positifs (rappel 22 % sur 47 applicables).
- Seules les paires fr / en ont été étudiées ; les entrées sans libellé fr (774 clés) et les clés à doublon sont exclues.
- Aucun contrôle de la sensibilité aux seuils (0,5, 0,62, 0,34, 0,25) n'a été fait ; ils ont été fixés avant la mesure, sans optimisation sur les cas connus. Le script est déterministe.
