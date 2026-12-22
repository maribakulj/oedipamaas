# Rappel de bout en bout R-B, premier résultat : E7 sur 60 textes de P-comp (22/12)

Protocole : `PROTOCOLE_C5_SUIVANTE_RAPPEL.md`, § 10.2 et § 10.3 (projet 0.3). Données, consigne, annotations,
adjudication, scripts et commandes : `/home/user/donnees/campagnes_2012/c5_suivante/r_b/`, archivés sur
`donnees/banc-graphes`, sans les textes du corpus. Ni référence scellée ni jeu indépendant ouverts.

> **Statut.** La référence ne vient que de la phase 1 : annotation ouverte, aveugle et adjugée. La phase 2, le jugement
> du regroupement des couples, n'est pas faite. Le rappel est donc relatif à ce que les annotateurs ont trouvé. La
> précision de la fin du § 2 est indicative : un couple absent de la référence n'est pas prouvé faux. Seule E7 est
> mesurée, avec ses sorties du 19/12 ; aucune comparaison entre états n'est faite. Les annotateurs sont des agents, et la
> contre-annotation humaine est préparée sans être faite.

## 1. Référence

- **Échantillon.** 120 textes tirés sans regarder le moteur : 60 de P-comp (40 fr, 20 en) et 60 de P-réel (12 par
  strate). Seuls les 60 textes de P-comp ont des sorties de moteur.
- **Consigne.** `CONSIGNE_RB_PHASE1.md`, version 0.2, issue d'un pilote de 10 textes. Elle demande la notation la plus
  précise que le texte seul justifie, une par contenu distinct.
- **Annotation.** Deux annotateurs indépendants ont donné 433 et 444 notations, dont 326 en commun (F1 exact 0,74). Les
  premières lectures sont scellées.
- **Adjudication.** Un troisième lecteur, aveugle à l'auteur, a jugé les 225 notations proposées par un seul
  annotateur : 138 retenues, 81 retirées, 6 précisées.
- **Référence obtenue.** 470 notations ; 10 textes n'en ont aucune.

## 2. Rappel de E7 (60 textes de P-comp)

| | fr (40 textes, 147 codes) | en (20 textes, 73 codes) |
|---|---|---|
| rappel exact | **0,41** [0,32 ; 0,50] | **0,44** [0,33 ; 0,54] |
| retrouvé en amont seulement (ancêtre strict) | 0,20 [0,13 ; 0,27] | 0,12 [0,05 ; 0,20] |
| exact ou en amont | 0,61 | 0,55 |

L'estimation est la moyenne pondérée par texte, avec un bootstrap par texte. Ces intervalles n'ont pas été validés par
simulation, contrairement à ceux de la précision.

- **Lectures filtrées de E7.** Codes de la référence produits par E7 puis écartés, sur 58 en français et 32 en anglais :
  - vue (c) : 19 en français, 8 en anglais ;
  - rang de traduction : 15 en français, 4 en anglais ;
  - variante qui retire des sens (A-lex) : 56 sur 58 en français.
  La vue (c) monte la précision, mais elle perd environ un tiers des codes justes que E7 trouve en français. Ce n'est
  pas une politique gratuite.
- **Précision indicative** (couple de la référence, ou ancêtre d'un couple de la référence) : 1,5 % en français, 5,7 %
  en anglais. Ces valeurs sont du même ordre que la mesure du 19/12.

## 3. Omissions (requête fermée, outil de la PR #82)

| première cause, lecture littérale | fr (89) | en (41) |
|---|---|---|
| compilation | 42 | 18 |
| hors portée | 26 | 7 |
| K, lexicalisation | 9 | 6 |
| K, connaissances | 7 | 3 |
| mixte | 5 | 7 |
| lecteur, noyau, sélection | 0 | 0 |

- En lecture stricte, K se répartit autrement : lexicalisation 1 et 0, connaissances 15 et 9.
- Dans la lecture « ensemble des causes », le lecteur figure 5 fois en français et 6 en anglais.
- 21 causes K portent sur des atomes dont les candidats sont comptés plus strictement que par le noyau. Elles sont à lire
  avec prudence.
- Le codage libre et la requête fermée concordent sur tous les codes de la référence. La sélection ne cause aucune
  omission : comme en R-A, le codage libre produit tout ce que la requête fermée établit.
- **Contrôle de l'hypothèse de R-A1.** Sur 14 fiches positives, la notation de la fiche est dans la référence pour 12.
  Pour une autre, la référence n'a qu'un ancêtre ; la dernière en est absente. L'hypothèse de R-A1 tient donc pour
  l'essentiel.

## 4. Lecture

- E7 trouve environ 40 % des notations qu'un lecteur attentif tire du texte, et 60 % au moins à un niveau plus général.
  Les omissions viennent d'abord de la compilation et des notations hors portée, avant K. Le lecteur, le noyau et la
  sélection n'y sont presque pour rien.
- Le gain de validité le plus direct est donc dans la compilation des définitions, qui produit des requêtes, plus que dans
  K. Ce constat est à confirmer sur P-réel et sur l'état intégré.
- Les filtres de lecture échangent du rappel contre de la précision, dans des proportions désormais mesurées. Aucun ne
  doit devenir une politique sans ce compte.

## 5. Limites

- La phase 2 n'est pas faite, et le sens du biais de la phase 1 est inconnu.
- L'échantillon est petit (60 textes) et ne contient pas encore P-réel.
- La base de E7 est antérieure au code de l'outil : `OEDIPAMAAS_INDEX_PERIME=accepter`, déclaré.
- Les tests de la mesure sont de son auteur seul.
- La pondération suit le plan de sondage. Les 6 paires absentes de l'index (clés, noms libres) sont classées hors portée.
