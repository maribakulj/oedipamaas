# Rappel de bout en bout, instruments déterministes R-A (20/12) : résultats

Protocole : `PROTOCOLE_C5_SUIVANTE_RAPPEL.md`, § 10.1 et § 10.3 (projet 0.2). Données, scripts, commandes et manifeste
d'identité des états : `/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra/` (`RAPPEL_RA.md`, `rappel_ra.json`,
`MANIFESTE_ETATS.json`), archivés sur `donnees/banc-graphes`. Développement seulement : ni référence scellée ni jeu
indépendant ouverts. Ces instruments sont construits ; leurs chiffres ne s'étendent pas à une population.

## 1. R-A1 : fiches françaises de P-comp

Code attendu = notation de la fiche de chacun des 100 textes français positifs, **sous l'hypothèse non vérifiée** que le
texte la justifie (R-B la contrôlera). L'anglais positif est perdu.

| état | retrouvé exactement | retrouvé en amont (ancêtre strict) | omis |
|---|---|---|---|
| E0 à E5 | 12 | 33 | 55 (dont le texte 156, interrompu) |
| E6, E7 | 12 | 34 | 54 |

- Les 12 codes retrouvés sont les mêmes dans tous les états, tous `conditionnel`. E7 produit environ 259 codes par texte.
- En amont : 5 fiches à un pas, 9 à deux, 20 à trois ou plus. Un ancêtre n'est pas le code.
- **Pertes des lectures filtrées de E7, sur les 12 codes retrouvés** :
  - vue (c) (A-c) : 5 perdus ;
  - rang de traduction (A-pref) : 5 perdus (7 sous la politique historique) ;
  - variante qui retire des sens (A-lex) : 11 perdus ;
  - certification (A-cert) : 12 perdus ;
  - renforcement (A-renf) : aucun.
  Le 19/12, aucun juste n'avait été observé parmi les couples que la vue (c) écarte, mais cela ne prouvait pas l'absence
  de perte (rectificatif de `CAMPAGNE_C5_1912_RESULTATS.md`, § 0). Ici, sur un autre instrument, la vue (c) perd 5 des
  12 codes attendus. L'effectif est petit et l'hypothèse sur les fiches reste à vérifier. Il suffit pourtant pour ne pas
  faire de la vue (c) une politique sans mesure du rappel (R-B).
- **Attribution des 88 omissions exactes de E7** (requête fermée de la vraie notation, compilation Iconclass réelle).
  La requête fermée conclut pour exactement les 12 codes retrouvés, et pour aucune omission : la **sélection n'est pour
  rien** dans les omissions (cause 5 vide).

  | première cause (lecture littérale) | omissions |
  |---|---|
  | hors portée (lettres doublées 24, type attribut 8, type concept 6, gabarit 1) | 39 |
  | compilation | 39 |
  | lecteur | 3 |
  | K, lexicalisation | 2 |
  | K, connaissances | 2 |
  | mixte | 2 |
  | noyau | 1 |

  En lecture stricte de K : lexicalisation 0, connaissances 5, mixte 1.

## 2. R-A2 : banc de développement, requête fermée

- E7 (853b607a) et la tête de `main` (d6c41d5d) donnent les mêmes résultats, paire par paire : statut, requête compilée,
  graphe de lecture et atomes manquants. Les produits de la chaîne de base sont identiques octet pour octet.
- Omissions : 250 en français, 238 en anglais. Les 14 nombres de la première cause sont ceux du bilan 0.4 (§ 2, point 3).
  La comparaison paire par paire avec 0.4 est impossible : ses sorties par paire n'ont pas été conservées.
- Un seul écart avec 0.4, hors omissions : dc-017 (en) passe de `etablie` à `etablie_sous_hypotheses`, avec une hypothèse
  de désignation pour les noms propres.
- Sensibilité de la lecture de K (première cause, littérale puis stricte) :
  - français : lexicalisation 19 → 10, connaissances 11 → 25 ;
  - anglais : lexicalisation 34 → 8, connaissances 10 → 27.
  La part de K dans les omissions est stable, mais sa répartition entre lexicalisation et connaissances dépend de la
  lecture.

## 3. Lecture

- Les omissions viennent d'abord de ce que la compilation ne traite pas : notations hors portée et définitions non
  compilées en entier, 78 sur 88 en R-A1, 65 % et 60 % en R-A2. K, le lecteur et le noyau viennent loin derrière.
- Le travail fusionné depuis le 14/12 n'a changé ni le rappel R-A1 ni les omissions R-A2.
- Les filtres de lecture qui montent la précision perdent des codes attendus. On ne peut pas les comparer sans une mesure
  du rappel sur une référence vérifiée (R-B).

## 4. Limites et choix de méthode

- **Outil.** La requête fermée d'une vraie notation, avec ses atomes manquants, est posée par `complement.pl`, un script
  de la mesure 0.4 conservé sur la branche de données. Aucun outil du dépôt ne le fait. Un outil Prolog du dépôt devra le
  remplacer avant la campagne suivante.
- **Règle 0 (hors portée).** Elle est lue de façon conservatrice : statut `non_prise_en_charge` et requête `aucune`. Les
  constructions négatives dont une requête existe (fiche 156, mn-016) restent en « compilation ».
- **Délai.** Il n'est pas isolé en R-A1, car aucun texte positif n'est interrompu en E7.
- **Mesures non faites** :
  - R-A1 sur la tête de `main` ;
  - relecture indépendante des omissions de cause 4 ;
  - contrefactuels (délai long, K d'essai).
- **Lecteur anglais.** Stanza a été réinstallé (1.10.1, avec torch 2.5.1). L'identité de ses modèles avec ceux de 0.4
  n'est pas démontrée. Les nombres anglais de R-A2 sont pourtant identiques.
